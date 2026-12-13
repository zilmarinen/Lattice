//
//  HexagonVertexLatticeTests.swift
//  Lattice
//
//  Created by Zack Brown on 28/08/2026.
//

import Deltille
@testable import Lattice
import Testing

private class Lattice: VertexLattice<Chunk, Value> {}

private class Chunk: TileChunk<Hexagon> {}

private struct Value: DataStoreValue {
    
    internal typealias T = Triangle
    
    internal let vertex: Hexagon.Vertex
    
    internal let footprint: Set<Hexagon.Vertex>
    
    internal let value: String
    
    internal init(vertex: Hexagon.Vertex,
                  value: String,
                  footprint: Set<Hexagon.Vertex>? = nil) {
        
        self.vertex = vertex
        self.value = value
        self.footprint = footprint ?? [vertex]
    }
}

@MainActor
struct HexagonVertexLatticeTests {
    
    // MARK: Lattice
    
    @Test
    func valueStorageAndRetrieval() {
        
        let lattice = Lattice()
        
        let vertex0 = Hexagon.Vertex(-6, 10, -5)
        let vertex1 = Hexagon.Vertex(24, -13, -12)
        
        lattice.set(.init(vertex: vertex0,
                          value: vertex0.id))
        
        lattice.set(.init(vertex: vertex1,
                          value: vertex1.id))
        
        let result0 = lattice.value(for: vertex0)
        let result1 = lattice.value(for: vertex1)
        
        #expect(vertex0 == result0?.vertex)
        #expect(vertex0.id == result0?.value)
        #expect(vertex1 == result1?.vertex)
        #expect(vertex1.id == result1?.value)
    }
    
    @Test
    func valueDeletion() {
        
        let lattice = Lattice()
        
        let vertex = Hexagon.Vertex(-13, 10, 4)
        
        let footprint = Set(vertex.vertices + [vertex])
        
        lattice.set(.init(vertex: vertex,
                          value: vertex.id,
                          footprint: footprint))
        
        lattice.remove([vertex])
        
        let regions = lattice.store.regions
        let chunks = regions.flatMap(\.chunks)
        
        let dirtyRegions = lattice.grid.dirtyRegions
        let dirtyChunks = Set(dirtyRegions.flatMap {
            
            $0.dirtyChunks.map(\.boundingVolume.tile)
        })
        
        #expect(regions.count == 0)
        #expect(chunks.count == 0)
        
        #expect(dirtyRegions.count == 1)
        #expect(dirtyChunks.count == 1)
    }
    
    @Test
    func soilablePropagation() {
        
        let lattice = Lattice()
        
        let vertex = Hexagon.Vertex(-13, 10, 4)
        
        let tiles = vertex.tiles.map {
            
            Hexagon($0.vertex.vector(1.0), 1.0)
        }
        
        let chunk = tiles[0].transpose(.tile,
                                       .chunk)
        let region = tiles[0].transpose(.tile,
                                        .region)
        
        lattice.set(.init(vertex: vertex,
                          value: vertex.id))
        
        let dirtyRegions = lattice.grid.dirtyRegions
        let dirtyChunks = dirtyRegions.flatMap(\.dirtyChunks)
        
        #expect(dirtyRegions.count == 1)
        #expect(region == dirtyRegions.first?.boundingVolume.tile)
        
        #expect(dirtyChunks.count == 1)
        #expect(chunk == dirtyChunks.first?.boundingVolume.tile)
    }
    
    @Test
    func latticeMerge() throws {
        
        let source = Lattice()
        let target = Lattice()
        
        let vertex = Hexagon.Vertex(-13, 10, 4)
        let tile = Hexagon(-13, 9, 4)
        let region = tile.transpose(.tile,
                                    .region)
        
        source.set(.init(vertex: vertex,
                         value: vertex.id))
        
        let slice = source.slice(for: region)
        
        try target.merge(#require(slice))
        
        #expect(vertex.id == target.value(for: vertex)?.value)
        #expect(source.value(for: vertex) == nil)
        
        let sourceRegions = source.store.regions
        let targetRegions = target.store.regions
        
        #expect(sourceRegions.count == 1)
        #expect(sourceRegions.flatMap(\.chunks).count == 0)
        
        #expect(targetRegions.count == 1)
        #expect(targetRegions.flatMap(\.chunks).count == 1)
    }
    
    @Test
    func mergeConflict() throws {
        
        let source = Lattice()
        let target = Lattice()
        
        let vertex = Hexagon.Vertex(-13, 10, 4)
        let tile = Hexagon(-13, 9, 4)
        let region = tile.transpose(.tile,
                                    .region)
        
        source.set(.init(vertex: vertex,
                         value: "source"))
        
        target.set(.init(vertex: vertex,
                         value: "target"))
        
        let slice = source.slice(for: region)
        
        try target.merge(#require(slice))
        
        #expect(target.value(for: vertex)?.value == "target")
        #expect(target.store.regions.flatMap(\.chunks).count == 1)
    }
    
    // MARK: Lattice Slice
    
    @Test
    func latticeSlice() {
        
        let lattice = Lattice()
        
        let vertex = Hexagon.Vertex(-13, 10, 4)
        let tile = Hexagon(-13, 9, 4)
        let region = tile.transpose(.tile,
                                    .region)
        
        let footprint = Set(vertex.vertices + [vertex])
        
        lattice.set(.init(vertex: vertex,
                          value: vertex.id,
                          footprint: footprint))
        
        let slice = lattice.slice(for: region)
        
        let vertices = slice?.chunks.flatMap {
            
            $0.store.data.keys
            
        } ?? []
        
        let values = slice?.chunks.flatMap {
            
            $0.store.data.values
            
        } ?? []
        
        #expect(slice?.region.boundingVolume.tile == region)
        #expect(values.count == footprint.count)
        #expect(vertices.contains(vertex))
    }
    
    @Test
    func sliceRemove() {
        
        let lattice = Lattice()
        
        let vertex = Hexagon.Vertex(-13, 10, 4)
        let tile = Hexagon(-13, 9, 4)
        let region = tile.transpose(.tile,
                                    .region)
        
        let footprint = Set(vertex.vertices + [vertex])
        
        lattice.set(.init(vertex: vertex,
                          value: vertex.id,
                          footprint: footprint))
        
        let slice = lattice.slice(for: region)
        
        slice?.remove(keys: [vertex])
        
        #expect(lattice.value(for: vertex) == nil)
        #expect(slice?.chunks.count == 1)
        #expect(slice?.region.soilable.isDirty == true)
        #expect(slice?.region.chunks.map(\.soilable.isDirty) == [true])
    }
    
    @Test
    func sliceMiss() {
        
        let lattice = Lattice()
        
        let tile = Hexagon(99, 0, -99)
        let region = tile.transpose(.tile,
                                    .region)
        
        #expect(lattice.slice(for: region) == nil)
    }
}

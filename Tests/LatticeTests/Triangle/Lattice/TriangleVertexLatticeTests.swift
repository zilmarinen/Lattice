//
//  TriangleVertexLatticeTests.swift
//  Lattice
//
//  Created by Zack Brown on 28/08/2026.
//

import Deltille
@testable import Lattice
import Testing

private class Lattice: VertexLattice<Chunk, Value> {}

private class Chunk: TileChunk<Triangle> {}

private struct Value: DataStoreValue {
    
    internal typealias T = Hexagon
    
    internal let vertex: Triangle.Vertex
    
    internal let footprint: Set<Triangle.Vertex>
    
    internal let value: String
    
    internal init(vertex: Triangle.Vertex,
                  value: String,
                  footprint: Set<Triangle.Vertex>? = nil) {
        
        self.vertex = vertex
        self.value = value
        self.footprint = footprint ?? [vertex]
    }
}

@MainActor
struct TriangleVertexLatticeTests {
    
    // MARK: Data Store
    
    @Test
    func valueStorageAndRetrieval() {
        
        let lattice = Lattice()
        
        let vertex0 = Triangle.Vertex(-15, 17, -1)
        let vertex1 = Triangle.Vertex(6, -12, 7)
        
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
        
        let vertex = Triangle.Vertex(9, 4, -12)
        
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
        #expect(dirtyChunks.count == 3)
    }
    
    // MARK: Lattice Slice
    
    @Test
    func latticeSlice() {
        
        let lattice = Lattice()
        
        let vertex = Triangle.Vertex(9, 4, -12)
        let tile = Triangle(8, 4, -12)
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
}

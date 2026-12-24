//
//  HexagonLatticeTests.swift
//  Lattice
//
//  Created by Zack Brown on 11/03/2026.
//

import Deltille
@testable import Lattice
import Testing

private class Lattice: TileLattice<Chunk, Value> {}

private class Chunk: TileChunk<Hexagon> {}

private struct Value: DataStoreValue {
    
    internal typealias T = Hexagon
    
    internal let vertex: Hexagon
    
    internal let footprint: Set<Hexagon>
    
    internal let value: String
    
    internal init(vertex: Hexagon,
                  value: String,
                  footprint: Set<Hexagon>? = nil) {
        
        self.vertex = vertex
        self.value = value
        self.footprint = footprint ?? [vertex]
    }
}

@MainActor
struct HexagonLatticeTests {
    
    // MARK: Lattice
    
    @Test
    func valueStorageAndRetrieval() {
        
        let lattice = Lattice()
        
        let tile0 = Hexagon(22, -5, -17)
        let tile1 = Hexagon(3, -2, -1)
        
        lattice.set(.init(vertex: tile0,
                          value: tile0.id))
        
        lattice.set(.init(vertex: tile1,
                          value: tile1.id))
        
        let result0 = lattice.value(for: tile0)
        let result1 = lattice.value(for: tile1)
        
        #expect(tile0 == result0?.vertex)
        #expect(tile0.id == result0?.value)
        #expect(tile1 == result1?.vertex)
        #expect(tile1.id == result1?.value)
    }
    
    @Test
    func valueDeletion() {
        
        let lattice = Lattice()
        
        let tile = Hexagon(-13, 9, 4)
        
        lattice.set(.init(vertex: tile,
                          value: tile.id))
        
        lattice.remove([tile])
        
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
    func multiChunkFootprintDeletion() {
        
        let lattice = Lattice()
        
        let tile0 = Hexagon(2, 0, -2)
        let tile1 = Hexagon(3, 0, -3)
        
        #expect(tile0.transpose(.tile,
                                .chunk) != tile1.transpose(.tile,
                                                           .chunk))
        
        lattice.set(.init(vertex: tile0,
                          value: "multi",
                          footprint: [tile0, tile1]))
        
        lattice.remove([tile0])
        
        #expect(lattice.value(for: tile1) == nil)
        
        let dirtyRegions = lattice.grid.dirtyRegions
        let dirtyChunks = Set(dirtyRegions.flatMap {
            
            $0.dirtyChunks.map(\.boundingVolume.tile)
        })
        
        #expect(dirtyRegions.count == 1)
        #expect(dirtyChunks.count == 2)
    }
    
    @Test
    func rejectedSetDoesNotPropagate() {
        
        let lattice = Lattice()
        
        let tile0 = Hexagon(22, -5, -17)
        
        lattice.set(.init(vertex: tile0,
                          value: "anchor"))
        
        let tileFar = Hexagon(100, -40, -60)
        
        // Collides with the anchor's footprint -> store must reject.
        #expect(lattice.set(.init(vertex: tileFar,
                                  value: "rejected",
                                  footprint: [tileFar, tile0])) == false)
        
        #expect(lattice.value(for: tileFar) == nil)
        
        let dirtyRegions = lattice.grid.dirtyRegions
        let dirtyChunks = Set(dirtyRegions.flatMap {
            
            $0.dirtyChunks.map(\.boundingVolume.tile)
        })
        
        #expect(dirtyRegions.count == 1)
        #expect(dirtyChunks.count == 1)
    }
    
    @Test
    func soilablePropagation() {
        
        let lattice = Lattice()
        
        let tile = Hexagon(22, -5, -17)
        let chunk = tile.transpose(.tile,
                                   .chunk)
        let region = tile.transpose(.tile,
                                    .region)
        
        lattice.set(.init(vertex: tile,
                          value: tile.id))
        
        let dirtyRegions = lattice.grid.dirtyRegions
        let dirtyChunks = dirtyRegions.flatMap(\.dirtyChunks)
        
        #expect(dirtyRegions.count == 1)
        #expect(region == dirtyRegions.first?.boundingVolume.tile)
        
        #expect(dirtyChunks.count == 1)
        #expect(chunk == dirtyChunks.first?.boundingVolume.tile)
    }
    
    @Test
    func testFootprint() {
        
        let lattice = Lattice()
        
        let tile = Hexagon(22, -5, -17)
        
        let footprint = Set(tile.adjacent + [tile])
        
        lattice.set(.init(vertex: tile,
                          value: tile.id,
                          footprint: footprint))
        
        lattice.remove([tile])
        
        let regions = lattice.store.regions
        let chunks = regions.flatMap(\.chunks)
        
        #expect(regions.count == 0)
        #expect(chunks.count == 0)
    }
    
    @Test
    func latticeMerge() throws {
        
        let source = Lattice()
        let target = Lattice()
        
        let tile = Hexagon(15, -6, -9)
        let region = tile.transpose(.tile,
                                    .region)
        
        source.set(.init(vertex: tile,
                         value: tile.id))
        
        let slice = source.slice(for: region)
        
        try target.merge(#require(slice))
        
        #expect(tile.id == target.value(for: tile)?.value)
        #expect(source.value(for: tile) == nil)
        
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
        
        let tile = Hexagon(15, -6, -9)
        let region = tile.transpose(.tile,
                                    .region)
        
        source.set(.init(vertex: tile,
                         value: "source"))
        
        target.set(.init(vertex: tile,
                         value: "target"))
        
        let slice = source.slice(for: region)
        
        try target.merge(#require(slice))
        
        #expect(target.value(for: tile)?.value == "target")
        #expect(target.store.regions.flatMap(\.chunks).count == 1)
    }
    
    // MARK: Lattice Slice
    
    @Test
    func latticeSlice() {
        
        let lattice = Lattice()
        
        let tile = Hexagon(15, -6, -9)
        let region = tile.transpose(.tile,
                                    .region)
        
        let footprint = Set(tile.adjacent + [tile])
        
        lattice.set(.init(vertex: tile,
                          value: tile.id,
                          footprint: footprint))
        
        let slice = lattice.slice(for: region)
        
        let tiles = slice?.chunks.flatMap {
            
            $0.store.data.keys
            
        } ?? []
        
        let values = slice?.chunks.flatMap {
            
            $0.store.data.values
            
        } ?? []
        
        #expect(values.count == footprint.count)
        #expect(tiles.contains(tile))
    }
    
    @Test
    func sliceRemove() {
        
        let lattice = Lattice()
        
        let tile = Hexagon(15, -6, -9)
        let region = tile.transpose(.tile,
                                    .region)
        
        let footprint = Set(tile.adjacent + [tile])
        
        lattice.set(.init(vertex: tile,
                          value: tile.id,
                          footprint: footprint))
        
        let slice = lattice.slice(for: region)
        
        slice?.remove(keys: [tile])
        
        #expect(lattice.value(for: tile) == nil)
        #expect(slice?.chunks.count == 1)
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

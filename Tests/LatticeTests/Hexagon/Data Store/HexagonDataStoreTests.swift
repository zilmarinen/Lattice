//
//  HexagonDataStoreTests.swift
//  Lattice
//
//  Created by Zack Brown on 11/03/2026.
//

import Deltille
@testable import Lattice
import Testing

private class DataStore: TileDataStore<Value> {}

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
struct HexagonDataStoreTests {
    
    // MARK: Data Store
    
    @Test
    func valueStorageAndRetrieval() {
        
        let dataStore = DataStore()
        
        let tile0 = Hexagon(22, -5, -17)
        let tile1 = Hexagon(3, -2, -1)
        
        dataStore.set(.init(vertex: tile0,
                            value: tile0.id))
        
        dataStore.set(.init(vertex: tile1,
                            value: tile1.id))
        
        let result0 = dataStore.value(for: tile0)
        let result1 = dataStore.value(for: tile1)
        
        #expect(tile0 == result0?.vertex)
        #expect(tile0.id == result0?.value)
        #expect(tile1 == result1?.vertex)
        #expect(tile1.id == result1?.value)
    }
    
    @Test
    func valueUpdate() {
        
        let dataStore = DataStore()
        
        let tile = Hexagon(22, -5, -17)
        
        dataStore.set(.init(vertex: tile,
                            value: "old"))
        
        dataStore.set(.init(vertex: tile,
                            value: "new"))
        
        let result = dataStore.value(for: tile)
        
        #expect(tile == result?.vertex)
        #expect(result?.value == "new")
    }
    
    @Test
    func valueLookupMiss() {
        
        let dataStore = DataStore()
        
        let tile = Hexagon(99, 0, -99)
        
        #expect(dataStore.value(for: tile) == nil)
    }
    
    @Test
    func setRejection() {
        
        let dataStore = DataStore()
        
        let tile0 = Hexagon(2, 0, -2)
        let tile1 = Hexagon(3, 0, -3)
        let tile2 = Hexagon(4, 0, -4)
        
        #expect(dataStore.set(.init(vertex: tile0,
                                    value: "a",
                                    footprint: [tile0, tile1])) == true)
        
        #expect(dataStore.set(.init(vertex: tile1,
                                    value: "b",
                                    footprint: [tile1, tile2])) == false)
        
        #expect(dataStore.value(for: tile1)?.value == "a")
        #expect(dataStore.value(for: tile2) == nil)
    }
    
    @Test
    func valueDeletion() {
        
        let dataStore = DataStore()
        
        let tile = Hexagon(-13, 9, 4)
        
        let footprint = Set(tile.adjacent + [tile])
        
        dataStore.set(.init(vertex: tile,
                            value: tile.id,
                            footprint: footprint))
        
        dataStore.remove([tile])
        
        let regions = dataStore.regions
        let chunks = regions.flatMap(\.chunks)
        
        #expect(regions.count == 0)
        #expect(chunks.count == 0)
    }
    
    @Test
    func chunkAndRegionLookup() {
        
        let dataStore = DataStore()
        
        let tile = Hexagon(2, 0, -2)
        
        dataStore.set(.init(vertex: tile,
                            value: tile.id))
        
        #expect(dataStore.chunk(for: tile,
                                .tile) != nil)
        
        #expect(dataStore.region(for: tile,
                                 .tile) != nil)
        
        let miss = Hexagon(99, 0, -99)
        
        #expect(dataStore.chunk(for: miss,
                                .tile) == nil)
        
        #expect(dataStore.region(for: miss,
                                 .tile) == nil)
    }
    
    @Test
    func chunksIntersecting() {
        
        let dataStore = DataStore()
        
        let tile0 = Hexagon(2, 0, -2)
        let tile1 = Hexagon(3, 0, -3)
        
        dataStore.set(.init(vertex: tile0,
                            value: tile0.id))
        
        dataStore.set(.init(vertex: tile1,
                            value: tile1.id))
        
        let hit = Hexagon(0, 0, 0)
        let miss = Hexagon(99, 0, -99)
        
        #expect(dataStore.chunks(intersecting: hit).count == 2)
        #expect(dataStore.chunks(intersecting: miss).count == 0)
    }
    
    @Test
    func multiChunkFootprint() {
        
        let dataStore = DataStore()
        
        let tile0 = Hexagon(2, 0, -2)
        let tile1 = Hexagon(3, 0, -3)
        
        dataStore.set(.init(vertex: tile0,
                            value: "multi",
                            footprint: [tile0, tile1]))
        
        #expect(dataStore.value(for: tile0)?.value == "multi")
        #expect(dataStore.value(for: tile1)?.value == "multi")
        
        let regions = dataStore.regions
        let chunks = regions.flatMap(\.chunks)
        
        #expect(regions.count == 1)
        #expect(chunks.count == 2)
    }
    
    // MARK: Merge
    
    @Test
    func merge() {
        
        let source = DataStore()
        let target = DataStore()
        
        let tile = Hexagon(15, -6, -9)
        let region = tile.transpose(.tile,
                                    .region)
        
        source.set(.init(vertex: tile,
                         value: tile.id))
        
        let chunks = source.chunks(intersecting: region)
        
        target.merge(chunks)
        
        #expect(tile.id == target.value(for: tile)?.value)
        #expect(source.value(for: tile) == nil)
        
        let sourceRegions = source.regions
        let targetRegions = target.regions
        
        #expect(sourceRegions.count == 1)
        #expect(sourceRegions.flatMap(\.chunks).count == 0)
        
        #expect(targetRegions.count == 1)
        #expect(targetRegions.flatMap(\.chunks).count == 1)
    }
    
    @Test
    func mergeConflict() {
        
        let source = DataStore()
        let target = DataStore()
        
        let tile = Hexagon(15, -6, -9)
        let region = tile.transpose(.tile,
                                    .region)
        
        source.set(.init(vertex: tile,
                         value: "source"))
        
        target.set(.init(vertex: tile,
                         value: "target"))
        
        let chunks = source.chunks(intersecting: region)
        
        target.merge(chunks)
        
        #expect(target.value(for: tile)?.value == "target")
        #expect(target.regions.flatMap(\.chunks).count == 1)
        
        #expect(source.regions.flatMap(\.chunks).count == 1)
    }
    
    // MARK: Wedge
    
    @Test
    func testWedge() {
        
        let dataStore = DataStore()
        
        let tile = Hexagon(15, -6, -9)
        let chunk = tile.transpose(.tile,
                                   .chunk)
        
        let footprint = Set(tile.adjacent + [tile])
        
        dataStore.set(.init(vertex: tile,
                            value: tile.id,
                            footprint: footprint))
        
        let wedge = dataStore.wedge(for: chunk.sieve(.chunk))
        
        let tiles = wedge.data.map(\.value.vertex)
        
        #expect(wedge.data.count == footprint.count)
        #expect(tiles.contains(tile))
        #expect(wedge.value(for: tile)?.value == tile.id)
    }
    
    @Test
    func emptyWedge() {
        
        let dataStore = DataStore()
        
        let tile = Hexagon(15, -6, -9)
        let chunk = tile.transpose(.tile,
                                   .chunk)
        
        let wedge = dataStore.wedge(for: chunk.sieve(.chunk))
        
        #expect(wedge.data.isEmpty)
    }
}

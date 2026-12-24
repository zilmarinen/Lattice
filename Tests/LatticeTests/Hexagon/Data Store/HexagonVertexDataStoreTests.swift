//
//  HexagonVertexDataStoreTests.swift
//  Lattice
//
//  Created by Zack Brown on 28/08/2026.
//

import Deltille
@testable import Lattice
import Testing

private class DataStore: VertexDataStore<Value> {}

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
struct HexagonVertexDataStoreTests {
    
    // MARK: Data Store
    
    @Test
    func valueStorageAndRetrieval() {
        
        let dataStore = DataStore()
        
        let vertex0 = Hexagon.Vertex(-6, 10, -5)
        let vertex1 = Hexagon.Vertex(24, -13, -12)
        
        dataStore.set(.init(vertex: vertex0,
                            value: vertex0.id))
        
        dataStore.set(.init(vertex: vertex1,
                            value: vertex1.id))
        
        let result0 = dataStore.value(for: vertex0)
        let result1 = dataStore.value(for: vertex1)
        
        #expect(vertex0.id == result0?.value)
        #expect(vertex1.id == result1?.value)
    }
    
    @Test
    func valueUpdate() {
        
        let dataStore = DataStore()
        
        let vertex = Hexagon.Vertex(-6, 10, -5)
        
        dataStore.set(.init(vertex: vertex,
                            value: "old"))
        
        dataStore.set(.init(vertex: vertex,
                            value: "new"))
        
        let result = dataStore.value(for: vertex)
        
        #expect(vertex == result?.vertex)
        #expect(result?.value == "new")
    }
    
    @Test
    func valueLookupMiss() {
        
        let dataStore = DataStore()
        
        let vertex = Hexagon.Vertex(99, 0, -99)
        
        #expect(dataStore.value(for: vertex) == nil)
    }
    
    @Test
    func setRejection() {
        
        let dataStore = DataStore()
        
        let vertex0 = Hexagon.Vertex(-3, 1, 1)
        let vertex1 = Hexagon.Vertex(-3, 2, 2)
        let vertex2 = Hexagon.Vertex(-3, 3, 3)
        
        #expect(dataStore.set(.init(vertex: vertex0,
                                    value: "a",
                                    footprint: [vertex0, vertex1])) == true)
        
        #expect(dataStore.set(.init(vertex: vertex1,
                                    value: "b",
                                    footprint: [vertex1, vertex2])) == false)
        
        #expect(dataStore.value(for: vertex1)?.value == "a")
        #expect(dataStore.value(for: vertex2) == nil)
    }
    
    @Test
    func valueDeletion() {
        
        let dataStore = DataStore()
        
        let vertex = Hexagon.Vertex(15, -6, -10)
        
        let footprint = Set(vertex.vertices + [vertex])
        
        dataStore.set(.init(vertex: vertex,
                            value: vertex.id,
                            footprint: footprint))
        
        dataStore.remove([vertex])
        
        let regions = dataStore.regions
        let chunks = regions.flatMap(\.chunks)
        
        #expect(regions.count == 0)
        #expect(chunks.count == 0)
    }
    
    @Test
    func chunkAndRegionLookup() {
        
        let dataStore = DataStore()
        
        let vertex = Hexagon.Vertex(-6, 10, -5)
        
        dataStore.set(.init(vertex: vertex,
                            value: vertex.id))
        
        let tile = Triangle(vertex.vector(1.0),
                            2.0)
        
        #expect(dataStore.chunk(for: tile,
                                .tile) != nil)
        
        #expect(dataStore.region(for: tile,
                                 .tile) != nil)
        
        let missVertex = Hexagon.Vertex(99, 0, -99)
        let missTile = Triangle(missVertex.vector(1.0),
                                2.0)
        
        #expect(dataStore.chunk(for: missTile,
                                .tile) == nil)
        
        #expect(dataStore.region(for: missTile,
                                 .tile) == nil)
    }
    
    @Test
    func chunksIntersecting() {
        
        let dataStore = DataStore()
        
        let vertex = Hexagon.Vertex(-6, 10, -5)
        
        dataStore.set(.init(vertex: vertex,
                            value: vertex.id))
        
        let hit = Hexagon(0, 1, -1)
        let miss = Hexagon(99, 0, -99)
        
        #expect(dataStore.chunks(intersecting: hit).count == 1)
        #expect(dataStore.chunks(intersecting: miss).count == 0)
    }
    
    @Test
    func multiChunkFootprint() {
        
        let dataStore = DataStore()
        
        let vertex0 = Hexagon.Vertex(-3, 1, 1)
        let vertex1 = Hexagon.Vertex(-3, 2, 2)
        
        dataStore.set(.init(vertex: vertex0,
                            value: "multi",
                            footprint: [vertex0, vertex1]))
        
        #expect(dataStore.value(for: vertex0)?.value == "multi")
        #expect(dataStore.value(for: vertex1)?.value == "multi")
        
        let regions = dataStore.regions
        let chunks = regions.flatMap(\.chunks)
        
        #expect(regions.count == 1)
        #expect(chunks.count == 2)
    }
    
    // MARK: Wedge
    
    @Test
    func testWedge() {
        
        let dataStore = DataStore()
        
        let tile = Hexagon(15, -6, -9)
        let vertex = Hexagon.Vertex(15, -6, -10)
        let chunk = tile.transpose(.tile,
                                   .chunk)
        let sieve = chunk.sieve(.chunk)
        
        let footprint = Set(vertex.vertices + [vertex])
        
        dataStore.set(.init(vertex: vertex,
                            value: vertex.id,
                            footprint: footprint))
        
        let wedge = dataStore.wedge(for: sieve)
        
        let vertices = Set(wedge.data.map(\.value.vertex))
        
        #expect(wedge.data.count == footprint.count)
        #expect(vertices.contains(vertex))
        #expect(wedge.value(for: vertex)?.value == vertex.id)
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
    
    // MARK: Weave
    
    @Test
    func testWeave() {
        
        let dataStore = DataStore()
        
        let tile = Hexagon(15, -6, -9)
        let vertex = Hexagon.Vertex(15, -6, -10)
        let chunk = tile.transpose(.tile,
                                   .chunk)
        let sieve = chunk.sieve(.chunk)
        
        let footprint = Set(vertex.vertices + [vertex])
        
        dataStore.set(.init(vertex: vertex,
                            value: vertex.id,
                            footprint: footprint))
        
        let wedge = dataStore.wedge(for: sieve)
        let weave = wedge.weave(sieve)
        
        #expect(wedge.data.count == footprint.count)
        #expect(weave.data.keys.contains(tile))
        #expect(wedge.value(for: vertex)?.value == vertex.id)
        #expect(weave.value(for: tile)?.values[vertex]?.value == vertex.id)
    }
}

//
//  TriangleVertexDataStoreTests.swift
//  Lattice
//
//  Created by Zack Brown on 28/08/2026.
//

import Deltille
@testable import Lattice
import Testing

private class DataStore: VertexDataStore<Value> {}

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
struct TriangleVertexDataStoreTests {
    
    // MARK: Data Store
    
    @Test
    func valueStorageAndRetrieval() {
        
        let dataStore = DataStore()
        
        let vertex0 = Triangle.Vertex(-15, 17, -1)
        let vertex1 = Triangle.Vertex(6, -12, 7)
        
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
        
        let vertex = Triangle.Vertex(-15, 17, -1)
        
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
        
        let vertex = Triangle.Vertex(99, 0, -99)
        
        #expect(dataStore.value(for: vertex) == nil)
    }
    
    @Test
    func setRejection() {
        
        let dataStore = DataStore()
        
        let vertex0 = Triangle.Vertex(-5, 1, 5)
        let vertex1 = Triangle.Vertex(-4, 1, 4)
        let vertex2 = Triangle.Vertex(-3, 1, 3)
        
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
        
        let vertex = Triangle.Vertex(8, -15, 8)
        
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
        
        let vertex = Triangle.Vertex(-15, 17, -1)
        
        dataStore.set(.init(vertex: vertex,
                            value: vertex.id))
        
        let tile = Hexagon(vertex.vector(1.0),
                           2.0)
        
        #expect(dataStore.chunk(for: tile,
                                .tile) != nil)
        
        #expect(dataStore.region(for: tile,
                                 .tile) != nil)
        
        let missVertex = Triangle.Vertex(99, 0, -99)
        let missTile = Hexagon(missVertex.vector(1.0),
                               2.0)
        
        #expect(dataStore.chunk(for: missTile,
                                .tile) == nil)
        
        #expect(dataStore.region(for: missTile,
                                 .tile) == nil)
    }
    
    @Test
    func chunksIntersecting() {
        
        let dataStore = DataStore()
        
        let vertex = Triangle.Vertex(-15, 17, -1)
        
        dataStore.set(.init(vertex: vertex,
                            value: vertex.id))
        
        let hit = Triangle(-1, 1, 0)
        let miss = Triangle(99, 0, -99)
        
        #expect(dataStore.chunks(intersecting: hit).count == 1)
        #expect(dataStore.chunks(intersecting: miss).count == 0)
    }
    
    @Test
    func multiChunkFootprint() {
        
        let dataStore = DataStore()
        
        let vertex0 = Triangle.Vertex(-5, 1, 5)
        let vertex1 = Triangle.Vertex(-4, 1, 4)
        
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
    func pointyWedge() {
        
        let dataStore = DataStore()
        
        let tile = Triangle(8, -16, 8)
        let vertex = Triangle.Vertex(8, -15, 8)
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
    func flatWedge() {
        
        let dataStore = DataStore()
        
        let tile = Triangle(0, -1, 0)
        let vertex = Triangle.Vertex(0, 0, 1)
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
        
        let tile = Triangle(8, -16, 8)
        let chunk = tile.transpose(.tile,
                                   .chunk)
        
        let wedge = dataStore.wedge(for: chunk.sieve(.chunk))
        
        #expect(wedge.data.isEmpty)
    }
    
    // MARK: Weave
    
    @Test
    func pointyWeave() {
        
        let dataStore = DataStore()
        
        let tile = Triangle(8, -16, 8)
        let vertex = Triangle.Vertex(8, -15, 8)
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
        #expect(weave.value(for: tile)?.values[vertex]?.value == vertex.id)
    }
    
    @Test
    func flatWeave() {
        
        let dataStore = DataStore()
        
        let tile = Triangle(0, -1, 0)
        let vertex = Triangle.Vertex(0, 0, 1)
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
        #expect(weave.value(for: tile)?.values[vertex]?.value == vertex.id)
    }
}

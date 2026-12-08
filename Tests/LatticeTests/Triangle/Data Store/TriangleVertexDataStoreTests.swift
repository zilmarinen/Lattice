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
    
    // MARK: Wedge
    
    @Test
    func testPointyWedge() {
        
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
    func testWedge() {
        
        let dataStore = DataStore()
        
        let tile = Triangle(0, -2, 2)
        let vertex = Triangle.Vertex(1, -2, 2)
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
    
    // MARK: Weave
    
    @Test
    func testPointyWeave() {
        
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
    func testWeave() {
        
        let dataStore = DataStore()
        
        let tile = Triangle(0, -2, 2)
        let vertex = Triangle.Vertex(1, -2, 2)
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

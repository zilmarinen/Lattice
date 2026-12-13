//
//  LatticeSystemTests.swift
//  Lattice
//

import Apiary
import Deltille
@testable import Lattice
import Testing

private class HexLattice: TileLattice<Chunk, Value> {}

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

private class HexVertexLattice: VertexLattice<HexChunk, VertexValue> {}

private class HexChunk: TileChunk<Hexagon> {}

private struct VertexValue: DataStoreValue {
    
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
private final class CleanSystem: LatticeSystem {
    
    var lattice: HexLattice
    
    private let emptyChunks: Set<Hexagon>
    
    private(set) var cleanedChunks: [Hexagon] = []
    
    init(lattice: HexLattice,
         emptyChunks: Set<Hexagon> = []) {
        
        self.lattice = lattice
        self.emptyChunks = emptyChunks
    }
    
    func clean(_ chunk: Chunk,
               _: Hexagon.Sieve,
               _: DataStoreWedge<Hexagon, Value>) -> Bool {
        
        cleanedChunks.append(chunk.boundingVolume.tile)
        
        return !emptyChunks.contains(chunk.boundingVolume.tile)
    }
}

@MainActor
private final class VertexCleanSystem: LatticeSystem {
    
    var lattice: HexVertexLattice
    
    private(set) var cleanedChunks: [Hexagon] = []
    
    init(lattice: HexVertexLattice) {
        
        self.lattice = lattice
    }
    
    func clean(_ chunk: HexChunk,
               _: Hexagon.Sieve,
               _: DataStoreWedge<Hexagon.Vertex, VertexValue>) -> Bool {
        
        cleanedChunks.append(chunk.boundingVolume.tile)
        
        return true
    }
}

@MainActor
struct LatticeSystemTests {
    
    // MARK: Tile Lattice
    
    @Test
    func cleansDirtyChunksAndRegions() {
        
        let lattice = HexLattice()
        
        let tile = Hexagon(22, -5, -17)
        
        lattice.set(.init(vertex: tile,
                          value: tile.id))
        
        let chunk = lattice.grid.chunk(for: tile,
                                       .tile)
        
        let region = lattice.grid.region(for: tile,
                                         .tile)
        
        #expect(chunk?.soilable.isDirty == true)
        #expect(region?.soilable.isDirty == true)
        
        let system = CleanSystem(lattice: lattice)
        
        system.update(scene: Scene())
        
        #expect(system.cleanedChunks == [tile.transpose(.tile,
                                                        .chunk)])
        
        #expect(chunk?.soilable.isDirty == false)
        #expect(region?.soilable.isDirty == false)
        
        #expect(lattice.grid.chunk(for: tile,
                                   .tile) != nil)
        
        #expect(lattice.grid.region(for: tile,
                                    .tile) != nil)
    }
    
    @Test
    func removesEmptyChunksAndRegions() {
        
        let lattice = HexLattice()
        
        let tile = Hexagon(22, -5, -17)
        
        lattice.set(.init(vertex: tile,
                          value: tile.id))
        
        let system = CleanSystem(lattice: lattice,
                                 emptyChunks: [tile.transpose(.tile,
                                                              .chunk)])
        
        system.update(scene: Scene())
        
        #expect(lattice.grid.chunk(for: tile,
                                   .tile) == nil)
        
        #expect(lattice.grid.region(for: tile,
                                    .tile) == nil)
        
        #expect(lattice.grid.regions.isEmpty)
    }
    
    @Test
    func keepsNonEmptyChunksInPartiallyEmptyRegion() {
        
        let lattice = HexLattice()
        
        let tile0 = Hexagon(2, 0, -2)
        let tile1 = Hexagon(3, 0, -3)
        
        let chunk0 = tile0.transpose(.tile,
                                     .chunk)
        
        let chunk1 = tile1.transpose(.tile,
                                     .chunk)
        
        lattice.set(.init(vertex: tile0,
                          value: tile0.id))
        
        lattice.set(.init(vertex: tile1,
                          value: tile1.id))
        
        let system = CleanSystem(lattice: lattice,
                                 emptyChunks: [chunk0])
        
        system.update(scene: Scene())
        
        #expect(Set(system.cleanedChunks) == [chunk0, chunk1])
        
        #expect(lattice.grid.chunk(for: tile0,
                                   .tile) == nil)
        
        let chunk = lattice.grid.chunk(for: tile1,
                                       .tile)
        
        let region = lattice.grid.region(for: tile1,
                                         .tile)
        
        #expect(chunk?.soilable.isDirty == false)
        #expect(region?.soilable.isDirty == false)
        #expect(region?.chunks.count == 1)
    }
    
    // MARK: Vertex Lattice
    
    @Test
    func cleansVertexLatticeChunksAndRegions() {
        
        let lattice = HexVertexLattice()
        
        let vertex = Hexagon.Vertex(-13, 10, 4)
        
        lattice.set(.init(vertex: vertex,
                          value: vertex.id))
        
        let dirtyRegions = lattice.grid.dirtyRegions
        let dirtyChunks = Set(dirtyRegions.flatMap(\.dirtyChunks))
        
        #expect(dirtyRegions.count == 1)
        #expect(dirtyChunks.count == 1)
        
        let system = VertexCleanSystem(lattice: lattice)
        
        system.update(scene: Scene())
        
        #expect(Set(system.cleanedChunks) == Set(dirtyChunks.map(\.boundingVolume.tile)))
        
        #expect(lattice.grid.dirtyRegions.isEmpty)
        #expect(lattice.grid.regions.count == 1)
        #expect(lattice.grid.regions.first?.chunks.count == 1)
    }
}

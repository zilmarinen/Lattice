//
//  TriangleGridTests.swift
//  Lattice
//
//  Created by Zack Brown on 19/12/2026.
//

import Deltille
@testable import Lattice
import Testing

private class Chunk: TileChunk<Triangle> {}

@MainActor
struct TriangleGridTests {
    
    // MARK: Grid
    
    @Test
    func merge() throws {
        
        let source = TileGrid<Chunk, Triangle>()
        let target = TileGrid<Chunk, Triangle>()
        
        let tile = Triangle(8, -16, 8)
        let region = tile.transpose(.tile,
                                    .region)
        let chunk = tile.transpose(.tile,
                                   .chunk)
        
        source.propagate(Set([chunk]),
                         true)
        
        let sourceRegion = source.region(for: region,
                                         .region)
        
        try target.merge(#require(sourceRegion))
        
        #expect(target.region(for: region,
                              .region) != nil)
        
        #expect(target.chunk(for: tile,
                             .tile) != nil)
        
        let sourceRegions = source.regions
        let targetRegions = target.regions
        
        #expect(sourceRegions.count == 1)
        #expect(sourceRegions.flatMap(\.chunks).count == 0)
        
        #expect(targetRegions.count == 1)
        #expect(targetRegions.flatMap(\.chunks).count == 1)
    }
    
    @Test
    func mergeConflict() throws {
        
        let source = TileGrid<Chunk, Triangle>()
        let target = TileGrid<Chunk, Triangle>()
        
        let tile = Triangle(8, -16, 8)
        let region = tile.transpose(.tile,
                                    .region)
        let chunk = tile.transpose(.tile,
                                   .chunk)
        
        source.propagate(Set([chunk]),
                         true)
        
        target.propagate(Set([chunk]),
                         true)
        
        let sourceRegion = source.region(for: region,
                                         .region)
        
        try target.merge(#require(sourceRegion))
        
        #expect(target.regions.count == 1)
        #expect(target.regions.flatMap(\.chunks).count == 1)
        
        #expect(source.regions.count == 1)
        #expect(source.regions.flatMap(\.chunks).count == 1)
    }
}

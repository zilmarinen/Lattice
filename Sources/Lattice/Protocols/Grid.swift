//
//  Grid.swift
//  Lattice
//
//  Created by Zack Brown on 07/09/2026.
//

import Apiary
import Deltille

@MainActor
public protocol Grid: Entity {
    
    associatedtype C: TileChunk<T>
    associatedtype R: TileRegion<C, T>
    associatedtype T: Tile
    
    var regions: [R] { get }
    
    var dirtyRegions: [R] { get }
    
    func region(for tile: T,
                _ from: Scale) -> R?
    
    func chunk(for tile: T,
               _ from: Scale) -> C?
    
    func merge(_ region: R)
    
    func propagate(_ keys: Set<T>,
                   _ insertion: Bool)
}

@MainActor
public extension Grid {
    
    func merge(_ region: TileRegion<C, T>) {
        
        let candidate = self.region(for: region.boundingVolume.tile,
                                    .region) ?? .init(region.boundingVolume.tile,
                                                      grid.lattice)
        
        if candidate.parent == nil {
            
            add(child: candidate)
        }
        
        for chunk in region.chunks {
            
            guard candidate.chunk(for: chunk.boundingVolume.tile,
                                  .chunk) == nil else { continue }
            
            chunk.removeFromParent()
            
            candidate.add(child: chunk)
        }
    }
}

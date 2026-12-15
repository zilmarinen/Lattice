//
//  DataStore.swift
//  Lattice
//
//  Created by Zack Brown on 29/08/2026.
//

import Apiary
import Deltille

@MainActor
public protocol DataStore: Entity {
    
    associatedtype C: DataStoreChunk<T, V>
    associatedtype I: Tile
    associatedtype R: DataStoreRegion<C, T, V>
    associatedtype SI: Sieve
    associatedtype T: Tile
    associatedtype V: DataStoreValue
    associatedtype W: Wedge
    
    var regions: [R] { get }
    
    func region(for tile: T,
                _ from: Scale) -> R?
    
    func chunk(for tile: T,
               _ from: Scale) -> C?
    
    func chunks(intersecting tile: I) -> [C]
    
    func merge(_ chunks: [C])
    
    func remove(_ keys: Set<V.K>)
    
    func set(_ value: V)
    
    func value(for key: V.K) -> V?
    func values(for keys: [V.K]) -> [V]
    
    func wedge(for sieve: SI) -> W
}

public extension DataStore {
    
    func region(for tile: T,
                _ from: Scale) -> R? {
        
        let region = tile.transpose(from,
                                    .region)
        
        return regions.first {
            
            $0.boundingVolume.tile == region
        }
    }
    
    func chunk(for tile: T,
               _ from: Scale) -> C? {
        
        guard let region = region(for: tile,
                                  from) else { return nil }
        
        return region.chunk(for: tile,
                            from)
    }
    
    func merge(_ chunks: [C]) {
        
        for chunk in chunks {
            
            let region = region(for: chunk.boundingVolume.tile,
                                .chunk) ?? .init(chunk.boundingVolume.tile.transpose(.chunk,
                                                                                     .region),
                                                 grid.lattice)
            
            if region.parent == nil {
                
                add(child: region)
            }
            
            guard let candidate = region.chunk(for: chunk.boundingVolume.tile,
                                               .chunk) else {
                
                chunk.removeFromParent()
                
                region.add(child: chunk)
                
                continue
            }
            
            candidate.merge(chunk)
        }
    }
    
    func values(for keys: [V.K]) -> [V] {
        
        keys.compactMap {
            
            value(for: $0)
        }
    }
}

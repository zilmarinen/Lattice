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
    
    @discardableResult
    func remove(_ keys: Set<V.K>) -> Set<V.K>
    
    @discardableResult
    func set(_ value: V) -> Bool
    
    func value(for key: V.K) -> V?
    func values(for keys: [V.K]) -> [V]
    
    func wedge(for sieve: SI) -> W
    
    func collides(with value: V) -> Bool
}

public extension DataStore {
    
    func collides(with value: V) -> Bool {
        
        for vertex in value.footprint {
            
            let existing = self.value(for: vertex)
            
            if let existing,
               existing.footprint != value.footprint { return true }
        }
        
        return false
    }
    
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

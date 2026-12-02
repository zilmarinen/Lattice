//
//  Lattice.swift
//  Lattice
//
//  Created by Zack Brown on 29/08/2026.
//

import Deltille

@MainActor
public protocol Lattice where G.T.SI == S.SI, G.T == S.I, V == S.V {
    
    associatedtype G: Grid
    associatedtype S: DataStore
    associatedtype SL: Slice
    associatedtype V: DataStoreValue
    
    var grid: G { get }
    var store: S { get }
    
    func clean()
    func clean(_ chunk: G.C,
               _ sieve: S.SI,
               _ wedge: S.W) -> String
    
    func merge(_ slice: SL)
    
    func propagate(_ keys: Set<V.K>,
                   _ insertion: Bool)
    
    func remove(_ keys: Set<V.K>)
    
    func set(_ value: V)
    
    func slice(for tile: G.T) -> SL?
    
    func value(for key: V.K) -> V?
}

public extension Lattice {
    
    func clean() {
        
        var emptyRegions: [G.R] = []
        
        for region in grid.dirtyRegions {
            
            var emptyChunks: [G.C] = []
            
            for chunk in region.dirtyChunks {
                
                let sieve = chunk.boundingVolume.tile.sieve(.chunk)
                let wedge = store.wedge(for: sieve)
                let path = clean(chunk,
                                 sieve,
                                 wedge)
                
                guard !path.isEmpty else {
                    
                    emptyChunks.append(chunk)
                    
                    continue
                }
                
                chunk.soilable.clean()
            }
            
            for emptyChunk in emptyChunks {
                
                emptyChunk.removeFromParent()
            }
            
            region.soilable.clean()
            
            guard region.isEmpty else { continue }
            
            emptyRegions.append(region)
        }
        
        for emptyRegion in emptyRegions {
            
            emptyRegion.removeFromParent()
        }
    }
    
    func remove(_ keys: Set<V.K>) {
        
        store.remove(keys)
        
        propagate(keys,
                  false)
    }
    
    func set(_ value: V) {
        
        store.set(value)
        
        propagate(value.footprint,
                  true)
    }
    
    func slice(for tile: G.T) -> LatticeSlice<G.C, S.T, G.T, V>? {
        
        guard let region = grid.region(for: tile,
                                       .region) else { return nil }
        
        let chunks = store.chunks(intersecting: tile)
        
        return .init(chunks: chunks,
                     region: region)
    }
    
    func value(for key: V.K) -> V? {
        
        store.value(for: key)
    }
}

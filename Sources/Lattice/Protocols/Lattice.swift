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
    
    func merge(_ slice: SL)
    
    func propagate(_ keys: Set<V.K>,
                   _ insertion: Bool)
    
    func remove(_ keys: Set<V.K>)
    
    func set(_ value: V)
    
    func slice(for tile: G.T) -> SL?
    
    func value(for key: V.K) -> V?
    func values(for keys: [V.K]) -> [V]
    
    func collides(with value: V) -> Bool
}

public extension Lattice {
    
    func collides(with value: V) -> Bool {
        
        store.collides(with: value)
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
    
    func values(for keys: [V.K]) -> [V] {
        
        keys.compactMap {
            
            value(for: $0)
        }
    }
}

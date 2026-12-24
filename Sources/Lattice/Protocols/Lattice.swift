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
    associatedtype V: DataStoreValue
    
    var grid: G { get }
    var store: S { get }
    
    func merge(_ slice: Slice<S.T, V>)
    
    func propagate(_ keys: Set<V.K>,
                   _ insertion: Bool)
    
    func remove(_ keys: Set<V.K>)
    
    @discardableResult
    func set(_ value: V) -> Bool
    
    func slice(for tile: G.T) -> Slice<S.T, V>?
    
    func value(for key: V.K) -> V?
    func values(for keys: [V.K]) -> [V]
    
    func collides(with value: V) -> Bool
}

public extension Lattice {
    
    func collides(with value: V) -> Bool {
        
        store.collides(with: value)
    }
    
    func remove(_ keys: Set<V.K>) {
        
        let footprint = store.remove(keys)
        
        propagate(footprint,
                  false)
    }
    
    @discardableResult
    func set(_ value: V) -> Bool {
        
        guard store.set(value) else { return false }
        
        propagate(value.footprint,
                  true)
        
        return true
    }
    
    func slice(for tile: G.T) -> Slice<S.T, V>? {
        
        let chunks = store.chunks(intersecting: tile)
        
        guard !chunks.isEmpty else { return nil }
        
        return .init(chunks)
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

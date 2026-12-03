//
//  DataStoreChunk.swift
//  Lattice
//
//  Created by Zack Brown on 22/08/2026.
//

import Deltille
import Proscenium

@MainActor
public class DataStoreChunk<T: Tile, V: DataStoreValue>: Node, HasBoundingVolume, HasDataStore {
    
    internal required init(_ tile: T,
                           _ lattice: Double = 1.0) {
        
        super.init()
        
        let boundingVolume = BoundingVolumeComponent<T>(tile,
                                                        .chunk,
                                                        lattice)
        
        let store = DataStoreComponent<V>()
        
        set(boundingVolume)
        set(store)
    }
    
    public required init(from decoder: any Decoder) throws {
        
        try super.init(from: decoder)
    }
}

internal extension DataStoreChunk {
    
    var isEmpty: Bool {
        
        store.data.isEmpty
    }
}

internal extension DataStoreChunk {
    
    func merge(_ other: DataStoreChunk) {
        
        store.merge(other.store)
    }
    
    func remove(_ keys: Set<V.K>) {
        
        for key in keys {
            
            store.data.removeValue(forKey: key)
        }
    }
    
    func set(_ value: V,
             for key: V.K) {
        
        store.data[key] = value
    }
    
    func value(for key: V.K) -> V? {
        
        store.data[key]
    }
}

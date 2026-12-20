//
//  LatticeSlice.swift
//  Lattice
//
//  Created by Zack Brown on 04/09/2026.
//

import Deltille

public struct LatticeSlice<T: Tile, V: DataStoreValue>: @MainActor Codable, Slice {
    
    public let chunks: [DataStoreChunk<T, V>]
    
    public init(_ chunks: [DataStoreChunk<T, V>]) {
        
        self.chunks = chunks
    }
}

public extension LatticeSlice {
    
    var isEmpty: Bool {
        
        chunks.isEmpty
    }
}

@MainActor
public extension LatticeSlice {
    
    func remove(keys: Set<V.K>) {
        
        for chunk in chunks {
            
            chunk.remove(keys)
        }
    }
}

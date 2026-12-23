//
//  Slice.swift
//  Lattice
//
//  Created by Zack Brown on 04/09/2026.
//

import Deltille

public struct Slice<T: Tile, V: DataStoreValue>: @MainActor Codable {
    
    public let chunks: [DataStoreChunk<T, V>]
    
    public init(_ chunks: [DataStoreChunk<T, V>]) {
        
        self.chunks = chunks
    }
}

public extension Slice {
    
    var isEmpty: Bool {
        
        chunks.isEmpty
    }
}

@MainActor
public extension Slice {
    
    func remove(keys: Set<V.K>) {
        
        for chunk in chunks {
            
            chunk.remove(keys)
        }
    }
}

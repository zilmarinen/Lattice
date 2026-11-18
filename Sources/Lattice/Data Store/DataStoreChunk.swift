//
//  DataStoreChunk.swift
//  Lattice
//
//  Created by Zack Brown on 22/08/2026.
//

import Deltille

public class DataStoreChunk<T: Tile,
                            V: DataStoreValue>: DataStoreNode<T> {
    
    internal enum CodingKeys: CodingKey {
           
        case data
    }
    
    internal var data: [V.K : V]
    
    required internal init(_ tile: T,
                           _ lattice: Double = 1.0) {
        
        data = [:]
        
        super.init(tile,
                   .chunk,
                   lattice)
    }
    
    required public init(from decoder: any Decoder) throws {
         
        let container = try decoder.container(keyedBy: CodingKeys.self)
                
        data = try container.decode([V.K : V].self,
                                    forKey: .data)
        
        try super.init(from: decoder)
    }
    
    override public func encode(to encoder: any Encoder) throws {
            
        try super.encode(to: encoder)
        
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(data,
                             forKey: .data)
    }
}

internal extension DataStoreChunk {
    
    var isEmpty: Bool {
        
        data.isEmpty
    }
}

internal extension DataStoreChunk {
    
    func remove(_ keys: Set<V.K>) {
        
        keys.forEach {
            
            data.removeValue(forKey: $0)
        }
    }
    
    func set(_ value: V,
             for key: V.K) {
        
        data[key] = value
    }
    
    func value(for key: V.K) -> V? {
        
        data[key]
    }
}

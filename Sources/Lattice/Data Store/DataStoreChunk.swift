//
//  DataStoreChunk.swift
//  Lattice
//
//  Created by Zack Brown on 22/08/2026.
//

import Deltille
import Proscenium

public class DataStoreChunk<T: Tile, V: DataStoreValue>: Node, @MainActor Codable, HasBoundingVolume {
    
    internal enum CodingKeys: CodingKey {
        
        case bounds
        case data
    }
    
    public internal(set) var boundingVolume: BoundingVolumeComponent<T>
    
    internal var data: [V.K: V]
    
    internal required init(_ tile: T,
                           _ lattice: Double = 1.0) {
        
        self.data = [:]
        
        self.boundingVolume = .init(tile,
                                    .chunk,
                                    lattice)
        
        super.init()
        
        set(boundingVolume)
    }
    
    public required init(from decoder: any Decoder) throws {
        
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.data = try container.decode([V.K: V].self,
                                         forKey: .data)
        
        self.boundingVolume = try container.decode(BoundingVolumeComponent.self,
                                                   forKey: .bounds)
    }
    
    public func encode(to encoder: any Encoder) throws {
        
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(data,
                             forKey: .data)
        
        try container.encode(boundingVolume,
                             forKey: .bounds)
    }
}

internal extension DataStoreChunk {
    
    var isEmpty: Bool {
        
        data.isEmpty
    }
}

internal extension DataStoreChunk {
    
    func merge(_ other: DataStoreChunk) {
        
        data.merge(other.data) { current, _ in current }
    }
    
    func remove(_ keys: Set<V.K>) {
        
        for key in keys {
            
            data.removeValue(forKey: key)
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

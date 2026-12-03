//
//  DataStoreRegion.swift
//  Lattice
//
//  Created by Zack Brown on 22/08/2026.
//

import Deltille
import Proscenium

public class DataStoreRegion<C: DataStoreChunk<T, V>, T: Tile, V: DataStoreValue>: Node, HasBoundingVolume {
    
    internal required init(_ tile: T,
                           _ lattice: Double = 1.0) {
        
        super.init()
        
        set(BoundingVolumeComponent<T>(tile,
                                       .region,
                                       lattice))
    }
    
    required public init(from decoder: any Decoder) throws {
        
        try super.init(from: decoder)
    }
}

internal extension DataStoreRegion {
    
    var chunks: [C] {
        
        children.compactMap {
            
            $0 as? C
        }
    }
    
    var isEmpty: Bool {
        
        children.isEmpty
    }
}

internal extension DataStoreRegion {
    
    func chunk(for tile: T,
               _ from: Scale) -> C? {
        
        let chunk = tile.transpose(from,
                                   .chunk)
        
        return chunks.first {
            
            $0.boundingVolume.tile == chunk
        }
    }
}

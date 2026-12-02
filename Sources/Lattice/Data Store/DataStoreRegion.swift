//
//  DataStoreRegion.swift
//  Lattice
//
//  Created by Zack Brown on 22/08/2026.
//

import Deltille
import Proscenium

public class DataStoreRegion<C: DataStoreChunk<T, V>, T: Tile, V: DataStoreValue>: Node, HasBoundingVolume {
    
    public internal(set) var boundingVolume: BoundingVolumeComponent<T>
    
    internal required init(_ tile: T,
                           _ lattice: Double = 1.0) {
        
        self.boundingVolume = .init(tile,
                                    .region,
                                    lattice)
        
        super.init()
        
        set(boundingVolume)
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

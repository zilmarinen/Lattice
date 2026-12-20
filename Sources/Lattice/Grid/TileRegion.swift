//
//  TileRegion.swift
//  Lattice
//
//  Created by Zack Brown on 31/08/2026.
//

import Apiary
import Deltille

public class TileRegion<C: TileChunk<T>, T: Tile>: Entity, HasBoundingVolume {
    
    internal required init(_ tile: T,
                           _ lattice: Double) {
        
        super.init(lattice)
        
        set(BoundingVolumeComponent<T>(tile,
                                       .region))
    }
    
    @available(*, unavailable)
    public required init(from _: any Decoder) throws {
        
        fatalError("init(from decoder:) has not been implemented")
    }
}

internal extension TileRegion {
    
    var chunks: [C] {
        
        children.compactMap {
            
            $0 as? C
        }
    }
    
    var dirtyChunks: [C] {
        
        chunks.filter {
            
            $0.soilable.isDirty
        }
    }
    
    var isEmpty: Bool {
        
        children.isEmpty
    }
}

internal extension TileRegion {
    
    func chunk(for tile: T,
               _ from: Scale) -> C? {
        
        let chunk = tile.transpose(from,
                                   .chunk)
        
        return chunks.first {
            
            $0.boundingVolume.tile == chunk
        }
    }
}

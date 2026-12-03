//
//  TileRegion.swift
//  Lattice
//
//  Created by Zack Brown on 31/08/2026.
//

import Deltille
import Proscenium

public class TileRegion<C: TileChunk<T>, T: Tile>: Node, HasBoundingVolume, IsSoilable {
    
    public required init(_ tile: T,
                         _ lattice: Double) {
        
        super.init()
        
        set(BoundingVolumeComponent<T>(tile,
                                       .region,
                                       lattice))
        set(SoilableComponent())
    }
    
    required public init(from decoder: any Decoder) throws {
        
        try super.init(from: decoder)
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

//
//  TileChunk.swift
//  Lattice
//
//  Created by Zack Brown on 31/08/2026.
//

import Apiary
import Deltille

open class TileChunk<T: Tile>: Entity, HasBoundingVolume {
    
    public required init(_ tile: T,
                         _ lattice: Double) {
        
        super.init(lattice)
        
        set(BoundingVolumeComponent<T>(tile,
                                       .chunk))
    }
    
    @available(*, unavailable)
    public required init(from _: any Decoder) throws {
        
        fatalError("init(from decoder:) has not been implemented")
    }
}

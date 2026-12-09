//
//  TileChunk.swift
//  Lattice
//
//  Created by Zack Brown on 31/08/2026.
//

import Apiary
import Deltille

open class TileChunk<T: Tile>: Entity, HasBoundingVolume, Soilable {
    
    public required init(_ tile: T,
                         _ lattice: Double) {
        
        super.init(lattice)
        
        set(BoundingVolumeComponent<T>(tile,
                                       .chunk))
        set(SoilableComponent())
    }
    
    public required init(from decoder: any Decoder) throws {
        
        try super.init(from: decoder)
    }
}

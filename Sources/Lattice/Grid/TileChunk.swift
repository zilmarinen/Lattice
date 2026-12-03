//
//  TileChunk.swift
//  Lattice
//
//  Created by Zack Brown on 31/08/2026.
//

import Deltille
import Proscenium

open class TileChunk<T: Tile>: Node, HasBoundingVolume, IsSoilable {
    
    public required init(_ tile: T,
                         _ lattice: Double) {
        
        super.init()
        
        set(BoundingVolumeComponent<T>(tile,
                                       .chunk,
                                       lattice))
        set(SoilableComponent())
    }
    
    required public init(from decoder: any Decoder) throws {
        
        try super.init(from: decoder)
    }
}

//
//  TileChunk.swift
//  Lattice
//
//  Created by Zack Brown on 31/08/2026.
//

import Deltille
import Proscenium

open class TileChunk<T: Tile>: Node, HasBoundingVolume, IsSoilable {
    
    public internal(set) var boundingVolume: BoundingVolumeComponent<T>
    
    public internal(set) var soilable: SoilableComponent
    
    public required init(_ tile: T,
                         _ lattice: Double) {
        
        self.boundingVolume = .init(tile,
                                    .chunk,
                                    lattice)
        
        self.soilable = .init()
        
        super.init()
        
        set(boundingVolume)
        set(soilable)
    }
}

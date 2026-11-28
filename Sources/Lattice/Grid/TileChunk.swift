//
//  TileChunk.swift
//  Lattice
//
//  Created by Zack Brown on 31/08/2026.
//

import Deltille

open class TileChunk<T: Tile>: LatticeNode<T>, Soilable {
    
    public internal(set) var isDirty: Bool = false
    
    public required init(_ tile: T,
                         _ lattice: Double) {
        
        super.init(tile,
                   .chunk,
                   lattice)
    }
    
    @available(*, unavailable)
    public required init(from _: any Decoder) throws {
        
        fatalError("init(from:) has not been implemented")
    }
}

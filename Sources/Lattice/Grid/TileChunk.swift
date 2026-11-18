//
//  TileChunk.swift
//  Lattice
//
//  Created by Zack Brown on 31/08/2026.
//

import Deltille

open class TileChunk<T: Tile>: DataStoreNode<T>,
                               Soilable {
    
    internal(set) public var isDirty: Bool = false
    
    required public init(_ tile: T,
                         _ lattice: Double) {

        super.init(tile,
                   .chunk,
                   lattice)
    }
    
    @available(*, unavailable)
    required public init(from decoder: any Decoder) throws { fatalError("init(coder:) has not been implemented") }
}

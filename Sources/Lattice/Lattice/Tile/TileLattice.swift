//
//  TileLattice.swift
//  Lattice
//
//  Created by Zack Brown on 28/08/2026.
//

import CoreGraphics
import Deltille
import Foundation

open class TileLattice<C: TileChunk<V.T>,
                       V: DataStoreValue>: DataStoreNode<V.T>,
                                           Lattice where V.K == V.T,
                                                         V.K == V.K.SI.T {
    
    public let grid: TileGrid<C, V.T>
    public let store: TileDataStore<V>
    
    override internal(set) public var lattice: Double {
        
        didSet {
            
            grid.lattice = lattice
            store.lattice = lattice
        }
    }
    
    required public init(_ lattice: Double = 1.0) {
        
        self.grid = .init(lattice)
        self.store = .init(lattice)
        
        super.init(.zero,
                   .default,
                   lattice)
        
        addChild(grid)
    }
    
    @available(*, unavailable)
    required public init(from decoder: any Decoder) throws { fatalError("init(from:) has not been implemented") }
    
    open func clean(_ chunk: C,
                    _ sieve: V.T.SI,
                    _ wedge: DataStoreWedge<V.K, V>) -> CGPath {
        
        fatalError("clean(chunk:sieve:wedge:) has not been implemented")
    }
}

public extension TileLattice {
    
    func propagate(_ keys: Set<V.K>,
                   _ insertion: Bool = false) {
        
        let chunks = keys.unique(.tile,
                                 .chunk)
        
        grid.propagate(chunks,
                       insertion)
    }
}

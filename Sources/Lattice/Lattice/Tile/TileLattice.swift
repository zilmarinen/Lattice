//
//  TileLattice.swift
//  Lattice
//
//  Created by Zack Brown on 28/08/2026.
//

import Deltille
import Proscenium

@MainActor
open class TileLattice<C: TileChunk<V.T>, V: DataStoreValue>: Node, Lattice where V.K == V.T, V.K == V.K.SI.T {
    
    public let grid: TileGrid<C, V.T>
    public let store: TileDataStore<V>
    
    public var lattice: Double {
        
        didSet {
            
            grid.lattice = lattice
            store.lattice = lattice
        }
    }
    
    public required init(_ lattice: Double = 1.0) {
        
        self.lattice = lattice
        
        self.grid = .init(lattice)
        self.store = .init(lattice)
        
        super.init()
        
        add(child: grid)
        add(child: store)
    }
    
    @available(*, unavailable)
    public required init(from _: any Decoder) throws {
        
        fatalError("init(from decoder:) has not been implemented")
    }
    
    open func clean(_: C,
                    _: V.T.SI,
                    _: DataStoreWedge<V.K, V>) -> String {
        
        fatalError("clean(chunk:sieve:wedge:) has not been implemented")
    }
}

public extension TileLattice {
    
    func merge(_ slice: SL) {
        
        store.merge(slice.chunks)
        
        grid.merge(slice.region)
    }
    
    func propagate(_ keys: Set<V.K>,
                   _ insertion: Bool = false) {
        
        let chunks = keys.unique(.tile,
                                 .chunk)
        
        grid.propagate(chunks,
                       insertion)
    }
}

//
//  TileLattice.swift
//  Lattice
//
//  Created by Zack Brown on 28/08/2026.
//

import Apiary
import Deltille

@MainActor
open class TileLattice<C: TileChunk<V.T>, V: DataStoreValue>: Entity, Lattice where V.K == V.T, V.K == V.K.SI.T {
    
    public let grid: TileGrid<C, V.T>
    public let store: TileDataStore<V>
    
    override public required init(_ lattice: Double = 1.0) {
        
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
}

public extension TileLattice {
    
    func merge(_ slice: Slice<V.T, V>) {
        
        store.merge(slice.chunks)
        
        let keys = Set(slice.chunks.compactMap {
            
            $0.store.data.keys.first
        })
        
        propagate(keys,
                  true)
    }
    
    func propagate(_ keys: Set<V.K>,
                   _ insertion: Bool = false) {
        
        let chunks = keys.unique(.tile,
                                 .chunk)
        
        grid.propagate(chunks,
                       insertion)
    }
}

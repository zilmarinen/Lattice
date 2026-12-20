//
//  VertexLattice.swift
//  Lattice
//
//  Created by Zack Brown on 28/08/2026.
//

import Apiary
import Deltille

@MainActor
open class VertexLattice<C: TileChunk<V.T.D>, V: DataStoreValue>: Entity, Lattice where V.K == V.T.D.V, V.K == V.T.D.SI.V, V.K.T == V.T.D {
    
    public let grid: TileGrid<C, V.T.D>
    public let store: VertexDataStore<V>
    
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

public extension VertexLattice {
    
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
        
        let tiles = Set(keys.flatMap {
            
            $0.tiles.map { tile in
                
                V.K.T(tile.vertex.vector(store.grid.lattice),
                      grid.grid.lattice)
            }
        })
        
        let chunks = tiles.unique(.tile,
                                  .chunk)
        
        grid.propagate(chunks,
                       insertion)
    }
}

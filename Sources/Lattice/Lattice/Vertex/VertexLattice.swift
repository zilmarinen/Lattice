//
//  VertexLattice.swift
//  Lattice
//
//  Created by Zack Brown on 28/08/2026.
//

import Deltille
import Proscenium

@MainActor
open class VertexLattice<C: TileChunk<V.T.D>, V: DataStoreValue>: Node, Lattice where V.K == V.T.D.V, V.K == V.T.D.SI.V, V.K.T == V.T.D {
    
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
    
    func merge(_ slice: SL) {
        
        store.merge(slice.chunks)
        
        grid.merge(slice.region)
    }
    
    func propagate(_ keys: Set<V.K>,
                   _ insertion: Bool = false) {
        
        let tiles = Set(keys.flatMap {
            
            $0.tiles.map { tile in
                
                V.K.T(tile.vertex.vector(store.lattice.lattice),
                      grid.lattice.lattice)
            }
        })
        
        let chunks = tiles.unique(.tile,
                                  .chunk)
        
        grid.propagate(chunks,
                       insertion)
    }
}

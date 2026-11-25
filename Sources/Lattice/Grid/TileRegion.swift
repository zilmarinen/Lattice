//
//  TileRegion.swift
//  Lattice
//
//  Created by Zack Brown on 31/08/2026.
//

import Deltille

public class TileRegion<C: TileChunk<T>, T: Tile>: LatticeNode<T>, Soilable {
    
    public internal(set) var isDirty: Bool = false
    
    override public internal(set) var lattice: Double {
        
        didSet {
            
            for chunk in chunks {
                
                chunk.lattice = lattice
                chunk.becomeDirty()
            }
            
            becomeDirty()
        }
    }
    
    public required init(_ tile: T,
                         _ lattice: Double) {
        
        super.init(tile,
                   .region,
                   lattice)
    }
    
    @available(*, unavailable)
    public required init(from _: any Decoder) throws {
        
        fatalError("init(from:) has not been implemented")
    }
}

internal extension TileRegion {
    
    var chunks: [C] {
        
        children.compactMap {
            
            $0 as? C
        }
    }
    
    var dirtyChunks: [C] {
        
        chunks.filter(\.isDirty)
    }
    
    var isEmpty: Bool {
        
        children.isEmpty
    }
}

internal extension TileRegion {
    
    func chunk(for tile: T,
               _ from: Scale) -> C? {
        
        let chunk = tile.transpose(from,
                                   .chunk)
        
        return chunks.first {
            
            $0.tile == chunk
        }
    }
}

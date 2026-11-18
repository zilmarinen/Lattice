//
//  TileRegion.swift
//  Lattice
//
//  Created by Zack Brown on 31/08/2026.
//

import Deltille

public class TileRegion<C: TileChunk<T>,
                        T: Tile>: DataStoreNode<T>,
                                  Soilable {
    
    internal(set) public var isDirty: Bool = false
    
    override internal(set) public var lattice: Double {
            
        didSet {
        
            chunks.forEach {
                
                $0.lattice = lattice
                $0.becomeDirty()
            }
            
            becomeDirty()
        }
    }
    
    required public init(_ tile: T,
                         _ lattice: Double) {

        super.init(tile,
                   .region,
                   lattice)
    }
    
    @available(*, unavailable)
    required public init(from decoder: any Decoder) throws { fatalError("init(coder:) has not been implemented") }
}

internal extension TileRegion {
    
    var chunks: [C] {
        
        children.compactMap {
            
            $0 as? C
        }
    }
    
    var dirtyChunks: [C] {
        
        chunks.filter {
            
            $0.isDirty
        }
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

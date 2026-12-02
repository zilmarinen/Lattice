//
//  TileRegion.swift
//  Lattice
//
//  Created by Zack Brown on 31/08/2026.
//

import Deltille
import Proscenium

public class TileRegion<C: TileChunk<T>, T: Tile>: Node, @MainActor Codable, HasBoundingVolume, IsSoilable {
    
    public internal(set) var boundingVolume: BoundingVolumeComponent<T>
    
    public internal(set) var soilable: SoilableComponent
    
    public required init(_ tile: T,
                         _ lattice: Double) {
        
        self.boundingVolume = .init(tile,
                                    .region,
                                    lattice)
        
        self.soilable = .init()
        
        super.init()
        
        set(boundingVolume)
        set(soilable)
    }
}

internal extension TileRegion {
    
    var chunks: [C] {
        
        children.compactMap {
            
            $0 as? C
        }
    }
    
    var dirtyChunks: [C] {
        
        chunks.filter(\.soilable.isDirty)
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
            
            $0.boundingVolume.tile == chunk
        }
    }
}

//
//  TileGrid.swift
//  Lattice
//
//  Created by Zack Brown on 31/08/2026.
//

import Deltille
import Proscenium

public class TileGrid<C: TileChunk<T>, T: Tile>: Node, Grid {
    
    private enum CodingKeys: CodingKey {
        
        case lattice
    }
    
    public typealias R = TileRegion<C, T>
    
    public var lattice: Double {
        
        didSet {
            
            for region in regions {
                
                region.boundingVolume.lattice = lattice
                
                for chunk in region.chunks {
                    
                    chunk.boundingVolume.lattice = lattice
                    
                    chunk.soilable.becomeDirty()
                }
                
                region.soilable.becomeDirty()
            }
        }
    }
    
    public required init(_ lattice: Double) {
        
        self.lattice = lattice
        
        super.init()
    }
    
    required public init(from decoder: any Decoder) throws {
        
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.lattice = try container.decode(Double.self,
                                            forKey: .lattice)
        
        try super.init(from: decoder)
    }
    
    override public func encode(to encoder: any Encoder) throws {
        
        try super.encode(to: encoder)
        
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(lattice,
                             forKey: .lattice)
    }
}

public extension TileGrid {
    
    var regions: [R] {
        
        children.compactMap {
            
            $0 as? R
        }
    }
    
    var dirtyRegions: [R] {
        
        regions.filter{
            
            $0.soilable.isDirty
        }
    }
}

public extension TileGrid {
    
    func region(for tile: T,
                _ from: Scale) -> R? {
        
        let region = tile.transpose(from,
                                    .region)
        
        return regions.first {
            
            $0.boundingVolume.tile == region
        }
    }
    
    func chunk(for tile: T,
               _ from: Scale) -> C? {
        
        guard let region = region(for: tile,
                                  from) else { return nil }
        
        return region.chunk(for: tile,
                            from)
    }
    
    func propagate(_ keys: Set<T>,
                   _ insertion: Bool = false) {
        
        let partitions = keys.reduce(into: [T: Set<T>]()) { result, tile in
            
            let region = tile.transpose(.chunk,
                                        .region)
            
            var partition = result[region] ?? []
            
            partition.insert(tile)
            
            result[region] = partition
        }
        
        for (partition, chunks) in partitions {
            
            var region = region(for: partition,
                                .region)
            
            for triangle in chunks {
                
                guard insertion else {
                    
                    guard let chunk = region?.chunk(for: triangle,
                                                    .chunk) else { continue }
                    
                    chunk.soilable.becomeDirty()
                    
                    region?.soilable.becomeDirty()
                    
                    continue
                }
                
                region = region ?? R(partition,
                                     lattice)
                
                guard let region else { continue }
                
                let chunk = region.chunk(for: triangle,
                                         .chunk) ?? C(triangle,
                                                      lattice)
                
                if region.parent == nil {
                    
                    add(child: region)
                }
                
                if chunk.parent == nil {
                    
                    region.add(child: chunk)
                }
                
                chunk.soilable.becomeDirty()
                
                region.soilable.becomeDirty()
            }
        }
    }
}

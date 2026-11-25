//
//  TileGrid.swift
//  Lattice
//
//  Created by Zack Brown on 31/08/2026.
//

import Deltille

public class TileGrid<C: TileChunk<T>, T: Tile>: LatticeNode<T>, Grid {
    
    public typealias R = TileRegion<C, T>
    
    override public internal(set) var lattice: Double {
        
        didSet {
            
            for region in regions {
                
                region.lattice = lattice
            }
        }
    }
    
    public required init(_ lattice: Double) {
        
        super.init(.zero,
                   .default,
                   lattice)
    }
    
    @available(*, unavailable)
    public required init(from _: any Decoder) throws {
        
        fatalError("init(from:) has not been implemented")
    }
}

public extension TileGrid {
    
    var regions: [R] {
        
        children.compactMap {
            
            $0 as? R
        }
    }
    
    var dirtyRegions: [R] {
        
        regions.filter(\.isDirty)
    }
}

public extension TileGrid {
    
    func region(for tile: T,
                _ from: Scale) -> R? {
        
        let region = tile.transpose(from,
                                    .region)
        
        return regions.first {
            
            $0.tile == region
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
                    
                    chunk.becomeDirty()
                    
                    region?.becomeDirty()
                    
                    continue
                }
                
                region = region ?? R(partition,
                                     lattice)
                
                guard let region else { continue }
                
                let chunk = region.chunk(for: triangle,
                                         .chunk) ?? C(triangle,
                                                      lattice)
                
                if region.parent == nil {
                    
                    addChild(region)
                }
                
                if chunk.parent == nil {
                    
                    region.addChild(chunk)
                }
                
                chunk.becomeDirty()
                
                region.becomeDirty()
            }
        }
    }
}

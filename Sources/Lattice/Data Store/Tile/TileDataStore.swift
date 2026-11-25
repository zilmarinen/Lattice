//
//  TileDataStore.swift
//  Lattice
//
//  Created by Zack Brown on 22/08/2026.
//

import Deltille

public class TileDataStore<V: DataStoreValue>: LatticeNode<V.T>, DataStore where V.K == V.T, V.K == V.T.SI.T {
    
    public typealias C = DataStoreChunk<V.T, V>
    public typealias R = DataStoreRegion<C, V.T, V>
    public typealias T = V.T
    
    override public internal(set) var lattice: Double {
        
        didSet {
            
            for region in regions {
                
                region.lattice = lattice
                
                for chunk in region.chunks {
                    
                    chunk.lattice = lattice
                }
            }
        }
    }
    
    public init(_ lattice: Double = 1.0) {
        
        super.init(.zero,
                   .default,
                   lattice)
    }
    
    @available(*, unavailable)
    public required init(from _: any Decoder) throws {
        
        fatalError("init(from:) has not been implemented")
    }
}

public extension TileDataStore {
    
    var regions: [R] {
        
        children.compactMap {
            
            $0 as? R
        }
    }
}

public extension TileDataStore {
    
    func chunks(intersecting tile: V.T) -> [C] {
        
        regions.flatMap { region in
            
            region.chunks.filter { chunk in
                
                chunk.tile.transpose(.chunk,
                                     .region) == tile
            }
        }
    }
    
    func remove(_ keys: Set<V.K>) {
        
        let footprint = keys.reduce(into: Set<V.K>()) { result, vertex in
            
            guard let value = value(for: vertex) else { return }
            
            result.formUnion(value.footprint)
        }
        
        let chunks = footprint.unique(.tile,
                                      .chunk)
        
        for hexagon in chunks {
            
            guard let chunk = chunk(for: hexagon,
                                    .chunk) else { continue }
            
            chunk.remove(footprint)
            
            guard chunk.isEmpty,
                  let region = chunk.parent as? R else { continue }
            
            chunk.removeFromParent()
            
            guard region.isEmpty else { continue }
            
            region.removeFromParent()
        }
    }
    
    func set(_ value: V) {
        
        for vertex in value.footprint {
            
            guard self.value(for: vertex) == nil else { return }
        }
        
        let partitions = value.footprint.reduce(into: [T: Set<V.K>]()) { result, vertex in
            
            let chunk = vertex.transpose(.tile,
                                         .chunk)
            
            var partition = result[chunk] ?? []
            
            partition.insert(vertex)
            
            result[chunk] = partition
        }
        
        let regions = partitions.keys.unique(.chunk,
                                             .region)
        
        for hexagon in regions {
            
            let region = region(for: hexagon,
                                .region) ?? R(hexagon,
                                              lattice)
            
            if region.parent == nil {
                
                addChild(region)
            }
            
            for (partition, vertices) in partitions {
                
                guard partition.transpose(.chunk,
                                          .region) == hexagon else { continue }
                
                let chunk = region.chunk(for: partition,
                                         .chunk) ?? C(partition,
                                                      lattice)
                
                if chunk.parent == nil {
                    
                    region.addChild(chunk)
                }
                
                for vertex in vertices {
                    
                    chunk.set(value,
                              for: vertex)
                }
            }
        }
    }
    
    func value(for key: V.K) -> V? {
        
        guard let chunk = chunk(for: key,
                                .tile) else { return nil }
        
        return chunk.value(for: key)
    }
    
    func wedge(for sieve: T.SI) -> DataStoreWedge<V.K, V> {
        
        let data = sieve.tiles.reduce(into: [V.K: V]()) { result, tile in
            
            result[tile] = value(for: tile)
        }
        
        return .init(data: data)
    }
}

//
//  VertexDataStore.swift
//  Lattice
//
//  Created by Zack Brown on 28/08/2026.
//

import Apiary
import Deltille

public class VertexDataStore<V: DataStoreValue>: Entity, DataStore where V.K == V.T.D.SI.V {
    
    public typealias C = DataStoreChunk<V.T, V>
    public typealias R = DataStoreRegion<C, V.T, V>
    public typealias T = V.T
}

public extension VertexDataStore {
    
    var regions: [R] {
        
        children.compactMap {
            
            $0 as? R
        }
    }
}

public extension VertexDataStore {
    
    func chunks(intersecting tile: V.T.D) -> [C] {
        
        let corners = tile.vertices(.region).map {
            
            $0.vector(grid.lattice)
        }
        
        return regions.flatMap { region in
            
            region.chunks.filter { chunk in
                
                let chunkTile = chunk.boundingVolume.tile
                
                for corner in chunkTile.vertices(.chunk) {
                    
                    let world = corner.vector(grid.lattice * 2.0)
                    
                    guard !tile.contains(world,
                                         .region,
                                         grid.lattice) else { return true }
                }
                
                for corner in corners {
                    
                    guard !chunkTile.contains(corner,
                                              .chunk,
                                              grid.lattice * 2.0) else { return true }
                }
                
                return false
            }
        }
    }
    
    @discardableResult
    func remove(_ keys: Set<V.K>) -> Set<V.K> {
        
        let footprint = keys.reduce(into: Set<V.K>()) { result, vertex in
            
            guard let value = value(for: vertex) else { return }
            
            result.formUnion(value.footprint)
        }
        
        let transposed = Set(footprint.map {
            
            T($0.vector(grid.lattice),
              grid.lattice * 2.0)
        })
        
        let chunks = transposed.unique(.tile,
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
        
        return footprint
    }
    
    @discardableResult
    func set(_ value: V) -> Bool {
        
        guard !collides(with: value) else { return false }
        
        let partitions = value.footprint.reduce(into: [T: Set<V.K>]()) { result, vertex in
            
            let tile = T(vertex.vector(grid.lattice),
                         grid.lattice * 2.0)
            
            let chunk = tile.transpose(.tile,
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
                                              grid.lattice)
            
            if region.parent == nil {
                
                add(child: region)
            }
            
            for (partition, vertices) in partitions {
                
                guard partition.transpose(.chunk,
                                          .region) == hexagon else { continue }
                
                let chunk = region.chunk(for: partition,
                                         .chunk) ?? C(partition,
                                                      grid.lattice)
                
                if chunk.parent == nil {
                    
                    region.add(child: chunk)
                }
                
                for vertex in vertices {
                    
                    chunk.set(value,
                              for: vertex)
                }
            }
        }
        
        return true
    }
    
    func value(for key: V.K) -> V? {
        
        let tile = T(key.vector(grid.lattice),
                     grid.lattice * 2.0)
        
        guard let chunk = chunk(for: tile,
                                .tile) else { return nil }
        
        return chunk.value(for: key)
    }
    
    func wedge(for sieve: T.D.SI) -> DataStoreWedge<V.K, V> {
        
        let data = sieve.vertices.reduce(into: [V.K: V]()) { result, vertex in
            
            result[vertex] = value(for: vertex)
        }
        
        return .init(data: data)
    }
}

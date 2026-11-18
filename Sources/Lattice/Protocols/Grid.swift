//
//  Grid.swift
//  Lattice
//
//  Created by Zack Brown on 07/09/2026.
//

import Deltille

public protocol Grid {
    
    associatedtype C: TileChunk<T>
    associatedtype R: TileRegion<C, T>
    associatedtype T: Tile
    
    var lattice: Double { get }
    
    var regions: [R] { get }
    
    var dirtyRegions: [R] { get }
    
    func region(for tile: T,
                _ from: Scale) -> R?
    
    func chunk(for tile: T,
               _ from: Scale) -> C?
    
    func propagate(_ keys: Set<T>,
                   _ insertion: Bool)
}

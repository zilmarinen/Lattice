//
//  LatticeSystem.swift
//  Lattice
//
//  Created by Zack Brown on 07/12/2026.
//

import Proscenium

public protocol LatticeSystem: System {
    
    associatedtype L: Lattice
    
    var lattice: L { get }
    
    func clean(_ chunk: L.G.C,
               _ sieve: L.S.SI,
               _ wedge: L.S.W) -> Bool
}

public extension LatticeSystem {
    
    func update(scene: Scene) {
        
        clean(lattice)
    }
}

private extension LatticeSystem {
    
    func clean(_ lattice: L) {
        
        var emptyRegions: [L.G.R] = []
                
        for region in lattice.grid.dirtyRegions {
            
            var emptyChunks: [L.G.C] = []
            
            for chunk in region.dirtyChunks {
                
                let sieve = chunk.boundingVolume.tile.sieve(.chunk)
                let wedge = lattice.store.wedge(for: sieve)
                
                guard clean(chunk,
                            sieve,
                            wedge) else {
                    
                    emptyChunks.append(chunk)
                    
                    continue
                }
                
                chunk.soilable.clean()
            }
            
            for emptyChunk in emptyChunks {
                
                emptyChunk.removeFromParent()
            }
            
            region.soilable.clean()
            
            guard region.isEmpty else { continue }
            
            emptyRegions.append(region)
        }
        
        for emptyRegion in emptyRegions {
            
            emptyRegion.removeFromParent()
        }
    }
}

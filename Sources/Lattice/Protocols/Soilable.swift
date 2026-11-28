//
//  Soilable.swift
//  Lattice
//
//  Created by Zack Brown on 28/08/2026.
//

internal protocol Soilable: AnyObject {
    
    var isDirty: Bool { get set }
    
    func becomeDirty()
    func clean()
}

internal extension Soilable {
    
    func becomeDirty() {
        
        guard !isDirty else { return }
        
        isDirty = true
    }
    
    func clean() {}
}

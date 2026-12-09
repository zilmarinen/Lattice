//
//  HasDataStore.swift
//  Lattice
//
//  Created by Zack Brown on 03/12/2026.
//

import Apiary

public protocol HasDataStore: Entity {
    
    associatedtype V: DataStoreValue
    
    var store: DataStoreComponent<V> { get set }
}

public extension HasDataStore {
    
    var store: DataStoreComponent<V> {
        
        get {
            
            guard let component = get(component: DataStoreComponent<V>.self) else { fatalError("Invalid component") }
            
            return component
        }
        set {
            
            set(newValue)
        }
    }
}

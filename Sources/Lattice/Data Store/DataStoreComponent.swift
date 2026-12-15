//
//  DataStoreComponent.swift
//  Lattice
//
//  Created by Zack Brown on 03/12/2026.
//

import Apiary

public struct DataStoreComponent<V: DataStoreValue>: @MainActor Component {
    
    public static var componentID: String { "\(V.self)".lowercased() + "_store" }
    
    internal var data: [V.K: V]
    
    public init() {
        
        self.data = [:]
    }
}

public extension DataStoreComponent {
    
    mutating func merge(_ other: DataStoreComponent<V>) {
        
        data.merge(other.data) { current, _ in current }
    }
}

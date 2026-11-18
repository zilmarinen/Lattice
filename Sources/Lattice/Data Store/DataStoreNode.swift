//
//  DataStoreNode.swift
//  Lattice
//
//  Created by Zack Brown on 22/08/2026.
//

import Deltille

open class DataStoreNode<T: Tile>: @MainActor Codable,
                                    Equatable,
                                    Hashable {
    
    internal enum CodingKeys: CodingKey {
        
        case lattice
        case tile
        case scale
    }
    
    internal weak var parent: DataStoreNode?
    internal var children: Set<DataStoreNode> = []
    
    public let tile: T
    public let scale: Scale
    internal(set) public var lattice: Double
    
    internal init(_ tile: T,
                  _ scale: Scale,
                  _ lattice: Double) {
     
        self.tile = tile
        self.scale = scale
        self.lattice = lattice
    }
    
    required public init(from decoder: any Decoder) throws {
        
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.tile = try container.decode(T.self,
                                         forKey: .tile)
        
        self.scale = try container.decode(Scale.self,
                                          forKey: .scale)
        
        self.lattice = try container.decode(Double.self,
                                            forKey: .lattice)
    }
    
    public func encode(to encoder: any Encoder) throws {
        
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(tile,
                             forKey: .tile)
                
        try container.encode(scale,
                             forKey: .scale)
        
        try container.encode(lattice,
                             forKey: .lattice)
    }
    
    public static func == (lhs: DataStoreNode,
                           rhs: DataStoreNode) -> Bool {
        
        lhs.tile == rhs.tile &&
        lhs.scale == rhs.scale &&
        lhs.lattice == rhs.lattice
    }
    
    public func hash(into hasher: inout Hasher) {
        
        hasher.combine(tile)
        hasher.combine(scale)
        hasher.combine(lattice)
    }
}

internal extension DataStoreNode {
    
    func addChild(_ node: DataStoreNode) {
        
        guard node.parent == nil,
              children.firstIndex(of: node) == nil else { return }
        
        node.parent = self
        
        children.insert(node)
    }
    
    func removeFromParent() {
        
        guard let parent,
              let index = parent.children.firstIndex(of: self) else { return }
        
        parent.children.remove(at: index)
        
        self.parent = nil
    }
}

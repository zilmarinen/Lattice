// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(name: "Lattice",
                      platforms: [.macOS(.v15),
                                  .iOS(.v17)],
                      products: [.library(name: "Lattice",
                                          targets: ["Lattice"])],
                      dependencies: [.package(path: "../Apiary"),
                                     .package(path: "../Deltille")],
                      targets: [.target(name: "Lattice",
                                        dependencies: ["Apiary",
                                                       "Deltille"]),
                                .testTarget(name: "LatticeTests",
                                            dependencies: ["Apiary",
                                                           "Deltille",
                                                           "Lattice"])])

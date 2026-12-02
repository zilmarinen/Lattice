// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(name: "Lattice",
                      platforms: [.macOS(.v15),
                                  .iOS(.v17)],
                      products: [.library(name: "Lattice",
                                          targets: ["Lattice"])],
                      dependencies: [.package(url: "https://github.com/zilmarinen/Deltille.git",
                                              branch: "main"),
                                     .package(path: "../Proscenium")],
                      targets: [.target(name: "Lattice",
                                        dependencies: ["Deltille",
                                                       "Proscenium"]),
                                .testTarget(name: "LatticeTests",
                                            dependencies: ["Deltille",
                                                           "Lattice",
                                                           "Proscenium"])])

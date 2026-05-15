// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "PullTheTicketCore",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(name: "PullTheTicketCore", targets: ["PullTheTicketCore"])
    ],
    dependencies: [
        .package(url: "https://github.com/AlbertBudanov/PullTheTicketContracts.git", branch: "main"),
        .package(url: "https://github.com/AlbertBudanov/PullTheTicketModels.git", branch: "main"),
        .package(url: "https://github.com/AlbertBudanov/PullTheTicketPersistence.git", branch: "main")
    ],
    targets: [
        .target(
            name: "PullTheTicketCore",
            dependencies: [
                .product(name: "PullTheTicketContracts", package: "PullTheTicketContracts"),
                .product(name: "PullTheTicketPersistence", package: "PullTheTicketPersistence"),
                .product(name: "PullTheTicketModels", package: "PullTheTicketModels")
            ]
        )
    ]
)

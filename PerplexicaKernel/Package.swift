// swift-tools-version: 6.2
import PackageDescription

// PerplexicaKernel — the platform-agnostic "common kernel" (see openspec design.md).
//
// Module boundaries are enforced by the compiler: each concern is its own target
// with an explicit dependency graph. Nothing here imports UIKit/AppKit, so the
// whole kernel is headless-testable and reusable across iOS / iPadOS / macOS.
//
//   Domain        value types mirroring the GraphQL schema  (no deps)
//   DesignSystem  tokens + reusable SwiftUI components       (no deps — decoupled from Domain)
//   Networking    transport contracts (GraphQL / realtime) + mocks   (← Domain)
//   Feature       native unidirectional Stores (UI = projection)      (← Domain, Networking)
//
// Cache (SwiftData read-cache), Sync (SyncEngine) and OnDeviceAI (Foundation
// Models) are documented seams in design.md; their contracts live in Networking
// for this slice and graduate to their own targets when implemented.
let package = Package(
    name: "PerplexicaKernel",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(name: "Domain", targets: ["Domain"]),
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        .library(name: "Networking", targets: ["Networking"]),
        .library(name: "Feature", targets: ["Feature"]),
    ],
    targets: [
        .target(name: "Domain"),
        .target(name: "DesignSystem"),
        .target(name: "Networking", dependencies: ["Domain"]),
        .target(name: "Feature", dependencies: ["Domain", "Networking"]),
        .testTarget(name: "DomainTests", dependencies: ["Domain"]),
        .testTarget(name: "FeatureTests", dependencies: ["Feature"]),
    ]
)

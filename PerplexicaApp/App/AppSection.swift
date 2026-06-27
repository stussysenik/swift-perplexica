import SwiftUI

/// Top-level destinations, shared by the iPhone tab bar and the iPad/Mac sidebar
/// so both navigation idioms stay in sync from one definition.
enum AppSection: String, CaseIterable, Identifiable, Hashable {
    case search, library, designSystem

    var id: String { rawValue }

    var title: String {
        switch self {
        case .search: "Search"
        case .library: "Library"
        case .designSystem: "Design System"
        }
    }

    var systemImage: String {
        switch self {
        case .search: "sparkle.magnifyingglass"
        case .library: "books.vertical"
        case .designSystem: "swatchpalette"
        }
    }
}

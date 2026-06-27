import DesignSystem
import Feature
import SwiftUI

/// Adaptive navigation shell. The same stores back both idioms:
/// - **iPhone (compact):** a `TabView`, one `NavigationStack` per tab.
/// - **iPad / Mac (regular):** a `NavigationSplitView` with a sidebar.
///
/// Stores are created once and held in `@State` so feature state survives view
/// updates and is shared across whichever idiom is showing.
struct RootView: View {
    @Environment(\.theme) private var theme

    @State private var search: Store<SearchState, SearchAction>
    @State private var library: Store<LibraryState, LibraryAction>
    @State private var section: AppSection? = .search

    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    init(dependencies: AppDependencies) {
        _search = State(initialValue: .search(client: dependencies.searchClient))
        _library = State(initialValue: .library(client: dependencies.libraryClient))
    }

    var body: some View {
        content
            .tint(theme.colors.accent)
    }

    @ViewBuilder
    private var content: some View {
        #if os(iOS)
        if horizontalSizeClass == .compact {
            tabs
        } else {
            split
        }
        #else
        split
        #endif
    }

    private var tabs: some View {
        TabView {
            NavigationStack { SearchScreen(store: search) }
                .tabItem { Label(AppSection.search.title, systemImage: AppSection.search.systemImage) }
            NavigationStack { LibraryScreen(store: library) }
                .tabItem { Label(AppSection.library.title, systemImage: AppSection.library.systemImage) }
            NavigationStack { ComponentGallery() }
                .tabItem { Label(AppSection.designSystem.title, systemImage: AppSection.designSystem.systemImage) }
        }
    }

    private var split: some View {
        NavigationSplitView {
            List(AppSection.allCases, selection: $section) { item in
                Label(item.title, systemImage: item.systemImage).tag(item)
            }
            .navigationTitle("Perplexica")
        } detail: {
            NavigationStack {
                switch section ?? .search {
                case .search: SearchScreen(store: search)
                case .library: LibraryScreen(store: library)
                case .designSystem: ComponentGallery()
                }
            }
        }
    }
}

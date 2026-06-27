import DesignSystem
import Domain
import Feature
import SwiftUI

/// The search experience. A pure projection of `SearchState`: the `phase` decides
/// which surface shows (hero / loading skeleton / streaming answer / error), and
/// the composer is pinned to the bottom via `safeAreaInset` across all states.
struct SearchScreen: View {
    @Environment(\.theme) private var theme

    let store: Store<SearchState, SearchAction>

    var body: some View {
        content
            .background(theme.colors.background)
            .safeAreaInset(edge: .bottom) {
                SearchComposer(store: store)
                    .padding(.horizontal, theme.spacing.lg)
                    .padding(.bottom, theme.spacing.sm)
                    .background(.bar)
            }
            .navigationTitle("Search")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
    }

    @ViewBuilder
    private var content: some View {
        switch store.state.phase {
        case .idle:
            SearchHero { prompt in
                store.send(.queryChanged(prompt))
                store.send(.submit)
            }
        default:
            results
        }
    }

    private var results: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.spacing.xl) {
                queryHeader
                switch store.state.phase {
                case .searching where store.state.blocks.isEmpty:
                    LoadingAnswer()
                case .failed:
                    errorBanner
                default:
                    AnswerView(blocks: store.state.blocks, sources: store.state.sources)
                }
            }
            .frame(maxWidth: 760, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(theme.spacing.lg)
        }
    }

    private var queryHeader: some View {
        HStack(alignment: .top, spacing: theme.spacing.sm) {
            Text(store.state.query)
                .font(theme.typography.title.weight(.semibold))
                .foregroundStyle(theme.colors.textPrimary)
            Spacer(minLength: 0)
            Button("New", systemImage: "plus") { store.send(.clear) }
                .labelStyle(.iconOnly)
                .buttonStyle(.pressable)
                .foregroundStyle(theme.colors.textSecondary)
                .accessibilityLabel("New search")
        }
    }

    private var errorBanner: some View {
        HStack(spacing: theme.spacing.sm) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(theme.colors.danger)
            Text(store.state.errorMessage ?? "Something went wrong.")
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.colors.textPrimary)
            Spacer(minLength: 0)
            Button("Retry") { store.send(.submit) }
                .buttonStyle(.pressable)
                .foregroundStyle(theme.colors.accent)
        }
        .padding(theme.spacing.lg)
        .background(theme.colors.danger.opacity(0.12), in: .rect(cornerRadius: theme.radius.md, style: .continuous))
    }
}

/// Skeleton shown between submit and the first streamed event.
private struct LoadingAnswer: View {
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.lg) {
            HStack(spacing: theme.spacing.md) {
                ForEach(0..<3, id: \.self) { _ in
                    Skeleton(cornerRadius: theme.radius.lg).frame(width: 200, height: 116)
                }
            }
            HStack(spacing: theme.spacing.sm) {
                TypingDots()
                Text("Searching the web…")
                    .font(theme.typography.subheadline)
                    .foregroundStyle(theme.colors.textSecondary)
            }
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                Skeleton().frame(height: 16)
                Skeleton().frame(height: 16)
                Skeleton().frame(width: 240, height: 16)
            }
        }
        .accessibilityLabel("Searching")
    }
}

import DesignSystem
import Domain
import SwiftUI

/// Renders a streamed answer: a horizontally-scrolling source rail, then the
/// answer blocks. Each block reveals through `StreamingText`; citation chips under
/// a block deep-link to their source. Headings and prose share the same reveal so
/// the whole answer reads as one continuous stream.
struct AnswerView: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL

    let blocks: [Block]
    let sources: [Source]

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xl) {
            if !sources.isEmpty {
                sourceRail
            }
            VStack(alignment: .leading, spacing: theme.spacing.lg) {
                ForEach(blocks) { block in
                    blockView(block)
                }
            }
        }
    }

    private var sourceRail: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            Label("Sources", systemImage: "link")
                .font(theme.typography.caption.weight(.semibold))
                .foregroundStyle(theme.colors.textTertiary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: theme.spacing.md) {
                    ForEach(sources) { source in
                        SourceCard(source: source).scrollReveal()
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
        }
    }

    @ViewBuilder
    private func blockView(_ block: Block) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            StreamingText(
                block.text,
                isStreaming: block.isStreaming,
                font: block.kind == .heading ? theme.typography.title2 : theme.typography.body
            )
            if !block.citations.isEmpty {
                citationChips(block.citations)
            }
        }
    }

    private func citationChips(_ ordinals: [Int]) -> some View {
        FlowLayout(spacing: theme.spacing.xs, lineSpacing: theme.spacing.xs) {
            ForEach(ordinals, id: \.self) { ordinal in
                Chip("\(ordinal)", systemImage: "quote.opening") {
                    if let source = sources.first(where: { $0.ordinal == ordinal }) {
                        openURL(source.url)
                    }
                }
                .accessibilityLabel("Citation \(ordinal)")
            }
        }
    }
}

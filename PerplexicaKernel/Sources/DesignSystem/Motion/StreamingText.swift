import SwiftUI

/// Word-by-word answer reveal — the signature motion of the product.
///
/// Each word enters with the production "enter recipe" (opacity + upward offset +
/// de-blur on a spring). Two modes:
/// - **streaming**: words are revealed on a cadence as if tokens are arriving.
/// - **settled**: the whole answer cascades in with a per-word stagger, capped so
///   long answers never feel slow.
///
/// All three animated properties (opacity, offset, blur) are render-server
/// transforms, so even a long answer stays GPU-bound. Reduce Motion shows the
/// text immediately. The full string is exposed to VoiceOver as one element, so
/// the visual stagger never fragments the reading experience.
public struct StreamingText: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let text: String
    private let isStreaming: Bool
    private let font: Font?

    @State private var revealedCount = 0

    public init(_ text: String, isStreaming: Bool = false, font: Font? = nil) {
        self.text = text
        self.isStreaming = isStreaming
        self.font = font
    }

    private var words: [String] {
        text.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
    }

    public var body: some View {
        let words = self.words
        FlowLayout(spacing: 5, lineSpacing: 6) {
            ForEach(Array(words.enumerated()), id: \.offset) { index, word in
                WordView(
                    text: word,
                    revealed: index < revealedCount,
                    animation: animation(for: index)
                )
            }
        }
        .font(font ?? theme.typography.body)
        .foregroundStyle(theme.colors.textPrimary)
        .task(id: revealKey) { await runReveal(wordCount: words.count) }
        .accessibilityElement()
        .accessibilityLabel(text)
    }

    private var revealKey: String { "\(text.count)-\(isStreaming)" }

    private func animation(for index: Int) -> Animation {
        if reduceMotion { return .easeOut(duration: 0.1) }
        // Streaming words pop in immediately; settled words cascade with a capped stagger.
        let stagger = isStreaming ? 0 : min(Double(index) * 0.012, 0.45)
        return Animation.spring(theme.motion.transitionSpring).delay(stagger)
    }

    private func runReveal(wordCount: Int) async {
        guard wordCount > 0 else { return }
        if reduceMotion {
            revealedCount = wordCount
            return
        }
        if isStreaming {
            // Resume from wherever we were; reveal the tail at a token-like cadence.
            while revealedCount < wordCount {
                revealedCount += 1
                try? await Task.sleep(for: .milliseconds(26))
            }
        } else {
            revealedCount = wordCount // per-word .animation delay produces the cascade
        }
    }

    private struct WordView: View {
        let text: String
        let revealed: Bool
        let animation: Animation

        var body: some View {
            Text(text)
                .opacity(revealed ? 1 : 0)
                .blur(radius: revealed ? 0 : 4)
                .offset(y: revealed ? 0 : 6)
                .animation(animation, value: revealed)
        }
    }
}

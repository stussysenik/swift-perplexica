import DesignSystem
import Domain
import Feature
import SwiftUI

/// The persistent search composer: focus-mode chips above a text field with a
/// submit/cancel affordance. Writes flow through `store.binding`, so even typing
/// obeys the unidirectional data flow.
struct SearchComposer: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let store: Store<SearchState, SearchAction>
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: theme.spacing.sm) {
            focusChips
            field
        }
    }

    private var focusChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: theme.spacing.sm) {
                ForEach(ModeConfig.Focus.allCases) { focus in
                    Chip(focus.title, systemImage: focus.systemImage, isSelected: store.state.mode.focus == focus) {
                        store.send(.modeChanged(ModeConfig(focus: focus, optimization: store.state.mode.optimization)))
                    }
                }
            }
            .padding(.horizontal, 2)
        }
    }

    private var field: some View {
        HStack(spacing: theme.spacing.sm) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(theme.colors.textTertiary)
            TextField("Ask anything…", text: store.binding(\.query, send: SearchAction.queryChanged), axis: .vertical)
                .textFieldStyle(.plain)
                .lineLimit(1...4)
                .font(theme.typography.body)
                .focused($isFocused)
                .onSubmit { store.send(.submit) }
            actionButton
        }
        .padding(.vertical, theme.spacing.md)
        .padding(.horizontal, theme.spacing.lg)
        .background(theme.colors.fieldBackground, in: .capsule)
        .overlay(Capsule().strokeBorder(theme.colors.separator, lineWidth: isFocused ? 1.5 : 1))
        .animation(theme.motion.microFeedback.respectingReduceMotion(reduceMotion), value: isFocused)
    }

    @ViewBuilder
    private var actionButton: some View {
        if store.state.isWorking {
            iconButton("stop.fill", label: "Stop search", tint: theme.colors.danger) {
                store.send(.cancel)
            }
        } else {
            iconButton("arrow.up", label: "Search", tint: theme.colors.accent) {
                store.send(.submit)
            }
            .disabled(!store.state.canSubmit)
            .opacity(store.state.canSubmit ? 1 : 0.4)
        }
    }

    private func iconButton(_ systemImage: String, label: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(theme.colors.onAccent)
                .frame(width: 32, height: 32)
                .background(tint, in: .circle)
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(label)
    }
}

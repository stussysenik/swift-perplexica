import SwiftUI

/// A compact pill for filters, focus modes, and tags. Works as a static label or
/// a toggle (pass `isSelected` + `action`). Selection animates through the shared
/// transition spring so a row of chips feels cohesive when toggled.
public struct Chip: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let title: String
    private let systemImage: String?
    private let isSelected: Bool
    private let action: (() -> Void)?

    public init(
        _ title: String,
        systemImage: String? = nil,
        isSelected: Bool = false,
        action: (() -> Void)? = nil
    ) {
        self.title = title
        self.systemImage = systemImage
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        if let action {
            Button(action: action) { label }
                .buttonStyle(.pressable)
                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
        } else {
            label
        }
    }

    private var label: some View {
        HStack(spacing: theme.spacing.xs) {
            if let systemImage {
                Image(systemName: systemImage).imageScale(.small)
            }
            Text(title)
        }
        .font(theme.typography.subheadline.weight(.medium))
        .padding(.vertical, theme.spacing.sm)
        .padding(.horizontal, theme.spacing.md)
        .foregroundStyle(isSelected ? theme.colors.accent : theme.colors.textSecondary)
        .background(isSelected ? theme.colors.accentSoft : theme.colors.fieldBackground, in: .capsule)
        .animation(theme.motion.transition.respectingReduceMotion(reduceMotion), value: isSelected)
    }
}

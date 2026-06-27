import SwiftUI

/// Press feedback that every interactive surface in the system shares: a small
/// spring scale + opacity dip. Both properties animate on the render server
/// (GPU-composited, off the main thread) and the spring is interruptible, so a
/// rapid double-tap retargets cleanly instead of queueing. Honors Reduce Motion.
public struct PressableButtonStyle: ButtonStyle {
    public var pressedScale: CGFloat

    public init(pressedScale: CGFloat = 0.96) {
        self.pressedScale = pressedScale
    }

    public func makeBody(configuration: Configuration) -> some View {
        StyleBody(configuration: configuration, pressedScale: pressedScale)
    }

    private struct StyleBody: View {
        let configuration: Configuration
        let pressedScale: CGFloat
        @Environment(\.theme) private var theme
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        var body: some View {
            configuration.label
                .scaleEffect(configuration.isPressed ? pressedScale : 1)
                .opacity(configuration.isPressed ? 0.92 : 1)
                .animation(
                    theme.motion.microFeedback.respectingReduceMotion(reduceMotion),
                    value: configuration.isPressed
                )
        }
    }
}

extension ButtonStyle where Self == PressableButtonStyle {
    /// `.buttonStyle(.pressable)`
    public static var pressable: PressableButtonStyle { PressableButtonStyle() }
}

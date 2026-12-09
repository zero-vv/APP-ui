import SwiftUI

struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(Motion.press, value: configuration.isPressed)
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(Motion.press, value: configuration.isPressed)
    }
}

struct CardButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = 12
    var backgroundColor: Color = Color(.systemBackground)

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(backgroundColor)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(Motion.press, value: configuration.isPressed)
    }
}

struct PressableScaleModifier: ViewModifier {
    var isPressed: Bool
    var scale: CGFloat = 0.96

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPressed ? scale : 1.0)
            .animation(Motion.press, value: isPressed)
    }
}

extension View {
    func pressableScale(_ isPressed: Bool, scale: CGFloat = 0.96) -> some View {
        modifier(PressableScaleModifier(isPressed: isPressed, scale: scale))
    }
}

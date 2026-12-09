import SwiftUI
import UIKit

/// Metrics that match how iOS lays controls out: 44pt rows and hit targets,
/// 10pt control corners, 16pt insets, hairlines instead of borders.
enum IOSMetric {
    static let hitTarget: CGFloat = 44
    static let rowHeight: CGFloat = 44
    static let controlRadius: CGFloat = 10
    static let cardRadius: CGFloat = 12
    static let inset: CGFloat = 16
}

/// Symbol sizes, three roles only: inline next to text, standard row icon,
/// and standalone. Weight stays `.regular`/`.medium`.
enum IOSIconSize {
    static let inline: CGFloat = 12
    static let standard: CGFloat = 16
    static let standalone: CGFloat = 20
}

/// The primary action: a solid tinted rectangle, 17pt semibold, that darkens
/// slightly on press. No scale, no glow, no gradient.
struct IOSFilledButtonStyle: ButtonStyle {
    var tint: Color = .accentColor
    var height: CGFloat = IOSMetric.hitTarget
    var cornerRadius: CGFloat = IOSMetric.controlRadius
    var expands: Bool = false

    private var labelColor: Color {
        tint.isLight ? Color(hex: "#0B1220") : .white
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(labelColor)
            .lineLimit(1)
            .padding(.horizontal, 20)
            .frame(maxWidth: expands ? .infinity : nil)
            .frame(height: height)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(tint)
            )
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color.black.opacity(configuration.isPressed ? 0.12 : 0))
            }
            .opacity(configuration.isEnabled ? 1 : 0.4)
            .animation(Motion.press, value: configuration.isPressed)
    }
}

/// The secondary action: a light grey fill with tinted text, exactly like
/// iOS "gray" buttons. Works on both appearances because it is built from
/// system fills.
struct IOSGrayButtonStyle: ButtonStyle {
    var tint: Color = .accentColor
    var height: CGFloat = IOSMetric.hitTarget
    var cornerRadius: CGFloat = IOSMetric.controlRadius
    var expands: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(tint)
            .lineLimit(1)
            .padding(.horizontal, 20)
            .frame(maxWidth: expands ? .infinity : nil)
            .frame(height: height)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color(.secondarySystemFill))
            )
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color.black.opacity(configuration.isPressed ? 0.08 : 0))
            }
            .opacity(configuration.isEnabled ? 1 : 0.4)
            .animation(Motion.press, value: configuration.isPressed)
    }
}

/// Plain text and glyph buttons: no chrome, the label dims on press the way
/// UIKit does it.
struct IOSPlainButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.45 : 1)
            .animation(Motion.press, value: configuration.isPressed)
    }
}

/// A tappable row or card: a faint fill appears while held, corners follow the
/// surface it sits on. This replaces the pressed-scale effect.
struct IOSRowButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = IOSMetric.cardRadius
    var highlight: Color = Color.primary.opacity(0.06)

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(configuration.isPressed ? highlight : Color.clear)
            )
            .animation(Motion.press, value: configuration.isPressed)
    }
}

/// Icon-only buttons get the full 44pt target and a circular highlight, so a
/// 16pt glyph never sits in a 26pt tap area.
struct IOSIconButtonStyle: ButtonStyle {
    var size: CGFloat = IOSMetric.hitTarget
    var showsHighlight: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(width: size, height: size)
            .contentShape(Circle())
            .background {
                if showsHighlight {
                    Circle()
                        .fill(Color.primary.opacity(configuration.isPressed ? 0.08 : 0))
                }
            }
            .animation(Motion.press, value: configuration.isPressed)
    }
}

/// Disclosure indicator, one size and one colour on every row.
struct IOSChevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: IOSIconSize.inline, weight: .semibold))
            .foregroundStyle(Color(.tertiaryLabel))
            .accessibilityHidden(true)
    }
}

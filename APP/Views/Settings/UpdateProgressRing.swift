import SwiftUI

struct UpdateProgressRing: View {
    var progress: Double
    var tint: Color
    var size: CGFloat = 72
    var lineWidth: CGFloat = 6

    private var clamped: Double {
        min(max(progress, 0), 1)
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.primary.opacity(Hairline.opacity), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: max(0.001, clamped))
                .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(Motion.base, value: clamped)

            Text("\(Int(clamped * 100))%")
                .font(.system(size: min(AppType.callout, size * 0.24), weight: .semibold, design: .monospaced))
                .monospacedDigit()
                .foregroundStyle(.primary)
                .numericTextTransition(clamped)
        }
        .frame(width: size, height: size)
        .accessibilityLabel("\(Int(clamped * 100))%")
    }
}

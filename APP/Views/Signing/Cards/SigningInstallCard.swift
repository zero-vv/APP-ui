import SwiftUI

struct SigningInstallCard: SwiftUI.View {
    let phase: SigningInstallPhase
    let accent: Color
    @EnvironmentObject private var themeManager: ThemeManager

    var body: some SwiftUI.View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack(spacing: Spacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(color)
                Text("sign_install_phase_title".localized)
                    .font(.app(size: AppType.body, weight: .semibold))
                    .foregroundStyle(themeManager.textPrimary)
                Spacer()
                Text(percent)
                    .font(.system(size: AppType.caption, weight: .medium, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(color)
            }

            HStack(alignment: .top, spacing: Spacing.xs) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, title in
                    VStack(spacing: Spacing.xs) {
                        stepMark(index: index)
                        Text(title)
                            .font(.system(size: AppType.micro, weight: index == step ? .medium : .regular))
                            .foregroundStyle(index <= step ? themeManager.textSecondary : themeManager.textTertiary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity)

                    if index < steps.count - 1 {
                        Rectangle()
                            .fill(index < step ? accent.opacity(0.45) : themeManager.hairline(Hairline.opacity))
                            .frame(height: 1)
                            .offset(y: 7)
                    }
                }
            }

            ProgressView(value: progress)
                .tint(color)
                .scaleEffect(y: 0.75)

            Text(message)
                .font(.app(size: AppType.caption))
                .foregroundStyle(themeManager.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: AppCorner.r(Radius.lg), style: .continuous)
                .fill(themeManager.surfacePrimary)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppCorner.r(Radius.lg), style: .continuous)
                .strokeBorder(themeManager.hairline(Hairline.opacity), lineWidth: Hairline.width)
        )
    }

    @ViewBuilder
    private func stepMark(index: Int) -> some SwiftUI.View {
        if index == step {
            ZStack {
                Circle()
                    .fill(color)
                    .frame(width: 20, height: 20)
                Image(systemName: "checkmark")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(height: 20)
        } else if index < step {
            Circle()
                .fill(color.opacity(0.45))
                .frame(width: 14, height: 14)
                .overlay {
                    Image(systemName: "checkmark")
                        .font(.system(size: 7, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .frame(height: 20)
        } else {
            Circle()
                .strokeBorder(themeManager.hairline(0.20), lineWidth: 1)
                .frame(width: 14, height: 14)
                .frame(height: 20)
        }
    }

    private var steps: [String] {
        [
            "sign_install_step_prepare".localized,
            "sign_install_step_connect".localized,
            "sign_install_step_transfer".localized,
            "sign_install_step_install".localized,
            "sign_install_step_deliver".localized
        ]
    }

    private var step: Int {
        switch phase {
        case .idle, .preparing: return 0
        case .connecting: return 1
        case .transferring: return 2
        case .awaitingSystem: return 3
        case .delivered: return 4
        case .failed: return 0
        }
    }

    private var progress: Double {
        switch phase {
        case .transferring(let fraction): return max(0.05, min(0.95, fraction))
        case .preparing: return 0.05
        case .connecting: return 0.2
        case .awaitingSystem: return 0.7
        case .delivered: return 1
        case .failed: return 0
        case .idle: return 0
        }
    }

    private var percent: String {
        "\(Int(min(1, max(0, progress)) * 100))%"
    }

    private var color: Color {
        switch phase {
        case .failed: return .red
        case .delivered: return .green
        default: return accent
        }
    }

    private var icon: String {
        switch phase {
        case .failed: return "exclamationmark.triangle"
        case .delivered: return "checkmark.seal"
        default: return "iphone.arrow.down"
        }
    }

    private var message: String {
        switch phase {
        case .idle: return ""
        case .preparing: return "sign_install_msg_preparing".localized
        case .connecting: return "sign_install_msg_connecting".localized
        case .transferring(let fraction): return String(format: "sign_install_msg_transferring".localized, Int(fraction * 100))
        case .awaitingSystem: return "sign_install_msg_awaiting".localized
        case .delivered: return "sign_install_msg_delivered".localized
        case .failed(let message): return message
        }
    }
}

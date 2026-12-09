import SwiftUI

struct SigningActionCard: SwiftUI.View {
    @EnvironmentObject private var themeManager: ThemeManager
    let canSign: Bool
    let isRunning: Bool
    let hint: String
    let accent: Color
    @Binding var autoInstall: Bool
    let onTap: () -> Void

    private var isEnabled: Bool {
        canSign || isRunning
    }

    private var labelColor: Color {
        accent.isLight ? Color(hex: "#0B1220") : .white
    }

    var body: some SwiftUI.View {
        VStack(spacing: Spacing.sm) {
            Button(action: onTap) {
                HStack(spacing: Spacing.sm) {
                    if isRunning {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(labelColor)
                            .scaleEffect(0.85)
                    } else {
                        Image(systemName: "signature")
                            .font(.system(size: 16, weight: .medium))
                    }
                    Text(isRunning ? "sign_running".localized : "sign_start".localized)
                        .font(.app(size: AppType.callout, weight: .semibold))
                }
                .foregroundStyle(isEnabled ? labelColor : themeManager.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Spacing.lg)
                .background {
                    RoundedRectangle(cornerRadius: AppCorner.r(Radius.md), style: .continuous)
                        .fill(isEnabled ? accent : themeManager.surfacePrimary)
                }
                .overlay {
                    if !isEnabled {
                        RoundedRectangle(cornerRadius: AppCorner.r(Radius.md), style: .continuous)
                            .strokeBorder(themeManager.hairline(Hairline.opacity), lineWidth: Hairline.width)
                    }
                }
            }
            .buttonStyle(IOSPlainButtonStyle())
            .disabled(isRunning)
            .opacity(isRunning ? 0.75 : 1)

            if !canSign && !isRunning {
                Text(hint)
                    .font(.app(size: AppType.caption))
                    .foregroundStyle(themeManager.textTertiary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if !isRunning {
                autoInstallRow
                    .padding(.top, Spacing.xxs)
            }
        }
    }

    private var autoInstallRow: some SwiftUI.View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Toggle(isOn: $autoInstall) {
                Text("sign_auto_install".localized)
                    .font(.app(size: AppType.footnote, weight: .medium))
                    .foregroundStyle(themeManager.textPrimary)
            }
            .tint(accent)

            Text("sign_auto_install_hint".localized)
                .font(.app(size: AppType.caption))
                .foregroundStyle(themeManager.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppCorner.r(Radius.md), style: .continuous)
                .fill(themeManager.surfacePrimary)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppCorner.r(Radius.md), style: .continuous)
                .strokeBorder(themeManager.hairline(Hairline.opacity), lineWidth: Hairline.width)
        )
    }
}

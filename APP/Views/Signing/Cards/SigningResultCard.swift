import SwiftUI

struct SigningResultCard: SwiftUI.View {
    let output: URL
    let onShare: () -> Void
    let onInstall: () -> Void
    @EnvironmentObject private var themeManager: ThemeManager

    private var info: SigningIPAInfo? {
        try? SigningIPAInfo.read(url: output)
    }

    private var isSelf: Bool {
        info?.bundleIdentifier == Bundle.main.bundleIdentifier
    }

    var body: some SwiftUI.View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack(spacing: Spacing.sm) {
                TelegramRadialProgress(
                    progress: 1,
                    outcome: .completed,
                    tint: .green,
                    size: 26,
                    lineWidth: 2.2
                )
                Text("sign_result_title".localized)
                    .font(.app(size: AppType.body, weight: .semibold))
                    .foregroundStyle(themeManager.textPrimary)
                Spacer()
                Text(info?.sizeText ?? "")
                    .font(.system(size: AppType.micro, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(themeManager.textTertiary)
            }

            if let info {
                HStack(spacing: Spacing.md) {
                    meta("sign_result_bundle_id".localized, info.bundleIdentifier, tint: isSelf ? .red : themeManager.textSecondary)
                    meta("sign_version".localized, info.version, tint: themeManager.textSecondary)
                }
            }

            if isSelf {
                HStack(alignment: .top, spacing: Spacing.sm) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.red)
                    Text("sign_result_same_warning".localized)
                        .font(.app(size: AppType.caption))
                        .foregroundStyle(.red)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            HStack(spacing: Spacing.sm) {
                Button(action: onInstall) {
                    Label("sign_install".localized, systemImage: "arrow.down.app")
                        .font(.app(size: AppType.caption, weight: .semibold))
                        .foregroundStyle(themeManager.accentColor.isLight ? Color(hex: "#0B1220") : .white)
                        .padding(.horizontal, Spacing.md)
                        .padding(.vertical, Spacing.sm)
                        .background(
                            Capsule().fill(themeManager.accentColor)
                        )
                }
                .buttonStyle(.plain)

                Button(action: onShare) {
                    Label("sign_share".localized, systemImage: "square.and.arrow.up")
                        .font(.app(size: AppType.caption, weight: .medium))
                        .foregroundStyle(themeManager.textSecondary)
                        .padding(.horizontal, Spacing.md)
                        .padding(.vertical, Spacing.sm)
                        .overlay(
                            Capsule().strokeBorder(themeManager.hairline(Hairline.opacity), lineWidth: Hairline.width)
                        )
                }
                .buttonStyle(.plain)

                Spacer()
            }
        }
        .padding(Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: AppCorner.r(Radius.lg), style: .continuous)
                .fill(themeManager.surfacePrimary)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppCorner.r(Radius.lg), style: .continuous)
                .strokeBorder(isSelf ? Color.red.opacity(0.24) : themeManager.hairline(Hairline.opacity), lineWidth: Hairline.width)
        )
    }

    private func meta(_ title: String, _ value: String, tint: Color) -> some SwiftUI.View {
        HStack(spacing: Spacing.xs) {
            Text(title)
                .font(.app(size: AppType.micro))
                .foregroundStyle(themeManager.textTertiary)
            Text(value)
                .font(.system(size: AppType.micro, weight: .medium, design: .monospaced))
                .foregroundStyle(tint)
                .lineLimit(1)
                .truncationMode(.middle)
        }
    }
}

import SwiftUI

struct SigningIPACard: SwiftUI.View {
    @EnvironmentObject private var themeManager: ThemeManager
    let selectedIPA: SigningIPAInfo?
    let isLoading: Bool
    let accent: Color
    let colorScheme: ColorScheme
    let onPick: () -> Void
    let onImportFiles: () -> Void
    let onClear: () -> Void

    var body: some SwiftUI.View {
        SigningSectionCard(
            title: "sign_ipa_section".localized,
            icon: "shippingbox.fill",
            accent: accent,
            action: onPick
        ) {
            if isLoading {
                HStack(spacing: Spacing.md) {
                    DoubleHelixIndicator(color: accent, amplitude: 6)
                    Text("sign_loading_ipa".localized)
                        .font(.app(size: AppType.caption))
                        .foregroundStyle(themeManager.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Spacing.md)
            } else if let selectedIPA {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            Text(selectedIPA.displayName)
                                .font(.app(size: AppType.callout, weight: .semibold))
                                .lineLimit(1)
                            Text(selectedIPA.bundleIdentifier)
                                .font(.system(size: AppType.micro, design: .monospaced))
                                .foregroundStyle(themeManager.textSecondary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                            HStack(spacing: Spacing.sm) {
                                SigningMetaText(title: "sign_version".localized, value: selectedIPA.version)
                                SigningMetaText(title: "sign_ipa_size".localized, value: selectedIPA.sizeText)
                                if selectedIPA.isEncrypted {
                                    Label("sign_ipa_encrypted_tag".localized, systemImage: "lock.fill")
                                        .font(.app(size: AppType.micro, weight: .medium))
                                        .foregroundStyle(.red)
                                }
                            }
                        }
                        Spacer(minLength: 4)
                        Button {
                            ActionMenuPresenter.shared.present(
                                ActionMenuRequest(items: [
                                    ActionMenuItem(
                                        title: "sign_from_downloads".localized,
                                        icon: "arrow.down.circle",
                                        action: onPick
                                    ),
                                    ActionMenuItem(
                                        title: "sign_from_files".localized,
                                        icon: "doc.badge.plus",
                                        action: onImportFiles
                                    ),
                                    ActionMenuItem(
                                        title: "sign_clear".localized,
                                        icon: "xmark.circle",
                                        role: .destructive,
                                        action: onClear
                                    )
                                ])
                            )
                        } label: {
                            Image(systemName: "ellipsis")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(themeManager.textSecondary)
                                .frame(width: 28, height: 28)
                        }
                        .buttonStyle(IOSPlainButtonStyle())
                    }
                }
                .padding(Spacing.md)
                .background(
                    RoundedRectangle(cornerRadius: AppCorner.r(Radius.md), style: .continuous)
                        .fill(themeManager.subtleFill(colorScheme == .dark ? 0.05 : 0.03))
                )
            } else {
                SigningEmptyRow(
                    icon: "shippingbox",
                    title: "sign_no_ipa".localized,
                    hint: "sign_no_ipa_hint".localized,
                    actionTitle: "sign_choose_ipa".localized,
                    accent: accent,
                    colorScheme: colorScheme,
                    action: onPick
                )
            }
        }
    }
}

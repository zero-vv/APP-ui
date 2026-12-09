import SwiftUI

struct SigningExtensionCard: SwiftUI.View {
    @EnvironmentObject private var themeManager: ThemeManager
    var title: String = "sign_injection_section".localized
    let injections: [SigningInjection]
    let accent: Color
    let colorScheme: ColorScheme
    let onAdd: () -> Void
    let onEditTargets: (SigningInjection) -> Void
    let onRemove: (UUID) -> Void
    let onToggleWeak: (UUID, Bool) -> Void

    var body: some SwiftUI.View {
        SigningSectionCard(
            title: title,
            icon: "puzzlepiece.extension",
            count: injections.count,
            accent: accent,
            action: onAdd
        ) {
            if injections.isEmpty {
                SigningEmptyRow(
                    icon: "puzzlepiece.extension",
                    title: "sign_injection_empty".localized,
                    hint: "sign_injection_empty_hint".localized,
                    actionTitle: "sign_injection_add".localized,
                    accent: accent,
                    colorScheme: colorScheme,
                    action: onAdd
                )
            } else {
                VStack(spacing: Spacing.sm) {
                    ForEach(injections) { injection in
                        row(for: injection)
                    }
                    HStack(alignment: .top, spacing: Spacing.sm) {
                        Image(systemName: "info.circle")
                            .font(.system(size: 12))
                        Text("sign_injection_weak_hint".localized)
                            .font(.app(size: AppType.caption))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .foregroundStyle(themeManager.textTertiary)
                    .padding(.top, Spacing.xxs)
                }
            }
        }
    }

    private func row(for injection: SigningInjection) -> some SwiftUI.View {
        HStack(spacing: Spacing.md) {
            Image(systemName: injection.isFramework ? "shippingbox" : "link")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(accent)
                .frame(width: 32, height: 32)
                .background(
                    RoundedRectangle(cornerRadius: AppCorner.r(Radius.sm), style: .continuous)
                        .fill(accent.opacity(0.10))
                )

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                HStack(spacing: Spacing.sm) {
                    Text(injection.name)
                        .font(.app(size: AppType.body, weight: .medium))
                        .foregroundStyle(themeManager.textPrimary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    if injection.name == "内购破解.dylib" {
                        Text("sign_injection_builtin".localized)
                            .font(.app(size: AppType.micro, weight: .medium))
                            .foregroundStyle(accent)
                    }
                }
                HStack(spacing: Spacing.md) {
                    Text(injection.isFramework ? "sign_injection_framework_type".localized : "sign_injection_dylib_type".localized)
                        .font(.system(size: AppType.micro, design: .monospaced))
                        .foregroundStyle(themeManager.textTertiary)
                    Button {
                        onEditTargets(injection)
                    } label: {
                        HStack(spacing: Spacing.xxs) {
                            Image(systemName: "scope")
                                .font(.system(size: 12, weight: .medium))
                            Text(targetSummary(injection))
                                .font(.app(size: AppType.caption, weight: .medium))
                                .lineLimit(1)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundStyle(accent)
                        .padding(.vertical, 2)
                    }
                    .buttonStyle(IOSPlainButtonStyle())
                }
            }

            Spacer(minLength: Spacing.sm)

            VStack(spacing: Spacing.xxs) {
                Toggle("", isOn: Binding(
                    get: { injection.weak },
                    set: { onToggleWeak(injection.id, $0) }
                ))
                .labelsHidden()
                .scaleEffect(0.8)
                .tint(accent)
                Text("sign_injection_weak".localized)
                    .font(.app(size: AppType.micro))
                    .foregroundStyle(themeManager.textTertiary)
                    .lineLimit(1)
            }

            Button {
                onRemove(injection.id)
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.red.opacity(0.85))
                    .frame(width: 32, height: 32)
                    .contentShape(Circle())
            }
            .buttonStyle(IOSPlainButtonStyle())
            .accessibilityLabel("delete".localized)
        }
        .padding(Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppCorner.r(Radius.md), style: .continuous)
                .fill(themeManager.subtleFill(colorScheme == .dark ? 0.05 : 0.03))
        )
    }

    private func targetSummary(_ injection: SigningInjection) -> String {
        let extensionCount = injection.targets.filter { $0 != "." }.count
        let mainSelected = injection.targets.contains(".")
        if extensionCount == 0 {
            return mainSelected ? "sign_target_main".localized : "sign_target_none".localized
        }
        if mainSelected {
            return String(format: "sign_target_summary".localized, extensionCount)
        }
        return String(format: "sign_target_summary_extensions".localized, extensionCount)
    }
}

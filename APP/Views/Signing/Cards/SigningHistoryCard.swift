import SwiftUI

struct SigningHistoryCard: SwiftUI.View {
    @EnvironmentObject private var themeManager: ThemeManager
    let records: [SigningHistoryRecord]
    let accent: Color
    let colorScheme: ColorScheme
    let onOpen: () -> Void

    var body: some SwiftUI.View {
        SigningSectionCard(
            title: "sign_history_title".localized,
            icon: "clock.arrow.circlepath",
            count: records.count,
            accent: accent,
            action: onOpen
        ) {
            if records.isEmpty {
                SigningEmptyRow(
                    icon: "clock",
                    title: "sign_history_empty".localized,
                    hint: "sign_history_empty_hint".localized,
                    actionTitle: "sign_history_open".localized,
                    accent: accent,
                    colorScheme: colorScheme,
                    action: onOpen
                )
            } else {
                VStack(spacing: Spacing.sm) {
                    ForEach(records.prefix(3)) { record in
                        Button(action: onOpen) {
                            HStack(spacing: Spacing.md) {
                                Image(systemName: "app")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(accent)
                                    .frame(width: 32, height: 32)
                                    .background(
                                        RoundedRectangle(cornerRadius: AppCorner.r(Radius.sm), style: .continuous)
                                            .fill(accent.opacity(0.10))
                                    )
                                VStack(alignment: .leading, spacing: Spacing.xxs) {
                                    Text(record.displayName)
                                        .font(.app(size: AppType.body, weight: .medium))
                                        .foregroundStyle(themeManager.textPrimary)
                                        .lineLimit(1)
                                    Text(record.bundleId.isEmpty ? record.outputName : record.bundleId)
                                        .font(.system(size: AppType.micro, design: .monospaced))
                                        .foregroundStyle(themeManager.textSecondary)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                }
                                Spacer(minLength: Spacing.sm)
                                Text(record.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.system(size: AppType.micro, design: .monospaced))
                                    .foregroundStyle(themeManager.textTertiary)
                            }
                            .padding(Spacing.sm)
                            .background(
                                RoundedRectangle(cornerRadius: AppCorner.r(Radius.sm), style: .continuous)
                                    .fill(themeManager.subtleFill(0.03))
                            )
                        }
                        .buttonStyle(IOSPlainButtonStyle())
                    }
                    if records.count > 3 {
                        Button(action: onOpen) {
                            Text("sign_history_view_all".localized)
                                .font(.app(size: AppType.caption, weight: .medium))
                                .foregroundStyle(accent)
                        }
                        .buttonStyle(IOSPlainButtonStyle())
                    }
                }
            }
        }
    }
}

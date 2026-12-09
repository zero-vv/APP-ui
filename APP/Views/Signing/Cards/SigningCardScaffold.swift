import SwiftUI

struct SigningSectionCard<Content: SwiftUI.View>: SwiftUI.View {
    let title: String
    let icon: String
    var count: Int?
    let accent: Color
    var action: (() -> Void)?
    @SwiftUI.ViewBuilder var content: () -> Content
    @EnvironmentObject private var themeManager: ThemeManager

    init(
        title: String,
        icon: String,
        count: Int? = nil,
        accent: Color,
        action: (() -> Void)? = nil,
        @SwiftUI.ViewBuilder content: @escaping () -> Content
    ) {
        self.title = title
        self.icon = icon
        self.count = count
        self.accent = accent
        self.action = action
        self.content = content
    }

    var body: some SwiftUI.View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack(spacing: Spacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(themeManager.textTertiary)
                    .frame(width: 16)

                Text(title)
                    .font(.app(size: AppType.footnote, weight: .medium))
                    .foregroundStyle(themeManager.textSecondary)
                    .lineLimit(1)

                if let count, count > 0 {
                    Text("\(count)")
                        .font(.system(size: AppType.micro, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(themeManager.textTertiary)
                }

                Spacer()

                if let action {
                    Button(action: action) {
                        Image(systemName: "plus")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(accent)
                            .frame(width: 28, height: 28)
                            .background(Circle().fill(accent.opacity(0.10)))
                    }
                    .buttonStyle(IOSPlainButtonStyle())
                }
            }

            Rectangle()
                .fill(themeManager.hairline(Hairline.opacity))
                .frame(height: Hairline.width)

            content()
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
}

struct SigningEmptyRow: SwiftUI.View {
    @EnvironmentObject private var themeManager: ThemeManager
    let icon: String
    let title: String
    let hint: String
    let actionTitle: String
    let accent: Color
    let colorScheme: ColorScheme
    let action: () -> Void

    var body: some SwiftUI.View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(accent)
                    .frame(width: 32, height: 32)
                    .background(
                        RoundedRectangle(cornerRadius: AppCorner.r(Radius.sm), style: .continuous)
                            .fill(accent.opacity(0.10))
                    )
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(title)
                        .font(.app(size: AppType.body, weight: .medium))
                        .foregroundStyle(themeManager.textPrimary)
                    Text(hint)
                        .font(.app(size: AppType.caption))
                        .foregroundStyle(themeManager.textSecondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: Spacing.sm)
                Text(actionTitle)
                    .font(.app(size: AppType.caption, weight: .medium))
                    .foregroundStyle(accent)
                    .lineLimit(1)
            }
            .padding(Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppCorner.r(Radius.sm), style: .continuous)
                    .fill(themeManager.subtleFill(colorScheme == .dark ? 0.05 : 0.03))
            )
        }
        .buttonStyle(IOSPlainButtonStyle())
    }
}

struct SigningMetaText: SwiftUI.View {
    @EnvironmentObject private var themeManager: ThemeManager
    let title: String
    let value: String
    var warning: Bool = false

    var body: some SwiftUI.View {
        HStack(spacing: Spacing.xs) {
            Text(title)
                .font(.app(size: AppType.micro))
                .foregroundStyle(themeManager.textTertiary)
            Text(value)
                .font(.system(size: AppType.micro, weight: .medium, design: .monospaced))
                .monospacedDigit()
                .foregroundStyle(warning ? Color.red : themeManager.textSecondary)
                .lineLimit(1)
        }
    }
}

struct SigningLabeledField: SwiftUI.View {
    @EnvironmentObject private var themeManager: ThemeManager
    let title: String
    @Binding var text: String
    let mono: Bool
    let colorScheme: ColorScheme

    var body: some SwiftUI.View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(title)
                .font(.app(size: AppType.caption, weight: .medium))
                .foregroundStyle(themeManager.textSecondary)
            TextField(title, text: $text)
                .font(.app(size: AppType.body, design: mono ? .monospaced : .default))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.sm)
                .background(
                    RoundedRectangle(cornerRadius: AppCorner.r(Radius.sm), style: .continuous)
                        .fill(themeManager.subtleFill(colorScheme == .dark ? 0.06 : 0.04))
                )
        }
    }
}

struct SigningIssue: Identifiable {
    let id = UUID()
    let text: String
    let isError: Bool
}

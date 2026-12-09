import SwiftUI

struct AppSearchResultCardView: View {
    let app: iTunesSearchResult
    let onTap: () -> Void
    var onGetAction: (() -> Void)? = nil
    var isDownloading: Bool
    var showLicenseHint: Bool = false
    var isOwned: Bool? = nil
    var onHistory: (() -> Void)? = nil
    var actionTitle: String? = nil
    var iconURLOverride: String? = nil

    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.sizeCategory) private var sizeCategory

    private var ratingText: String {
        guard let rating = app.averageUserRating, rating > 0 else { return "" }
        return String(format: "%.1f", rating)
    }

    private var ratingCountText: String {
        guard let count = app.userRatingCount, count > 0 else { return "" }
        return formatRatingCount(count)
    }

    private var hasRating: Bool {
        guard let rating = app.averageUserRating, rating > 0,
              let count = app.userRatingCount, count > 0 else { return false }
        return true
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                topSection
                screenshotsSection
            }
            .padding(Spacing.lg)
            .background(Color.clear)
        }
        .buttonStyle(IOSPlainButtonStyle())
        .id(app.trackId)
    }

    private var topSection: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            appIconView
            appInfoView
            getButtonView
        }
    }

    private var appIconView: some View {
        Group {
            if let iconURL = iconURLOverride ?? app.artworkUrl100, let url = URL(string: iconURL) {
                ResourceImage(
                    url: url,
                    pointSize: CGSize(width: 64, height: 64),
                    contentMode: .fill,
                    cornerRadius: AppCorner.r(Radius.md),
                    showsBorder: true
                )
                .frame(width: 64, height: 64)
            } else {
                RoundedRectangle(cornerRadius: AppCorner.r(Radius.md))
                    .fill(themeManager.fillTertiary)
                    .overlay(
                        Image(systemName: "app.fill")
                            .font(.system(size: 24))
                            .foregroundColor(themeManager.textSecondary)
                    )
                    .frame(width: 64, height: 64)
            }
        }
    }

    private var appInfoView: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            if let genre = app.primaryGenreName {
                Text(genre)
                    .font(.app(size: AppType.caption, weight: .medium))
                    .foregroundColor(themeManager.textSecondary)
                    .lineLimit(1)
            } else {
                Text(" ")
                    .font(.app(size: AppType.caption, weight: .medium))
                    .foregroundColor(.clear)
            }

            Text(app.name)
                .font(.app(size: AppType.title, weight: .semibold))
                .foregroundColor(themeManager.textPrimary)
                .lineLimit(1)

            if let developer = app.artistName {
                Text(developer)
                    .font(.app(size: AppType.callout))
                    .foregroundColor(themeManager.textSecondary)
                    .lineLimit(1)
            } else {
                Text(" ")
                    .font(.app(size: AppType.callout))
                    .foregroundColor(.clear)
            }

            if hasRating, let rating = app.averageUserRating {
                ratingView(rating: rating)
            } else {
                HStack(spacing: Spacing.xs) {
                    Image(systemName: "star")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.clear)
                    Text("0.0")
                        .font(.app(size: AppType.footnote))
                        .foregroundColor(.clear)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func ratingView(rating: Double) -> some View {
        HStack(spacing: Spacing.xs) {
            StarRatingView(rating: rating, size: 12)

            Text(ratingText)
                .font(.app(size: AppType.footnote))
                .foregroundColor(themeManager.textSecondary)
                .lineLimit(1)
                .fixedSize()

            Text("·")
                .font(.app(size: AppType.footnote))
                .foregroundColor(themeManager.textTertiary)
                .lineLimit(1)
                .fixedSize()

            Text(ratingCountText)
                .font(.app(size: AppType.footnote))
                .foregroundColor(themeManager.textSecondary)
                .lineLimit(1)
                .fixedSize()
        }
    }

    private var getButtonView: some View {
        VStack(spacing: Spacing.xxs) {
            if onHistory != nil || onGetAction != nil {
                HStack(spacing: Spacing.sm) {
                    if let onHistory {
                        Button(action: onHistory) {
                            Image(systemName: "clock.arrow.circlepath")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(themeManager.textSecondary)
                                .frame(width: 34, height: 32)
                                .background(Capsule().fill(themeManager.fillTertiary))
                        }
                        .buttonStyle(IOSPlainButtonStyle())
                        .accessibilityLabel("testflight_history_builds".localized)
                    }

                    if let onGetAction {
                        Group {
                            if isDownloading {
                                AppStoreProgressButtonStyle()
                            } else if isOwned == true {
                                Button(action: onGetAction) {
                                    AppStoreOwnedButtonStyle()
                                }
                                .buttonStyle(IOSPlainButtonStyle())
                            } else {
                                Button(action: onGetAction) {
                                    Text(buttonTitle)
                                }
                                .buttonStyle(AppStoreButtonStyle())
                            }
                        }
                    }
                }
            }
            if showLicenseHint, let owned = isOwned {
                licenseHintText(isOwned: owned)
            }
        }
    }

    private func licenseHintText(isOwned: Bool) -> some View {
        HStack(spacing: Spacing.xs) {
            Image(systemName: isOwned ? "checkmark.circle.fill" : "arrow.down.circle")
                .font(.system(size: 12))
                .foregroundColor(isOwned ? themeManager.accentColor : themeManager.textTertiary)
            Text(isOwned ? "status_owned".localized : "status_not_owned".localized)
                .font(.app(size: AppType.micro, weight: .medium))
                .foregroundColor(themeManager.textSecondary)
        }
    }

    @ViewBuilder
    private var screenshotsSection: some View {
        let screenshots = app.screenshotUrls ?? app.ipadScreenshotUrls ?? []
        if !screenshots.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: Spacing.sm) {
                    ForEach(Array(screenshots.enumerated()), id: \.offset) { _, screenshotURL in
                        if let url = URL(string: screenshotURL) {
                            ArtworkView(
                                url: url,
                                pointSize: CGSize(width: screenshotWidth, height: screenshotHeight),
                                placeholderColor: .clear,
                                contentMode: .fit,
                                cornerRadius: AppCorner.r(Radius.md),
                                showsBorder: true,
                                loadingAnimation: false
                            )
                            .frame(
                                width: screenshotWidth,
                                height: screenshotHeight
                            )
                            .clipped()
                        }
                    }
                }
            }
        }
    }

    private var screenshotWidth: CGFloat {
        140
    }

    private var screenshotHeight: CGFloat {
        220
    }

    private var buttonTitle: String {
        if let actionTitle { return actionTitle }
        if let fp = app.formattedPrice {
            let lower = fp.lowercased()
            if lower.contains("free") || fp == "free".localized || app.price == 0 {
                return "get".localized
            }
            return fp
        }
        return "get".localized
    }

    private func formatRatingCount(_ count: Int) -> String {
        CompactNumber.string(count)
    }
}

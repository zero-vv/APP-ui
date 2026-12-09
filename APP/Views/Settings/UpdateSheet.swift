import MarkdownUI
import SwiftUI
import UIKit

struct UpdateSheet: View {
    var checker: UpdateChecker
    @EnvironmentObject private var themeManager: ThemeManager
    @Environment(\.dismiss) private var dismiss
    @StateObject private var downloader = UpdateDownloader()
    @State private var shareItem: ShareFile?

    private var accent: Color { themeManager.accentColor }

    private var latest: AppRelease? { checker.latestRelease }
    private var asset: AppReleaseAsset? { checker.ipaAsset }

    private var displayedReleases: [AppRelease] {
        if !checker.changelog.isEmpty { return checker.changelog }
        return latest.map { [$0] } ?? []
    }

    private var localBaseIPA: URL? {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Updates", isDirectory: true)
            .appendingPathComponent("APP_\(checker.currentVersion).ipa")
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: Spacing.lg) {
                        headerCard
                        changelogCard
                    }
                    .padding(16)
                }
                actionBar
            }
            .background {
                LiquidGlassBackdrop()
                    .environmentObject(themeManager)
            }
            .navigationTitle("update_title".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("done".localized) { dismiss() }
                        .font(.app(size: AppType.callout, weight: .semibold))
                }
            }
        }
        .navigationViewStyle(.stack)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .onDisappear { downloader.cancel() }
        .onChange(of: downloader.phase) { phase in
            guard case .finished(let url) = phase else { return }
            shareItem = ShareFile(url: url)
        }
        .sheet(item: $shareItem) { file in
            ActivityView(items: [file.url])
        }
    }

    private var headerCard: some View {
        GlassSurface(cornerRadius: AppCorner.r(Radius.lg), blur: 18, saturation: 1.7, tintOpacity: 0.08) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: AppCorner.r(Radius.inner(Radius.lg, inset: Spacing.xs)), style: .continuous)
                        .fill(accent)
                        .frame(width: 44, height: 44)
                    Image(systemName: "arrow.down.app.fill")
                        .font(.system(size: AppType.title, weight: .semibold))
                        .foregroundStyle(themeManager.onAccent)
                }

                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text("v\(latest?.version ?? "-")")
                        .font(.system(size: AppType.headline, weight: .semibold, design: .rounded))
                    Text("update_current_version".localized(checker.currentVersion))
                        .font(.app(size: AppType.caption))
                        .foregroundStyle(themeManager.textSecondary)
                }

                Spacer(minLength: 4)

                VStack(alignment: .trailing, spacing: Spacing.xs) {
                    Text(EnvironmentDetector.shared.environmentDescription)
                        .font(.app(size: AppType.micro, weight: .semibold))
                        .foregroundStyle(themeManager.onAccent)
                        .padding(.horizontal, Spacing.sm)
                        .padding(.vertical, Spacing.xs)
                        .background(Capsule().fill(accent))
                    if let asset {
                        Text(DownloadByteFormatter.file.string(fromByteCount: asset.size))
                            .font(.system(size: AppType.micro, design: .monospaced))
                            .foregroundStyle(themeManager.textSecondary)
                    }
                }
            }
            .padding(Spacing.lg)
        }
    }

    private var changelogCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("update_changelog".localized)
                .font(.app(size: AppType.footnote, weight: .semibold))
                .foregroundStyle(themeManager.textSecondary)

            ForEach(displayedReleases) { release in
                VStack(alignment: .leading, spacing: 8) {
                    Text("v\(release.version)")
                        .font(.system(size: AppType.callout, weight: .semibold, design: .rounded))

                    if let text = changelogBody(release.body) {
                        Markdown(text)
                            .markdownTheme(.changelog(accent: accent))
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text("update_no_notes".localized)
                            .font(.app(size: AppType.footnote))
                            .foregroundStyle(.tertiary)
                    }
                }

                if release.id != displayedReleases.last?.id {
                    Divider().overlay(themeManager.borderSecondary).opacity(0.4)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AppCorner.r(Radius.lg), style: .continuous)
                .fill(themeManager.subtleFill(0.05))
        )
    }

    private var actionBar: some View {
        VStack(spacing: Spacing.md) {
            if downloader.isDownloading {
                HStack {
                    Spacer()
                    UpdateProgressRing(progress: downloader.progressFraction, tint: accent)
                    Spacer()
                }
                .padding(.bottom, Spacing.xxs)
            }

            Button(action: primaryAction) {
                HStack(spacing: 8) {
                    Image(systemName: primaryIcon)
                        .font(.system(size: AppType.callout, weight: .semibold))
                    Text(primaryTitle)
                        .font(.app(size: AppType.callout, weight: .semibold))
                }
                .foregroundStyle(themeManager.onAccent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Spacing.md)
                .background(
                    RoundedRectangle(cornerRadius: AppCorner.r(Radius.control), style: .continuous)
                        .fill(accent)
                )
            }
            .buttonStyle(IOSPlainButtonStyle())

            if case .failed(let message) = downloader.phase {
                Text("update_install_failed".localized(message))
                    .font(.app(size: AppType.caption))
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(hintText)
                    .font(.app(size: AppType.micro))
                    .foregroundStyle(themeManager.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button {
                checker.openReleasesPage()
            } label: {
                Text("update_view_github".localized)
                    .font(.app(size: AppType.footnote, weight: .medium))
                    .foregroundStyle(themeManager.textSecondary)
            }
            .buttonStyle(IOSPlainButtonStyle())
        }
        .padding(16)
        .themedGlassCard(cornerRadius: AppCorner.r(Radius.lg))
    }

    private var primaryTitle: String {
        switch downloader.phase {
        case .preparing:
            return "update_preparing".localized
        case .downloading:
            return "update_cancel".localized
        case .finished:
            return "update_share".localized
        default:
            return localBaseIPA != nil
                ? "update_incremental".localized
                : "update_download".localized
        }
    }

    private var primaryIcon: String {
        switch downloader.phase {
        case .preparing:
            return "hourglass"
        case .downloading:
            return "xmark"
        case .finished:
            return "square.and.arrow.up"
        default:
            return "square.and.arrow.down"
        }
    }

    private var hintText: String {
        switch downloader.phase {
        case .finished(let url):
            return "update_downloaded".localized(url.lastPathComponent)
        case .preparing:
            return "update_preparing_hint".localized
        case .downloading where downloader.isIncremental && downloader.totalBytes > 0:
            return "update_incremental_progress".localized(
                DownloadByteFormatter.file.string(fromByteCount: downloader.downloadedBytes),
                DownloadByteFormatter.file.string(fromByteCount: downloader.totalBytes)
            )
        default:
            return localBaseIPA != nil
                ? "update_incremental_hint".localized
                : "update_share_hint".localized
        }
    }

    private func primaryAction() {
        switch downloader.phase {
        case .preparing:
            break
        case .downloading:
            downloader.cancel()
        case .finished(let url):
            shareItem = ShareFile(url: url)
        case .idle, .failed:
            Task { await startDownload() }
        }
    }

    @MainActor
    private func startDownload() async {
        if checker.ipaAsset == nil {
            await checker.refreshAssetsIfNeeded()
        }
        guard let asset = checker.ipaAsset else {
            downloader.fail("update_asset_unavailable".localized)
            return
        }
        let version = latest?.version ?? "latest"
        if let base = localBaseIPA {
            downloader.startIncremental(
                newURL: asset.browserDownloadURL,
                newSize: asset.size,
                version: version,
                baseURL: base
            )
        } else {
            downloader.start(url: asset.browserDownloadURL, version: version)
        }
    }

    private func changelogBody(_ raw: String?) -> String? {
        guard var text = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else {
            return nil
        }
        text = text.replacingOccurrences(of: "<br\\s*/?>", with: "\n", options: .regularExpression)
        text = text.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        text = text.replacingOccurrences(of: "\n{3,}", with: "\n\n", options: .regularExpression)
        text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return text.isEmpty ? nil : text
    }
}

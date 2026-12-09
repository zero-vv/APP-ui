import SwiftUI

enum DecryptConsoleOutcome {
    case idle
    case running
    case completed
    case failed
    case cancelled
}

struct DecryptConsoleView: SwiftUI.View {
    @AppStorage("APP.fontFamily") private var fontFamilyRaw = AppFontFamily.yahei.rawValue

    @ObservedObject var log: DecryptLog
    let outcome: DecryptConsoleOutcome
    let appName: String
    let bundleIdentifier: String
    let message: String?
    let decryptedURL: URL?
    let accentColor: Color
    let onCancel: () -> Void
    let onShare: () -> Void
    var onCollapse: () -> Void = {}

    @SwiftUI.Environment(\.colorScheme) private var colorScheme
    @State private var pulse = false
    @State private var sweep: CGFloat = -0.35

    private static let logTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss.SSS"
        return formatter
    }()

    private let bottomAnchor = "decrypt-console-bottom"

    private var consolePrimary: Color {
        colorScheme == .dark ? .white : Color(red: 0.10, green: 0.12, blue: 0.16)
    }

    private var consoleBackground: Color {
        colorScheme == .dark
            ? Color(red: 0.035, green: 0.045, blue: 0.06)
            : Color(red: 0.955, green: 0.963, blue: 0.976)
    }

    var body: some SwiftUI.View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            header
            progressSection
            statsRow
            phaseRail
            console
            footer
        }
        .padding(Spacing.lg)
        .background {
            cardBackground
                .clipShape(RoundedRectangle(cornerRadius: AppCorner.r(Radius.lg), style: .continuous))
        }
        .overlay(
            RoundedRectangle(cornerRadius: AppCorner.r(Radius.lg), style: .continuous)
                .strokeBorder(consolePrimary.opacity(Hairline.opacity), lineWidth: Hairline.width)
        )
        .contentShape(RoundedRectangle(cornerRadius: AppCorner.r(Radius.lg), style: .continuous))
        .onTapGesture { }
        .onAppear {
            if outcome == .running {
                startLiveAnimations()
                log.isExpanded = true
            }
        }
        .onChange(of: isRunning) { running in
            if running {
                startLiveAnimations()
            } else {
                stopLiveAnimations()
            }
        }
    }

    private var isRunning: Bool { outcome == .running }

    /// Only things that are actually running may animate.
    private func startLiveAnimations() {
        withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
            pulse = true
        }
        withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: false)) {
            sweep = 1.35
        }
    }

    private func stopLiveAnimations() {
        withAnimation(nil) {
            pulse = false
            sweep = -0.35
        }
    }

    private var header: some SwiftUI.View {
        HStack(alignment: .center, spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: AppCorner.r(Radius.sm), style: .continuous)
                    .fill(accentColor.opacity(0.16))
                    .frame(width: 36, height: 36)
                    .overlay {
                        RoundedRectangle(cornerRadius: AppCorner.r(Radius.sm), style: .continuous)
                            .strokeBorder(accentColor.opacity(0.22), lineWidth: Hairline.width)
                    }
                Image(systemName: outcome == .completed ? "checkmark.shield.fill" : "lock.open.fill")
                    .font(.system(size: 16, weight: .medium))
                    .symbolSwapTransition()
                    .foregroundStyle(accentColor)
                    .repeatingPulse(outcome == .running)
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text("dc_console_title".localized)
                        .font(.app(size: AppType.body, weight: .semibold))
                        .foregroundStyle(consolePrimary)
                    statusPill
                }
                Text("\(appName) · \(bundleIdentifier)")
                    .font(.system(size: AppType.micro, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            Spacer(minLength: 4)

            VStack(alignment: .trailing, spacing: 1) {
                Text(percentText)
                    .numericTextTransition(progress)
                    .font(.system(size: AppType.headline, weight: .semibold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(consolePrimary)
                    .contentTransition(.numericText())
                    .animation(Motion.quick, value: percentText)
                Text("\( "dc_stat_elapsed".localized ) \(elapsedText)")
                    .font(.system(size: AppType.micro, design: .monospaced))
                    .foregroundStyle(consolePrimary.opacity(0.45))
            }
        }
    }

    private var statusPill: some SwiftUI.View {
        HStack(spacing: 4) {
            Circle()
                .fill(statusColor)
                .frame(width: 5, height: 5)
                .scaleEffect(pulse && outcome == .running ? 1.35 : 1)
            Text(statusText)
                .font(.app(size: AppType.micro, weight: .medium))
                .foregroundStyle(statusColor)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(Capsule().fill(statusColor.opacity(0.12)))
        .overlay(Capsule().strokeBorder(statusColor.opacity(0.22), lineWidth: 0.5))
    }

    private var progressSection: some SwiftUI.View {
        VStack(spacing: 5) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.primary.opacity(colorScheme == .dark ? 0.09 : 0.06))
                    if log.total > 0 {
                        Capsule()
                            .fill(accentColor)
                            .frame(width: max(6, geometry.size.width * progress))
                            .animation(Motion.base, value: progress)
                    } else if outcome == .running {
                        Capsule()
                            .fill(accentColor.opacity(0.55))
                            .frame(width: geometry.size.width * 0.3)
                            .offset(x: geometry.size.width * sweep - geometry.size.width * 0.3)
                    }
                }
            }
            .frame(height: 6)

            HStack {
                Text(progressCaption)
                    .font(.system(size: AppType.micro, weight: .medium, design: .monospaced))
                    .foregroundStyle(consolePrimary.opacity(0.5))
                Spacer()
                Text(log.total > 0 ? log.summary : "")
                    .font(.system(size: AppType.micro, design: .monospaced))
                    .foregroundStyle(consolePrimary.opacity(0.45))
            }
        }
    }

    private var statsRow: some SwiftUI.View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
            Text("\(log.decrypted)")
                .font(.system(size: AppType.headline, weight: .semibold, design: .monospaced))
                .monospacedDigit()
                .foregroundStyle(consolePrimary)
                .contentTransition(.numericText())
            Text("dc_stat_decrypted".localized)
                .font(.app(size: AppType.caption))
                .foregroundStyle(consolePrimary.opacity(0.5))
                .lineLimit(1)

            Spacer(minLength: Spacing.sm)

            Text(statMeta)
                .font(.system(size: AppType.micro, design: .monospaced))
                .monospacedDigit()
                .foregroundStyle(consolePrimary.opacity(0.45))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }

    private var statMeta: String {
        let plain = "dc_stat_plain".localized
        let failed = "dc_status_failed".localized
        let total = "dc_stat_total".localized
        let totalValue = log.total > 0 ? "\(log.total)" : "—"
        return "\(plain) \(log.plain) · \(failed) \(log.failed) · \(total) \(totalValue)"
    }

    private var phaseRail: some SwiftUI.View {
        ZStack(alignment: .top) {
            GeometryReader { geometry in
                Rectangle()
                    .fill(consolePrimary.opacity(0.10))
                    .frame(height: 1)
                    .padding(.horizontal, 24)
                    .offset(y: 7)
            }
            HStack(spacing: 0) {
                ForEach(Array(phases.enumerated()), id: \.offset) { index, title in
                    VStack(spacing: 3) {
                        phaseCircle(index: index)
                        Text(title)
                            .font(.system(size: AppType.micro, weight: .medium, design: .monospaced))
                            .foregroundStyle(stepColor(index: index).opacity(index == phaseIndex ? 1 : 0.7))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .frame(height: 36)
    }

    private func phaseCircle(index: Int) -> some SwiftUI.View {
        let state = stepState(index: index)
        return ZStack {
            switch state {
            case .done:
                Circle()
                    .fill(Color.green.opacity(0.85))
                    .frame(width: 14, height: 14)
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white)
            case .failed:
                Circle()
                    .fill(Color.red.opacity(0.85))
                    .frame(width: 14, height: 14)
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white)
            case .current:
                Circle()
                    .stroke(accentColor.opacity(0.28), lineWidth: 1)
                    .frame(width: 21, height: 21)
                    .scaleEffect(pulse ? 1.08 : 0.85)
                    .opacity(pulse ? 0.2 : 0.6)
                Circle()
                    .fill(accentColor)
                    .frame(width: 14, height: 14)
                Circle()
                    .fill(.white)
                    .frame(width: 5, height: 5)
            case .pending:
                Circle()
                    .strokeBorder(Color.secondary.opacity(0.35), lineWidth: 1)
                    .frame(width: 13, height: 13)
            }
        }
        .frame(width: 22, height: 22)
    }

    private var console: some SwiftUI.View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                HStack(spacing: 3) {
                    Circle().fill(Color(red: 1.0, green: 0.27, blue: 0.23)).frame(width: 5, height: 5)
                    Circle().fill(Color(red: 1.0, green: 0.74, blue: 0.18)).frame(width: 5, height: 5)
                    Circle().fill(Color(red: 0.16, green: 0.78, blue: 0.35)).frame(width: 5, height: 5)
                }
                Text("dc_console_log".localized)
                    .font(.system(size: AppType.micro, weight: .medium, design: .monospaced))
                    .foregroundStyle(consolePrimary.opacity(0.45))
                Spacer()
                Text("\(log.lines.count)")
                    .font(.system(size: AppType.micro, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(consolePrimary.opacity(0.35))
                Button {
                    withAnimation(Motion.base) {
                        log.isExpanded.toggle()
                    }
                } label: {
                    Image(systemName: log.isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(consolePrimary.opacity(0.55))
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(consolePrimary.opacity(0.06)))
                }
                .buttonStyle(IOSIconButtonStyle(size: 32, showsHighlight: false))
                .accessibilityLabel(log.isExpanded ? "dc_collapse_log".localized : "dc_expand_log".localized)

                Button(action: onCollapse) {
                    Image(systemName: "rectangle.compress.vertical")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(consolePrimary.opacity(0.55))
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(consolePrimary.opacity(0.06)))
                }
                .buttonStyle(IOSIconButtonStyle(size: 32, showsHighlight: false))
                .accessibilityLabel("dc_collapse_log".localized)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(consolePrimary.opacity(0.04))

            if log.isExpanded {
                Rectangle()
                    .fill(consolePrimary.opacity(0.08))
                    .frame(height: 0.5)
                ScrollViewReader { proxy in
                    ZStack(alignment: .top) {
                        ScrollView(.vertical, showsIndicators: false) {
                            LazyVStack(alignment: .leading, spacing: 3) {
                                if log.lines.isEmpty {
                                    Text("dc_console_waiting".localized)
                                        .font(.system(size: AppType.micro, design: .monospaced))
                                        .foregroundStyle(consolePrimary.opacity(0.4))
                                } else {
                                    ForEach(Array(log.lines.suffix(400))) { line in
                                        logRow(line)
                                    }
                                }
                                Color.clear
                                    .frame(height: 1)
                                    .id(bottomAnchor)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                        }
                        .frame(height: 170)
                        .textSelection(.enabled)
                        .onChange(of: log.lines.count) { _ in
                            withAnimation(.easeOut(duration: 0.12)) {
                                proxy.scrollTo(bottomAnchor, anchor: .bottom)
                            }
                        }
                        .onAppear {
                            proxy.scrollTo(bottomAnchor, anchor: .bottom)
                        }

                        if log.lines.count > 12 {
                            ProgressiveBlur(edge: .top, maxRadius: 3)
                                .frame(height: 20)
                                .allowsHitTesting(false)
                        }
                    }
                    .frame(height: 170)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(consoleBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppCorner.r(Radius.sm), style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppCorner.r(Radius.sm), style: .continuous)
                .strokeBorder(consolePrimary.opacity(0.08), lineWidth: Hairline.width)
        )
    }

    private func logRow(_ line: DecryptLogLine) -> some SwiftUI.View {
        HStack(alignment: .top, spacing: 5) {
            Text(Self.logTimeFormatter.string(from: line.time))
                .font(.system(size: 9, design: .monospaced))
                .monospacedDigit()
                .foregroundStyle(consolePrimary.opacity(0.32))
                .frame(width: 56, alignment: .leading)
            Text(logSymbol(for: line.level))
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .foregroundStyle(logColor(for: line.level))
                .frame(width: 10)
            Text(line.text)
                .font(.system(size: AppType.micro, design: .monospaced))
                .foregroundStyle(logColor(for: line.level).opacity(0.95))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }

    private var footer: some SwiftUI.View {
        HStack(spacing: 8) {
            if outcome == .running {
                Button(action: onCancel) {
                    HStack(spacing: 6) {
                        Image(systemName: "stop.circle.fill")
                            .font(.system(size: 13, weight: .medium))
                        Text("dc_cancel".localized)
                            .font(.app(size: AppType.caption, weight: .medium))
                    }
                    .foregroundStyle(Color.red.opacity(0.9))
                    .padding(.vertical, 4)
                }
                .buttonStyle(IOSPlainButtonStyle())
            } else if outcome == .completed, decryptedURL != nil {
                Button(action: onShare) {
                    HStack(spacing: 6) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 13, weight: .medium))
                        Text("dc_share_decrypted".localized)
                            .font(.app(size: AppType.caption, weight: .semibold))
                    }
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(accentColor))
                }
                .buttonStyle(IOSPlainButtonStyle())
            }
            Spacer(minLength: 4)
            Text(footerText)
                .font(.system(size: AppType.micro, design: .monospaced))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.tail)
        }
    }

    private var progress: Double {
        if log.total > 0 { return log.fraction }
        return outcome == .completed ? 1 : 0
    }

    private var percentText: String {
        if log.total > 0 { return log.percentText }
        return outcome == .completed ? "100%" : "—"
    }

    private var progressCaption: String {
        if log.total == 0 && outcome == .running {
            return "dc_scanning".localized
        }
        if outcome == .completed {
            return "dc_phase_done".localized
        }
        if outcome == .failed {
            return "dc_status_failed".localized
        }
        if outcome == .cancelled {
            return "dc_status_cancelled".localized
        }
        return phaseTitle
    }

    private var elapsedText: String {
        let value = max(0, log.elapsed)
        let minutes = Int(value) / 60
        let seconds = value - Double(minutes * 60)
        return String(format: "%02d:%04.1f", minutes, seconds)
    }

    private var phaseTitle: String {
        switch log.phase.uppercased() {
        case "INIT", "EXTRACT": return "dc_phase_extract".localized
        case "SINF": return "dc_phase_sinf".localized
        case "DECRYPT": return "dc_phase_decrypt".localized
        case "PACK": return "dc_phase_pack".localized
        case "DONE": return "dc_phase_done".localized
        default: return log.phase.isEmpty ? "dc_phase_prepare".localized : log.phase
        }
    }

    private var statusText: String {
        switch outcome {
        case .idle: return "dc_phase_prepare".localized
        case .running: return "dc_status_running".localized
        case .completed: return "dc_status_completed".localized
        case .failed: return "dc_status_failed".localized
        case .cancelled: return "dc_status_cancelled".localized
        }
    }

    private var statusColor: Color {
        switch outcome {
        case .idle: return .secondary
        case .running: return accentColor
        case .completed: return .green
        case .failed: return .red
        case .cancelled: return .orange
        }
    }

    private var footerText: String {
        if let message, !message.isEmpty { return message }
        if outcome == .running {
            return log.total > 0 ? phaseTitle : "dc_scanning".localized
        }
        return statusText
    }

    private var phases: [String] {
        [
            "dc_phase_prepare".localized,
            "dc_phase_sinf".localized,
            "dc_phase_decrypt".localized,
            "dc_phase_pack".localized,
            "dc_phase_done".localized,
        ]
    }

    private var phaseIndex: Int {
        if outcome == .completed { return phases.count - 1 }
        switch log.phase.uppercased() {
        case "INIT", "EXTRACT": return 0
        case "SINF": return 1
        case "DECRYPT": return 2
        case "PACK": return 3
        case "DONE": return 4
        default: return -1
        }
    }

    private enum StepState {
        case done
        case current
        case failed
        case pending
    }

    private func stepState(index: Int) -> StepState {
        if outcome == .completed { return .done }
        if index < phaseIndex { return .done }
        if index == phaseIndex {
            if outcome == .failed { return .failed }
            if outcome == .cancelled { return .pending }
            return .current
        }
        return .pending
    }

    private func stepColor(index: Int) -> Color {
        switch stepState(index: index) {
        case .done: return .green
        case .current: return accentColor
        case .failed: return .red
        case .pending: return .secondary
        }
    }

    private func logSymbol(for level: DecryptLogLevel) -> String {
        switch level {
        case .phase: return "▸"
        case .info: return "·"
        case .detail: return "·"
        case .success: return "✓"
        case .warning: return "!"
        case .failure: return "✕"
        }
    }

    private func logColor(for level: DecryptLogLevel) -> Color {
        switch level {
        case .phase:
            return accentColor
        case .info:
            return consolePrimary.opacity(0.82)
        case .detail:
            return consolePrimary.opacity(0.52)
        case .success:
            return colorScheme == .dark
                ? Color(red: 0.35, green: 0.85, blue: 0.55)
                : Color(red: 0.08, green: 0.52, blue: 0.28)
        case .warning:
            return colorScheme == .dark
                ? Color(red: 1.0, green: 0.72, blue: 0.28)
                : Color(red: 0.72, green: 0.42, blue: 0.0)
        case .failure:
            return colorScheme == .dark
                ? Color(red: 1.0, green: 0.38, blue: 0.38)
                : Color(red: 0.78, green: 0.13, blue: 0.13)
        }
    }

    private var cardBackground: some SwiftUI.View {
        (colorScheme == .dark
            ? Color(red: 0.075, green: 0.082, blue: 0.098)
            : Color(red: 0.976, green: 0.980, blue: 0.988))
    }
}

import AppKit
import SolixBarCore

private enum WakeRefreshError: LocalizedError {
    case deviceStillOffline

    var errorDescription: String? {
        "SOLIX ist nach dem Aufwachen noch nicht erreichbar. / SOLIX is not reachable yet after wake."
    }
}

private struct BarDisplayStyle {
    var metrics: [BarMetric]
    var showLabels: Bool
    var showSymbols: Bool
    var showFlow: Bool
}

private func menuBarUsesDarkBackground(_ appearance: NSAppearance) -> Bool {
    var label: NSColor?
    appearance.performAsCurrentDrawingAppearance {
        label = NSColor.labelColor.usingColorSpace(.deviceRGB)
    }
    if let label {
        let luminance = 0.2126 * label.redComponent
            + 0.7152 * label.greenComponent
            + 0.0722 * label.blueComponent
        return luminance > 0.55
    }

    let match = appearance.bestMatch(from: [.vibrantDark, .darkAqua, .vibrantLight, .aqua])
    return match == .vibrantDark || match == .darkAqua
}

@MainActor
final class StatusController: NSObject {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let settings = AppSettings.shared
    private let historyStore = SolixHistoryStore.shared
    private let warningMonitor = WarningMonitor()
    private var timer: Timer?
    private var lastSnapshot: SolixSnapshot?
    private var lastSnapshotMode: DataSourceMode?
    private var lastError: String?
    private var settingsWindow: SettingsWindowController?
    private var largeGraphWindow: LargeGraphWindowController?
    private var detachedDashboardWindow: DetachedDashboardWindowController?
    private var detachedMenuBarWindow: DetachedMenuBarWindowController?
    private var isMenuBarDetached = false
    private var isTerminating = false
    private var isRefreshing = false
    private var refreshRequestedWhileBusy = false
    private var refreshTask: Task<Void, Never>?
    private var refreshStartedAt: Date?
    private var nextRefreshDueAt: Date?
    private var refreshWatchdog: DispatchSourceTimer?
    private var refreshAnimationTimer: Timer?
    private var wakeRefreshTimer: Timer?
    private var lastWakeSignalAt: Date?
    private var wakeRefreshAttemptsRemaining = 0
    private var refreshAnimationFrame = 0
    private var consecutiveRefreshFailures = 0
    private let refreshFrames = ["↻", "↺"]

    func start() {
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(workspaceBecameUsable(_:)),
            name: NSWorkspace.didWakeNotification,
            object: nil
        )
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(workspaceBecameUsable(_:)),
            name: NSWorkspace.screensDidWakeNotification,
            object: nil
        )
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(workspaceBecameUsable(_:)),
            name: NSWorkspace.sessionDidBecomeActiveNotification,
            object: nil
        )
        startRefreshWatchdog()
        AutostartManager.repairIfNeeded()
        settings.migrateMenuBarGridMetricIfNeeded()
        settings.migrateDetachedBarSettingsIfNeeded()
        applyAppearance()
        updateMenuBarIcon()
        setStatusTitle("SOLIX")
        rebuildMenu()
        warningMonitor.activateIfNeeded(rules: settings.warningRules)
        refresh()
        if settings.isDetachedMenuBarActive {
            AppLogger.info("Restoring detached slim bar from previous session.")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
                self?.openDetachedMenuBar()
            }
        }
    }

    func prepareForTermination() {
        isTerminating = true
        NSWorkspace.shared.notificationCenter.removeObserver(self)
        timer?.invalidate()
        wakeRefreshTimer?.invalidate()
        refreshAnimationTimer?.invalidate()
        refreshTask?.cancel()
        refreshWatchdog?.cancel()
        refreshWatchdog = nil
        settings.isDetachedMenuBarActive = isMenuBarDetached
        AppLogger.info("Persisted detached slim bar state: \(isMenuBarDetached ? "active" : "inactive").")
    }

    private func provider() -> SolixDataProvider {
        switch settings.dataSourceMode {
        case .solix:
            BundledSolixDataProvider(
                country: settings.solixCountry,
                todayBaseKWh: settings.solixTodayBaseKWh,
                totalBaseKWh: settings.solixTotalBaseKWh
            )
        case .demo:
            DemoSolixDataProvider()
        case .command:
            CommandSolixDataProvider(command: settings.command)
        case .url:
            URLSolixDataProvider(urlString: settings.urlString)
        }
    }

    private func refresh(force: Bool = false) {
        guard !isTerminating else { return }
        guard !isRefreshing else {
            refreshRequestedWhileBusy = true
            if force {
                AppLogger.info("Active refresh cancelled so the requested refresh can start with a fresh connection.")
                refreshTask?.cancel()
            } else {
                AppLogger.info("Refresh queued because a previous refresh is still running.")
            }
            return
        }
        timer?.invalidate()
        timer = nil
        nextRefreshDueAt = nil
        isRefreshing = true
        refreshStartedAt = Date()
        startRefreshAnimation()
        AppLogger.info("Refreshing data source: \(settings.dataSourceMode.rawValue).")
        updateTitle()
        refreshTask = Task {
            defer {
                isRefreshing = false
                refreshStartedAt = nil
                refreshTask = nil
                stopRefreshAnimation()
                if refreshRequestedWhileBusy {
                    refreshRequestedWhileBusy = false
                    scheduleWakeRefresh(after: 2, reason: "queued while another refresh was running")
                } else if wakeRefreshTimer == nil {
                    scheduleRefreshTimer()
                }
            }
            do {
                var snapshot = try await provider().fetchSnapshot()
                if wakeRefreshAttemptsRemaining > 0,
                   snapshot.status?.localizedCaseInsensitiveContains("offline") == true {
                    throw WakeRefreshError.deviceStillOffline
                }
                snapshot.updatedAt = Date()
                if snapshot.todayKWhIsAuthoritative != true {
                    let startOfDay = Calendar.current.startOfDay(for: snapshot.updatedAt)
                    let measuredToday = historyStore.estimatedSolarKWh(since: startOfDay)
                    snapshot.todayKWh = max(snapshot.todayKWh ?? 0, measuredToday)
                }
                let totalSource = snapshot.totalKWhIsAuthoritative == true ? "provider" : "local"
                snapshot.totalKWh = historyStore.cumulativeSolarKWh(
                    recording: snapshot,
                    sourceKey: settings.dataSourceMode.rawValue,
                    configuredManualBaseKWh: settings.dataSourceMode == .solix
                        ? settings.solixTotalBaseKWh
                        : nil
                )
                lastSnapshot = snapshot
                lastSnapshotMode = settings.dataSourceMode
                lastError = nil
                consecutiveRefreshFailures = 0
                wakeRefreshAttemptsRemaining = 0
                historyStore.record(snapshot)
                warningMonitor.process(snapshot: snapshot, rules: settings.warningRules)
                AppLogger.info(
                    "Refresh succeeded: battery=\(snapshot.batteryPercent.map(String.init) ?? "-")%, "
                        + "solar=\(snapshot.solarWatts.map(String.init) ?? "-")W, "
                        + "grid=\(snapshot.gridWatts.map(String.init) ?? "-")W, "
                        + "today=\(snapshot.todayKWh.map { String(format: "%.3f", $0) } ?? "-")kWh, "
                        + "total=\(snapshot.totalKWh.map { String(format: "%.3f", $0) } ?? "-")kWh "
                        + "(source=\(totalSource))."
                )
            } catch is CancellationError {
                AppLogger.info("Refresh cancelled; a fresh retrieval is already scheduled.")
            } catch {
                let keepsLastSnapshot = currentSnapshot() != nil
                    && (wakeRefreshAttemptsRemaining > 0 || consecutiveRefreshFailures < 2)
                if !keepsLastSnapshot {
                    lastSnapshot = nil
                    lastSnapshotMode = nil
                }
                lastError = (error as? SolixProviderError)?.localizedDisplayDescription ?? error.localizedDescription
                consecutiveRefreshFailures += 1
                AppLogger.error("Refresh failed: \(error.localizedDescription)")
                if wakeRefreshAttemptsRemaining > 0 {
                    let delay: TimeInterval = wakeRefreshAttemptsRemaining == 2 ? 8 : 20
                    wakeRefreshAttemptsRemaining -= 1
                    scheduleWakeRefresh(after: delay, reason: "network not ready after wake")
                }
            }
            updateTitle()
            rebuildMenu()
            if detachedDashboardWindow?.window?.isVisible == true {
                detachedDashboardWindow?.rebuild()
            }
            detachedMenuBarWindow?.rebuild()
            if largeGraphWindow?.window?.isVisible == true {
                largeGraphWindow?.rebuild()
            }
        }
    }

    @objc private func workspaceBecameUsable(_ notification: Notification) {
        let now = Date()
        if let lastWakeSignalAt, now.timeIntervalSince(lastWakeSignalAt) < 1 {
            return
        }
        lastWakeSignalAt = now
        AppLogger.info("Mac or screen became active; scheduling a fresh network-aware refresh.")
        consecutiveRefreshFailures = 0
        wakeRefreshAttemptsRemaining = 2
        if isRefreshing {
            refreshRequestedWhileBusy = false
            refreshTask?.cancel()
        }
        scheduleWakeRefresh(after: 3, reason: "macOS wake notification")
    }

    private func scheduleWakeRefresh(after delay: TimeInterval, reason: String) {
        timer?.invalidate()
        timer = nil
        nextRefreshDueAt = nil
        wakeRefreshTimer?.invalidate()
        let wakeTimer = Timer(timeInterval: delay, repeats: false) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.wakeRefreshTimer = nil
                self.refresh()
            }
        }
        RunLoop.main.add(wakeTimer, forMode: .common)
        wakeRefreshTimer = wakeTimer
        AppLogger.info("Wake refresh scheduled in \(Int(delay)) seconds (\(reason)).")
    }

    private func startRefreshWatchdog() {
        refreshWatchdog?.cancel()
        let watchdog = DispatchSource.makeTimerSource(queue: .main)
        watchdog.schedule(deadline: .now() + 15, repeating: 15, leeway: .seconds(2))
        watchdog.setEventHandler { [weak self] in
            Task { @MainActor in
                self?.recoverOverdueRefreshIfNeeded()
            }
        }
        refreshWatchdog = watchdog
        watchdog.resume()
    }

    private func recoverOverdueRefreshIfNeeded() {
        guard !isTerminating else { return }
        let now = Date()
        if isRefreshing,
           RefreshReliabilityPolicy.refreshIsStuck(now: now, startedAt: refreshStartedAt) {
            AppLogger.error("Refresh watchdog found a fetch running for more than 60 seconds; restarting it.")
            refresh(force: true)
            return
        }
        guard !isRefreshing,
              wakeRefreshTimer == nil,
              RefreshReliabilityPolicy.timerIsOverdue(now: now, scheduledFor: nextRefreshDueAt) else {
            return
        }
        AppLogger.info("Refresh watchdog recovered an overdue automatic refresh.")
        timer?.invalidate()
        timer = nil
        nextRefreshDueAt = nil
        refresh()
    }

    private func startRefreshAnimation() {
        refreshAnimationFrame = 0
        refreshAnimationTimer?.invalidate()
        let timer = Timer(timeInterval: 0.16, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.refreshAnimationFrame = (self.refreshAnimationFrame + 1) % self.refreshFrames.count
                self.updateTitle()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        refreshAnimationTimer = timer
    }

    private func stopRefreshAnimation() {
        refreshAnimationTimer?.invalidate()
        refreshAnimationTimer = nil
        refreshAnimationFrame = 0
        updateTitle()
    }

    private func scheduleRefreshTimer() {
        guard !isTerminating else { return }
        timer?.invalidate()
        let baseInterval = max(60, settings.refreshInterval)
        let multiplier = pow(2.0, Double(min(4, consecutiveRefreshFailures)))
        let interval = min(30 * 60, baseInterval * multiplier)
        let newTimer = Timer(timeInterval: interval, repeats: false) { [weak self] _ in
            Task { @MainActor in
                self?.timer = nil
                self?.refresh()
            }
        }
        newTimer.tolerance = min(5, interval * 0.1)
        RunLoop.main.add(newTimer, forMode: .common)
        timer = newTimer
        nextRefreshDueAt = Date().addingTimeInterval(interval)
        AppLogger.info("Next refresh scheduled in \(Int(interval)) seconds (failures=\(consecutiveRefreshFailures)).")
    }

    private func updateTitle() {
        if isRefreshing {
            setStatusAttributedTitle(refreshStatusAttributedTitle(scale: settings.menuBarScale))
            return
        }

        guard let snapshot = currentSnapshot() else {
            let title = lastError == nil ? "SOLIX" : "SOLIX !"
            setStatusTitle(title)
            return
        }

        let battery = snapshot.batteryPercent.map { "\($0)%" } ?? "--%"
        let style = menuBarStyle
        if style.showSymbols || style.showFlow || style.metrics.contains(.flow) {
            setStatusAttributedTitle(barAttributedText(for: snapshot, scale: settings.menuBarScale, style: style))
        } else {
            let parts = visibleBarMetrics(for: snapshot, style: style).map { metric in
                barText(for: metric, snapshot: snapshot, style: style)
            }
            let title = parts.isEmpty ? battery : parts.joined(separator: separator())
            setStatusTitle(title)
        }
    }

    private func rebuildMenu() {
        let menu = NSMenu()

        if let snapshot = currentSnapshot() {
            menu.addItem(dashboardItem(snapshot))
        } else {
            menu.addItem(header("Anker SOLIX"))
            menu.addItem(value(LocalizedText.text("Status", "Status"), lastError ?? LocalizedText.text("Warte auf Daten ...", "Waiting for data ..."), symbol: "hourglass", color: .systemGray))
        }

        if let lastError {
            menu.addItem(NSMenuItem.separator())
            menu.addItem(value(LocalizedText.text("Fehler", "Error"), lastError, symbol: "exclamationmark.triangle.fill", color: ContrastPalette.enhancingDark(.systemRed, with: ContrastPalette.batteryLow)))
        }

        menu.addItem(NSMenuItem.separator())
        menu.addItem(action(LocalizedText.text("Aktualisieren", "Refresh"), #selector(refreshMenuAction), "arrow.clockwise"))
        menu.addItem(action(
            isMenuBarDetached
                ? LocalizedText.text("Menüleiste andocken", "Dock menu bar")
                : LocalizedText.text("Menüleiste abdocken", "Detach menu bar"),
            #selector(toggleDetachedMenuBar),
            "menubar.rectangle"
        ))
        menu.addItem(action(LocalizedText.text("Dashboard abdocken", "Detach dashboard"), #selector(openDetachedDashboard), "macwindow.on.rectangle"))
        menu.addItem(action(LocalizedText.text("Einstellungen ...", "Settings ..."), #selector(openSettings), "gearshape"))
        menu.addItem(action(LocalizedText.text("Logdatei anzeigen", "Show log file"), #selector(showLogFile), "doc.text.magnifyingglass"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(versionItem())
        menu.addItem(action(LocalizedText.text("Beenden", "Quit"), #selector(quit), "power"))
        item.menu = menu
    }

    private func dashboardItem(_ snapshot: SolixSnapshot) -> NSMenuItem {
        let item = NSMenuItem()
        item.view = SolixMenuDashboardView(
            snapshot: snapshot,
            graphProvider: { [weak self] in self?.graphSamples() ?? [] },
            onRangeChange: { [weak self] in
                self?.largeGraphWindow?.rebuild()
            },
            onOpenLarge: { [weak self] in
                self?.openLargeGraph()
            }
        )
        return item
    }

    private func historyGraphItem() -> NSMenuItem {
        let item = NSMenuItem()
        item.view = HistoryGraphMenuView(
            graphProvider: { [weak self] in self?.graphSamples() ?? [] },
            onRangeChange: { [weak self] in
                self?.largeGraphWindow?.rebuild()
            },
            onOpenLarge: { [weak self] in
                self?.openLargeGraph()
            }
        )
        return item
    }

    private func graphSamples() -> [SolixHistorySample] {
        let samples = historyStore.samples(duration: settings.historyDuration)
        guard samples.count < 3, settings.dataSourceMode == .demo else { return samples }
        return demoGraphSamples(duration: settings.historyDuration)
    }

    private func demoGraphSamples(duration: TimeInterval) -> [SolixHistorySample] {
        let now = Date()
        let count = 32
        return (0..<count).map { index in
            let progress = Double(index) / Double(count - 1)
            let wave = sin(progress * .pi * 2.4)
            let sunlight = max(0, sin(progress * .pi))
            return SolixHistorySample(
                date: now.addingTimeInterval(-duration * (1 - progress)),
                batteryPercent: 58 + Int(progress * 22) + Int(wave * 6),
                solarWatts: Int(720 * sunlight),
                gridWatts: Int(max(0, 220 - (720 * sunlight * 0.45)))
            )
        }
    }

    private func header(_ title: String) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        item.isEnabled = false
        item.attributedTitle = NSAttributedString(
            string: title,
            attributes: [
                .font: NSFont.boldSystemFont(ofSize: 13),
                .foregroundColor: ContrastPalette.primaryText
            ]
        )
        return item
    }

    private func value(_ label: String, _ text: String?, symbol: String, color: NSColor) -> NSMenuItem {
        let title = "\(label): \(text ?? "-")"
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        item.isEnabled = false
        item.attributedTitle = NSAttributedString(
            string: title,
            attributes: [
                .font: NSFont.systemFont(ofSize: 13, weight: .medium),
                .foregroundColor: ContrastPalette.primaryText
            ]
        )
        item.image = coloredSymbol(symbol, color: color, accessibilityDescription: label)
        return item
    }

    private func metricValue(_ metric: BarMetric, _ text: String?, snapshot: SolixSnapshot, label: String? = nil) -> NSMenuItem {
        value(label ?? metricTitle(metric), text, symbol: symbol(for: metric, snapshot: snapshot), color: color(for: metric, snapshot: snapshot))
    }

    private func action(_ title: String, _ selector: Selector, _ symbol: String) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: selector, keyEquivalent: "")
        item.target = self
        item.image = NSImage(systemSymbolName: symbol, accessibilityDescription: title)
        return item
    }

    private func versionItem() -> NSMenuItem {
        let item = NSMenuItem(title: AppVersion.display, action: nil, keyEquivalent: "")
        item.isEnabled = false
        item.image = NSImage(systemSymbolName: "info.circle", accessibilityDescription: "Version")
        item.attributedTitle = NSAttributedString(
            string: AppVersion.display,
            attributes: [
                .font: NSFont.systemFont(ofSize: 12, weight: .medium),
                .foregroundColor: ContrastPalette.secondaryText
            ]
        )
        return item
    }

    private func coloredSymbol(_ symbol: String, color: NSColor, accessibilityDescription: String) -> NSImage? {
        guard let image = NSImage(systemSymbolName: symbol, accessibilityDescription: accessibilityDescription) else {
            return nil
        }
        let configuration = NSImage.SymbolConfiguration(pointSize: 14, weight: .semibold)
        let configured = image.withSymbolConfiguration(configuration) ?? image
        let copy = configured.copy() as? NSImage ?? configured
        copy.isTemplate = false
        copy.lockFocus()
        color.set()
        NSRect(origin: .zero, size: copy.size).fill(using: .sourceAtop)
        copy.unlockFocus()
        return copy
    }

    private func updateMenuBarIcon() {
        guard shouldShowMenuBarIcon else {
            item.button?.image = nil
            item.button?.imagePosition = .noImage
            return
        }

        item.button?.image = menuBarIcon()
        item.button?.imagePosition = .imageLeading
    }

    private var shouldShowMenuBarIcon: Bool {
        MenuBarIconPolicy.shouldShowAppIcon(
            settingIsEnabled: settings.showMenuBarIcon,
            detachedBarIsOpen: isMenuBarDetached
        )
    }

    private var menuBarStyle: BarDisplayStyle {
        BarDisplayStyle(
            metrics: settings.barMetrics,
            showLabels: settings.showMetricLabels,
            showSymbols: settings.showMenuBarMetricSymbols,
            showFlow: settings.showEnergyFlowArrows
        )
    }

    private var detachedBarStyle: BarDisplayStyle {
        BarDisplayStyle(
            metrics: settings.detachedBarMetrics,
            showLabels: settings.showDetachedMetricLabels,
            showSymbols: settings.showDetachedMetricSymbols,
            showFlow: settings.showDetachedEnergyFlowArrows
        )
    }

    private func menuBarIcon() -> NSImage? {
        let appIcon = Bundle.main.url(forResource: "SolixBar", withExtension: "png")
            .flatMap { NSImage(contentsOf: $0) }

        guard let image = appIcon ?? coloredSymbol("bolt.fill", color: .systemYellow, accessibilityDescription: "SOLIX") else {
            return nil
        }

        let size = round(18 * settings.menuBarScale)
        return roundedIconImage(image, size: size)
    }

    private func setStatusTitle(_ title: String) {
        let prefix = shouldShowMenuBarIcon ? " " : ""
        let fontSize = round(13 * settings.menuBarScale)
        item.button?.attributedTitle = NSAttributedString(
            string: prefix + title,
            attributes: [
                .font: NSFont.monospacedDigitSystemFont(ofSize: fontSize, weight: .medium),
                .foregroundColor: ContrastPalette.primaryText
            ]
        )
    }

    private func setStatusAttributedTitle(_ value: NSAttributedString) {
        let title = NSMutableAttributedString()
        if shouldShowMenuBarIcon {
            title.append(NSAttributedString(string: " "))
        }
        title.append(value)
        item.button?.attributedTitle = title
    }

    private func refreshIndicator() -> String {
        refreshFrames[refreshAnimationFrame % refreshFrames.count]
    }

    private func refreshIndicatorAttributedText(scale: Double) -> NSAttributedString {
        NSAttributedString(
            string: refreshIndicator(),
            attributes: [
                .font: NSFont.monospacedDigitSystemFont(ofSize: round(14 * scale), weight: .bold),
                .foregroundColor: refreshColor,
                .shadow: menuBarTextShadow
            ]
        )
    }

    private func refreshStatusAttributedTitle(scale: Double) -> NSAttributedString {
        NSAttributedString(
            string: "\(refreshIndicator()) \(LocalizedText.text("Aktualisiert ...", "Refreshing ..."))",
            attributes: [
                .font: NSFont.monospacedDigitSystemFont(ofSize: round(13 * scale), weight: .bold),
                .foregroundColor: refreshColor,
                .shadow: menuBarTextShadow
            ]
        )
    }

    private func separator(scale: Double? = nil) -> String {
        (scale ?? settings.menuBarScale) < 0.95 ? " " : "  "
    }

    private func symbol(for metric: BarMetric, snapshot: SolixSnapshot) -> String {
        switch metric {
        case .battery:
            batterySymbol(snapshot.batteryPercent)
        case .batteryFlow:
            batteryFlowSymbol(snapshot.batteryWatts)
        case .flow:
            metric.symbolName
        default:
            metric.symbolName
        }
    }

    private func color(for metric: BarMetric, snapshot: SolixSnapshot) -> NSColor {
        switch metric {
        case .battery:
            batteryColor(snapshot.batteryPercent)
        case .solar:
            solarColor
        case .home:
            homeConsumptionColor
        case .grid:
            gridColor(snapshot.gridWatts)
        case .batteryFlow:
            batteryFlowColor(snapshot.batteryWatts)
        case .flow:
            ContrastPalette.enhancingDark(.systemGreen, with: ContrastPalette.charging)
        case .today:
            ContrastPalette.enhancingDark(.systemGreen, with: ContrastPalette.charging)
        case .total:
            ContrastPalette.enhancingDark(.systemPurple, with: ContrastPalette.yield)
        case .status:
            ContrastPalette.enhancingDark(.systemGreen, with: ContrastPalette.charging)
        }
    }

    private func batterySymbol(_ percent: Int?) -> String {
        guard let percent else { return "battery.75percent" }
        if percent <= 20 { return "battery.25percent" }
        if percent <= 60 { return "battery.50percent" }
        return "battery.100percent"
    }

    private func batteryColor(_ percent: Int?) -> NSColor {
        guard let percent else { return ContrastPalette.enhancingDark(.systemGray, with: ContrastPalette.secondaryText) }
        if percent <= 20 { return batteryLowColor }
        if percent <= 60 { return batteryMediumColor }
        return batteryHighColor
    }

    private func gridColor(_ watts: Int?) -> NSColor {
        guard let watts else { return ContrastPalette.enhancingDark(.systemGray, with: ContrastPalette.secondaryText) }
        if watts > 0 { return gridImportColor }
        if watts < 0 { return gridExportColor }
        return ContrastPalette.enhancingDark(.systemGray, with: ContrastPalette.secondaryText)
    }

    private var solarColor: NSColor {
        solarFlowColor
    }

    private func batteryFlowSymbol(_ watts: Int?) -> String {
        guard let watts else { return "bolt.fill" }
        return watts >= 0 ? "arrow.down.circle.fill" : "arrow.up.circle.fill"
    }

    private func batteryFlowColor(_ watts: Int?) -> NSColor {
        guard let watts else { return .systemGray }
        if watts > 0 { return batteryChargingColor }
        if watts < 0 { return batteryDischargingColor }
        return .systemGray
    }

    private func formatSignedWatts(_ value: Int?) -> String? {
        guard let value else { return nil }
        return value > 0 ? "+\(value) W" : "\(value) W"
    }

    private func formatFlowWatts(_ value: Int?, showFlow: Bool) -> String? {
        guard let value else { return nil }
        return showFlow ? "\(abs(value)) W" : formatSignedWatts(value)
    }

    private func barText(for metric: BarMetric, snapshot: SolixSnapshot, style: BarDisplayStyle) -> String {
        switch metric {
        case .battery:
            formatBarMetric(metric, value: snapshot.batteryPercent.map { "\($0)%" } ?? "--%", showLabels: style.showLabels)
        case .solar:
            formatBarMetric(metric, value: snapshot.solarWatts.map { "\($0)W" } ?? "--W", showLabels: style.showLabels)
        case .home:
            formatBarMetric(metric, value: snapshot.homeWatts.map { "\($0)W" } ?? "--W", showLabels: style.showLabels)
        case .grid:
            formatBarMetric(metric, value: formatFlowWatts(snapshot.gridWatts, showFlow: style.showFlow) ?? "--W", showLabels: style.showLabels)
        case .batteryFlow:
            formatBarMetric(metric, value: formatFlowWatts(snapshot.batteryWatts, showFlow: style.showFlow) ?? "--W", showLabels: style.showLabels)
        case .flow:
            style.showLabels ? "\(metricShortTitle(metric))" : "Flow"
        case .today:
            formatBarMetric(metric, value: snapshot.todayKWh.map { String(format: "%.2fkWh", $0) } ?? "--kWh", showLabels: style.showLabels)
        case .total:
            formatBarMetric(metric, value: snapshot.totalKWh.map { String(format: "%.1fkWh", $0) } ?? "--kWh", showLabels: style.showLabels)
        case .status:
            formatBarMetric(metric, value: LocalizedText.status(snapshot.status), showLabels: style.showLabels)
        }
    }

    private func formatBarMetric(_ metric: BarMetric, value: String, showLabels: Bool) -> String {
        showLabels ? "\(metricShortTitle(metric)) \(value)" : value
    }

    private func metricTitle(_ metric: BarMetric) -> String {
        LocalizedText.metricTitle(metric)
    }

    private func metricShortTitle(_ metric: BarMetric) -> String {
        LocalizedText.metricTitle(metric, short: true)
    }

    private func barAttributedText(for snapshot: SolixSnapshot, scale: Double, style: BarDisplayStyle) -> NSAttributedString {
        let result = NSMutableAttributedString()
        let metrics = visibleBarMetrics(for: snapshot, style: style)
        for (index, metric) in metrics.enumerated() {
            if index > 0 {
                result.append(textAttachment(separator(scale: scale), scale: scale))
            }
            if metric == .flow {
                appendFlowField(to: result, snapshot: snapshot, scale: scale, style: style)
                continue
            }
            if style.showFlow,
               let flow = energyFlowText(for: metric, snapshot: snapshot) {
                result.append(textAttachment(flow.text, color: flow.color, weight: .bold, scale: scale))
                result.append(textAttachment(" ", scale: scale))
            }
            if style.showSymbols,
                let image = coloredSymbol(
                    symbol(for: metric, snapshot: snapshot),
                    color: (metric == .battery || style.showFlow)
                        ? color(for: metric, snapshot: snapshot)
                        : ContrastPalette.primaryText,
                    accessibilityDescription: metricTitle(metric)
                ) {
                result.append(imageAttachment(image, scale: scale))
                result.append(textAttachment(" ", scale: scale))
            }
            result.append(textAttachment(barText(for: metric, snapshot: snapshot, style: style), color: valueColor(for: metric, snapshot: snapshot, showFlow: style.showFlow), scale: scale))
        }
        return result
    }

    private func visibleBarMetrics(for snapshot: SolixSnapshot, style: BarDisplayStyle) -> [BarMetric] {
        let metrics = style.metrics.isEmpty ? [BarMetric.battery, .solar, .grid] : style.metrics
        return metrics.filter { metric in
            metric != .total || snapshot.totalKWh != nil
        }
    }

    private func appendFlowField(to result: NSMutableAttributedString, snapshot: SolixSnapshot, scale: Double, style: BarDisplayStyle) {
        if style.showLabels {
            result.append(textAttachment("\(metricShortTitle(.flow)) ", color: ContrastPalette.secondaryText, scale: scale))
        }

        guard style.showFlow else {
            result.append(textAttachment("aus", color: ContrastPalette.secondaryText, scale: scale))
            return
        }

        let flows: [BarMetric] = [.solar, .batteryFlow, .grid]
        var didAppend = false
        for metric in flows {
            guard let flow = energyFlowText(for: metric, snapshot: snapshot) else {
                continue
            }
            if didAppend {
                result.append(textAttachment(" ", scale: scale))
            }
            result.append(textAttachment(flow.text, color: flow.color, weight: .bold, scale: scale))
            didAppend = true
        }

        if !didAppend {
            result.append(textAttachment("-", color: ContrastPalette.secondaryText, scale: scale))
        }
    }

    private func energyFlowText(for metric: BarMetric, snapshot: SolixSnapshot) -> (text: String, color: NSColor)? {
        switch metric {
        case .solar:
            guard let watts = snapshot.solarWatts else { return nil }
            return watts > 0
                ? (LocalizedText.text("↓ Erzeugt", "↓ Producing"), solarFlowColor)
                : ("•", .systemGray)
        case .grid:
            guard let watts = snapshot.gridWatts else { return nil }
            if watts > 0 {
                return (LocalizedText.text("← Bezug", "← Import"), gridImportColor)
            }
            if watts < 0 {
                return (LocalizedText.text("→ Einspeisen", "→ Export"), gridExportColor)
            }
            return ("•", .systemGray)
        case .batteryFlow:
            guard let watts = snapshot.batteryWatts else { return nil }
            if watts > 0 {
                return (LocalizedText.text("↓ Laden", "↓ Charging"), batteryChargingColor)
            }
            if watts < 0 {
                return (LocalizedText.text("↑ Entladen", "↑ Discharging"), batteryDischargingColor)
            }
            return ("•", .systemGray)
        default:
            return nil
        }
    }

    private func energyFlowArrow(for metric: BarMetric, snapshot: SolixSnapshot) -> (symbol: String, color: NSColor, description: String)? {
        switch metric {
        case .solar:
            guard let watts = snapshot.solarWatts else { return nil }
            return watts > 0
                ? ("arrow.down.circle.fill", productionColor(watts), LocalizedText.text("Solar erzeugt Energie", "Solar is producing energy"))
                : ("minus.circle.fill", .systemGray, LocalizedText.text("Keine Solarleistung", "No solar output"))
        case .grid:
            guard let watts = snapshot.gridWatts else { return nil }
            if watts > 0 {
                return ("arrow.up.circle.fill", consumptionColor(watts), LocalizedText.text("Strom wird aus dem Netz bezogen", "Power is imported from the grid"))
            }
            if watts < 0 {
                return ("arrow.down.circle.fill", storageColor(abs(watts)), LocalizedText.text("Strom wird ins Netz eingespeist", "Power is exported to the grid"))
            }
            return ("minus.circle.fill", .systemGray, LocalizedText.text("Kein Netzfluss", "No grid flow"))
        case .batteryFlow:
            guard let watts = snapshot.batteryWatts else { return nil }
            if watts > 0 {
                return ("arrow.down.circle.fill", storageColor(watts), LocalizedText.text("Akku wird geladen", "Battery is charging"))
            }
            if watts < 0 {
                return ("arrow.up.circle.fill", consumptionColor(abs(watts)), LocalizedText.text("Akku gibt Strom ab", "Battery is discharging"))
            }
            return ("minus.circle.fill", .systemGray, LocalizedText.text("Kein Akku-Fluss", "No battery flow"))
        default:
            return nil
        }
    }

    private func imageAttachment(_ image: NSImage, scale: Double) -> NSAttributedString {
        let attachment = NSTextAttachment()
        let size = round(13 * scale)
        image.size = NSSize(width: size, height: size)
        attachment.image = image
        attachment.bounds = NSRect(x: 0, y: -2, width: size, height: size)
        return NSAttributedString(attachment: attachment)
    }

    private func textAttachment(_ string: String, color: NSColor = ContrastPalette.primaryText, weight: NSFont.Weight = .medium, scale: Double) -> NSAttributedString {
        NSAttributedString(
            string: string,
            attributes: [
                .font: NSFont.monospacedDigitSystemFont(
                    ofSize: round((string.contains("↓") || string.contains("↑") || string.contains("←") || string.contains("→")) ? 13.5 * scale : 13 * scale),
                    weight: weight
                ),
                .foregroundColor: color,
                .shadow: menuBarTextShadow
            ]
        )
    }

    private func valueColor(for metric: BarMetric, snapshot: SolixSnapshot, showFlow: Bool) -> NSColor {
        if metric == .battery {
            return snapshot.batteryPercent.map(batteryColor) ?? ContrastPalette.secondaryText
        }
        guard showFlow else { return ContrastPalette.primaryText }
        switch metric {
        case .solar:
            return snapshot.solarWatts == nil ? ContrastPalette.secondaryText : solarFlowColor
        case .home:
            return snapshot.homeWatts == nil ? ContrastPalette.secondaryText : homeConsumptionColor
        case .grid:
            guard let watts = snapshot.gridWatts else { return ContrastPalette.secondaryText }
            if watts > 0 { return gridImportColor }
            if watts < 0 { return gridExportColor }
            return ContrastPalette.secondaryText
        case .batteryFlow:
            guard let watts = snapshot.batteryWatts else { return ContrastPalette.secondaryText }
            if watts > 0 { return batteryChargingColor }
            if watts < 0 { return batteryDischargingColor }
            return ContrastPalette.secondaryText
        default:
            return ContrastPalette.primaryText
        }
    }

    private func productionColor(_ watts: Int) -> NSColor {
        if watts <= 0 { return ContrastPalette.secondaryText }
        return readableSolarColor(watts)
    }

    private func readableSolarColor(_ watts: Int) -> NSColor {
        let fraction = min(1, max(0, Double(watts) / 2000.0))
        return interpolateColor(
            from: NSColor(calibratedRed: 0.82, green: 0.45, blue: 0.00, alpha: 1),
            to: NSColor(calibratedRed: 0.00, green: 0.54, blue: 0.25, alpha: 1),
            fraction: fraction
        )
    }

    private var solarFlowColor: NSColor {
        adaptiveFlowColor(
            light: (0.48, 0.22, 0.00),
            dark: (1.00, 0.82, 0.30)
        )
    }

    private var homeConsumptionColor: NSColor {
        adaptiveFlowColor(
            light: (0.00, 0.20, 0.80),
            dark: (0.40, 0.88, 1.00)
        )
    }

    private var batteryChargingColor: NSColor {
        adaptiveFlowColor(
            light: (0.00, 0.36, 0.12),
            dark: (0.42, 1.00, 0.58)
        )
    }

    private var batteryDischargingColor: NSColor {
        adaptiveFlowColor(
            light: (0.55, 0.12, 0.00),
            dark: (1.00, 0.55, 0.32)
        )
    }

    private var gridImportColor: NSColor {
        adaptiveFlowColor(
            light: (0.00, 0.20, 0.80),
            dark: (0.40, 0.88, 1.00)
        )
    }

    private var gridExportColor: NSColor {
        adaptiveFlowColor(
            light: (0.34, 0.10, 0.58),
            dark: (0.82, 0.65, 1.00)
        )
    }

    private var refreshColor: NSColor {
        adaptiveFlowColor(
            light: (0.00, 0.20, 0.80),
            dark: (0.40, 0.88, 1.00)
        )
    }

    private var batteryLowColor: NSColor {
        adaptiveFlowColor(
            light: (0.69, 0.00, 0.13),
            dark: (1.00, 0.42, 0.46)
        )
    }

    private var batteryMediumColor: NSColor {
        adaptiveFlowColor(
            light: (0.54, 0.35, 0.00),
            dark: (1.00, 0.85, 0.30)
        )
    }

    private var batteryHighColor: NSColor {
        adaptiveFlowColor(
            light: (0.00, 0.36, 0.12),
            dark: (0.42, 1.00, 0.58)
        )
    }

    private var menuBarTextShadow: NSShadow {
        let shadow = NSShadow()
        shadow.shadowColor = NSColor(name: nil) { appearance in
            menuBarUsesDarkBackground(appearance)
                ? NSColor.black.withAlphaComponent(0.85)
                : NSColor.white.withAlphaComponent(0.90)
        }
        shadow.shadowBlurRadius = 1.5
        shadow.shadowOffset = NSSize(width: 0, height: -0.5)
        return shadow
    }

    private func adaptiveFlowColor(light: (CGFloat, CGFloat, CGFloat), dark: (CGFloat, CGFloat, CGFloat)) -> NSColor {
        NSColor(name: nil) { appearance in
            let components = menuBarUsesDarkBackground(appearance) ? dark : light
            return NSColor(
                calibratedRed: components.0,
                green: components.1,
                blue: components.2,
                alpha: 1
            )
        }
    }

    private func storageColor(_ watts: Int) -> NSColor {
        let fraction = min(1, max(0, Double(watts) / 2000.0))
        return interpolateColor(
            from: NSColor(calibratedRed: 1.00, green: 0.65, blue: 0.03, alpha: 1),
            to: NSColor(calibratedRed: 0.00, green: 0.68, blue: 0.32, alpha: 1),
            fraction: fraction
        )
    }

    private func consumptionColor(_ watts: Int) -> NSColor {
        let fraction = min(1, max(0, Double(watts) / 2000.0))
        return interpolateColor(
            from: NSColor(calibratedRed: 1.00, green: 0.65, blue: 0.03, alpha: 1),
            to: NSColor(calibratedRed: 0.92, green: 0.08, blue: 0.12, alpha: 1),
            fraction: fraction
        )
    }

    private func interpolateColor(from start: NSColor, to end: NSColor, fraction: Double) -> NSColor {
        guard let start = start.usingColorSpace(.deviceRGB),
              let end = end.usingColorSpace(.deviceRGB) else {
            return fraction > 0.5 ? end : start
        }
        let t = CGFloat(fraction)
        return NSColor(
            calibratedRed: start.redComponent + (end.redComponent - start.redComponent) * t,
            green: start.greenComponent + (end.greenComponent - start.greenComponent) * t,
            blue: start.blueComponent + (end.blueComponent - start.blueComponent) * t,
            alpha: 1
        )
    }

    @objc private func refreshMenuAction() {
        AppLogger.info("Manual refresh requested from menu.")
        refresh(force: true)
    }

    @objc private func toggleDetachedMenuBar() {
        AppLogger.info(isMenuBarDetached ? "Dock slim menu bar requested." : "Detach slim menu bar requested.")
        if isMenuBarDetached {
            dockDetachedMenuBar()
        } else {
            openDetachedMenuBar()
        }
    }

    @objc private func openSettings() {
        AppLogger.info("Settings window requested.")
        if settingsWindow == nil {
            settingsWindow = SettingsWindowController(
                onPreview: { [weak self] in
                    AppLogger.info("Settings preview applied.")
                    self?.applyCurrentSettings(refreshNow: false)
                },
                onSave: { [weak self] in
                    AppLogger.info("Settings saved.")
                    if let self {
                        self.warningMonitor.activateIfNeeded(rules: self.settings.warningRules)
                    }
                    self?.applyCurrentSettings(refreshNow: true)
                },
                onReset: { [weak self] in
                    AppLogger.info("Settings reset or cancelled.")
                    self?.applyCurrentSettings(refreshNow: true)
                }
            )
        }
        settingsWindow?.showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func openLargeGraph() {
        AppLogger.info("Large graph window requested.")
        if largeGraphWindow == nil {
            largeGraphWindow = LargeGraphWindowController(graphProvider: { [weak self] in self?.graphSamples() ?? [] })
        }
        largeGraphWindow?.rebuild()
        largeGraphWindow?.showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func openDetachedDashboard() {
        AppLogger.info("Detached dashboard requested.")
        if detachedDashboardWindow == nil {
            detachedDashboardWindow = DetachedDashboardWindowController(
                snapshotProvider: { [weak self] in self?.currentSnapshot() },
                graphProvider: { [weak self] in self?.graphSamples() ?? [] },
                onRangeChange: { [weak self] in
                    self?.detachedDashboardWindow?.rebuild()
                    self?.largeGraphWindow?.rebuild()
                },
                onOpenLarge: { [weak self] in
                    self?.openLargeGraph()
                }
            )
        }
        detachedDashboardWindow?.showBelowMenuBar(anchor: statusButtonFrameOnScreen())
    }

    @objc private func openDetachedMenuBar() {
        if detachedMenuBarWindow == nil {
            detachedMenuBarWindow = DetachedMenuBarWindowController(
                attributedBarProvider: { [weak self] in
                    guard let self, let snapshot = self.currentSnapshot() else { return nil }
                    return self.barAttributedText(
                        for: snapshot,
                        scale: self.settings.detachedMenuBarScale,
                        style: self.detachedBarStyle
                    )
                },
                onClose: { [weak self] in
                    self?.isMenuBarDetached = false
                    if self?.isTerminating != true {
                        self?.settings.isDetachedMenuBarActive = false
                        AppLogger.info("Detached slim bar closed by user.")
                    }
                    self?.detachedMenuBarWindow = nil
                    self?.updateMenuBarIcon()
                    self?.updateTitle()
                    self?.rebuildMenu()
                }
            )
        }
        isMenuBarDetached = true
        settings.isDetachedMenuBarActive = true
        AppLogger.info("Detached slim bar opened.")
        updateMenuBarIcon()
        updateTitle()
        rebuildMenu()
        detachedMenuBarWindow?.showBelowMenuBar(anchor: statusButtonFrameOnScreen())
    }

    private func dockDetachedMenuBar() {
        if let detachedMenuBarWindow {
            detachedMenuBarWindow.closeFromOwner()
            return
        }
        isMenuBarDetached = false
        settings.isDetachedMenuBarActive = false
        updateMenuBarIcon()
        updateTitle()
        rebuildMenu()
    }

    private func statusButtonFrameOnScreen() -> NSRect? {
        guard let button = item.button, let window = button.window else { return nil }
        return window.convertToScreen(button.convert(button.bounds, to: nil))
    }

    private func applyCurrentSettings(refreshNow: Bool) {
        applyAppearance()
        updateMenuBarIcon()
        clearStaleSnapshotIfNeeded()
        updateTitle()
        rebuildMenu()
        detachedMenuBarWindow?.rebuild()
        if refreshNow {
            refresh()
        } else {
            scheduleRefreshTimer()
        }
    }

    private func applyAppearance() {
        switch settings.appearanceMode {
        case .system:
            NSApp.appearance = nil
        case .light:
            NSApp.appearance = NSAppearance(named: .aqua)
        case .dark:
            NSApp.appearance = NSAppearance(named: .darkAqua)
        }
    }

    private func currentSnapshot() -> SolixSnapshot? {
        guard lastSnapshotMode == settings.dataSourceMode else { return nil }
        return lastSnapshot
    }

    private func clearStaleSnapshotIfNeeded() {
        guard lastSnapshotMode == settings.dataSourceMode else {
            lastSnapshot = nil
            lastSnapshotMode = nil
            lastError = configurationMessage()
            return
        }

        if !isCurrentDataSourceConfigured {
            lastSnapshot = nil
            lastSnapshotMode = nil
            lastError = configurationMessage()
        }
    }

    private var isCurrentDataSourceConfigured: Bool {
        switch settings.dataSourceMode {
        case .solix:
            EncryptedCredentialStore.load().isComplete
        case .demo:
            true
        case .command:
            !settings.command.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .url:
            !settings.urlString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    private func configurationMessage() -> String? {
        switch settings.dataSourceMode {
        case .solix:
            isCurrentDataSourceConfigured
                ? LocalizedText.text("Noch keine SOLIX-Daten geladen.", "No SOLIX data loaded yet.")
                : LocalizedText.text("SOLIX-Mail und Passwort fehlen.", "SOLIX email and password are missing.")
        case .demo:
            nil
        case .command:
            isCurrentDataSourceConfigured ? "Noch keine Daten vom JSON-Befehl geladen." : "Kein JSON-Befehl konfiguriert."
        case .url:
            isCurrentDataSourceConfigured ? "Noch keine Daten von der JSON-URL geladen." : "Keine JSON-URL konfiguriert."
        }
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }

    @objc private func showLogFile() {
        AppLogger.info("Log file requested from menu.")
        NSWorkspace.shared.activateFileViewerSelecting([AppLogger.logURL])
    }
}

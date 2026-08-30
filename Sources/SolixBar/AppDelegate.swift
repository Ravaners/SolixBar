import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusController: StatusController?
    private var launchSplash: LaunchSplashWindowController?

    func applicationWillFinishLaunching(_ notification: Notification) {
        switch AppSettings.shared.appearanceMode {
        case .system:
            NSApp.appearance = nil
        case .light:
            NSApp.appearance = NSAppearance(named: .aqua)
        case .dark:
            NSApp.appearance = NSAppearance(named: .darkAqua)
        }
        launchSplash = LaunchSplashWindowController()
        launchSplash?.showImmediately()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        UserDefaults.standard.set(0.1, forKey: "NSInitialToolTipDelay")
        AppLogger.info("SolixBar \(AppVersion.display) started. Log: \(AppLogger.logURL.path)")
        statusController = StatusController()
        statusController?.start()
        DispatchQueue.main.asyncAfter(deadline: .now() + 7.0) { [weak self] in
            self?.launchSplash?.finish()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                self?.launchSplash = nil
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        statusController?.prepareForTermination()
        AppLogger.info("SolixBar terminated.")
    }
}

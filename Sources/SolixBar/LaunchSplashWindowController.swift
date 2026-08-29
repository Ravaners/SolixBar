import AppKit

@MainActor
final class LaunchSplashWindowController: NSWindowController {
    init() {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 360, height: 280),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.hidesOnDeactivate = false
        panel.contentView = LaunchSplashView()
        super.init(window: panel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func showImmediately() {
        window?.center()
        window?.orderFrontRegardless()
    }

    func finish() {
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.22
            window?.animator().alphaValue = 0
        } completionHandler: { [weak self] in
            Task { @MainActor in
                self?.close()
            }
        }
    }
}

private final class LaunchSplashView: NSView {
    private let surface = NSView()

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        surface.wantsLayer = true
        surface.layer?.cornerRadius = 26
        surface.layer?.borderWidth = 1

        let icon = NSImageView()
        icon.imageScaling = .scaleProportionallyUpOrDown
        icon.image = Bundle.main.url(forResource: "LaunchLogo", withExtension: "png")
            .flatMap(NSImage.init(contentsOf:))

        let title = NSTextField(labelWithString: "SOLIX Bar")
        title.alignment = .center
        title.font = .systemFont(ofSize: 26, weight: .bold)
        title.textColor = ContrastPalette.primaryText

        let version = NSTextField(labelWithString: AppVersion.display)
        version.alignment = .center
        version.font = .monospacedDigitSystemFont(ofSize: 12, weight: .semibold)
        version.textColor = ContrastPalette.secondaryText

        let progress = NSProgressIndicator()
        progress.style = .spinning
        progress.controlSize = .small
        progress.startAnimation(nil)

        for view in [surface, icon, title, version, progress] {
            view.translatesAutoresizingMaskIntoConstraints = false
        }
        addSubview(surface)
        surface.addSubview(icon)
        surface.addSubview(title)
        surface.addSubview(version)
        surface.addSubview(progress)

        NSLayoutConstraint.activate([
            surface.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            surface.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            surface.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            surface.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -14),

            icon.topAnchor.constraint(equalTo: surface.topAnchor, constant: 28),
            icon.centerXAnchor.constraint(equalTo: surface.centerXAnchor),
            icon.widthAnchor.constraint(equalToConstant: 112),
            icon.heightAnchor.constraint(equalToConstant: 112),

            title.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 14),
            title.leadingAnchor.constraint(equalTo: surface.leadingAnchor, constant: 20),
            title.trailingAnchor.constraint(equalTo: surface.trailingAnchor, constant: -20),

            version.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 4),
            version.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            version.trailingAnchor.constraint(equalTo: title.trailingAnchor),

            progress.topAnchor.constraint(equalTo: version.bottomAnchor, constant: 15),
            progress.centerXAnchor.constraint(equalTo: surface.centerXAnchor)
        ])
        updateSurfaceColors()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        updateSurfaceColors()
    }

    private func updateSurfaceColors() {
        let background = NSColor(name: nil) { appearance in
            ContrastPalette.isDark(appearance)
                ? NSColor(calibratedRed: 0.08, green: 0.10, blue: 0.11, alpha: 0.98)
                : NSColor(calibratedRed: 0.97, green: 0.985, blue: 0.98, alpha: 0.98)
        }
        surface.layer?.backgroundColor = ContrastPalette.cgColor(background, for: effectiveAppearance)
        surface.layer?.borderColor = ContrastPalette.cgColor(NSColor.separatorColor.withAlphaComponent(0.72), for: effectiveAppearance)
    }
}

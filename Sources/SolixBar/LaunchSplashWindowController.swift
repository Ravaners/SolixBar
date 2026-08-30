import AppKit
import QuartzCore

@MainActor
final class LaunchSplashWindowController: NSWindowController {
    init() {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 500, height: 420),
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
        icon.wantsLayer = true
        icon.layer?.masksToBounds = false
        icon.image = Bundle.main.url(forResource: "LaunchLogo", withExtension: "png")
            .flatMap(NSImage.init(contentsOf:))

        let lightning = LaunchLightningView()
        lightning.wantsLayer = true

        let title = NSTextField(labelWithString: "SOLIX Bar")
        title.alignment = .center
        title.font = .systemFont(ofSize: 24, weight: .bold)
        title.textColor = ContrastPalette.primaryText

        let version = NSTextField(labelWithString: AppVersion.display)
        version.alignment = .center
        version.font = .monospacedDigitSystemFont(ofSize: 12, weight: .semibold)
        version.textColor = ContrastPalette.secondaryText

        let progress = NSProgressIndicator()
        progress.style = .spinning
        progress.controlSize = .small
        progress.startAnimation(nil)

        for view in [surface, icon, lightning, title, version, progress] {
            view.translatesAutoresizingMaskIntoConstraints = false
        }
        addSubview(surface)
        surface.addSubview(icon)
        icon.addSubview(lightning)
        surface.addSubview(title)
        surface.addSubview(version)
        surface.addSubview(progress)

        NSLayoutConstraint.activate([
            surface.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            surface.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            surface.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            surface.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -14),

            icon.topAnchor.constraint(equalTo: surface.topAnchor, constant: 10),
            icon.centerXAnchor.constraint(equalTo: surface.centerXAnchor),
            icon.widthAnchor.constraint(equalToConstant: 300),
            icon.heightAnchor.constraint(equalToConstant: 300),

            lightning.leadingAnchor.constraint(equalTo: icon.leadingAnchor),
            lightning.trailingAnchor.constraint(equalTo: icon.trailingAnchor),
            lightning.topAnchor.constraint(equalTo: icon.topAnchor),
            lightning.bottomAnchor.constraint(equalTo: icon.bottomAnchor),

            title.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 4),
            title.leadingAnchor.constraint(equalTo: surface.leadingAnchor, constant: 20),
            title.trailingAnchor.constraint(equalTo: surface.trailingAnchor, constant: -20),

            version.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 2),
            version.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            version.trailingAnchor.constraint(equalTo: title.trailingAnchor),

            progress.topAnchor.constraint(equalTo: version.bottomAnchor, constant: 3),
            progress.centerXAnchor.constraint(equalTo: surface.centerXAnchor)
        ])
        updateSurfaceColors()
        animateLogo(icon, lightning: lightning)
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

    private func animateLogo(_ icon: NSImageView, lightning: NSView) {
        guard !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else { return }
        DispatchQueue.main.async { [weak icon] in
            guard let layer = icon?.layer else { return }

            let entrance = CASpringAnimation(keyPath: "transform.scale")
            entrance.fromValue = 0.76
            entrance.toValue = 1.0
            entrance.mass = 1
            entrance.stiffness = 150
            entrance.damping = 14
            entrance.initialVelocity = 0.4
            entrance.duration = min(1.25, entrance.settlingDuration)
            layer.add(entrance, forKey: "launchEntrance")

            let pulse = CABasicAnimation(keyPath: "transform.scale")
            pulse.fromValue = 1.0
            pulse.toValue = 1.035
            pulse.duration = 1.25
            pulse.autoreverses = true
            pulse.repeatCount = .greatestFiniteMagnitude
            pulse.beginTime = CACurrentMediaTime() + entrance.duration
            layer.add(pulse, forKey: "launchPulse")
        }

        DispatchQueue.main.async { [weak lightning] in
            guard let layer = lightning?.layer else { return }

            let glow = CABasicAnimation(keyPath: "opacity")
            glow.fromValue = 0.48
            glow.toValue = 1.0
            glow.duration = 0.72
            glow.autoreverses = true
            glow.repeatCount = .greatestFiniteMagnitude
            layer.add(glow, forKey: "energyGlow")

        }
    }
}

/// Traces the existing bolt in the approved 768-point artwork, so the glow
/// stays aligned with the image throughout the shared entrance and pulse.
private final class LaunchLightningView: NSView {
    override var isFlipped: Bool { true }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let points: [NSPoint] = [
            .init(x: 399, y: 471), .init(x: 384, y: 513),
            .init(x: 409, y: 514), .init(x: 352, y: 583),
            .init(x: 369, y: 534), .init(x: 347, y: 533)
        ]
        let path = NSBezierPath()
        for (index, point) in points.enumerated() {
            let scaled = NSPoint(x: point.x * bounds.width / 768, y: point.y * bounds.height / 768)
            if index == 0 { path.move(to: scaled) } else { path.line(to: scaled) }
        }
        path.close()
        NSGraphicsContext.saveGraphicsState()
        let glow = NSShadow()
        glow.shadowColor = NSColor(calibratedRed: 0.75, green: 1, blue: 0.25, alpha: 0.95)
        glow.shadowBlurRadius = 10
        glow.shadowOffset = .zero
        glow.set()
        NSColor(calibratedRed: 1, green: 0.98, blue: 0.62, alpha: 1).setFill()
        path.fill()
        NSGraphicsContext.restoreGraphicsState()
    }
}

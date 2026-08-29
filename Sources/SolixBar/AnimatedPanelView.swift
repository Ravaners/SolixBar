import AppKit
import QuartzCore

final class AnimatedPanelView: NSView {
    var baseColor: NSColor = .controlBackgroundColor {
        didSet {
            updateLayerColors()
        }
    }

    var highlightColor: NSColor = .controlBackgroundColor

    init() {
        super.init(frame: .zero)
        wantsLayer = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window == nil {
            layer?.removeAnimation(forKey: "softPanelGlow")
        } else {
            startSoftAnimation()
        }
    }

    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        updateLayerColors()
        if window != nil {
            startSoftAnimation()
        }
    }

    private func updateLayerColors() {
        layer?.backgroundColor = ContrastPalette.cgColor(baseColor, for: effectiveAppearance)
    }

    private func startSoftAnimation() {
        guard let layer else { return }
        layer.backgroundColor = ContrastPalette.cgColor(baseColor, for: effectiveAppearance)
        let animation = CABasicAnimation(keyPath: "backgroundColor")
        animation.fromValue = ContrastPalette.cgColor(baseColor, for: effectiveAppearance)
        animation.toValue = ContrastPalette.cgColor(highlightColor, for: effectiveAppearance)
        animation.duration = 3.8
        animation.autoreverses = true
        animation.repeatCount = .infinity
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        layer.add(animation, forKey: "softPanelGlow")
    }
}

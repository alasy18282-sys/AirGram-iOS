import UIKit

/// A light and shadow treatment layered over the existing profile cover. The cover itself remains the
/// peer's server-provided photo or color, while Profile V2 adds depth without replacing that content.
final class ProfileV2BackdropView: UIView {
    private let upperGlow = CAGradientLayer()
    private let lowerShade = CAGradientLayer()
    private let accentGlow = CAGradientLayer()
    private var isMusicPlaying = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.isUserInteractionEnabled = false
        self.backgroundColor = .clear
        self.upperGlow.startPoint = CGPoint(x: 0.5, y: 0.0)
        self.upperGlow.endPoint = CGPoint(x: 0.5, y: 1.0)
        self.lowerShade.startPoint = CGPoint(x: 0.5, y: 0.0)
        self.lowerShade.endPoint = CGPoint(x: 0.5, y: 1.0)
        self.accentGlow.type = .radial
        self.accentGlow.startPoint = CGPoint(x: 0.5, y: 0.5)
        self.accentGlow.endPoint = CGPoint(x: 1.0, y: 1.0)
        self.layer.addSublayer(self.upperGlow)
        self.layer.addSublayer(self.accentGlow)
        self.layer.addSublayer(self.lowerShade)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(main: UIColor, accent: UIColor, isDark: Bool, musicPlaying: Bool) {
        self.upperGlow.colors = [main.withAlphaComponent(isDark ? 0.34 : 0.24).cgColor, UIColor.clear.cgColor]
        self.upperGlow.locations = [0.0, 1.0]
        self.accentGlow.colors = [accent.withAlphaComponent(isDark ? 0.32 : 0.2).cgColor, UIColor.clear.cgColor]
        self.lowerShade.colors = [UIColor.clear.cgColor, UIColor.black.withAlphaComponent(isDark ? 0.3 : 0.12).cgColor]
        self.lowerShade.locations = [0.35, 1.0]
        if self.isMusicPlaying != musicPlaying {
            self.isMusicPlaying = musicPlaying
            if musicPlaying {
                let pulse = CABasicAnimation(keyPath: "transform.scale")
                pulse.fromValue = 0.96
                pulse.toValue = 1.12
                pulse.duration = 0.62
                pulse.autoreverses = true
                pulse.repeatCount = .infinity
                pulse.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                self.accentGlow.add(pulse, forKey: "profileV2.musicPulse")
            } else {
                self.accentGlow.removeAnimation(forKey: "profileV2.musicPulse")
                self.accentGlow.transform = CATransform3DIdentity
            }
        }
        self.setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        self.upperGlow.frame = self.bounds
        self.lowerShade.frame = self.bounds
        self.accentGlow.frame = CGRect(x: self.bounds.width * 0.35, y: 0.0, width: self.bounds.width * 0.8, height: self.bounds.height * 0.9)
    }
}

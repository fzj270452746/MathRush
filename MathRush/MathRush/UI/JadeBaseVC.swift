import UIKit

class JadeBaseVC: UIViewController {
    let palette = JadePalette()
    let fonts = JadeFontKit.shared
    let metrics = JadeMetrics()
    let shell = UIView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = palette.background.top
        setupGradient()
        setupGlowClouds()
        setupShell()
    }

    private func setupGradient() {
        let layer = CAGradientLayer()
        layer.colors = [palette.background.top.cgColor, palette.background.mid.cgColor, palette.background.bottom.cgColor]
        layer.locations = [0, 0.45, 1]
        layer.frame = view.bounds
        layer.zPosition = -20
        view.layer.addSublayer(layer)
    }

    private func setupGlowClouds() {
        let cloudA = makeGlow(size: CGSize(width: 260, height: 260), color: palette.accent.violet.withAlphaComponent(0.34))
        cloudA.center = CGPoint(x: 46, y: 130)
        let cloudB = makeGlow(size: CGSize(width: 220, height: 220), color: palette.accent.jade.withAlphaComponent(0.28))
        cloudB.center = CGPoint(x: view.bounds.width - 28, y: view.bounds.height * 0.28)
        let cloudC = makeGlow(size: CGSize(width: 280, height: 280), color: palette.accent.rose.withAlphaComponent(0.20))
        cloudC.center = CGPoint(x: view.bounds.width * 0.55, y: view.bounds.height - 80)
        [cloudA, cloudB, cloudC].forEach {
            $0.layer.zPosition = -10
            view.addSubview($0)
        }
    }

    private func makeGlow(size: CGSize, color: UIColor) -> UIView {
        let v = UIView(frame: CGRect(origin: .zero, size: size))
        v.backgroundColor = color
        v.layer.cornerRadius = size.width * 0.5
        v.layer.shadowColor = color.cgColor
        v.layer.shadowOpacity = 0.52
        v.layer.shadowRadius = 48
        v.layer.shadowOffset = .zero
        return v
    }

    private func setupShell() {
        shell.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(shell)
        NSLayoutConstraint.activate([
            shell.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            shell.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            shell.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            shell.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.94),
            shell.widthAnchor.constraint(lessThanOrEqualToConstant: metrics.shellWidth)
        ])
    }

    func makeButton(_ title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(palette.ink.primary, for: .normal)
        button.titleLabel?.font = fonts.body()
        button.backgroundColor = UIColor.white.withAlphaComponent(0.09)
        button.layer.borderWidth = 1
        button.layer.borderColor = palette.accent.mint.withAlphaComponent(0.56).cgColor
        button.layer.cornerRadius = metrics.buttonRadius
        button.layer.shadowColor = palette.accent.jade.cgColor
        button.layer.shadowOpacity = 0.34
        button.layer.shadowOffset = CGSize(width: 0, height: 10)
        button.layer.shadowRadius = 16
        return button
    }

    func makeGlassCard() -> UIView {
        let card = UIView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.backgroundColor = palette.background.panel
        card.layer.cornerRadius = metrics.panelRadius
        card.layer.borderWidth = 1
        card.layer.borderColor = palette.accent.mint.withAlphaComponent(0.42).cgColor
        card.layer.shadowColor = palette.accent.violet.cgColor
        card.layer.shadowOpacity = 0.22
        card.layer.shadowRadius = 20
        card.layer.shadowOffset = CGSize(width: 0, height: 8)
        return card
    }
}

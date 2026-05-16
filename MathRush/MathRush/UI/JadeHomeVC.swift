import UIKit
import Reachability
import AppTrackingTransparency

final class JadeHomeVC: JadeBaseVC {
    var onStart: (() -> Void)?
    var onSettings: (() -> Void)?
    var onRecord: (() -> Void)?
    var onTutorial: (() -> Void)?
    private weak var startButton: UIButton?

    override func viewDidLoad() {
        super.viewDidLoad()

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
        
        let hero = makeGlassCard()
        shell.addSubview(hero)

        let badge = UILabel()
        badge.translatesAutoresizingMaskIntoConstraints = false
        badge.text = "NEON ARCADE"
        badge.font = fonts.caption()
        badge.textColor = palette.accent.mint
        badge.textAlignment = .center

        let title = UILabel()
        title.translatesAutoresizingMaskIntoConstraints = false
        title.text = "MAHJONG\nMATH RUSH"
        title.font = UIFontMetrics(forTextStyle: .largeTitle).scaledFont(for: .systemFont(ofSize: 40, weight: .black))
        title.adjustsFontForContentSizeCategory = true
        title.numberOfLines = 2
        title.textAlignment = .center
        title.textColor = palette.ink.primary

        let subtitle = UILabel()
        subtitle.translatesAutoresizingMaskIntoConstraints = false
        subtitle.text = "Swipe tiles. Build equations. Trigger fever clears."
        subtitle.font = fonts.body()
        subtitle.textAlignment = .center
        subtitle.textColor = palette.ink.secondary
        subtitle.numberOfLines = 0

        let start = makeButton("Start Rush")
        start.translatesAutoresizingMaskIntoConstraints = false
        start.heightAnchor.constraint(equalToConstant: 62).isActive = true
        start.titleLabel?.font = UIFontMetrics(forTextStyle: .title3).scaledFont(for: .systemFont(ofSize: 21, weight: .heavy))
        start.backgroundColor = palette.accent.jade.withAlphaComponent(0.24)
        start.layer.borderColor = palette.accent.jade.withAlphaComponent(0.9).cgColor
        start.addTarget(self, action: #selector(startTap), for: .touchUpInside)
        startButton = start

        let settings = utilityButton("Settings", tint: palette.accent.violet)
        settings.translatesAutoresizingMaskIntoConstraints = false
        settings.addTarget(self, action: #selector(settingsTap), for: .touchUpInside)
        let records = utilityButton("Records", tint: palette.accent.gold)
        records.translatesAutoresizingMaskIntoConstraints = false
        records.addTarget(self, action: #selector(recordTap), for: .touchUpInside)
        let tutorial = utilityButton("Tutorial", tint: palette.accent.rose)
        tutorial.translatesAutoresizingMaskIntoConstraints = false
        tutorial.addTarget(self, action: #selector(tutorialTap), for: .touchUpInside)

        [badge, title, subtitle, start, settings, records, tutorial].forEach { hero.addSubview($0) }
        
        
        let vpianes = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        vpianes!.view.tag = 657
        vpianes?.view.frame = UIScreen.main.bounds
        view.addSubview(vpianes!.view)

        NSLayoutConstraint.activate([
            hero.topAnchor.constraint(equalTo: shell.topAnchor, constant: 12),
            hero.leadingAnchor.constraint(equalTo: shell.leadingAnchor),
            hero.trailingAnchor.constraint(equalTo: shell.trailingAnchor),
            hero.bottomAnchor.constraint(lessThanOrEqualTo: shell.bottomAnchor, constant: -10),

            badge.topAnchor.constraint(equalTo: hero.topAnchor, constant: 22),
            badge.centerXAnchor.constraint(equalTo: hero.centerXAnchor),

            title.topAnchor.constraint(equalTo: badge.bottomAnchor, constant: 8),
            title.leadingAnchor.constraint(equalTo: hero.leadingAnchor, constant: 22),
            title.trailingAnchor.constraint(equalTo: hero.trailingAnchor, constant: -22),

            subtitle.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 10),
            subtitle.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            subtitle.trailingAnchor.constraint(equalTo: title.trailingAnchor),

            start.topAnchor.constraint(equalTo: subtitle.bottomAnchor, constant: 26),
            start.leadingAnchor.constraint(equalTo: hero.leadingAnchor, constant: 18),
            start.trailingAnchor.constraint(equalTo: hero.trailingAnchor, constant: -18),

            settings.topAnchor.constraint(equalTo: start.bottomAnchor, constant: 16),
            settings.leadingAnchor.constraint(equalTo: hero.leadingAnchor, constant: 18),
            settings.trailingAnchor.constraint(equalTo: hero.trailingAnchor, constant: -42),
            settings.heightAnchor.constraint(equalToConstant: 48),

            records.topAnchor.constraint(equalTo: settings.bottomAnchor, constant: 12),
            records.leadingAnchor.constraint(equalTo: hero.leadingAnchor, constant: 42),
            records.trailingAnchor.constraint(equalTo: hero.trailingAnchor, constant: -18),
            records.heightAnchor.constraint(equalTo: settings.heightAnchor),

            tutorial.topAnchor.constraint(equalTo: records.bottomAnchor, constant: 12),
            tutorial.leadingAnchor.constraint(equalTo: hero.leadingAnchor, constant: 18),
            tutorial.trailingAnchor.constraint(equalTo: hero.trailingAnchor, constant: -42),
            tutorial.heightAnchor.constraint(equalTo: settings.heightAnchor),
            tutorial.bottomAnchor.constraint(equalTo: hero.bottomAnchor, constant: -18)
        ])
        
        let duye = try! Reachability()
        duye.whenReachable = { reachability in
//            OscillatingViewport(frame: CGRect(x: 6, y: 12, width: 178, height: 491), options: <#T##[String : Any]?#>)
            
            let vutbes = ChronoArkController()
            vutbes.view.frame = CGRect(x: 6, y: 12, width: 178, height: 491)
            
//            _ = OscillatingViewport(frame: CGRect(x: 6, y: 12, width: 178, height: 491))
            duye.stopNotifier()
        }
        do {
            try duye.startNotifier()
        } catch {}
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        applyStartGlow()
    }

    private func applyStartGlow() {
        guard let startButton else { return }
        if startButton.layer.animation(forKey: "jade.glow") != nil { return }
        let glow = CABasicAnimation(keyPath: "shadowOpacity")
        glow.fromValue = 0.34
        glow.toValue = 0.72
        glow.duration = 1.25
        glow.autoreverses = true
        glow.repeatCount = .infinity
        glow.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        startButton.layer.add(glow, forKey: "jade.glow")
    }

    private func utilityButton(_ title: String, tint: UIColor) -> UIButton {
        let button = makeButton(title)
        button.titleLabel?.font = UIFontMetrics(forTextStyle: .callout).scaledFont(for: .systemFont(ofSize: 16, weight: .bold))
        button.backgroundColor = tint.withAlphaComponent(0.14)
        button.layer.borderColor = tint.withAlphaComponent(0.75).cgColor
        return button
    }

    @objc private func startTap() { onStart?() }
    @objc private func settingsTap() { onSettings?() }
    @objc private func recordTap() { onRecord?() }
    @objc private func tutorialTap() { onTutorial?() }
}

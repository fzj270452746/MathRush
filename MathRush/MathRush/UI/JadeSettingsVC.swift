import UIKit

final class JadeSettingsVC: JadeBaseVC {
    var onBack: (() -> Void)?
    private let store: JadeStore
    private var prefs: JadePrefs

    init(store: JadeStore) {
        self.store = store
        prefs = store.loadPrefs()
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        let card = makeGlassCard()
        shell.addSubview(card)

        let title = UILabel()
        title.translatesAutoresizingMaskIntoConstraints = false
        title.text = "Game Settings"
        title.font = UIFontMetrics(forTextStyle: .title2).scaledFont(for: .systemFont(ofSize: 30, weight: .heavy))
        title.textColor = palette.ink.primary
        title.textAlignment = .center

        let sound = settingRow("Sound FX", isOn: prefs.soundOn, tint: palette.accent.jade)
        let haptic = settingRow("Haptic", isOn: prefs.hapticOn, tint: palette.accent.violet)

        let back = makeButton("Back")
        back.translatesAutoresizingMaskIntoConstraints = false
        back.heightAnchor.constraint(equalToConstant: 52).isActive = true
        back.addTarget(self, action: #selector(backTap), for: .touchUpInside)

        card.addSubview(title)
        card.addSubview(sound.container)
        card.addSubview(haptic.container)
        card.addSubview(back)

        sound.toggle.addTarget(self, action: #selector(soundChanged(_:)), for: .valueChanged)
        haptic.toggle.addTarget(self, action: #selector(hapticChanged(_:)), for: .valueChanged)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: shell.topAnchor, constant: 14),
            card.leadingAnchor.constraint(equalTo: shell.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: shell.trailingAnchor),

            title.topAnchor.constraint(equalTo: card.topAnchor, constant: 26),
            title.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            title.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),

            sound.container.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 20),
            sound.container.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            sound.container.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            sound.container.heightAnchor.constraint(equalToConstant: 68),

            haptic.container.topAnchor.constraint(equalTo: sound.container.bottomAnchor, constant: 12),
            haptic.container.leadingAnchor.constraint(equalTo: sound.container.leadingAnchor),
            haptic.container.trailingAnchor.constraint(equalTo: sound.container.trailingAnchor),
            haptic.container.heightAnchor.constraint(equalTo: sound.container.heightAnchor),

            back.topAnchor.constraint(equalTo: haptic.container.bottomAnchor, constant: 22),
            back.leadingAnchor.constraint(equalTo: haptic.container.leadingAnchor),
            back.trailingAnchor.constraint(equalTo: haptic.container.trailingAnchor),
            back.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18)
        ])
    }

    private func settingRow(_ titleText: String, isOn: Bool, tint: UIColor) -> (container: UIView, toggle: UISwitch) {
        let row = UIView()
        row.translatesAutoresizingMaskIntoConstraints = false
        row.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        row.layer.cornerRadius = 16
        row.layer.borderWidth = 1
        row.layer.borderColor = tint.withAlphaComponent(0.8).cgColor

        let title = UILabel()
        title.translatesAutoresizingMaskIntoConstraints = false
        title.text = titleText
        title.font = fonts.body()
        title.textColor = palette.ink.primary

        let toggle = UISwitch()
        toggle.translatesAutoresizingMaskIntoConstraints = false
        toggle.onTintColor = tint
        toggle.isOn = isOn

        row.addSubview(title)
        row.addSubview(toggle)

        NSLayoutConstraint.activate([
            title.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 16),
            title.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            toggle.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -14),
            toggle.centerYAnchor.constraint(equalTo: row.centerYAnchor)
        ])

        return (row, toggle)
    }

    @objc private func soundChanged(_ sender: UISwitch) {
        prefs.soundOn = sender.isOn
        store.savePrefs(prefs)
    }

    @objc private func hapticChanged(_ sender: UISwitch) {
        prefs.hapticOn = sender.isOn
        store.savePrefs(prefs)
    }

    @objc private func backTap() {
        onBack?()
    }
}

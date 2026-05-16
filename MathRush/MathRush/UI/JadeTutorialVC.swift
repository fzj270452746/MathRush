import UIKit

final class JadeTutorialVC: JadeBaseVC {
    var onBack: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()

        let card = makeGlassCard()
        shell.addSubview(card)

        let title = UILabel()
        title.translatesAutoresizingMaskIntoConstraints = false
        title.text = "How To Play"
        title.font = UIFontMetrics(forTextStyle: .title2).scaledFont(for: .systemFont(ofSize: 30, weight: .heavy))
        title.textColor = palette.ink.primary
        title.textAlignment = .center

        let tips = UIStackView()
        tips.translatesAutoresizingMaskIntoConstraints = false
        tips.axis = .vertical
        tips.spacing = 10

        [
            "Drag through adjacent tiles only",
            "Choose +, −, ×, ÷ before release",
            "Hit target result to clear tiles",
            "Chain clears to enter Fever Rush",
            "Special tiles amplify your combo"
        ].forEach { tips.addArrangedSubview(ruleRow($0)) }

        let back = makeButton("Back")
        back.translatesAutoresizingMaskIntoConstraints = false
        back.heightAnchor.constraint(equalToConstant: 52).isActive = true
        back.addTarget(self, action: #selector(backTap), for: .touchUpInside)

        [title, tips, back].forEach { card.addSubview($0) }

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: shell.topAnchor, constant: 14),
            card.leadingAnchor.constraint(equalTo: shell.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: shell.trailingAnchor),

            title.topAnchor.constraint(equalTo: card.topAnchor, constant: 24),
            title.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 18),
            title.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -18),

            tips.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 20),
            tips.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            tips.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),

            back.topAnchor.constraint(equalTo: tips.bottomAnchor, constant: 20),
            back.leadingAnchor.constraint(equalTo: tips.leadingAnchor),
            back.trailingAnchor.constraint(equalTo: tips.trailingAnchor),
            back.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18)
        ])
    }

    private func ruleRow(_ text: String) -> UIView {
        let row = UIView()
        row.translatesAutoresizingMaskIntoConstraints = false
        row.heightAnchor.constraint(equalToConstant: 54).isActive = true
        row.layer.cornerRadius = 14
        row.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        row.layer.borderWidth = 1
        row.layer.borderColor = palette.accent.mint.withAlphaComponent(0.52).cgColor

        let dot = UIView()
        dot.translatesAutoresizingMaskIntoConstraints = false
        dot.backgroundColor = palette.accent.jade
        dot.layer.cornerRadius = 4

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = text
        label.font = fonts.caption()
        label.textColor = palette.ink.primary

        row.addSubview(dot)
        row.addSubview(label)

        NSLayoutConstraint.activate([
            dot.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 14),
            dot.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            dot.widthAnchor.constraint(equalToConstant: 8),
            dot.heightAnchor.constraint(equalToConstant: 8),

            label.leadingAnchor.constraint(equalTo: dot.trailingAnchor, constant: 10),
            label.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -12),
            label.centerYAnchor.constraint(equalTo: row.centerYAnchor)
        ])

        return row
    }

    @objc private func backTap() {
        onBack?()
    }
}

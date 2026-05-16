import UIKit

final class JadeModeVC: JadeBaseVC {
    var onPick: ((JadeMode) -> Void)?
    var onBack: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()

        let card = makeGlassCard()
        shell.addSubview(card)

        let title = UILabel()
        title.translatesAutoresizingMaskIntoConstraints = false
        title.text = "Choose Your Rush"
        title.font = UIFontMetrics(forTextStyle: .title1).scaledFont(for: .systemFont(ofSize: 33, weight: .heavy))
        title.textColor = palette.ink.primary
        title.textAlignment = .center

        let subtitle = UILabel()
        subtitle.translatesAutoresizingMaskIntoConstraints = false
        subtitle.text = "Each mode has a different rhythm and pressure."
        subtitle.font = fonts.body()
        subtitle.textColor = palette.ink.secondary
        subtitle.numberOfLines = 0
        subtitle.textAlignment = .center

        let classic = modeButton("Classic Rush", "Balanced pace")
        let timed = modeButton("Timed Rush", "60s intense scoring")
        let puzzle = modeButton("Puzzle Math", "Plan each equation")
        let formula = modeButton("Formula Challenge", "Target formulas only")
        let back = makeButton("Back")
        back.translatesAutoresizingMaskIntoConstraints = false
        back.backgroundColor = palette.accent.rose.withAlphaComponent(0.22)
        back.layer.borderColor = palette.accent.rose.withAlphaComponent(0.8).cgColor
        back.heightAnchor.constraint(equalToConstant: 52).isActive = true

        [classic, timed, puzzle, formula, back].forEach { card.addSubview($0) }
        [title, subtitle].forEach { card.addSubview($0) }

        classic.addTarget(self, action: #selector(classicTap), for: .touchUpInside)
        timed.addTarget(self, action: #selector(timedTap), for: .touchUpInside)
        puzzle.addTarget(self, action: #selector(puzzleTap), for: .touchUpInside)
        formula.addTarget(self, action: #selector(formulaTap), for: .touchUpInside)
        back.addTarget(self, action: #selector(backTap), for: .touchUpInside)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: shell.topAnchor, constant: 12),
            card.leadingAnchor.constraint(equalTo: shell.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: shell.trailingAnchor),

            title.topAnchor.constraint(equalTo: card.topAnchor, constant: 24),
            title.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            title.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),

            subtitle.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 10),
            subtitle.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            subtitle.trailingAnchor.constraint(equalTo: title.trailingAnchor),

            classic.topAnchor.constraint(equalTo: subtitle.bottomAnchor, constant: 18),
            classic.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            classic.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            classic.heightAnchor.constraint(equalToConstant: 74),

            timed.topAnchor.constraint(equalTo: classic.bottomAnchor, constant: 12),
            timed.leadingAnchor.constraint(equalTo: classic.leadingAnchor),
            timed.trailingAnchor.constraint(equalTo: classic.trailingAnchor),
            timed.heightAnchor.constraint(equalTo: classic.heightAnchor),

            puzzle.topAnchor.constraint(equalTo: timed.bottomAnchor, constant: 12),
            puzzle.leadingAnchor.constraint(equalTo: classic.leadingAnchor),
            puzzle.trailingAnchor.constraint(equalTo: classic.trailingAnchor),
            puzzle.heightAnchor.constraint(equalTo: classic.heightAnchor),

            formula.topAnchor.constraint(equalTo: puzzle.bottomAnchor, constant: 12),
            formula.leadingAnchor.constraint(equalTo: classic.leadingAnchor),
            formula.trailingAnchor.constraint(equalTo: classic.trailingAnchor),
            formula.heightAnchor.constraint(equalTo: classic.heightAnchor),

            back.topAnchor.constraint(equalTo: formula.bottomAnchor, constant: 18),
            back.leadingAnchor.constraint(equalTo: classic.leadingAnchor),
            back.trailingAnchor.constraint(equalTo: classic.trailingAnchor),
            back.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
    }

    private func modeButton(_ title: String, _ detail: String) -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.layer.cornerRadius = 18
        button.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        button.layer.borderWidth = 1
        button.layer.borderColor = palette.accent.jade.withAlphaComponent(0.5).cgColor

        let head = UILabel()
        head.translatesAutoresizingMaskIntoConstraints = false
        head.text = title
        head.font = UIFontMetrics(forTextStyle: .body).scaledFont(for: .systemFont(ofSize: 18, weight: .bold))
        head.textColor = palette.ink.primary

        let sub = UILabel()
        sub.translatesAutoresizingMaskIntoConstraints = false
        sub.text = detail
        sub.font = UIFontMetrics(forTextStyle: .caption1).scaledFont(for: .systemFont(ofSize: 13, weight: .medium))
        sub.textColor = palette.ink.secondary

        button.addSubview(head)
        button.addSubview(sub)
        NSLayoutConstraint.activate([
            head.leadingAnchor.constraint(equalTo: button.leadingAnchor, constant: 16),
            head.topAnchor.constraint(equalTo: button.topAnchor, constant: 12),
            sub.leadingAnchor.constraint(equalTo: head.leadingAnchor),
            sub.topAnchor.constraint(equalTo: head.bottomAnchor, constant: 3)
        ])
        return button
    }

    @objc private func classicTap() { onPick?(.classic) }
    @objc private func timedTap() { onPick?(.timed) }
    @objc private func puzzleTap() { onPick?(.puzzle) }
    @objc private func formulaTap() { onPick?(.formula) }
    @objc private func backTap() { onBack?() }
}

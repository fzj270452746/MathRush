import UIKit

final class JadeRecordVC: JadeBaseVC {
    var onBack: (() -> Void)?
    private let store: JadeStore

    init(store: JadeStore) {
        self.store = store
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        let record = store.loadRecord()

        let card = makeGlassCard()
        shell.addSubview(card)

        let title = UILabel()
        title.translatesAutoresizingMaskIntoConstraints = false
        title.text = "Career Board"
        title.font = UIFontMetrics(forTextStyle: .title2).scaledFont(for: .systemFont(ofSize: 30, weight: .heavy))
        title.textColor = palette.ink.primary
        title.textAlignment = .center

        let classic = statTile("Best Classic", "\(record.bestClassic)", palette.accent.jade)
        let timed = statTile("Best Timed", "\(record.bestTimed)", palette.accent.gold)
        let runs = statTile("Total Runs", "\(record.runs)", palette.accent.violet)

        let back = makeButton("Back")
        back.translatesAutoresizingMaskIntoConstraints = false
        back.heightAnchor.constraint(equalToConstant: 52).isActive = true
        back.addTarget(self, action: #selector(backTap), for: .touchUpInside)

        [title, classic, timed, runs, back].forEach { card.addSubview($0) }

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: shell.topAnchor, constant: 14),
            card.leadingAnchor.constraint(equalTo: shell.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: shell.trailingAnchor),

            title.topAnchor.constraint(equalTo: card.topAnchor, constant: 24),
            title.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 18),
            title.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -18),

            classic.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 20),
            classic.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            classic.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            classic.heightAnchor.constraint(equalToConstant: 76),

            timed.topAnchor.constraint(equalTo: classic.bottomAnchor, constant: 12),
            timed.leadingAnchor.constraint(equalTo: classic.leadingAnchor),
            timed.trailingAnchor.constraint(equalTo: classic.trailingAnchor),
            timed.heightAnchor.constraint(equalTo: classic.heightAnchor),

            runs.topAnchor.constraint(equalTo: timed.bottomAnchor, constant: 12),
            runs.leadingAnchor.constraint(equalTo: classic.leadingAnchor),
            runs.trailingAnchor.constraint(equalTo: classic.trailingAnchor),
            runs.heightAnchor.constraint(equalTo: classic.heightAnchor),

            back.topAnchor.constraint(equalTo: runs.bottomAnchor, constant: 22),
            back.leadingAnchor.constraint(equalTo: classic.leadingAnchor),
            back.trailingAnchor.constraint(equalTo: classic.trailingAnchor),
            back.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18)
        ])
    }

    private func statTile(_ name: String, _ value: String, _ tint: UIColor) -> UIView {
        let panel = UIView()
        panel.translatesAutoresizingMaskIntoConstraints = false
        panel.layer.cornerRadius = 18
        panel.backgroundColor = tint.withAlphaComponent(0.12)
        panel.layer.borderWidth = 1
        panel.layer.borderColor = tint.withAlphaComponent(0.82).cgColor

        let left = UILabel()
        left.translatesAutoresizingMaskIntoConstraints = false
        left.text = name
        left.font = fonts.body()
        left.textColor = palette.ink.primary

        let right = UILabel()
        right.translatesAutoresizingMaskIntoConstraints = false
        right.text = value
        right.font = UIFontMetrics(forTextStyle: .title3).scaledFont(for: .systemFont(ofSize: 28, weight: .heavy))
        right.textColor = palette.ink.primary

        panel.addSubview(left)
        panel.addSubview(right)
        NSLayoutConstraint.activate([
            left.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 16),
            left.centerYAnchor.constraint(equalTo: panel.centerYAnchor),
            right.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -16),
            right.centerYAnchor.constraint(equalTo: panel.centerYAnchor)
        ])
        return panel
    }

    @objc private func backTap() {
        onBack?()
    }
}

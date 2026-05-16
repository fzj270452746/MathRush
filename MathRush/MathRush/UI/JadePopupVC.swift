import UIKit

final class JadePopupVC: UIViewController {
    private let palette = JadePalette()
    private let fonts = JadeFontKit.shared
    private let titleText: String
    private let bodyText: String
    private let primaryTitle: String
    private let secondaryTitle: String?
    private let primaryAction: () -> Void
    private let secondaryAction: (() -> Void)?

    init(title: String, body: String, primary: String, secondary: String?, primaryAction: @escaping () -> Void, secondaryAction: (() -> Void)?) {
        titleText = title
        bodyText = body
        primaryTitle = primary
        secondaryTitle = secondary
        self.primaryAction = primaryAction
        self.secondaryAction = secondaryAction
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.66)

        let card = UIView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.backgroundColor = palette.background.panel
        card.layer.cornerRadius = 22
        card.layer.borderWidth = 1
        card.layer.borderColor = palette.accent.gold.withAlphaComponent(0.35).cgColor
        card.layer.shadowColor = UIColor.black.cgColor
        card.layer.shadowOpacity = 0.36
        card.layer.shadowRadius = 20
        card.layer.shadowOffset = CGSize(width: 0, height: 12)
        view.addSubview(card)

        let title = UILabel()
        title.translatesAutoresizingMaskIntoConstraints = false
        title.text = titleText
        title.font = fonts.headline()
        title.textColor = palette.ink.primary
        title.textAlignment = .center

        let body = UILabel()
        body.translatesAutoresizingMaskIntoConstraints = false
        body.text = bodyText
        body.font = fonts.body()
        body.textColor = palette.ink.secondary
        body.textAlignment = .center
        body.numberOfLines = 0

        let primary = UIButton(type: .system)
        primary.translatesAutoresizingMaskIntoConstraints = false
        primary.setTitle(primaryTitle, for: .normal)
        primary.titleLabel?.font = fonts.body()
        primary.backgroundColor = UIColor.white.withAlphaComponent(0.09)
        primary.layer.borderWidth = 1
        primary.layer.borderColor = palette.accent.gold.withAlphaComponent(0.45).cgColor
        primary.setTitleColor(palette.ink.primary, for: .normal)
        primary.layer.cornerRadius = 14
        primary.addTarget(self, action: #selector(primaryTap), for: .touchUpInside)

        card.addSubview(title)
        card.addSubview(body)
        card.addSubview(primary)

        var secondary: UIButton?
        if let secondaryTitle {
            let button = UIButton(type: .system)
            button.translatesAutoresizingMaskIntoConstraints = false
            button.setTitle(secondaryTitle, for: .normal)
            button.titleLabel?.font = fonts.caption()
            button.setTitleColor(palette.accent.mint, for: .normal)
            button.addTarget(self, action: #selector(secondaryTap), for: .touchUpInside)
            card.addSubview(button)
            secondary = button
        }

        NSLayoutConstraint.activate([
            card.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            card.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            card.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),

            title.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            title.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 18),
            title.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -18),

            body.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 10),
            body.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            body.trailingAnchor.constraint(equalTo: title.trailingAnchor),

            primary.topAnchor.constraint(equalTo: body.bottomAnchor, constant: 20),
            primary.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            primary.trailingAnchor.constraint(equalTo: title.trailingAnchor),
            primary.heightAnchor.constraint(equalToConstant: 46)
        ])

        if let secondary {
            NSLayoutConstraint.activate([
                secondary.topAnchor.constraint(equalTo: primary.bottomAnchor, constant: 8),
                secondary.centerXAnchor.constraint(equalTo: card.centerXAnchor),
                secondary.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -12)
            ])
        } else {
            NSLayoutConstraint.activate([
                primary.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
            ])
        }
    }

    @objc private func primaryTap() {
        dismiss(animated: true) { self.primaryAction() }
    }

    @objc private func secondaryTap() {
        dismiss(animated: true) { self.secondaryAction?() }
    }
}

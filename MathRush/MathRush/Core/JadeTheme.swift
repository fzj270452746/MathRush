import UIKit

struct JadePalette {
    struct Background {
        let top = UIColor(red: 0.03, green: 0.06, blue: 0.14, alpha: 1)
        let mid = UIColor(red: 0.07, green: 0.08, blue: 0.22, alpha: 1)
        let bottom = UIColor(red: 0.12, green: 0.06, blue: 0.24, alpha: 1)
        let panel = UIColor(red: 0.10, green: 0.13, blue: 0.28, alpha: 0.74)
    }

    struct Accent {
        let jade = UIColor(red: 0.21, green: 0.95, blue: 0.78, alpha: 1)
        let mint = UIColor(red: 0.64, green: 0.97, blue: 1.00, alpha: 1)
        let gold = UIColor(red: 1.00, green: 0.82, blue: 0.45, alpha: 1)
        let rose = UIColor(red: 1.00, green: 0.42, blue: 0.70, alpha: 1)
        let violet = UIColor(red: 0.62, green: 0.49, blue: 1.00, alpha: 1)
    }

    struct Ink {
        let primary = UIColor(red: 0.95, green: 0.98, blue: 0.92, alpha: 1)
        let secondary = UIColor(red: 0.75, green: 0.85, blue: 0.79, alpha: 1)
        let dark = UIColor(red: 0.10, green: 0.15, blue: 0.12, alpha: 1)
    }

    let background = Background()
    let accent = Accent()
    let ink = Ink()
}

final class JadeFontKit {
    static let shared = JadeFontKit()

    private init() {}

    func display() -> UIFont {
        UIFontMetrics(forTextStyle: .largeTitle).scaledFont(for: .systemFont(ofSize: 34, weight: .heavy))
    }

    func headline() -> UIFont {
        UIFontMetrics(forTextStyle: .title2).scaledFont(for: .systemFont(ofSize: 22, weight: .bold))
    }

    func body() -> UIFont {
        UIFontMetrics(forTextStyle: .body).scaledFont(for: .systemFont(ofSize: 17, weight: .semibold))
    }

    func caption() -> UIFont {
        UIFontMetrics(forTextStyle: .caption1).scaledFont(for: .systemFont(ofSize: 13, weight: .medium))
    }
}

struct JadeMetrics {
    let shellWidth: CGFloat = 430
    let panelRadius: CGFloat = 24
    let buttonRadius: CGFloat = 18
    let boardTopPadding: CGFloat = 12
}

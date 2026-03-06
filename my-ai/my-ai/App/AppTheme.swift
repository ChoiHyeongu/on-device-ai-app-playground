import SwiftUI

struct AppTheme {
    let backgroundTop: Color
    let backgroundBottom: Color
    let card: Color
    let primaryText: Color
    let secondaryText: Color
    let accent: Color

    static func from(_ option: ThemeOption) -> AppTheme {
        switch option {
        case .sunrise:
            return AppTheme(
                backgroundTop: Color(red: 0.98, green: 0.89, blue: 0.79),
                backgroundBottom: Color(red: 0.99, green: 0.96, blue: 0.88),
                card: Color.white.opacity(0.86),
                primaryText: Color(red: 0.17, green: 0.16, blue: 0.15),
                secondaryText: Color(red: 0.34, green: 0.32, blue: 0.30),
                accent: Color(red: 0.89, green: 0.38, blue: 0.18)
            )
        case .slate:
            return AppTheme(
                backgroundTop: Color(red: 0.77, green: 0.84, blue: 0.92),
                backgroundBottom: Color(red: 0.90, green: 0.93, blue: 0.96),
                card: Color.white.opacity(0.82),
                primaryText: Color(red: 0.11, green: 0.15, blue: 0.20),
                secondaryText: Color(red: 0.25, green: 0.30, blue: 0.37),
                accent: Color(red: 0.10, green: 0.43, blue: 0.74)
            )
        case .mint:
            return AppTheme(
                backgroundTop: Color(red: 0.80, green: 0.95, blue: 0.87),
                backgroundBottom: Color(red: 0.93, green: 0.99, blue: 0.95),
                card: Color.white.opacity(0.85),
                primaryText: Color(red: 0.11, green: 0.24, blue: 0.20),
                secondaryText: Color(red: 0.25, green: 0.38, blue: 0.34),
                accent: Color(red: 0.14, green: 0.61, blue: 0.48)
            )
        }
    }
}

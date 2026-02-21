import SwiftUI

enum AppTheme {
    // MARK: - Colors
    enum Colors {
        // Primary palette — warm, child-friendly
        static let primary = Color(hex: "#FF6B35")         // vibrant orange
        static let primaryLight = Color(hex: "#FF9A6C")
        static let primaryDark = Color(hex: "#E85A24")

        static let secondary = Color(hex: "#4ECDC4")       // teal
        static let secondaryLight = Color(hex: "#7EDDD7")
        static let secondaryDark = Color(hex: "#34B5AC")

        static let accent = Color(hex: "#FFE66D")          // sunny yellow
        static let accentLight = Color(hex: "#FFF0A0")

        // Module colors
        static let readModule = Color(hex: "#6C5CE7")      // purple
        static let writeModule = Color(hex: "#00B894")     // green
        static let drawModule = Color(hex: "#E17055")      // coral

        // Background
        static let background = Color(hex: "#FFF8F0")      // warm white
        static let backgroundSecondary = Color(hex: "#F0E6D3")
        static let surface = Color.white
        static let surfaceElevated = Color(hex: "#FFFEF9")

        // Text
        static let textPrimary = Color(hex: "#2D3436")
        static let textSecondary = Color(hex: "#636E72")
        static let textOnPrimary = Color.white
        static let textOnDark = Color.white

        // Semantic
        static let success = Color(hex: "#00B894")
        static let warning = Color(hex: "#FDCB6E")
        static let error = Color(hex: "#D63031")

        // Rewards
        static let star = Color(hex: "#FFD700")
        static let starOutline = Color(hex: "#FFA500")
        static let badge = Color(hex: "#A29BFE")
    }

    // MARK: - Typography
    enum Typography {
        // Display — for hero text (avatar speech, big numbers)
        static func display(_ size: CGFloat = 48, weight: Font.Weight = .bold) -> Font {
            .system(size: size, weight: weight, design: .rounded)
        }

        // Heading — screen titles
        static func heading(_ size: CGFloat = 28, weight: Font.Weight = .bold) -> Font {
            .system(size: size, weight: weight, design: .rounded)
        }

        // Subheading — section headers
        static func subheading(_ size: CGFloat = 20, weight: Font.Weight = .semibold) -> Font {
            .system(size: size, weight: weight, design: .rounded)
        }

        // Body — main content
        static func body(_ size: CGFloat = 16, weight: Font.Weight = .regular) -> Font {
            .system(size: size, weight: weight, design: .rounded)
        }

        // Label — small labels, captions
        static func label(_ size: CGFloat = 13, weight: Font.Weight = .medium) -> Font {
            .system(size: size, weight: weight, design: .rounded)
        }

        // Lesson — large readable text for children
        static func lesson(_ size: CGFloat = 36, weight: Font.Weight = .bold) -> Font {
            .system(size: size, weight: weight, design: .rounded)
        }

        // Phonics — extra large letter display
        static func phonics(_ size: CGFloat = 80, weight: Font.Weight = .black) -> Font {
            .system(size: size, weight: weight, design: .rounded)
        }
    }

    // MARK: - Spacing
    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
        static let xxxl: CGFloat = 64
    }

    // MARK: - Corner Radius
    enum CornerRadius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let pill: CGFloat = 100
        static let circle: CGFloat = .infinity
    }

    // MARK: - Shadows
    enum Shadow {
        static let small = ShadowStyle(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
        static let medium = ShadowStyle(color: .black.opacity(0.12), radius: 8, x: 0, y: 4)
        static let large = ShadowStyle(color: .black.opacity(0.16), radius: 16, x: 0, y: 8)
        static let colored = ShadowStyle(color: Colors.primary.opacity(0.3), radius: 12, x: 0, y: 6)
    }
}

struct ShadowStyle {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

// MARK: - Gradient helpers
extension AppTheme.Colors {
    static let primaryGradient = LinearGradient(
        colors: [primary, primaryLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let backgroundGradient = LinearGradient(
        colors: [background, backgroundSecondary],
        startPoint: .top,
        endPoint: .bottom
    )

    static let readGradient = LinearGradient(
        colors: [Color(hex: "#6C5CE7"), Color(hex: "#A29BFE")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let writeGradient = LinearGradient(
        colors: [Color(hex: "#00B894"), Color(hex: "#55EFC4")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let drawGradient = LinearGradient(
        colors: [Color(hex: "#E17055"), Color(hex: "#FAB1A0")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let rewardGradient = LinearGradient(
        colors: [Color(hex: "#FFD700"), Color(hex: "#FFA500")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

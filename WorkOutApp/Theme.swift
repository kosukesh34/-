import SwiftUI

// MARK: - Color Extensions
extension Color {
    // Primary Colors
    static let primaryOrange = Color(red: 1.0, green: 0.45, blue: 0.0) // #FF7300
    static let primaryBlue = Color(red: 0.2, green: 0.4, blue: 0.8) // #3366CC
    static let primaryGreen = Color(red: 0.2, green: 0.7, blue: 0.4) // #33B366
    static let primaryRed = Color(red: 0.9, green: 0.3, blue: 0.3) // #E64D4D
    static let primaryPurple = Color(red: 0.6, green: 0.3, blue: 0.9) // #994DE6
    
    // Background Colors
    static let backgroundPrimary = Color(UIColor.systemBackground)
    static let backgroundSecondary = Color(UIColor.secondarySystemBackground)
    static let backgroundTertiary = Color(UIColor.tertiarySystemBackground)
    static let backgroundCard = Color(UIColor.systemBackground)
    
    // Text Colors
    static let textPrimary = Color(UIColor.label)
    static let textSecondary = Color(UIColor.secondaryLabel)
    static let textTertiary = Color(UIColor.tertiaryLabel)
    
    // Gray Scale
    static let gray100 = Color(red: 0.97, green: 0.97, blue: 0.97)
    static let gray200 = Color(red: 0.93, green: 0.93, blue: 0.93)
    static let gray300 = Color(red: 0.87, green: 0.87, blue: 0.87)
    static let gray400 = Color(red: 0.67, green: 0.67, blue: 0.67)
    static let gray500 = Color(red: 0.47, green: 0.47, blue: 0.47)
    static let gray600 = Color(red: 0.33, green: 0.33, blue: 0.33)
    static let gray700 = Color(red: 0.2, green: 0.2, blue: 0.2)
    static let gray800 = Color(red: 0.13, green: 0.13, blue: 0.13)
    static let gray900 = Color(red: 0.07, green: 0.07, blue: 0.07)
    
    // Semantic Colors
    static let success = Color.primaryGreen
    static let warning = Color(red: 1.0, green: 0.7, blue: 0.0) // #FFB300
    static let error = Color.primaryRed
    static let info = Color.primaryBlue
    
    // Shadow Colors
    static let shadowLight = Color.black.opacity(0.05)
    static let shadowMedium = Color.black.opacity(0.1)
    static let shadowDark = Color.black.opacity(0.15)
}

// MARK: - Typography
struct AppFont {
    // Display Fonts
    static let displayLarge = Font.system(size: 34, weight: .bold, design: .rounded)
    static let displayMedium = Font.system(size: 28, weight: .bold, design: .rounded)
    static let displaySmall = Font.system(size: 24, weight: .semibold, design: .rounded)
    
    // Headline Fonts
    static let headlineLarge = Font.system(size: 22, weight: .semibold, design: .rounded)
    static let headlineMedium = Font.system(size: 20, weight: .semibold, design: .rounded)
    static let headlineSmall = Font.system(size: 18, weight: .medium, design: .rounded)
    
    // Body Fonts
    static let bodyLarge = Font.system(size: 16, weight: .medium)
    static let bodyMedium = Font.system(size: 14, weight: .regular)
    static let bodySmall = Font.system(size: 12, weight: .regular)
    
    // Caption Fonts
    static let captionLarge = Font.system(size: 12, weight: .medium)
    static let captionMedium = Font.system(size: 11, weight: .regular)
    static let captionSmall = Font.system(size: 10, weight: .regular)
    
    // Button Fonts
    static let buttonLarge = Font.system(size: 16, weight: .semibold, design: .rounded)
    static let buttonMedium = Font.system(size: 14, weight: .semibold, design: .rounded)
    static let buttonSmall = Font.system(size: 12, weight: .medium, design: .rounded)
}

// MARK: - Spacing
struct AppSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
    static let xxxl: CGFloat = 64
}

// MARK: - Corner Radius
struct AppRadius {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let full: CGFloat = 999
}

// MARK: - Shadow Styles
struct AppShadow {
    static let light = Shadow(color: .shadowLight, radius: 2, x: 0, y: 1)
    static let medium = Shadow(color: .shadowMedium, radius: 8, x: 0, y: 4)
    static let large = Shadow(color: .shadowDark, radius: 16, x: 0, y: 8)
}

// Shadow modifier
extension View {
    func appShadow(_ style: Shadow) -> some View {
        self.shadow(color: style.color, radius: style.radius, x: style.x, y: style.y)
    }
}

struct Shadow {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

// MARK: - Animation Presets
struct AppAnimation {
    static let easeInOut = Animation.easeInOut(duration: 0.3)
    static let easeOut = Animation.easeOut(duration: 0.25)
    static let spring = Animation.spring(response: 0.6, dampingFraction: 0.8)
    static let bouncy = Animation.bouncy(duration: 0.6)
    static let quick = Animation.easeOut(duration: 0.15)
}

// MARK: - Theme Environment
class ThemeManager: ObservableObject {
    @Published var isDarkMode: Bool = false
    
    init() {
        // システムの外観設定を取得
        isDarkMode = UITraitCollection.current.userInterfaceStyle == .dark
    }
    
    func toggleTheme() {
        isDarkMode.toggle()
    }
}

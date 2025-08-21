import SwiftUI

// MARK: - Custom Button Styles
struct PrimaryButtonStyle: ButtonStyle {
    let color: Color
    let isDisabled: Bool
    
    init(color: Color = .primaryOrange, isDisabled: Bool = false) {
        self.color = color
        self.isDisabled = isDisabled
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.buttonMedium)
            .foregroundColor(.white)
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .fill(isDisabled ? Color.gray400 : color)
                    .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            )
            .appShadow(isDisabled ? AppShadow.light : AppShadow.medium)
            .animation(AppAnimation.quick, value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    let color: Color
    
    init(color: Color = .primaryOrange) {
        self.color = color
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.buttonMedium)
            .foregroundColor(color)
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .fill(color.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .stroke(color, lineWidth: 1)
                    )
                    .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            )
            .animation(AppAnimation.quick, value: configuration.isPressed)
    }
}

struct IconButtonStyle: ButtonStyle {
    let color: Color
    let size: CGFloat
    
    init(color: Color = .primaryOrange, size: CGFloat = 44) {
        self.color = color
        self.size = size
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: size * 0.4, weight: .medium))
            .foregroundColor(color)
            .frame(width: size, height: size)
            .background(
                Circle()
                    .fill(color.opacity(0.1))
                    .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            )
            .animation(AppAnimation.quick, value: configuration.isPressed)
    }
}

// MARK: - Modern Card View
struct ModernCard<Content: View>: View {
    let content: Content
    let padding: CGFloat
    let cornerRadius: CGFloat
    let shadowStyle: Shadow
    
    init(
        padding: CGFloat = AppSpacing.md,
        cornerRadius: CGFloat = AppRadius.lg,
        shadowStyle: Shadow = AppShadow.medium,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.shadowStyle = shadowStyle
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color.backgroundCard)
            )
            .appShadow(shadowStyle)
    }
}

// MARK: - Stats Card
struct StatsCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let trend: String?
    
    init(title: String, value: String, icon: String, color: Color, trend: String? = nil) {
        self.title = title
        self.value = value
        self.icon = icon
        self.color = color
        self.trend = trend
    }
    
    var body: some View {
        ModernCard {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                HStack {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(color)
                        .frame(width: 24, height: 24)
                    
                    Spacer()
                    
                    if let trend = trend {
                        Text(trend)
                            .font(AppFont.captionMedium)
                            .foregroundColor(trend.hasPrefix("+") ? .success : .error)
                            .padding(.horizontal, AppSpacing.xs)
                            .padding(.vertical, 2)
                            .background(
                                Capsule()
                                    .fill((trend.hasPrefix("+") ? Color.success : Color.error).opacity(0.1))
                            )
                    }
                }
                
                Text(value)
                    .font(AppFont.displaySmall)
                    .foregroundColor(.textPrimary)
                    .fontWeight(.bold)
                
                Text(title)
                    .font(AppFont.captionLarge)
                    .foregroundColor(.textSecondary)
            }
        }
    }
}

// MARK: - Progress Ring
struct ProgressRing: View {
    let progress: Double
    let color: Color
    let lineWidth: CGFloat
    let size: CGFloat
    
    init(progress: Double, color: Color = .primaryOrange, lineWidth: CGFloat = 8, size: CGFloat = 80) {
        self.progress = max(0, min(1, progress))
        self.color = color
        self.lineWidth = lineWidth
        self.size = size
    }
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: lineWidth)
            
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    color,
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .animation(AppAnimation.easeOut, value: progress)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Modern Tab Item
struct ModernTabItem: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let color: Color
    
    init(icon: String, title: String, isSelected: Bool, color: Color = .primaryOrange) {
        self.icon = icon
        self.title = title
        self.isSelected = isSelected
        self.color = color
    }
    
    var body: some View {
        VStack(spacing: AppSpacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(isSelected ? color : .textSecondary)
                .scaleEffect(isSelected ? 1.1 : 1.0)
                .animation(AppAnimation.spring, value: isSelected)
            
            Text(title)
                .font(AppFont.captionSmall)
                .foregroundColor(isSelected ? color : .textSecondary)
                .fontWeight(isSelected ? .semibold : .regular)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.xs)
    }
}

// MARK: - Modern Input Field
struct ModernTextField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    let icon: String?
    
    init(title: String, text: Binding<String>, placeholder: String, icon: String? = nil) {
        self.title = title
        self._text = text
        self.placeholder = placeholder
        self.icon = icon
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text(title)
                .font(AppFont.captionLarge)
                .foregroundColor(.textSecondary)
            
            HStack {
                if let icon = icon {
                    Image(systemName: icon)
                        .foregroundColor(.textTertiary)
                        .frame(width: 20)
                }
                
                TextField(placeholder, text: $text)
                    .font(AppFont.bodyMedium)
                    .textFieldStyle(PlainTextFieldStyle())
            }
            .padding(AppSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .fill(Color.backgroundSecondary)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .stroke(Color.gray300, lineWidth: 1)
                    )
            )
        }
    }
}

// MARK: - Floating Action Button
struct FloatingActionButton: View {
    let action: () -> Void
    let icon: String
    let color: Color
    
    init(icon: String = "plus", color: Color = .primaryOrange, action: @escaping () -> Void) {
        self.action = action
        self.icon = icon
        self.color = color
    }
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 56, height: 56)
                .background(
                    Circle()
                        .fill(color)
                        .appShadow(AppShadow.large)
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title: String
    let subtitle: String?
    let action: (() -> Void)?
    let actionTitle: String?
    
    init(title: String, subtitle: String? = nil, actionTitle: String? = nil, action: (() -> Void)? = nil) {
        self.title = title
        self.subtitle = subtitle
        self.action = action
        self.actionTitle = actionTitle
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppFont.headlineMedium)
                    .foregroundColor(.textPrimary)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(AppFont.captionLarge)
                        .foregroundColor(.textSecondary)
                }
            }
            
            Spacer()
            
            if let action = action, let actionTitle = actionTitle {
                Button(action: action) {
                    Text(actionTitle)
                        .font(AppFont.buttonSmall)
                        .foregroundColor(.primaryOrange)
                }
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }
}

// MARK: - Loading View
struct LoadingView: View {
    @State private var isAnimating = false
    let color: Color
    
    init(color: Color = .primaryOrange) {
        self.color = color
    }
    
    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            ProgressRing(progress: 1.0, color: color, size: 60)
                .rotationEffect(.degrees(isAnimating ? 360 : 0))
                .animation(
                    Animation.linear(duration: 1.0).repeatForever(autoreverses: false),
                    value: isAnimating
                )
                .onAppear {
                    isAnimating = true
                }
            
            Text("読み込み中...")
                .font(AppFont.bodyMedium)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.backgroundPrimary.opacity(0.8))
    }
}

// MARK: - Empty State View
struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    let actionTitle: String?
    let action: (() -> Void)?
    
    init(icon: String, title: String, message: String, actionTitle: String? = nil, action: (() -> Void)? = nil) {
        self.icon = icon
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }
    
    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            Image(systemName: icon)
                .font(.system(size: 64, weight: .thin))
                .foregroundColor(.textTertiary)
            
            VStack(spacing: AppSpacing.sm) {
                Text(title)
                    .font(AppFont.headlineMedium)
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text(message)
                    .font(AppFont.bodyMedium)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        }
        .padding(AppSpacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

import SwiftUI

// MARK: - Button Style Variants
enum DSButtonVariant {
    case primary    // Dark green filled
    case secondary  // Light surface filled
    case outlined   // Transparent with border
    case ghost      // Text only
    case danger     // Red filled
    case inverted   // Near-black filled
}

// MARK: - DS Button
struct DSButton: View {
    let title: String
    let variant: DSButtonVariant
    let action: () -> Void
    var icon: String? = nil
    var isFullWidth: Bool = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: DSSpacing.xs) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: DSIconSize.sm, weight: .semibold))
                }
                Text(title)
                    .font(.dsLabelL)
            }
            .padding(.horizontal, DSSpacing.lg)
            .padding(.vertical, DSSpacing.sm)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .background(backgroundForVariant)
            .foregroundColor(foregroundForVariant)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(borderForVariant, lineWidth: variant == .outlined ? 1.5 : 0)
            )
        }
        .buttonStyle(.plain)
    }

    private var backgroundForVariant: Color {
        switch variant {
        case .primary:   return .dsPrimaryDark
        case .secondary: return .dsSurface
        case .outlined:  return .clear
        case .ghost:     return .clear
        case .danger:    return .dsDanger
        case .inverted:  return .dsTextPrimary
        }
    }

    private var foregroundForVariant: Color {
        switch variant {
        case .primary:   return .white
        case .secondary: return .dsTextPrimary
        case .outlined:  return .dsPrimaryDark
        case .ghost:     return .dsPrimaryDark
        case .danger:    return .white
        case .inverted:  return .white
        }
    }

    private var borderForVariant: Color {
        switch variant {
        case .outlined: return .dsPrimaryDark
        default:        return .clear
        }
    }
}

// MARK: - Floating Action Button (NEW ENTRY)
struct DSFab: View {
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: DSSpacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: DSIconSize.sm, weight: .bold))
                Text(title)
                    .font(.dsLabelL)
            }
            .foregroundColor(.white)
            .padding(.horizontal, DSSpacing.lg)
            .padding(.vertical, DSSpacing.sm)
            .background(Color.dsPrimaryDark)
            .clipShape(Capsule())
            .dsElevatedShadow()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Icon Action Button (circular)
struct DSIconButton: View {
    let icon: String
    let style: Style
    let action: () -> Void

    enum Style { case primary, neutral, cancel }

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: DSIconSize.md, weight: .semibold))
                .foregroundColor(foreground)
                .frame(width: 44, height: 44)
                .background(background)
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }

    private var background: Color {
        switch style {
        case .primary: return .dsPrimaryDark
        case .neutral: return .dsTextPrimary
        case .cancel:  return .dsDanger
        }
    }

    private var foreground: Color { .white }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 16) {
        DSButton(title: "Primary", variant: .primary, action: {})
        DSButton(title: "Secondary", variant: .secondary, action: {})
        DSButton(title: "Outlined", variant: .outlined, action: {})
        DSButton(title: "Ghost", variant: .ghost, action: {})
        DSButton(title: "Danger", variant: .danger, action: {})
        DSFab(title: "NEW ENTRY", icon: "plus", action: {})
    }
    .padding()
    .background(Color.dsBackground)
}

import SwiftUI

// MARK: - Spacing Scale
enum DSSpacing {
    /// 4pt — hairline gap
    static let xxs: CGFloat = 4
    /// 8pt — tight spacing
    static let xs: CGFloat = 8
    /// 12pt — compact spacing
    static let sm: CGFloat = 12
    /// 16pt — standard spacing (default padding)
    static let md: CGFloat = 16
    /// 20pt — comfortable spacing
    static let lg: CGFloat = 20
    /// 24pt — section spacing
    static let xl: CGFloat = 24
    /// 32pt — large section gap
    static let xxl: CGFloat = 32
    /// 48pt — screen-level padding
    static let xxxl: CGFloat = 48
}

// MARK: - Corner Radius
enum DSRadius {
    /// 6pt — subtle rounding (chips, small elements)
    static let sm: CGFloat = 6
    /// 10pt — standard card radius
    static let md: CGFloat = 10
    /// 14pt — large card radius
    static let lg: CGFloat = 14
    /// 20pt — pill / badge radius
    static let pill: CGFloat = 20
    /// 100pt — full circle
    static let full: CGFloat = 100
}

// MARK: - Shadow
struct DSShadow {
    static let card = Shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 2)
    static let elevated = Shadow(color: Color.black.opacity(0.1), radius: 16, x: 0, y: 4)
    static let subtle = Shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 1)

    struct Shadow {
        let color: Color
        let radius: CGFloat
        let x: CGFloat
        let y: CGFloat
    }
}

// MARK: - View Modifier for Card Shadow
extension View {
    func dsCardShadow() -> some View {
        self.shadow(
            color: DSShadow.card.color,
            radius: DSShadow.card.radius,
            x: DSShadow.card.x,
            y: DSShadow.card.y
        )
    }

    func dsElevatedShadow() -> some View {
        self.shadow(
            color: DSShadow.elevated.color,
            radius: DSShadow.elevated.radius,
            x: DSShadow.elevated.x,
            y: DSShadow.elevated.y
        )
    }
}

// MARK: - Icon Size
enum DSIconSize {
    static let sm: CGFloat = 16
    static let md: CGFloat = 20
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
}

import SwiftUI

// MARK: - Font Names
// Headlines use Source Serif 4 (add font files to bundle to activate)
// Body & Labels use Plus Jakarta Sans (add font files to bundle to activate)
// Falls back to system serif / sans-serif if fonts are not bundled.

private enum FontName {
    static let serifRegular    = "SourceSerif4-Regular"
    static let serifSemiBold   = "SourceSerif4-SemiBold"
    static let serifBold       = "SourceSerif4-Bold"
    static let sansRegular     = "PlusJakartaSans-Regular"
    static let sansMedium      = "PlusJakartaSans-Medium"
    static let sansSemiBold    = "PlusJakartaSans-SemiBold"
    static let sansBold        = "PlusJakartaSans-Bold"
}

// MARK: - Font Helpers
extension Font {
    // MARK: Headline (Source Serif 4)
    /// H1 — large display serif, ~34pt
    static var dsH1: Font { serif(size: 34, name: FontName.serifBold) }
    /// H2 — section title serif, ~28pt
    static var dsH2: Font { serif(size: 28, name: FontName.serifSemiBold) }
    /// H3 — card title serif, ~22pt
    static var dsH3: Font { serif(size: 22, name: FontName.serifSemiBold) }
    /// H4 — small heading serif, ~18pt
    static var dsH4: Font { serif(size: 18, name: FontName.serifRegular) }

    // MARK: Body (Plus Jakarta Sans)
    /// Body L — large body text, ~17pt
    static var dsBodyL: Font { sans(size: 17, name: FontName.sansRegular) }
    /// Body M — default body text, ~15pt
    static var dsBodyM: Font { sans(size: 15, name: FontName.sansRegular) }
    /// Body S — small body / preview text, ~13pt
    static var dsBodyS: Font { sans(size: 13, name: FontName.sansRegular) }
    /// Caption — timestamps, metadata, ~12pt
    static var dsCaption: Font { sans(size: 12, name: FontName.sansRegular) }

    // MARK: Label (Plus Jakarta Sans)
    /// Label L — prominent label, ~15pt semibold
    static var dsLabelL: Font { sans(size: 15, name: FontName.sansSemiBold) }
    /// Label M — standard label, ~13pt semibold
    static var dsLabelM: Font { sans(size: 13, name: FontName.sansSemiBold) }
    /// Label S — small label / badge text, ~12pt medium
    static var dsLabelS: Font { sans(size: 12, name: FontName.sansMedium) }
    /// Label XS — micro label, ~11pt medium
    static var dsLabelXS: Font { sans(size: 11, name: FontName.sansMedium) }

    // MARK: - Private Helpers
    private static func serif(size: CGFloat, name: String) -> Font {
        .custom(name, size: size)
    }

    private static func sans(size: CGFloat, name: String) -> Font {
        .custom(name, size: size)
    }
}

// MARK: - View Modifier Convenience
extension View {
    func dsH1Style(color: Color = .dsTextPrimary) -> some View {
        self.font(.dsH1).foregroundColor(color)
    }
    func dsH2Style(color: Color = .dsTextPrimary) -> some View {
        self.font(.dsH2).foregroundColor(color)
    }
    func dsH3Style(color: Color = .dsTextPrimary) -> some View {
        self.font(.dsH3).foregroundColor(color)
    }
    func dsH4Style(color: Color = .dsTextPrimary) -> some View {
        self.font(.dsH4).foregroundColor(color)
    }
    func dsBodyStyle(color: Color = .dsTextPrimary) -> some View {
        self.font(.dsBodyM).foregroundColor(color)
    }
    func dsCaptionStyle(color: Color = .dsTextSecondary) -> some View {
        self.font(.dsCaption).foregroundColor(color)
    }
    func dsLabelStyle(color: Color = .dsTextPrimary) -> some View {
        self.font(.dsLabelM).foregroundColor(color)
    }
}

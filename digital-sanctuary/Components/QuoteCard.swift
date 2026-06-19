import SwiftUI

// MARK: - Quote Card
struct QuoteCard: View {
    let quote: String
    var attribution: String? = nil
    var subtext: String? = nil
    var backgroundColor: Color = .dsSurfaceSecondary

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            // Opening quotation mark
            Text("\u{201C}")
                .font(.system(size: 48, weight: .bold, design: .serif))
                .foregroundColor(.dsSecondary)
                .padding(.bottom, -DSSpacing.lg)

            Text(quote)
                .font(.dsH4)
                .foregroundColor(.dsTextPrimary)
                .italic()
                .fixedSize(horizontal: false, vertical: true)

            if let attribution {
                Text("— \(attribution)")
                    .font(.dsBodyS)
                    .foregroundColor(.dsTextSecondary)
                    .padding(.top, DSSpacing.xxs)
            }

            if let subtext {
                DSSubtleDivider()
                    .padding(.vertical, DSSpacing.xxs)
                Text(subtext)
                    .font(.dsCaption)
                    .foregroundColor(.dsTextSecondary)
            }
        }
        .padding(DSSpacing.lg)
        .background(backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: DSRadius.lg, style: .continuous))
        .dsCardShadow()
    }
}

// MARK: - Daily Featured Quote (Timeline top card)
struct FeaturedQuoteCard: View {
    let quote: String
    let attribution: String

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.md) {
            Text("\u{201C}")
                .font(.system(size: 56, weight: .bold, design: .serif))
                .foregroundColor(.dsSecondary.opacity(0.8))
                .padding(.bottom, -DSSpacing.xl)

            Text(quote)
                .font(.dsH3)
                .foregroundColor(.dsTextPrimary)
                .italic()
                .fixedSize(horizontal: false, vertical: true)

            Text("— \(attribution)")
                .font(.dsBodyS)
                .foregroundColor(.dsTextSecondary)
        }
        .padding(DSSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.dsSurfaceSecondary)
        .clipShape(RoundedRectangle(cornerRadius: DSRadius.lg, style: .continuous))
        .dsCardShadow()
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 16) {
        FeaturedQuoteCard(
            quote: "The soul usually knows what to do to heal itself. The challenge is to silence the mind.",
            attribution: "Caroline Myss"
        )
        QuoteCard(
            quote: "The quieter you become, the more you are able to hear.",
            subtext: "Suggested focus for tomorrow: Mindful Silence"
        )
    }
    .padding()
    .background(Color.dsBackground)
}

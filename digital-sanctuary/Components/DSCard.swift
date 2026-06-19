import SwiftUI

// MARK: - Base Card Container
struct DSCard<Content: View>: View {
    let content: Content
    var backgroundColor: Color = .dsSurface
    var padding: CGFloat = DSSpacing.md

    init(backgroundColor: Color = .dsSurface,
         padding: CGFloat = DSSpacing.md,
         @ViewBuilder content: () -> Content) {
        self.backgroundColor = backgroundColor
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: DSRadius.lg, style: .continuous))
            .dsCardShadow()
    }
}

// MARK: - Section Header Label
struct DSSectionHeader: View {
    let title: String

    var body: some View {
        Text(title.uppercased())
            .font(.dsLabelXS)
            .foregroundColor(.dsTextSecondary)
            .tracking(1.2)
    }
}

// MARK: - Divider Styles
struct DSPrimaryDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.dsBorder)
            .frame(height: 1)
    }
}

struct DSSubtleDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.dsBorderSubtle)
            .frame(height: 1)
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 16) {
        DSCard {
            VStack(alignment: .leading, spacing: 8) {
                DSSectionHeader(title: "Writing Streak")
                Text("12 Days")
                    .font(.dsH2)
                    .foregroundColor(.dsTextPrimary)
            }
        }
        DSCard(backgroundColor: .dsPrimaryDark) {
            Text("Dark card")
                .foregroundColor(.white)
        }
    }
    .padding()
    .background(Color.dsBackground)
}

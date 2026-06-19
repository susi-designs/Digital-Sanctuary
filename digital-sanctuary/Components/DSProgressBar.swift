import SwiftUI

// MARK: - Labeled Progress Bar
struct DSProgressBar: View {
    let label: String
    let value: Double   // 0.0 – 1.0
    var showPercentage: Bool = true
    var trackColor: Color = .dsBorderSubtle
    var fillColor: Color = .dsPrimaryDark
    var height: CGFloat = 6

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xxs) {
            HStack {
                Text(label)
                    .font(.dsLabelM)
                    .foregroundColor(.dsTextPrimary)
                Spacer()
                if showPercentage {
                    Text("\(Int(value * 100))%")
                        .font(.dsLabelS)
                        .foregroundColor(.dsTextSecondary)
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: DSRadius.full)
                        .fill(trackColor)
                        .frame(height: height)

                    RoundedRectangle(cornerRadius: DSRadius.full)
                        .fill(fillColor)
                        .frame(width: geo.size.width * CGFloat(min(max(value, 0), 1)), height: height)
                        .animation(.easeInOut(duration: 0.6), value: value)
                }
            }
            .frame(height: height)
        }
    }
}

// MARK: - Writing Streak Card
struct WritingStreakCard: View {
    let days: Int
    let message: String

    var body: some View {
        DSCard(backgroundColor: .dsPrimaryDark) {
            VStack(alignment: .leading, spacing: DSSpacing.sm) {
                DSSectionHeader(title: "Writing Streak")
                    .foregroundColor(.white.opacity(0.7))

                Text("\(days) Days")
                    .font(.dsH1)
                    .foregroundColor(.white)

                HStack(alignment: .top, spacing: DSSpacing.sm) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: DSIconSize.md))
                        .foregroundColor(.dsPrimaryLight)

                    Text(message)
                        .font(.dsBodyS)
                        .foregroundColor(.white.opacity(0.85))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(DSSpacing.sm)
                .background(Color.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: DSRadius.md, style: .continuous))
            }
        }
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 20) {
        DSProgressBar(label: "Consistency", value: 0.80)
        DSProgressBar(label: "Depth of Reflection", value: 0.65, fillColor: .dsSecondary)
        WritingStreakCard(days: 12, message: "Consistency is the bridge between your thoughts and clarity.")
    }
    .padding()
    .background(Color.dsBackground)
}

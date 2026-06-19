import SwiftUI

// MARK: - Mood Badge (pill tag on entry cards)
struct MoodBadge: View {
    let mood: String
    var style: Style = .filled

    enum Style { case filled, outlined }

    var body: some View {
        Text(mood)
            .font(.dsLabelS)
            .foregroundColor(foregroundColor)
            .padding(.horizontal, DSSpacing.sm)
            .padding(.vertical, DSSpacing.xxs)
            .background(backgroundColor)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(style == .outlined ? Color.dsPrimaryDark.opacity(0.4) : Color.clear, lineWidth: 1)
            )
    }

    private var backgroundColor: Color {
        switch style {
        case .filled:   return Color.dsPrimaryXLight
        case .outlined: return Color.clear
        }
    }

    private var foregroundColor: Color {
        Color.dsPrimaryDark
    }
}

// MARK: - Mood Picker Row (Compose screen)
struct MoodPickerRow: View {
    @Binding var selectedMood: String
    @State private var showCustomInput = false
    @State private var customMoodText = ""

    private let presetMoods = ["Calm", "Grateful", "Pensive", "Productive"]

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            DSSectionHeader(title: "How are you feeling?")

            FlowLayout(spacing: DSSpacing.xs) {
                ForEach(presetMoods, id: \.self) { mood in
                    MoodChip(
                        title: mood,
                        isSelected: selectedMood == mood,
                        onTap: { selectedMood = selectedMood == mood ? "" : mood }
                    )
                }

                // + Custom chip
                if showCustomInput {
                    HStack(spacing: DSSpacing.xxs) {
                        TextField("Type mood...", text: $customMoodText)
                            .font(.dsLabelS)
                            .foregroundColor(.dsTextPrimary)
                            .frame(maxWidth: 100)
                            .submitLabel(.done)
                            .onSubmit {
                                if !customMoodText.isEmpty {
                                    selectedMood = customMoodText
                                }
                                showCustomInput = false
                            }
                    }
                    .padding(.horizontal, DSSpacing.sm)
                    .padding(.vertical, DSSpacing.xxs)
                    .background(Color.dsSurface)
                    .clipShape(Capsule())
                } else {
                    Button {
                        showCustomInput = true
                    } label: {
                        HStack(spacing: DSSpacing.xxs) {
                            Image(systemName: "plus")
                                .font(.system(size: 11, weight: .semibold))
                            Text("Custom")
                                .font(.dsLabelS)
                        }
                        .foregroundColor(.dsTextSecondary)
                        .padding(.horizontal, DSSpacing.sm)
                        .padding(.vertical, DSSpacing.xxs)
                        .background(Color.dsSurface)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

// MARK: - Mood Chip (selectable pill)
private struct MoodChip: View {
    let title: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(title)
                .font(.dsLabelS)
                .foregroundColor(isSelected ? .white : .dsTextPrimary)
                .padding(.horizontal, DSSpacing.sm)
                .padding(.vertical, DSSpacing.xxs)
                .background(isSelected ? Color.dsPrimaryDark : Color.dsSurface)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Flow Layout (wrapping HStack)
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.replacingUnspecifiedDimensions().width, subviews: subviews, spacing: spacing)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, frame) in result.frames.enumerated() {
            subviews[index].place(at: CGPoint(x: frame.minX + bounds.minX, y: frame.minY + bounds.minY), proposal: ProposedViewSize(frame.size))
        }
    }

    struct FlowResult {
        var frames: [CGRect] = []
        var size: CGSize = .zero

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var lineHeight: CGFloat = 0
            var maxX: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                if x + size.width > maxWidth, x > 0 {
                    y += lineHeight + spacing
                    x = 0
                    lineHeight = 0
                }
                frames.append(CGRect(x: x, y: y, width: size.width, height: size.height))
                x += size.width + spacing
                lineHeight = max(lineHeight, size.height)
                maxX = max(maxX, x - spacing)
            }
            self.size = CGSize(width: maxX, height: y + lineHeight)
        }
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 16) {
        HStack {
            MoodBadge(mood: "Peaceful")
            MoodBadge(mood: "Refreshed")
            MoodBadge(mood: "Creative")
        }
        MoodPickerRow(selectedMood: .constant("Calm"))
    }
    .padding()
    .background(Color.dsBackground)
}

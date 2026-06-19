import SwiftUI

// MARK: - Theme Word
struct ThemeWord: Identifiable {
    let id = UUID()
    let word: String
    let weight: Double  // 0.0–1.0, larger = more prominent
    let isHighlighted: Bool
}

// MARK: - Word Cloud View
struct WordCloudView: View {
    let words: [ThemeWord]

    var body: some View {
        FlowLayout(spacing: DSSpacing.sm) {
            ForEach(words) { word in
                Text(word.word)
                    .font(fontForWeight(word.weight))
                    .foregroundColor(word.isHighlighted ? .dsPrimaryDark : .dsTextSecondary)
                    .opacity(opacityForWeight(word.weight))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func fontForWeight(_ weight: Double) -> Font {
        switch weight {
        case 0.8...: return .dsH2
        case 0.6..<0.8: return .dsH3
        case 0.4..<0.6: return .dsH4
        case 0.2..<0.4: return .dsBodyL
        default: return .dsBodyM
        }
    }

    private func opacityForWeight(_ weight: Double) -> Double {
        max(0.5, weight)
    }
}

// MARK: - Build theme words from entries
func buildThemeWords(from entries: [JournalEntry]) -> [ThemeWord] {
    // Extract words from all entry bodies, excluding stop words
    let stopWords: Set<String> = ["the", "a", "an", "and", "or", "but", "in", "on", "at",
                                   "to", "for", "of", "with", "i", "it", "is", "was", "my",
                                   "me", "this", "that", "had", "have", "be", "been", "by",
                                   "so", "up", "do", "did", "not", "are", "were", "from"]

    var wordFrequency: [String: Int] = [:]
    for entry in entries {
        let text = ((entry.title ?? "") + " " + (entry.body ?? "")).lowercased()
        let words = text.components(separatedBy: .whitespacesAndNewlines.union(.punctuationCharacters))
        for word in words where word.count > 3 && !stopWords.contains(word) {
            wordFrequency[word.capitalized, default: 0] += 1
        }
    }

    let maxFreq = Double(wordFrequency.values.max() ?? 1)
    let topWords = wordFrequency.sorted { $0.value > $1.value }.prefix(12)

    return topWords.enumerated().map { index, pair in
        ThemeWord(
            word: pair.key,
            weight: Double(pair.value) / maxFreq,
            isHighlighted: index < 3
        )
    }
}

// MARK: - Static sample words for preview
let sampleThemeWords: [ThemeWord] = [
    ThemeWord(word: "Growth",      weight: 1.0,  isHighlighted: true),
    ThemeWord(word: "Balance",     weight: 0.7,  isHighlighted: false),
    ThemeWord(word: "Morning Sun", weight: 0.5,  isHighlighted: false),
    ThemeWord(word: "Peace",       weight: 0.95, isHighlighted: true),
    ThemeWord(word: "Routine",     weight: 0.35, isHighlighted: false),
    ThemeWord(word: "Gratitude",   weight: 0.4,  isHighlighted: false),
    ThemeWord(word: "Work",        weight: 0.3,  isHighlighted: false),
    ThemeWord(word: "Creative",    weight: 0.55, isHighlighted: false),
    ThemeWord(word: "Quietude",    weight: 0.45, isHighlighted: false),
]

// MARK: - Preview
#Preview {
    WordCloudView(words: sampleThemeWords)
        .padding()
        .background(Color.dsBackground)
}

import SwiftUI
import Charts

// MARK: - Mood data point
struct MoodDataPoint: Identifiable {
    let id = UUID()
    let day: String
    let score: Double  // 1–5 scale derived from mood label
}

// MARK: - Mood Trend Chart (Swift Charts)
struct MoodTrendChart: View {
    let dataPoints: [MoodDataPoint]

    var body: some View {
        Chart(dataPoints) { point in
            BarMark(
                x: .value("Day", point.day),
                y: .value("Mood", point.score)
            )
            .foregroundStyle(
                LinearGradient(
                    colors: [.dsPrimaryDark, .dsPrimaryLight],
                    startPoint: .bottom,
                    endPoint: .top
                )
            )
            .cornerRadius(4)
        }
        .chartYScale(domain: 0...5)
        .chartXAxis {
            AxisMarks(values: .automatic) { _ in
                AxisValueLabel()
                    .font(.dsCaption)
                    .foregroundStyle(Color.dsTextTertiary)
            }
        }
        .chartYAxis(.hidden)
        .frame(height: 100)
    }
}

// MARK: - Helpers
extension Mood {
    /// Numeric score for chart display
    var score: Double {
        switch self {
        case .grateful:   return 5.0
        case .refreshed:  return 4.5
        case .peaceful:   return 4.0
        case .calm:       return 3.5
        case .creative:   return 3.5
        case .productive: return 3.0
        case .pensive:    return 2.0
        }
    }
}

func buildWeeklyMoodData(from entries: [JournalEntry]) -> [MoodDataPoint] {
    let days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    let calendar = Calendar.current
    let today = Date()

    return days.enumerated().map { index, day in
        let targetDate = calendar.date(byAdding: .day, value: index - 6, to: today) ?? today
        let dayEntries = entries.filter { calendar.isDate($0.date, inSameDayAs: targetDate) }
        let avgScore: Double
        if dayEntries.isEmpty {
            avgScore = 0
        } else {
            let scores = dayEntries.compactMap { Mood(rawValue: $0.mood ?? "") }.map { $0.score }
            avgScore = scores.isEmpty ? 2.5 : scores.reduce(0, +) / Double(scores.count)
        }
        return MoodDataPoint(day: day, score: avgScore)
    }
}

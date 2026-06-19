import SwiftUI
import Charts

// MARK: - Insights View
struct InsightsView: View {
    @FetchRequest(
        fetchRequest: JournalEntry.timelineFetchRequest(),
        animation: .default
    )
    private var entries: FetchedResults<JournalEntry>

    @AppStorage("writingStreakDays") private var writingStreakDays: Int = 12

    private let insightQuote = (
        text: "The quieter you become, the more you are able to hear.",
        focus: "Suggested focus for tomorrow: Mindful Silence"
    )

    var body: some View {
        ZStack {
            Color.dsBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                DSAppHeader()
                DSPrimaryDivider()

                ScrollView {
                    LazyVStack(alignment: .leading, spacing: DSSpacing.lg) {
                        weeklyReflectionHeader
                        moodTrendsSection
                        writingStreakSection
                        commonThemesSection
                        insightQuoteSection
                        milestoneProgressSection
                        landscapeImageSection
                    }
                    .padding(DSSpacing.md)
                    .padding(.bottom, DSSpacing.xxl)
                }
            }
        }
    }

    // MARK: - Weekly Reflection Header
    private var weeklyReflectionHeader: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            Text("Weekly Reflection")
                .font(.dsH2)
                .foregroundColor(.dsTextPrimary)
            Text("Your thoughts have been leaning towards growth and gratitude this week. Here is a summary of your internal landscape.")
                .font(.dsBodyM)
                .foregroundColor(.dsTextSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Mood Trends Section
    private var moodTrendsSection: some View {
        DSCard {
            VStack(alignment: .leading, spacing: DSSpacing.sm) {
                HStack {
                    DSSectionHeader(title: "Emotional Landscape")
                    Spacer()
                }
                HStack {
                    Text("Mood Trends")
                        .font(.dsH4)
                        .foregroundColor(.dsTextPrimary)
                    Spacer()
                    Text("This Week")
                        .font(.dsLabelXS)
                        .foregroundColor(.dsPrimaryDark)
                        .padding(.horizontal, DSSpacing.sm)
                        .padding(.vertical, DSSpacing.xxs)
                        .background(Color.dsPrimaryXLight)
                        .clipShape(Capsule())
                }

                MoodTrendChart(dataPoints: buildWeeklyMoodData(from: Array(entries)))
            }
        }
    }

    // MARK: - Writing Streak
    private var writingStreakSection: some View {
        WritingStreakCard(
            days: writingStreakDays,
            message: "Consistency is the bridge between your thoughts and clarity."
        )
    }

    // MARK: - Common Themes
    private var commonThemesSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            DSSectionHeader(title: "Common Themes")
            Text("What's on your mind?")
                .font(.dsH4)
                .foregroundColor(.dsTextPrimary)

            let words = entries.isEmpty ? sampleThemeWords : buildThemeWords(from: Array(entries))
            WordCloudView(words: words)
        }
    }

    // MARK: - Insight Quote
    private var insightQuoteSection: some View {
        QuoteCard(
            quote: insightQuote.text,
            subtext: insightQuote.focus
        )
    }

    // MARK: - Milestone Progress
    private var milestoneProgressSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.md) {
            Text("Milestone Progress")
                .font(.dsH3)
                .foregroundColor(.dsTextPrimary)

            Text("You are 80% of the way to completing your '30 Days of Reflection' goal. This journey is helping you build a deeper connection with yourself.")
                .font(.dsBodyS)
                .foregroundColor(.dsTextSecondary)
                .fixedSize(horizontal: false, vertical: true)

            DSProgressBar(label: "Consistency", value: 0.80)
            DSProgressBar(label: "Depth of Reflection", value: 0.65, fillColor: .dsSecondary)
        }
    }

    // MARK: - Landscape Image
    private var landscapeImageSection: some View {
        Image(systemName: "photo")
            .resizable()
            .scaledToFill()
            .frame(maxWidth: .infinity)
            .frame(height: 180)
            .background(Color.dsTertiary)
            .clipShape(RoundedRectangle(cornerRadius: DSRadius.lg))
            .overlay(
                // Placeholder — real app would use an asset or user photo
                VStack {
                    Image(systemName: "mountain.2.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.dsPrimaryDark.opacity(0.3))
                    Text("Your sanctuary landscape")
                        .font(.dsCaption)
                        .foregroundColor(.dsTextTertiary)
                }
            )
    }
}

// MARK: - Preview
#Preview {
    InsightsView()
        .environment(\.managedObjectContext, PersistenceController.previewWithEntries.container.viewContext)
}

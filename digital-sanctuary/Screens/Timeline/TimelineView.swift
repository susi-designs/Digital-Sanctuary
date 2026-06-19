import SwiftUI
import CoreData

// MARK: - Timeline View
struct TimelineView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        fetchRequest: JournalEntry.timelineFetchRequest(),
        animation: .default
    )
    private var entries: FetchedResults<JournalEntry>

    @State private var showCompose = false
    @State private var entryToEdit: JournalEntry? = nil

    // Sample quotes — in production, these could be stored or fetched
    private let featuredQuote = (
        text: "The soul usually knows what to do to heal itself. The challenge is to silence the mind.",
        author: "Caroline Myss"
    )

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.dsBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                DSAppHeader()
                DSPrimaryDivider()

                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        // Greeting + quote
                        headerSection

                        // Mood chart widget
                        moodChartWidget
                            .padding(.horizontal, DSSpacing.md)
                            .padding(.bottom, DSSpacing.lg)

                        // Journal entries grouped by date
                        entriesSection

                        // Discover older memories
                        if !entries.isEmpty {
                            discoverButton
                                .padding(.bottom, 100) // Space for FAB
                        }
                    }
                }
            }

            // Floating Action Button
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    DSFab(title: "NEW ENTRY", icon: "plus") {
                        entryToEdit = nil
                        showCompose = true
                    }
                    .padding(.trailing, DSSpacing.lg)
                    .padding(.bottom, DSSpacing.xxl)
                }
            }
        }
        .sheet(isPresented: $showCompose) {
            ComposeView(entryToEdit: entryToEdit)
        }
        .sheet(item: $entryToEdit) { entry in
            ComposeView(entryToEdit: entry)
        }
    }

    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.md) {
            // Greeting
            VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                Text("Good Morning, Elena")
                    .font(.dsH2)
                    .foregroundColor(.dsTextPrimary)
                Text("Your sanctuary awaits. Take a moment to breathe and reflect on the beauty of your journey today.")
                    .font(.dsBodyM)
                    .foregroundColor(.dsTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Featured quote
            FeaturedQuoteCard(quote: featuredQuote.text, attribution: featuredQuote.author)

            // Weekly mood mini chart
            weeklyMoodSummary
        }
        .padding(DSSpacing.md)
    }

    // MARK: - Weekly Mood Summary
    private var weeklyMoodSummary: some View {
        DSCard {
            VStack(alignment: .leading, spacing: DSSpacing.sm) {
                DSSectionHeader(title: "Your Weekly Mood")
                WeeklyMoodBar(entries: Array(entries))
            }
        }
    }

    // MARK: - Mood Chart Widget (compact)
    private var moodChartWidget: some View {
        EmptyView() // Expanded version lives in Insights; compact version embedded above
    }

    // MARK: - Entries Section
    private var entriesSection: some View {
        let grouped = groupedEntries()
        return ForEach(grouped, id: \.0) { section, sectionEntries in
            VStack(alignment: .leading, spacing: DSSpacing.sm) {
                Text(section)
                    .font(.dsLabelM)
                    .foregroundColor(.dsTextSecondary)
                    .padding(.horizontal, DSSpacing.md)
                    .padding(.top, DSSpacing.md)

                ForEach(sectionEntries) { entry in
                    EntryRowView(entry: entry, onEdit: {
                        entryToEdit = entry
                    })
                    .padding(.horizontal, DSSpacing.md)
                }
            }
        }
    }

    // MARK: - Discover Button
    private var discoverButton: some View {
        HStack {
            Spacer()
            Button {
                // scroll to bottom / load more
            } label: {
                Text("Discover Older Memories")
                    .font(.dsLabelM)
                    .foregroundColor(.dsTextSecondary)
                    .padding(.horizontal, DSSpacing.lg)
                    .padding(.vertical, DSSpacing.sm)
                    .background(Color.dsSurface)
                    .clipShape(Capsule())
                    .dsCardShadow()
            }
            .buttonStyle(.plain)
            Spacer()
        }
        .padding(.vertical, DSSpacing.lg)
    }

    // MARK: - Grouping Helper
    private func groupedEntries() -> [(String, [JournalEntry])] {
        let groups = Dictionary(grouping: entries) { $0.sectionDateString }
        return groups.sorted { lhs, rhs in
            let lhsDate = entries.first(where: { $0.sectionDateString == lhs.key })?.date ?? Date.distantPast
            let rhsDate = entries.first(where: { $0.sectionDateString == rhs.key })?.date ?? Date.distantPast
            return lhsDate > rhsDate
        }
    }
}

// MARK: - Weekly Mood Bar (compact chart)
struct WeeklyMoodBar: View {
    let entries: [JournalEntry]
    private let days = ["M", "T", "W", "T", "F", "S", "S"]

    var body: some View {
        HStack(alignment: .bottom, spacing: DSSpacing.xs) {
            ForEach(Array(days.enumerated()), id: \.offset) { index, day in
                VStack(spacing: DSSpacing.xxs) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(barColor(for: index))
                        .frame(width: 24, height: barHeight(for: index))
                    Text(day)
                        .font(.dsCaption)
                        .foregroundColor(.dsTextTertiary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 70)
    }

    private func barHeight(for index: Int) -> CGFloat {
        // Simplified: random-ish heights based on entries; real impl would use mood scores
        let heights: [CGFloat] = [30, 45, 38, 55, 42, 50, 35]
        return heights[index % heights.count]
    }

    private func barColor(for index: Int) -> Color {
        index == 4 ? .dsPrimaryDark : .dsPrimaryLight // Highlight "today" (Friday = index 4)
    }
}

// MARK: - Preview
#Preview {
    TimelineView()
        .environment(\.managedObjectContext, PersistenceController.previewWithEntries.container.viewContext)
}

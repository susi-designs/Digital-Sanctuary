import Foundation
import CoreData

// MARK: - Mood Type
enum Mood: String, CaseIterable, Identifiable {
    case calm       = "Calm"
    case grateful   = "Grateful"
    case pensive    = "Pensive"
    case productive = "Productive"
    case refreshed  = "Refreshed"
    case peaceful   = "Peaceful"
    case creative   = "Creative"

    var id: String { rawValue }

    /// Emoji associated with the mood for visual display
    var emoji: String {
        switch self {
        case .calm:       return "🌿"
        case .grateful:   return "✨"
        case .pensive:    return "🌙"
        case .productive: return "⚡️"
        case .refreshed:  return "💧"
        case .peaceful:   return "☀️"
        case .creative:   return "🎨"
        }
    }
}

// MARK: - JournalEntry Helpers
extension JournalEntry {

    /// Convenience initializer that sets default values
    convenience init(context: NSManagedObjectContext, title: String = "", body: String = "", mood: String = "") {
        self.init(context: context)
        self.id = UUID()
        self.date = Date()
        self.title = title
        self.body = body
        self.mood = mood
        self.wordCount = 0
        self.isIncognito = false
    }

    /// Typed mood accessor
    var moodEnum: Mood? {
        guard let mood else { return nil }
        return Mood(rawValue: mood)
    }

    /// Computed word count from body text
    var computedWordCount: Int {
        guard let body, !body.isEmpty else { return 0 }
        return body.split { $0.isWhitespace }.count
    }

    /// Formatted date string for section headers
    var sectionDateString: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today, \(date.formatted(.dateTime.month(.abbreviated).day()))"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday, \(date.formatted(.dateTime.month(.abbreviated).day()))"
        } else {
            return date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
        }
    }

    /// Formatted time string for entry cards
    var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "hh:mm a"
        return formatter.string(from: date)
    }

    /// Body preview — first ~120 characters
    var bodyPreview: String {
        guard let body, !body.isEmpty else { return "" }
        let trimmed = body.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.count > 120 ? String(trimmed.prefix(120)) + "..." : trimmed
    }
}

// MARK: - FetchRequest Helpers
extension JournalEntry {
    static func timelineFetchRequest() -> NSFetchRequest<JournalEntry> {
        let request = NSFetchRequest<JournalEntry>(entityName: "JournalEntry")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \JournalEntry.date, ascending: false)]
        return request
    }
}

// MARK: - Preview Sample Data
extension PersistenceController {
    @MainActor
    static var previewWithEntries: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let ctx = controller.container.viewContext

        let samples: [(String, String, String, TimeInterval)] = [
            ("Quiet moments with Jasmine tea",
             "Today started with a soft drizzle outside. I sat by the window, watching the droplets race down the glass while holding a warm cup. Everything felt slower, softer.",
             "Peaceful", -3600),

            ("Forest walk at dusk",
             "The light through the trees was almost magical. Every breath felt cleaner, every step lighter. I need to make this a habit.",
             "Refreshed", -90000),

            ("Ideas for the project",
             "Sketched out some initial thoughts for the Digital Sanctuary interface. Feeling excited about the direction.",
             "Creative", -86400),
        ]

        for (title, body, mood, offset) in samples {
            let entry = JournalEntry(context: ctx)
            entry.id = UUID()
            entry.title = title
            entry.body = body
            entry.mood = mood
            entry.date = Date().addingTimeInterval(offset)
            entry.wordCount = Int32(body.split { $0.isWhitespace }.count)
            entry.isIncognito = false
        }

        try? ctx.save()
        return controller
    }()
}

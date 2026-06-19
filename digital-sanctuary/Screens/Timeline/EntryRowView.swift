import SwiftUI

// MARK: - Entry Row Card
struct EntryRowView: View {
    let entry: JournalEntry
    var onEdit: (() -> Void)? = nil

    @AppStorage("incognitoMode") private var incognitoMode: Bool = false

    var body: some View {
        DSCard(backgroundColor: .dsSurface) {
            VStack(alignment: .leading, spacing: DSSpacing.sm) {
                // Mood badge + timestamp
                HStack {
                    if let mood = entry.mood, !mood.isEmpty {
                        MoodBadge(mood: mood)
                    }
                    Spacer()
                    Text(entry.timeString)
                        .font(.dsCaption)
                        .foregroundColor(.dsTextSecondary)
                }

                // Title
                if let title = entry.title, !title.isEmpty {
                    Text(title)
                        .font(.dsH4)
                        .foregroundColor(.dsTextPrimary)
                        .lineLimit(2)
                }

                // Body preview — hidden in incognito mode
                if !incognitoMode {
                    if let preview = entry.bodyPreview as String?, !preview.isEmpty {
                        Text(preview)
                            .font(.dsBodyS)
                            .foregroundColor(.dsTextSecondary)
                            .lineLimit(3)
                    }

                    // Hero image if available
                    if let imageData = entry.imageData, let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity)
                            .frame(height: 160)
                            .clipShape(RoundedRectangle(cornerRadius: DSRadius.md, style: .continuous))
                    }
                } else {
                    Text("Entry hidden in incognito mode")
                        .font(.dsBodyS)
                        .foregroundColor(.dsTextTertiary)
                        .italic()
                }

                // Action row
                DSSubtleDivider()

                HStack(spacing: DSSpacing.md) {
                    Button {
                        onEdit?()
                    } label: {
                        Label("Edit", systemImage: "pencil")
                            .font(.dsLabelS)
                            .foregroundColor(.dsTextSecondary)
                    }
                    .buttonStyle(.plain)

                    Button {
                        shareEntry()
                    } label: {
                        Label("Share", systemImage: "square.and.arrow.up")
                            .font(.dsLabelS)
                            .foregroundColor(.dsTextSecondary)
                    }
                    .buttonStyle(.plain)

                    Spacer()
                }
            }
        }
    }

    private func shareEntry() {
        guard let title = entry.title, let body = entry.body else { return }
        let text = "\(title)\n\n\(body)"
        let av = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = scene.windows.first,
           let vc = window.rootViewController {
            vc.present(av, animated: true)
        }
    }
}

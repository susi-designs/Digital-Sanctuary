import SwiftUI
import PhotosUI

// MARK: - Compose View
struct ComposeView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    var entryToEdit: JournalEntry? = nil

    @State private var title: String = ""
    @State private var body: String = ""
    @State private var selectedMood: String = ""
    @State private var selectedPhoto: PhotosPickerItem? = nil
    @State private var imageData: Data? = nil
    @State private var isSaving: Bool = false
    @State private var autoSaveTask: Task<Void, Never>? = nil
    @State private var wordCount: Int = 0
    @State private var isAutoSaving: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.dsBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Metadata row
                    HStack {
                        Text(formattedDate)
                            .font(.dsCaption)
                            .foregroundColor(.dsTextSecondary)
                        Text("•")
                            .foregroundColor(.dsTextTertiary)
                        Text("\(wordCount) words")
                            .font(.dsCaption)
                            .foregroundColor(.dsTextSecondary)
                        Spacer()
                    }
                    .padding(.horizontal, DSSpacing.md)
                    .padding(.top, DSSpacing.sm)
                    .padding(.bottom, DSSpacing.xs)

                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            // Title field
                            TextField("Title your reflection...", text: $title, axis: .vertical)
                                .font(.dsH3)
                                .foregroundColor(.dsTextPrimary)
                                .tint(.dsPrimaryDark)
                                .padding(.horizontal, DSSpacing.md)
                                .padding(.bottom, DSSpacing.sm)

                            // Image preview
                            if let imageData, let uiImage = UIImage(data: imageData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 200)
                                    .clipShape(RoundedRectangle(cornerRadius: DSRadius.md))
                                    .padding(.horizontal, DSSpacing.md)
                                    .padding(.bottom, DSSpacing.sm)
                            }

                            // Body text editor
                            TextEditor(text: $body)
                                .font(.dsBodyL)
                                .foregroundColor(.dsTextPrimary)
                                .tint(.dsPrimaryDark)
                                .scrollContentBackground(.hidden)
                                .background(Color.dsBackground)
                                .frame(minHeight: 300)
                                .padding(.horizontal, DSSpacing.sm)
                                .overlay(alignment: .topLeading) {
                                    if body.isEmpty {
                                        Text("Begin your journey into stillness...")
                                            .font(.dsBodyL)
                                            .foregroundColor(.dsTextTertiary)
                                            .padding(.horizontal, DSSpacing.sm)
                                            .padding(.top, DSSpacing.xs)
                                            .allowsHitTesting(false)
                                    }
                                }
                                .onChange(of: body) {
                                    updateWordCount()
                                    scheduleAutoSave()
                                }
                                .onChange(of: title) {
                                    scheduleAutoSave()
                                }

                            // Spacer for toolbar
                            Spacer().frame(height: 160)
                        }
                    }
                }

                // Bottom toolbar pinned above keyboard
                VStack {
                    Spacer()
                    bottomToolbar
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: DSIconSize.sm, weight: .semibold))
                            .foregroundColor(.dsTextPrimary)
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text("Digital Sanctuary")
                        .font(.dsH4)
                        .foregroundColor(.dsTextPrimary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: saveEntry) {
                        Text("Save")
                            .font(.dsLabelM)
                            .foregroundColor(.white)
                            .padding(.horizontal, DSSpacing.md)
                            .padding(.vertical, DSSpacing.xs)
                            .background(Color.dsPrimaryDark)
                            .clipShape(Capsule())
                    }
                    .disabled(title.isEmpty && body.isEmpty)
                }
            }
        }
        .onAppear(perform: loadExistingEntry)
        .photosPicker(isPresented: .constant(false), selection: $selectedPhoto, matching: .images)
        .onChange(of: selectedPhoto) {
            loadSelectedPhoto()
        }
    }

    // MARK: - Bottom Toolbar
    private var bottomToolbar: some View {
        VStack(spacing: 0) {
            DSSubtleDivider()

            VStack(alignment: .leading, spacing: DSSpacing.md) {
                // Attachment row
                HStack(spacing: DSSpacing.xl) {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label("Add Imagery", systemImage: "photo")
                            .font(.dsLabelS)
                            .foregroundColor(.dsTextSecondary)
                    }
                    .buttonStyle(.plain)

                    Button {
                        // Voice note — placeholder for future AVFoundation integration
                    } label: {
                        Label("Voice Note", systemImage: "mic")
                            .font(.dsLabelS)
                            .foregroundColor(.dsTextSecondary)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    // Auto-save indicator
                    HStack(spacing: DSSpacing.xxs) {
                        Circle()
                            .fill(isAutoSaving ? Color.dsWarning : Color.dsSuccess)
                            .frame(width: 6, height: 6)
                        Text(isAutoSaving ? "Saving..." : "Auto-saving...")
                            .font(.dsCaption)
                            .foregroundColor(.dsTextTertiary)
                    }
                }

                // Mood picker
                MoodPickerRow(selectedMood: $selectedMood)
            }
            .padding(DSSpacing.md)
            .background(Color.dsBackground)
        }
    }

    // MARK: - Helpers
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        return formatter.string(from: entryToEdit?.date ?? Date())
    }

    private func updateWordCount() {
        wordCount = body.split { $0.isWhitespace }.count
    }

    private func scheduleAutoSave() {
        autoSaveTask?.cancel()
        autoSaveTask = Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000) // 2s debounce
            guard !Task.isCancelled else { return }
            await MainActor.run {
                isAutoSaving = true
                performSave()
                isAutoSaving = false
            }
        }
    }

    private func loadExistingEntry() {
        guard let entry = entryToEdit else { return }
        title = entry.title ?? ""
        body = entry.body ?? ""
        selectedMood = entry.mood ?? ""
        imageData = entry.imageData
        updateWordCount()
    }

    private func loadSelectedPhoto() {
        Task {
            if let data = try? await selectedPhoto?.loadTransferable(type: Data.self) {
                await MainActor.run { imageData = data }
            }
        }
    }

    private func saveEntry() {
        performSave()
        dismiss()
    }

    private func performSave() {
        guard !title.isEmpty || !body.isEmpty else { return }

        let entry: JournalEntry
        if let existing = entryToEdit {
            entry = existing
        } else {
            entry = JournalEntry(context: viewContext)
            entry.id = UUID()
            entry.date = Date()
        }

        entry.title = title
        entry.body = body
        entry.mood = selectedMood
        entry.imageData = imageData
        entry.wordCount = Int32(wordCount)

        try? viewContext.save()
    }
}

// MARK: - Preview
#Preview {
    ComposeView()
        .environment(\.managedObjectContext, PersistenceController.previewWithEntries.container.viewContext)
}

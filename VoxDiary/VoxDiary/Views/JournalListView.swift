import SwiftUI
import SwiftData

struct JournalListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(PurchaseManager.self) private var purchaseManager
    @Query(sort: \JournalEntry.createdAt, order: .reverse) private var entries: [JournalEntry]
    @State private var searchText = ""
    @State private var selectedEntry: JournalEntry?
    @State private var showEntryDetail = false
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    emptyStateView
                } else {
                    entryList
                }
            }
            .navigationTitle("VoxDiary")
            .searchable(text: $searchText, prompt: "Search entries...")
            .sheet(isPresented: $showPaywall) {
                PurchaseView()
            }
            .overlay(alignment: .top) {
                if !purchaseManager.isProUser && purchaseManager.freeEntriesRemaining > 0 {
                    Button {
                        showPaywall = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "crown.fill")
                                .font(.caption2)
                            Text("\(purchaseManager.freeEntriesRemaining) free entries remaining — Upgrade for unlimited")
                                .font(.caption2)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(hex: "6C5CE7").opacity(0.1))
                        .foregroundStyle(Color(hex: "6C5CE7"))
                        .clipShape(Capsule())
                    }
                    .padding(.top, 4)
                } else if !purchaseManager.isProUser && purchaseManager.freeEntriesRemaining == 0 {
                    Button {
                        showPaywall = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "lock.fill")
                                .font(.caption2)
                            Text("Free limit reached — Upgrade to Pro")
                                .font(.caption2)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.red.opacity(0.1))
                        .foregroundStyle(.red)
                        .clipShape(Capsule())
                    }
                    .padding(.top, 4)
                }
            }
        }
    }

    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("No Entries Yet", systemImage: "mic")
        } description: {
            Text("Tap the microphone button to record your first voice journal entry")
        }
    }

    private var entryList: some View {
        List {
            ForEach(filteredEntries) { entry in
                Button {
                    selectedEntry = entry
                    showEntryDetail = true
                } label: {
                    EntryRow(entry: entry)
                }
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
            }
            .onDelete(perform: deleteEntries)
        }
        .listStyle(.plain)
        .sheet(isPresented: $showEntryDetail) {
            if let entry = selectedEntry {
                EntryDetailView(entry: entry)
            }
        }
    }

    private var filteredEntries: [JournalEntry] {
        guard !searchText.isEmpty else { return entries }
        return entries.filter {
            $0.transcription.localizedCaseInsensitiveContains(searchText) ||
            ($0.editedTranscription?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    private func deleteEntries(at offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                let entry = filteredEntries[index]
                if let fileName = entry.audioFileName {
                    let url = AudioRecordingService.audioFileURL(for: fileName)
                    try? FileManager.default.removeItem(at: url)
                }
                modelContext.delete(entry)
            }
        }
    }
}

struct EntryRow: View {
    let entry: JournalEntry

    var body: some View {
        HStack(spacing: 12) {
            moodIndicator

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(entry.createdAt, style: .date)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(formatDuration(entry.audioDuration))
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }

                Text(entry.editedTranscription ?? entry.transcription)
                    .font(.body)
                    .lineLimit(2)
                    .foregroundStyle(.primary)

                if !entry.tags.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(entry.tags.prefix(3), id: \.self) { tag in
                            Text("#\(tag)")
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color(hex: "6C5CE7").opacity(0.1))
                                .foregroundStyle(Color(hex: "6C5CE7"))
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
        .padding(12)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
    }

    private var moodIndicator: some View {
        Circle()
            .fill(Color(hex: entry.mood?.colorHex ?? "#B8B8B8").opacity(0.2))
            .frame(width: 44, height: 44)
            .overlay {
                Text(entry.mood?.emoji ?? "📝")
                    .font(.title3)
            }
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

#Preview {
    JournalListView()
        .modelContainer(for: JournalEntry.self, inMemory: true)
}

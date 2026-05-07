import SwiftUI
import SwiftData
import AVFoundation

struct EntryDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var entry: JournalEntry
    @State private var isEditing = false
    @State private var editedText = ""
    @State private var isPlaying = false
    @State private var playbackProgress: Double = 0
    @State private var playbackDuration: Double = 0
    @State private var audioPlayer: AVAudioPlayer?
    @State private var playbackTimer: Timer?
    @State private var showExportSheet = false
    @State private var exportURL: URL?
    @State private var newTag = ""
    @State private var transcriptionFailed = false

    private let moodService = MoodAnalysisService()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    headerSection
                    moodSection
                    transcriptionSection
                    tagsSection
                    audioSection
                    exportSection
                }
                .padding()
            }
            .navigationTitle("Entry Detail")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(isEditing ? "Save" : "Edit") {
                        toggleEditing()
                    }
                }
            }
            .sheet(item: $exportURL) { url in
                ShareSheet(activityItems: [url])
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(entry.mood?.emoji ?? "📝")
                    .font(.largeTitle)
                VStack(alignment: .leading) {
                    Text(entry.createdAt, style: .date)
                        .font(.title3.bold())
                    Text(entry.createdAt, style: .time)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if entry.isFavorite {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                }
            }

            HStack {
                Label(BackupService.formatDuration(entry.audioDuration), systemImage: "clock")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Label(entry.transcriptionEngine.displayName, systemImage: "waveform")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var moodSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Mood")
                .font(.headline)

            if let mood = entry.mood {
                HStack {
                    Text(mood.emoji)
                        .font(.title2)
                    Text(mood.displayName)
                        .font(.body)
                    if let confidence = entry.moodConfidence {
                        Text("\(Int(confidence * 100))%")
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color(hex: mood.colorHex).opacity(0.2))
                            .foregroundStyle(Color(hex: mood.colorHex))
                            .clipShape(Capsule())
                    }
                }
            }

            if !entry.moodKeywords.isEmpty {
                HStack(spacing: 6) {
                    ForEach(entry.moodKeywords, id: \.self) { keyword in
                        Text(keyword)
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(Color(hex: "6C5CE7").opacity(0.1))
                            .clipShape(Capsule())
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var transcriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Transcription")
                .font(.headline)

            if isEditing {
                TextEditor(text: $editedText)
                    .font(.body)
                    .frame(minHeight: 120)
                    .padding(8)
                    .background(Color(.tertiarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                Text(entry.editedTranscription ?? entry.transcription)
                    .font(.body)
                    .foregroundStyle(.primary)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Tags")
                .font(.headline)

            HStack {
                ForEach(entry.tags, id: \.self) { tag in
                    HStack(spacing: 4) {
                        Text("#\(tag)")
                            .font(.caption)
                        if isEditing {
                            Button {
                                removeTag(tag)
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.caption2)
                            }
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(hex: "6C5CE7").opacity(0.1))
                    .foregroundStyle(Color(hex: "6C5CE7"))
                    .clipShape(Capsule())
                }

                if isEditing {
                    TextField("Add tag", text: $newTag)
                        .font(.caption)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 100)
                        .onSubmit {
                            addTag()
                        }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var audioSection: some View {
        Group {
            if entry.audioFileName != nil {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Audio")
                        .font(.headline)

                    VStack(spacing: 8) {
                        ProgressView(value: playbackProgress, total: max(playbackDuration, 1))
                            .tint(Color(hex: "6C5CE7"))

                        HStack {
                            Text(formatPlaybackTime(playbackProgress))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(formatPlaybackTime(playbackDuration))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        Button {
                            togglePlayback()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                    .font(.title2)
                                Text(isPlaying ? "Pause" : "Play Recording")
                                    .font(.body)
                            }
                            .foregroundStyle(Color(hex: "6C5CE7"))
                        }
                    }
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .onDisappear {
                    stopPlayback()
                }
            }
        }
    }

    private var exportSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Export")
                .font(.headline)

            HStack(spacing: 12) {
                exportButton("TXT", format: .txt)
                exportButton("JSON", format: .json)
                exportButton("PDF", format: .pdf)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func exportButton(_ title: String, format: ExportFormat) -> some View {
        Button {
            if let url = try? BackupService.exportEntry(entry, format: format) {
                exportURL = url
            }
        } label: {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color(hex: "6C5CE7"))
                .foregroundStyle(.white)
                .clipShape(Capsule())
        }
    }

    private func toggleEditing() {
        if isEditing {
            if !editedText.isEmpty {
                entry.editedTranscription = editedText
                entry.updatedAt = Date()
                let moodResult = moodService.analyze(text: editedText)
                entry.mood = moodResult.mood
                entry.moodConfidence = moodResult.confidence
                entry.moodKeywords = moodResult.keywords
            }
        } else {
            editedText = entry.editedTranscription ?? entry.transcription
        }
        isEditing.toggle()
    }

    private func addTag() {
        let tag = newTag.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !tag.isEmpty, !entry.tags.contains(tag) else { return }
        entry.tags.append(tag)
        newTag = ""
    }

    private func removeTag(_ tag: String) {
        entry.tags.removeAll { $0 == tag }
    }

    private func togglePlayback() {
        if isPlaying {
            stopPlayback()
        } else {
            startPlayback()
        }
    }

    private func startPlayback() {
        guard let fileName = entry.audioFileName else { return }
        let url = AudioRecordingService.audioFileURL(for: fileName)

        guard FileManager.default.fileExists(atPath: url.path) else { return }

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)

            let player = try AVAudioPlayer(contentsOf: url)
            player.delegate = nil
            audioPlayer = player
            playbackDuration = player.duration
            player.play()
            isPlaying = true

            playbackTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
                if let p = audioPlayer {
                    playbackProgress = p.currentTime
                    if !p.isPlaying {
                        isPlaying = false
                        playbackProgress = 0
                        playbackTimer?.invalidate()
                        playbackTimer = nil
                    }
                }
            }
        } catch {
            isPlaying = false
        }
    }

    private func stopPlayback() {
        audioPlayer?.stop()
        audioPlayer = nil
        isPlaying = false
        playbackProgress = 0
        playbackTimer?.invalidate()
        playbackTimer = nil

        let session = AVAudioSession.sharedInstance()
        try? session.setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func formatPlaybackTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

extension URL: @retroactive Identifiable {
    public var id: String { absoluteString }
}

#Preview {
    EntryDetailView(entry: JournalEntry(transcription: "Sample entry text for preview"))
        .modelContainer(for: JournalEntry.self, inMemory: true)
}

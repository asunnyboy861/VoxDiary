import SwiftUI
import SwiftData

struct RecordingView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(PurchaseManager.self) private var purchaseManager
    @StateObject private var audioService = AudioRecordingService()
    @State private var transcriptionText = ""
    @State private var isTranscribing = false
    @State private var phase: RecordingPhase = .ready
    @State private var recordedFileURL: URL?
    @State private var showPermissionAlert = false
    @State private var permissionError = ""
    @State private var showPaywall = false
    @State private var showTranscriptionError = false
    @State private var transcriptionErrorMessage = ""

    private let speechEngine = AppleSpeechEngine()
    private let moodService = MoodAnalysisService()

    enum RecordingPhase {
        case ready, recording, transcribing, editing
    }

    var body: some View {
        NavigationStack {
            ZStack {
                backgroundGradient

                VStack(spacing: 32) {
                    Spacer()

                    waveformView

                    durationView

                    statusText

                    Spacer()

                    actionButtons

                    Spacer().frame(height: 32)
                }
            }
            .navigationTitle("New Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.white)
                }
            }
            .alert("Permission Required", isPresented: $showPermissionAlert) {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text(permissionError)
            }
            .sheet(isPresented: $showPaywall) {
                PurchaseView()
            }
            .onAppear {
                if !purchaseManager.canRecord {
                    showPaywall = true
                }
            }
            .alert("Transcription Issue", isPresented: $showTranscriptionError) {
                Button("Keep Recording Only") {
                    saveEmptyEntry()
                }
                Button("Try Again", role: .cancel) {
                    Task { await transcribeRecording() }
                }
            } message: {
                Text(transcriptionErrorMessage)
            }
        }
    }

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [Color(hex: "6C5CE7"), Color(hex: "A29BFE"), Color(hex: "DFE6E9")],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    private var waveformView: some View {
        VStack(spacing: 8) {
            if phase == .recording {
                WaveformView(samples: audioService.audioSamples)
                    .frame(height: 80)
            } else if phase == .transcribing {
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.white)
            } else {
                Image(systemName: phase == .ready ? "mic" : "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.white.opacity(phase == .ready ? 0.6 : 1))
            }
        }
        .frame(height: 80)
    }

    private var durationView: some View {
        Text(formatDuration(audioService.duration))
            .font(.system(.title, design: .monospaced))
            .foregroundStyle(.white)
            .opacity(phase == .recording ? 1 : 0)
    }

    private var statusText: some View {
        Text(statusMessage)
            .font(.headline)
            .foregroundStyle(.white.opacity(0.9))
            .multilineTextAlignment(.center)
            .padding(.horizontal)
    }

    private var statusMessage: String {
        switch phase {
        case .ready: return "Tap the microphone to start recording"
        case .recording: return "Listening..."
        case .transcribing: return "Transcribing your entry..."
        case .editing: return "Entry saved!"
        }
    }

    private var actionButtons: some View {
        HStack(spacing: 40) {
            switch phase {
            case .ready:
                Button { startRecording() } label: {
                    recordButton(icon: "mic.fill")
                }
            case .recording:
                Button { stopRecording() } label: {
                    recordButton(icon: "stop.fill", color: .red)
                }
            case .transcribing:
                EmptyView()
            case .editing:
                Button { dismiss() } label: {
                    Text("Done")
                        .font(.headline)
                        .foregroundStyle(Color(hex: "6C5CE7"))
                        .frame(width: 160, height: 50)
                        .background(.white)
                        .clipShape(Capsule())
                }
            }
        }
    }

    private func recordButton(icon: String, color: Color = Color(hex: "6C5CE7")) -> some View {
        ZStack {
            Circle()
                .fill(.white)
                .frame(width: 80, height: 80)
            Circle()
                .fill(color)
                .frame(width: 64, height: 64)
            Image(systemName: icon)
                .font(.title)
                .foregroundStyle(.white)
        }
    }

    private func startRecording() {
        do {
            let url = try audioService.startRecording()
            recordedFileURL = url
            phase = .recording
        } catch {
            permissionError = error.localizedDescription
            showPermissionAlert = true
        }
    }

    private func stopRecording() {
        audioService.stopRecording()
        phase = .transcribing
        Task { await transcribeRecording() }
    }

    private func transcribeRecording() async {
        guard let url = recordedFileURL else { return }

        do {
            let result = try await speechEngine.transcribe(url: url)
            if result.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                await MainActor.run {
                    transcriptionErrorMessage = "No speech was detected in your recording. You can keep the audio recording without text, or try again."
                    showTranscriptionError = true
                }
                return
            }

            transcriptionText = result.text

            let moodResult = moodService.analyze(text: result.text)

            let entry = JournalEntry(
                transcription: result.text,
                audioDuration: audioService.duration,
                engine: result.engine
            )
            entry.audioFileName = url.lastPathComponent
            entry.mood = moodResult.mood
            entry.moodConfidence = moodResult.confidence
            entry.moodKeywords = moodResult.keywords

            await MainActor.run {
                modelContext.insert(entry)
                purchaseManager.incrementFreeEntryCount()
                phase = .editing
            }
        } catch {
            await MainActor.run {
                transcriptionErrorMessage = "Transcription failed: \(error.localizedDescription). You can keep the audio recording without text, or try again."
                showTranscriptionError = true
            }
        }
    }

    private func saveEmptyEntry() {
        guard let url = recordedFileURL else { return }
        let entry = JournalEntry(
            transcription: "",
            audioDuration: audioService.duration,
            engine: .appleSpeech
        )
        entry.audioFileName = url.lastPathComponent
        modelContext.insert(entry)
        purchaseManager.incrementFreeEntryCount()
        phase = .editing
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

struct WaveformView: View {
    let samples: [Float]

    var body: some View {
        HStack(spacing: 2) {
            ForEach(Array(samples.enumerated()), id: \.offset) { _, value in
                Capsule()
                    .fill(Color.white.opacity(0.8))
                    .frame(width: 4, height: max(4, CGFloat(value) * 60))
            }
        }
    }
}

#Preview {
    RecordingView()
        .modelContainer(for: JournalEntry.self, inMemory: true)
}

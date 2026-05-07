import AVFoundation
import Combine

final class AudioRecordingService: ObservableObject {
    @Published var isRecording = false
    @Published var audioLevel: Float = 0
    @Published var duration: TimeInterval = 0
    @Published var audioSamples: [Float] = Array(repeating: 0, count: 40)

    private var audioEngine: AVAudioEngine?
    private var audioFile: AVAudioFile?
    private var timer: Timer?
    private var levelTimer: Timer?
    private let audioDirectory: URL

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        audioDirectory = docs.appendingPathComponent("Recordings", isDirectory: true)
        try? FileManager.default.createDirectory(at: audioDirectory, withIntermediateDirectories: true)
    }

    func startRecording() throws -> URL {
        let fileName = "recording_\(Int(Date().timeIntervalSince1970)).m4a"
        let fileURL = audioDirectory.appendingPathComponent(fileName)

        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
        try session.setActive(true, options: .notifyOthersOnDeactivation)

        let audioEngine = AVAudioEngine()
        let inputNode = audioEngine.inputNode

        let quality = UserDefaults.standard.integer(forKey: "recordingQuality")
        let sampleRate: Double
        let bitrate: Int
        switch quality {
        case 0:
            sampleRate = 22050.0
            bitrate = 64000
        case 2:
            sampleRate = 44100.0
            bitrate = 256000
        default:
            sampleRate = 44100.0
            bitrate = 128000
        }

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: sampleRate,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
            AVEncoderBitRateKey: bitrate
        ]

        let audioFile = try AVAudioFile(forWriting: fileURL, settings: settings)
        let format = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            try? audioFile.write(from: buffer)
            self?.processAudioLevel(buffer: buffer)
        }

        try audioEngine.start()
        self.audioEngine = audioEngine
        self.audioFile = audioFile
        self.isRecording = true
        self.duration = 0

        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.duration += 0.1
        }

        return fileURL
    }

    func stopRecording() {
        audioEngine?.inputNode.removeTap(onBus: 0)
        audioEngine?.stop()
        audioFile = nil
        timer?.invalidate()
        timer = nil
        levelTimer?.invalidate()
        levelTimer = nil
        isRecording = false
        audioLevel = 0

        let session = AVAudioSession.sharedInstance()
        try? session.setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func processAudioLevel(buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData?[0] else { return }
        let frameLength = Int(buffer.frameLength)
        var sum: Float = 0
        for i in 0..<frameLength {
            sum += channelData[i] * channelData[i]
        }
        let rms = sqrt(sum / Float(frameLength))
        let db = 20 * log10(max(rms, 0.0001))
        let normalizedLevel = max(Float(0), min(Float(1), (db + 60) / 60))

        DispatchQueue.main.async { [weak self] in
            self?.audioLevel = normalizedLevel
            if var samples = self?.audioSamples {
                samples.removeFirst()
                samples.append(normalizedLevel)
                self?.audioSamples = samples
            }
        }
    }

    static func audioFileURL(for fileName: String) -> URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("Recordings/\(fileName)")
    }
}

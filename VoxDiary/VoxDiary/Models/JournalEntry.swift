import SwiftData
import Foundation

@Model
final class JournalEntry {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var updatedAt: Date
    var audioFileName: String?
    var audioDuration: TimeInterval
    var transcription: String
    var editedTranscription: String?
    var mood: MoodType?
    var moodConfidence: Double?
    var moodKeywords: [String]
    var tags: [String]
    var isFavorite: Bool
    @Attribute(.externalStorage) var photoData: Data?
    var transcriptionEngine: TranscriptionEngine

    init(
        transcription: String = "",
        audioDuration: TimeInterval = 0,
        engine: TranscriptionEngine = .appleSpeech
    ) {
        self.id = UUID()
        self.createdAt = Date()
        self.updatedAt = Date()
        self.transcription = transcription
        self.audioDuration = audioDuration
        self.moodKeywords = []
        self.tags = []
        self.isFavorite = false
        self.transcriptionEngine = engine
    }
}

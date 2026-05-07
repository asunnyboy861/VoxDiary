import Foundation
import SwiftData

final class SearchService {
    static func buildPredicate(query: String) -> FetchDescriptor<JournalEntry> {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return FetchDescriptor<JournalEntry>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        }

        var descriptor = FetchDescriptor<JournalEntry>(
            predicate: #Predicate<JournalEntry> { entry in
                entry.transcription.localizedStandardContains(trimmed) ||
                entry.editedTranscription?.localizedStandardContains(trimmed) ?? false
            },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        descriptor.fetchLimit = 50
        return descriptor
    }

    static func buildByDateDescriptor(date: Date) -> FetchDescriptor<JournalEntry> {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start)!

        return FetchDescriptor<JournalEntry>(
            predicate: #Predicate<JournalEntry> { entry in
                entry.createdAt >= start && entry.createdAt < end
            },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
    }

    static func buildByMoodDescriptor(mood: MoodType) -> FetchDescriptor<JournalEntry> {
        FetchDescriptor<JournalEntry>(
            predicate: #Predicate<JournalEntry> { entry in
                entry.mood == mood
            },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
    }
}

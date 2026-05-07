import Foundation
import UIKit

enum ExportFormat {
    case txt
    case json
    case pdf
}

final class BackupService {
    static func exportEntry(_ entry: JournalEntry, format: ExportFormat) throws -> URL {
        switch format {
        case .txt: return try exportAsTXT(entry)
        case .json: return try exportAsJSON(entry)
        case .pdf: return try exportAsPDF(entry)
        }
    }

    private static func exportAsTXT(_ entry: JournalEntry) throws -> URL {
        var text = "VoxDiary Entry\n"
        text += "Date: \(entry.createdAt.formatted(date: .long, time: .shortened))\n"
        text += "Duration: \(formatDuration(entry.audioDuration))\n"
        if let mood = entry.mood {
            text += "Mood: \(mood.emoji) \(mood.displayName)\n"
        }
        if !entry.tags.isEmpty {
            text += "Tags: \(entry.tags.joined(separator: ", "))\n"
        }
        text += "\n--- Transcription ---\n"
        text += entry.editedTranscription ?? entry.transcription

        let fileName = "VoxDiary_\(entry.createdAt.formatted(.dateTime.year().month().day())).txt"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        try text.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    private static func exportAsJSON(_ entry: JournalEntry) throws -> URL {
        let dict: [String: Any] = [
            "id": entry.id.uuidString,
            "createdAt": entry.createdAt.ISO8601Format(),
            "duration": entry.audioDuration,
            "mood": entry.mood?.rawValue ?? "none",
            "moodConfidence": entry.moodConfidence ?? 0,
            "keywords": entry.moodKeywords,
            "tags": entry.tags,
            "transcription": entry.editedTranscription ?? entry.transcription,
            "engine": entry.transcriptionEngine.rawValue
        ]

        let data = try JSONSerialization.data(withJSONObject: dict, options: .prettyPrinted)
        let fileName = "VoxDiary_\(entry.createdAt.formatted(.dateTime.year().month().day())).json"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        try data.write(to: url)
        return url
    }

    private static func exportAsPDF(_ entry: JournalEntry) throws -> URL {
        let fileName = "VoxDiary_\(entry.createdAt.formatted(.dateTime.year().month().day())).pdf"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        let pageWidth: CGFloat = 612
        let pageHeight: CGFloat = 792
        let margin: CGFloat = 50
        let textWidth = pageWidth - margin * 2

        UIGraphicsBeginPDFContextToFile(url.path, CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight), nil)

        UIGraphicsBeginPDFPage()
        var y: CGFloat = margin

        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 24, weight: .bold),
            .foregroundColor: UIColor.black
        ]
        let bodyAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14),
            .foregroundColor: UIColor.darkGray
        ]

        let title = "VoxDiary Entry"
        (title as NSString).draw(in: CGRect(x: margin, y: y, width: textWidth, height: 30), withAttributes: titleAttrs)
        y += 40

        let dateStr = "Date: \(entry.createdAt.formatted(date: .long, time: .shortened))"
        (dateStr as NSString).draw(in: CGRect(x: margin, y: y, width: textWidth, height: 20), withAttributes: bodyAttrs)
        y += 25

        let durationStr = "Duration: \(formatDuration(entry.audioDuration))"
        (durationStr as NSString).draw(in: CGRect(x: margin, y: y, width: textWidth, height: 20), withAttributes: bodyAttrs)
        y += 25

        if let mood = entry.mood {
            let moodStr = "Mood: \(mood.emoji) \(mood.displayName)"
            (moodStr as NSString).draw(in: CGRect(x: margin, y: y, width: textWidth, height: 20), withAttributes: bodyAttrs)
            y += 25
        }

        y += 10
        let transcription = entry.editedTranscription ?? entry.transcription
        let bodyRect = CGRect(x: margin, y: y, width: textWidth, height: pageHeight - y - margin)
        (transcription as NSString).draw(in: bodyRect, withAttributes: bodyAttrs)

        UIGraphicsEndPDFContext()
        return url
    }

    static func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

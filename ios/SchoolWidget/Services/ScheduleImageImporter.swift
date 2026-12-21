import Foundation
import UIKit
import Vision

enum ScheduleImageImporter {
    struct DraftRow: Identifiable {
        let id = UUID()
        var title: String
        var startMinutes: Int
        var endMinutes: Int
        var room: String
    }

    static func recognize(_ image: UIImage) async throws -> (text: String, lessons: [DraftRow]) {
        guard let cgImage = image.cgImage else {
            throw ImportError.invalidImage
        }

        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.recognitionLanguages = ["ru-RU", "en-US"]
        request.usesLanguageCorrection = true

        let handler = VNImageRequestHandler(cgImage: cgImage)
        try handler.perform([request])

        let lines = (request.results ?? []).compactMap {
            $0.topCandidates(1).first?.string
        }
        let text = lines.joined(separator: "\n")
        return (text, parse(lines))
    }

    private static func parse(_ lines: [String]) -> [DraftRow] {
        // Recognizes common rows such as "08:00–08:45 Математика 24".
        // OCR is imperfect: all parsed rows are drafts and must be reviewed.
        let pattern = #"(?i)(\d{1,2})[:.](\d{2})\s*[-–—]\s*(\d{1,2})[:.](\d{2})\s+(.+)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }

        return lines.compactMap { line in
            let range = NSRange(line.startIndex..., in: line)
            guard
                let match = regex.firstMatch(in: line, range: range),
                let h1 = Int(capture(1, match, line)),
                let m1 = Int(capture(2, match, line)),
                let h2 = Int(capture(3, match, line)),
                let m2 = Int(capture(4, match, line))
            else { return nil }

            let remainder = capture(5, match, line)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard h1 < 24, h2 < 24, m1 < 60, m2 < 60 else { return nil }

            let parts = remainder.split(separator: " ").map(String.init)
            let possibleRoom = parts.last ?? ""
            let roomLooksNumeric = possibleRoom.range(of: #"^[0-9А-Яа-я-]+$"#, options: .regularExpression) != nil
            var titleParts = parts
            if roomLooksNumeric { titleParts.removeLast() }
            let title = titleParts.joined(separator: " ").trimmingCharacters(in: .whitespaces)
            guard !title.isEmpty else { return nil }

            let start = h1 * 60 + m1
            let end = h2 * 60 + m2
            guard end > start else { return nil }

            return DraftRow(
                title: title,
                startMinutes: start,
                endMinutes: end,
                room: roomLooksNumeric ? possibleRoom : ""
            )
        }
    }

    private static func capture(_ index: Int, _ match: NSTextCheckingResult, _ source: String) -> String {
        guard let range = Range(match.range(at: index), in: source) else { return "" }
        return String(source[range])
    }

    enum ImportError: LocalizedError {
        case invalidImage
        var errorDescription: String? { "Не удалось открыть изображение." }
    }
}

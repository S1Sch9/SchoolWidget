import Foundation

/// Weekday numbering is ISO-style: Monday = 1 ... Sunday = 7.
struct Lesson: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var startMinutes: Int
    var endMinutes: Int
    var room: String = ""
    var note: String = ""

    var startTime: String { Self.timeString(startMinutes) }
    var endTime: String { Self.timeString(endMinutes) }

    static func timeString(_ minutes: Int) -> String {
        String(format: "%02d:%02d", minutes / 60, minutes % 60)
    }

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        startMinutes >= 0 && endMinutes <= 24 * 60 &&
        endMinutes > startMinutes
    }
}

struct DaySchedule: Codable, Hashable {
    var weekday: Int
    var lessons: [Lesson]

    var sortedLessons: [Lesson] {
        lessons.sorted { $0.startMinutes < $1.startMinutes }
    }

    var hasOverlaps: Bool {
        let items = sortedLessons
        return zip(items, items.dropFirst()).contains { pair in pair.0.endMinutes > pair.1.startMinutes }
    }
}

struct Timetable: Codable, Hashable {
    var days: [DaySchedule] = (1...7).map {
        DaySchedule(weekday: $0, lessons: [])
    }

    func schedule(for weekday: Int) -> DaySchedule {
        days.first(where: { $0.weekday == weekday }) ??
            DaySchedule(weekday: weekday, lessons: [])
    }

    mutating func set(_ schedule: DaySchedule) {
        days.removeAll { $0.weekday == schedule.weekday }
        days.append(schedule)
        days.sort { $0.weekday < $1.weekday }
    }

    static func weekday(for date: Date, calendar: Calendar = .current) -> Int {
        let value = calendar.component(.weekday, from: date)
        return value == 1 ? 7 : value - 1
    }
}

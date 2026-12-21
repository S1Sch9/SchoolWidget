import Foundation

enum ScheduleStore {
    // Configure the same App Group identifier in the app and widget targets.
    static let appGroup = "group.com.s1sch9.schoolwidget"
    private static let storageKey = "schoolwidget.timetable.v1"

    static func load() -> Timetable {
        guard
            let defaults = UserDefaults(suiteName: appGroup),
            let data = defaults.data(forKey: storageKey),
            let timetable = try? JSONDecoder().decode(Timetable.self, from: data)
        else {
            return Timetable()
        }
        return timetable
    }

    static func save(_ timetable: Timetable) {
        guard
            let defaults = UserDefaults(suiteName: appGroup),
            let data = try? JSONEncoder().encode(timetable)
        else {
            return
        }
        defaults.set(data, forKey: storageKey)
    }
}

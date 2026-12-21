import SwiftUI
import WidgetKit

private struct ScheduleEntry: TimelineEntry {
    let date: Date
    let timetable: Timetable
}

private struct ScheduleProvider: TimelineProvider {
    func placeholder(in context: Context) -> ScheduleEntry {
        ScheduleEntry(date: .now, timetable: Timetable())
    }

    func getSnapshot(in context: Context, completion: @escaping (ScheduleEntry) -> Void) {
        completion(ScheduleEntry(date: .now, timetable: ScheduleStore.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ScheduleEntry>) -> Void) {
        let now = Date()
        let timetable = ScheduleStore.load()
        let today = timetable.schedule(for: Timetable.weekday(for: now)).sortedLessons

        // Ask WidgetKit to refresh around lesson boundaries. Actual delivery is system-controlled.
        let futureBoundaries = today
            .flatMap { [$0.startMinutes, $0.endMinutes] }
            .compactMap { minute -> Date? in
                Calendar.current.date(
                    bySettingHour: minute / 60,
                    minute: minute % 60,
                    second: 0,
                    of: now
                )
            }
            .filter { $0 > now }
            .sorted()

        let refreshDate = futureBoundaries.first ?? Calendar.current.date(
            byAdding: .minute,
            value: 30,
            to: now
        ) ?? now.addingTimeInterval(1800)

        let entry = ScheduleEntry(date: now, timetable: timetable)
        completion(Timeline(entries: [entry], policy: .after(refreshDate)))
    }
}

private struct ScheduleWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ScheduleEntry

    private var lessons: [Lesson] {
        entry.timetable.schedule(for: Timetable.weekday(for: entry.date)).sortedLessons
    }

    private var currentLesson: Lesson? {
        let minute = Calendar.current.component(.hour, from: entry.date) * 60 +
            Calendar.current.component(.minute, from: entry.date)
        return lessons.first { $0.startMinutes <= minute && minute < $0.endMinutes }
    }

    private var currentMinute: Int {
        Calendar.current.component(.hour, from: entry.date) * 60 +
            Calendar.current.component(.minute, from: entry.date)
    }

    private var nextLesson: Lesson? {
        lessons.first { $0.startMinutes > currentMinute }
    }

    private var statusLabel: String {
        if currentLesson != nil { return "Сейчас урок" }
        if lessons.isEmpty { return "Нет расписания" }
        if nextLesson == nil { return "Уроки закончились" }
        if currentMinute < (lessons.first?.startMinutes ?? 0) { return "До начала" }
        return "Перерыв"
    }

    var body: some View {
        Group {
            switch family {
            case .systemLarge:
                fullDay
            case .systemMedium:
                mediumDay
            default:
                compactDay
            }
        }
        .containerBackground(.background, for: .widget)
    }

    private var fullDay: some View {
        VStack(alignment: .leading, spacing: 3) {
            header
            if lessons.isEmpty {
                emptyState
            } else {
                ForEach(Array(lessons.enumerated()), id: \.element.id) { index, lesson in
                    lessonRow(lesson, number: index + 1, compact: true)
                }
                Spacer(minLength: 0)
            }
        }
        .padding()
    }

    private var mediumDay: some View {
        VStack(alignment: .leading, spacing: 7) {
            header
            if let focus = currentLesson ?? nextLesson {
                VStack(alignment: .leading, spacing: 2) {
                    Text(currentLesson == nil ? "ДАЛЕЕ" : "СЕЙЧАС")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Text(focus.title)
                        .font(.title3.weight(.semibold))
                        .lineLimit(1)
                    Text("\(focus.startTime)–\(focus.endTime)  \(focus.room)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } else if lessons.isEmpty {
                Text("Добавьте расписание в приложении")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text("Уроки на сегодня закончились")
                    .font(.subheadline)
            }
            Divider()
            // Compact list of the day's remaining lessons.
            ForEach(Array(lessons.prefix(4).enumerated()), id: \.element.id) { index, lesson in
                HStack(spacing: 8) {
                    Text(lesson.startTime).foregroundStyle(.secondary).frame(width: 42, alignment: .leading)
                    Text(lesson.title).lineLimit(1)
                    Spacer(minLength: 2)
                    Text(lesson.room).foregroundStyle(.secondary).lineLimit(1)
                }
                .font(.caption2)
            }
            Spacer(minLength: 0)
        }
        .padding()
    }

    private var compactDay: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(Date.now, format: .dateTime.weekday(.wide))
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
            if let lesson = currentLesson ?? nextLesson {
                Text(currentLesson == nil ? "Далее" : "Сейчас")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(lesson.title)
                    .font(.headline)
                    .lineLimit(2)
                Text("\(lesson.startTime)–\(lesson.endTime)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                Text(lessons.isEmpty ? "Нет расписания" : "На сегодня всё")
                    .font(.headline)
            }
            Spacer(minLength: 0)
        }
        .padding()
    }

    private var header: some View {
        HStack {
            Text(entry.date, format: .dateTime.weekday(.wide).day().month(.wide))
                .font(.headline)
                .lineLimit(1)
            Spacer()
            Text(statusLabel)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
        }
    }

    private func lessonRow(_ lesson: Lesson, number: Int, compact: Bool) -> some View {
        let isCurrent = currentLesson?.id == lesson.id
        return HStack(spacing: 6) {
            Text("\(number)")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(width: 14)
            Text(lesson.title)
                .font(.caption.weight(isCurrent ? .semibold : .regular))
                .lineLimit(1)
            Spacer(minLength: 2)
            Text("\(lesson.startTime)–\(lesson.endTime)")
                .font(.caption2.monospacedDigit())
                .foregroundStyle(.secondary)
                .fixedSize()
            if !lesson.room.isEmpty {
                Text(lesson.room)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .frame(maxWidth: 42, alignment: .trailing)
            }
        }
        .padding(.vertical, compact ? 1 : 0)
        .padding(.horizontal, isCurrent ? 5 : 0)
        .background(isCurrent ? Color.accentColor.opacity(0.12) : .clear, in: RoundedRectangle(cornerRadius: 7))
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Расписание пока пустое")
                .font(.subheadline.weight(.medium))
            Text("Откройте приложение и добавьте уроки на этот день.")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }
    }
}

@main
struct SchoolScheduleWidget: Widget {
    let kind = "SchoolScheduleWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ScheduleProvider()) { entry in
            ScheduleWidgetView(entry: entry)
        }
        .configurationDisplayName("Расписание")
        .description("Уроки на сегодня, текущий и следующий урок.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

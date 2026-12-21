import SwiftUI
import WidgetKit

struct ContentView: View {
    @State private var timetable = ScheduleStore.load()
    @State private var selectedDay = Timetable.weekday(for: .now)
    @State private var showingEditor = false
    @State private var showingImport = false
    @State private var editingLesson: Lesson?

    private var day: DaySchedule {
        timetable.schedule(for: selectedDay)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                dayPicker
                if day.sortedLessons.isEmpty {
                    ContentUnavailableView(
                        "Расписание не заполнено",
                        systemImage: "calendar.badge.plus",
                        description: Text("Добавьте уроки — они появятся в виджете.")
                    )
                } else {
                    List {
                        ForEach(Array(day.sortedLessons.enumerated()), id: \.element.id) { index, lesson in
                            Button {
                                editingLesson = lesson
                                showingEditor = true
                            } label: {
                                HStack(spacing: 12) {
                                    Text("\(index + 1)")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                        .frame(width: 24)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(lesson.title)
                                            .font(.body.weight(.medium))
                                            .foregroundStyle(.primary)
                                        Text("\(lesson.startTime)–\(lesson.endTime) · \(lesson.room.isEmpty ? "Кабинет не указан" : lesson.room)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.tertiary)
                                }
                            }
                            .listRowSeparator(.visible)
                            .swipeActions {
                                Button(role: .destructive) {
                                    delete(lesson)
                                } label: {
                                    Label("Удалить", systemImage: "trash")
                                }
                            }
                        }
                        .onMove(perform: moveLessons)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Расписание")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        showingImport = true
                    } label: {
                        Image(systemName: "photo")
                    }
                    .accessibilityLabel("Загрузить расписание с фото")
                    Button {
                        editingLesson = nil
                        showingEditor = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Добавить урок")
                }
            }
            .sheet(isPresented: $showingEditor) {
                LessonEditorSheet(
                    lesson: editingLesson,
                    onSave: saveLesson
                )
            }
            .sheet(isPresented: $showingImport) {
                ScheduleImportSheet { importedLessons in
                    var updated = day
                    updated.lessons.append(contentsOf: importedLessons)
                    timetable.set(updated)
                    persist()
                }
            }
        }
    }

    private var dayPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(1...7, id: \.self) { weekday in
                    Button {
                        selectedDay = weekday
                    } label: {
                        Text(Self.dayName(weekday))
                            .font(.subheadline.weight(.medium))
                            .padding(.horizontal, 13)
                            .padding(.vertical, 9)
                            .background(
                                selectedDay == weekday ? Color.accentColor : Color(uiColor: .secondarySystemBackground),
                                in: Capsule()
                            )
                            .foregroundStyle(selectedDay == weekday ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
    }

    private func saveLesson(_ lesson: Lesson) {
        var updated = day
        if let editingLesson {
            updated.lessons.removeAll { $0.id == editingLesson.id }
        }
        updated.lessons.append(lesson)
        timetable.set(updated)
        persist()
    }

    private func delete(_ lesson: Lesson) {
        var updated = day
        updated.lessons.removeAll { $0.id == lesson.id }
        timetable.set(updated)
        persist()
    }

    private func moveLessons(from source: IndexSet, to destination: Int) {
        var updated = day
        updated.lessons = updated.sortedLessons
        updated.lessons.move(fromOffsets: source, toOffset: destination)
        timetable.set(updated)
        persist()
    }

    private func persist() {
        ScheduleStore.save(timetable)
        WidgetCenter.shared.reloadAllTimelines()
    }

    private static func dayName(_ weekday: Int) -> String {
        let names = ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]
        return names[weekday - 1]
    }
}

private struct LessonEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var room: String
    @State private var start: Date
    @State private var end: Date
    let onSave: (Lesson) -> Void

    init(lesson: Lesson?, onSave: @escaping (Lesson) -> Void) {
        self.onSave = onSave
        _title = State(initialValue: lesson?.title ?? "")
        _room = State(initialValue: lesson?.room ?? "")
        _start = State(initialValue: Self.date(for: lesson?.startMinutes ?? 8 * 60))
        _end = State(initialValue: Self.date(for: lesson?.endMinutes ?? 8 * 60 + 45))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Урок") {
                    TextField("Название предмета", text: $title)
                    TextField("Кабинет (необязательно)", text: $room)
                }
                Section("Время") {
                    DatePicker("Начало", selection: $start, displayedComponents: .hourAndMinute)
                    DatePicker("Окончание", selection: $end, displayedComponents: .hourAndMinute)
                }
            }
            .navigationTitle("Урок")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        let lesson = Lesson(
                            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                            startMinutes: Self.minutes(from: start),
                            endMinutes: Self.minutes(from: end),
                            room: room.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                        onSave(lesson)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                              Self.minutes(from: end) <= Self.minutes(from: start))
                }
            }
        }
    }

    private static func date(for minutes: Int) -> Date {
        Calendar.current.date(
            bySettingHour: minutes / 60,
            minute: minutes % 60,
            second: 0,
            of: .now
        ) ?? .now
    }

    private static func minutes(from date: Date) -> Int {
        let components = Calendar.current.dateComponents([.hour, .minute], from: date)
        return (components.hour ?? 0) * 60 + (components.minute ?? 0)
    }
}

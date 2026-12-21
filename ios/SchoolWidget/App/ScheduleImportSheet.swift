import SwiftUI
import PhotosUI
import UIKit

struct ScheduleImportSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var rows: [ScheduleImageImporter.DraftRow] = []
    @State private var recognizedText = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    let onImport: ([Lesson]) -> Void

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView("Читаем расписание…")
                } else if rows.isEmpty {
                    ContentUnavailableView(
                        "Загрузите фото расписания",
                        systemImage: "doc.viewfinder",
                        description: Text("Распознавание поможет заполнить уроки. Перед сохранением проверьте результат.")
                    )
                } else {
                    List {
                        Section {
                            Text("Проверьте распознанные строки. Ошибки на фото могут повлиять на предметы и время.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        Section("Черновик уроков") {
                            ForEach(rows.indices, id: \.self) { index in
                                VStack(alignment: .leading, spacing: 8) {
                                    TextField("Предмет", text: $rows[index].title)
                                    HStack {
                                        Text("\(Lesson.timeString(rows[index].startMinutes))–\(Lesson.timeString(rows[index].endMinutes))")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                        Spacer()
                                        TextField("Кабинет", text: $rows[index].room)
                                            .multilineTextAlignment(.trailing)
                                            .frame(maxWidth: 100)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                            .onDelete { rows.remove(atOffsets: $0) }
                        }
                        if !recognizedText.isEmpty {
                            Section("Распознанный текст") {
                                Text(recognizedText)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .textSelection(.enabled)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Импорт расписания")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть") { dismiss() }
                }
                ToolbarItem(placement: .bottomBar) {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label("Выбрать фото", systemImage: "photo")
                    }
                    .disabled(isLoading)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Добавить") {
                        let lessons = rows.map {
                            Lesson(
                                title: $0.title.trimmingCharacters(in: .whitespacesAndNewlines),
                                startMinutes: $0.startMinutes,
                                endMinutes: $0.endMinutes,
                                room: $0.room
                            )
                        }.filter(\.isValid)
                        onImport(lessons)
                        dismiss()
                    }
                    .disabled(rows.isEmpty)
                }
            }
            .alert("Не удалось распознать фото", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("Понятно", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
            .onChange(of: selectedPhoto) { _, item in
                guard let item else { return }
                Task { await load(item) }
            }
        }
    }

    @MainActor
    private func load(_ item: PhotosPickerItem) async {
        isLoading = true
        defer { isLoading = false }
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else {
                throw ScheduleImageImporter.ImportError.invalidImage
            }
            let result = try await ScheduleImageImporter.recognize(image)
            recognizedText = result.text
            rows = result.lessons
            if rows.isEmpty {
                errorMessage = "Текст на фото прочитан, но строки со временем не распознаны автоматически. Можно добавить уроки вручную."
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

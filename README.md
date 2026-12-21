# SchoolWidget

A native iOS school timetable app and home-screen widget.

**Core product rule:** the widget must make the complete timetable for the selected day visible. It must not be limited to the current or next lesson.

## Product direction

- Native SwiftUI app + WidgetKit extension.
- User-owned timetable: no dependency on a school portal.
- Add, edit and delete lessons for each weekday; lessons are automatically sorted by start time.
- Set lesson name, start/end time, room and optional note.
- Copy one day's timetable to another day.
- Choose system, light or dark appearance in app settings.
- Import a timetable photo from Photos using on-device Vision text recognition; detected rows are drafts that the user reviews and confirms before saving.
- Show the full day in the medium/large widget layouts; compact layouts show as much as fits and provide a clear route to the full schedule.
- Highlight the current lesson or break, and identify the next lesson.
- Respect iOS light/dark appearance and Dynamic Type.
- Use an App Group to share schedule data between the app and widget extension.

## Important iOS limitation

WidgetKit controls refresh timing. The implementation must not promise a guaranteed second-by-second refresh. Use timeline entries around lesson transitions and SwiftUI relative-date text where appropriate; always show the scheduled time as the reliable source of truth.

## Planned structure

- `ios/SchoolWidget/` — SwiftUI app and timetable editor.
- `ios/SchoolWidgetWidget/` — WidgetKit extension.
- `project.yml` — XcodeGen project definition.
- `docs/PRODUCT_SPEC.md` — product and interaction requirements.

## Build status

This repository is the source-code foundation. A native iOS build, signing and installation require Xcode on macOS (or a macOS cloud build environment). The Xcode project is generated in CI with XcodeGen and the app/widget have passed an iOS Simulator build. Device installation still requires Apple signing and provisioning. A native iOS build and device installation require Xcode on macOS (or a macOS cloud build environment).

## Initial setup decisions

- No school portal integration is required.
- The timetable is private user data stored locally by default.
- Import from an image is an assisted draft workflow, not silent automatic saving.
- Example lesson data must always be clearly marked as sample data.


## Current MVP and roadmap

Implemented: weekly schedule editing, photo OCR draft review, copy-day, appearance settings, App Group storage, and WidgetKit small/medium/large layouts. The large widget is the full-day view.

Planned next: PDF import, one-off date overrides, iCloud sync, more robust OCR for varied timetable layouts, and signed device distribution.

# Product specification

## Primary experience

The widget is a glanceable view of the student's school day. The full sequence of lessons is the central feature, not an optional detail hidden behind a tap.

### Widget families

- **Large:** primary full-day layout. Displays every lesson for the selected day, including lesson number, subject, time and room when available. It must use compact typography and spacing before truncating the list. If the schedule exceeds the physical capacity, show a clear "Open full schedule" affordance and never imply that the visible subset is the whole day.
- **Medium:** shows the day label, current state (lesson / break / before school / finished), current or next lesson, and as many remaining rows as fit. The large widget is the complete-day view.
- **Small:** concise current/next lesson status; not advertised as the complete timetable.

## Schedule editing

The companion app supports:
1. Seven weekday schedules.
2. Lesson title, start time, end time, room and optional note.
3. Add, edit, delete and reorder.
4. Copy a day to another weekday.
5. Empty days. One-off date overrides are planned for a later version.
6. Import image/PDF as a proposed schedule. OCR results must be shown as editable draft rows. The user confirms before any data is saved.
7. Manual correction is always available; OCR is never treated as authoritative.

## Schedule rules

- Store times as local wall-clock hour/minute values, not fixed UTC timestamps.
- Validate that a lesson has a title, end is after start, and lessons do not overlap unless the user explicitly resolves the conflict.
- Sort lessons by start time.
- Breaks are inferred from the gap between lessons. Do not invent a break duration.
- Current lesson and next lesson are calculated from the device's local time and the selected day's schedule.

## Visual design

- Native SwiftUI; clean, restrained, high-contrast hierarchy.
- Follow system light/dark mode automatically.
- Use semantic system colors and Dynamic Type.
- Avoid excessive gradients, decorative icons, fake glass effects, oversized empty hero areas and arbitrary accent colors.
- Current lesson is emphasized with a subtle system tint; all other lessons remain easy to scan.

## Current implementation boundary

- Implemented in the first source version: weekly timetable editor, image OCR draft review, copy-day workflow, appearance setting, shared local storage and small/medium/large widgets.
- Not implemented yet: PDF import, one-off date overrides, iCloud sync, and polished conflict resolution for overlapping lessons.

## Privacy and reliability

- Local-first schedule storage.
- Share data with the widget through an App Group container.
- No account or school portal required.
- Widget refresh is best-effort under WidgetKit scheduling. Do not promise exact second-by-second refresh.
- Show explicit empty states and sample data labels. Never silently insert fake timetable data.

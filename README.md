# SchoolWidget

A personal iPhone school timetable and home-screen widget. The zero-cost, one-device version uses Scriptable and stores the timetable locally on the iPhone.

## Recommended setup: free, one iPhone, no Mac

For immediate use, use the Scriptable version in `ios/Scriptable/SchoolSchedule.js`.

- No server, account, subscription, database or cloud sync.
- The timetable is saved locally inside Scriptable on this iPhone.
- Edit all seven weekdays in a simple visual editor.
- Add lesson name, start/end time and optional classroom.
- The large widget lists the day's lessons; the current lesson is highlighted.
- The widget also has medium and small layouts.
- No school portal integration is required.

**Setup:** see [the short iPhone setup guide](docs/SCRIPTABLE-SETUP.md).

Scriptable is listed as free on the App Store and requires iOS 17 or later. It has optional in-app tips, which are not needed for this project.

## Native Swift version

The repository also contains a native SwiftUI app and WidgetKit extension under `ios/SchoolWidget/` and `ios/SchoolWidgetWidget/`. This is a longer-term native implementation. Building for the iOS Simulator is automated in GitHub Actions, but installing a signed native app on a physical iPhone requires Apple signing/provisioning and a macOS/Xcode environment. That is why the Scriptable version is the practical zero-budget route for one device.

## Product rules

- The timetable belongs to the user; no school portal dependency.
- The full daily schedule should be visible in the large widget.
- Widget refresh timing is controlled by iOS; do not promise second-by-second updates.
- No paid infrastructure or mandatory purchases.

# Building the iOS app

A Mac with Xcode is required for a native iOS build and device installation.

## Generate the Xcode project

Install XcodeGen, then run from the repository root:

```sh
brew install xcodegen
xcodegen generate
open SchoolWidget.xcodeproj
```

Select the `SchoolWidget` scheme and an iPhone simulator to build and run.

## App Group

The app and widget share data through:

`group.com.s1sch9.schoolwidget`

For a signed device build, enable this exact App Group for both bundle identifiers in the Apple Developer account and keep the entitlement files aligned with the registered capability.

## Widget installation

1. Run the app on an iPhone.
2. Add at least one day's lessons in the app.
3. Return to the Home Screen, enter widget editing, and add **SchoolWidget / Расписание**.
4. Choose the large size to see the complete day.

Widget refreshes are scheduled by iOS. The app requests timeline reloads after schedule changes, but the operating system controls actual delivery.

## Photo import

Tap the photo icon in the timetable screen, choose a timetable image, review the OCR draft and correct any mistakes before adding it. The first parser version recognizes rows where a start/end time range appears on the same line as the subject. Other layouts may need manual entry.

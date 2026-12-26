# System settings

*English* · [Tiếng Việt](../../../vi/testcase/catalog/compatibility/system_settings.md)

Aspect: Compatibility (C) · Code: CSY · Related: UAC-03 (large font size), UCO-03 (switching dark mode), UAC-0601 (reduced motion), RRL-03 (battery saving), DTZ-0304 (wrong device clock)
Checks the app with system settings that are not the default. Cases of other aspects to re-run are listed at the end of the file; the file itself keeps only the situations specific to system settings.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Display, accessibility |
| 02 | Other system settings |

## 01. Display, accessibility

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CSY-0101 | Bold text, increased contrast | Bold Text / Increase Contrast / High contrast text is on | 1. Go through the main screens | Text and borders are clearer; the layout does not break, bold text is not cut off | P3 | Android, iOS | Manual | |
| CSY-0102 | Reduced transparency | Reduce Transparency is on (iOS) | 1. Look at the top / bottom bar and blurred sheets | A solid background replaces the blur effect, text can still be read | P3 | iOS | Manual | |
| CSY-0103 | Button shapes / underlined links | Button Shapes is on (iOS) | 1. Look at the buttons and links | As designed; the layout does not break | P3 | iOS | Manual | |
| CSY-0104 | Animations turned off (Android: animation scale = 0) | Animations are turned off in Developer options | 1. Go through the main flow | Nothing is stuck halfway through an animation; everything still shows correctly | P2 | Android | Manual | |

## 02. Other system settings

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CSY-0201 | Automatic time turned off, time zone changed manually | The device clock is set by hand | 1. Use features that involve time, scheduling, OTP | No confusing error; the server's time is used when needed | P2 | Android, iOS | Manual | |
| CSY-0202 | Background data restricted, background app refresh turned off | Background App Refresh is off (iOS) / background data is restricted (Android) | 1. Leave the app in the background 2. Come back | The data is refreshed when the app is reopened; push notifications still arrive | P2 | Android, iOS | Real device | |
| CSY-0203 | Focus / Do Not Disturb | Do Not Disturb / Focus is on | 1. Trigger a notification and a call | They follow the system settings; urgent calls are as designed | P3 | Android, iOS | Real device | |
| CSY-0204 | Screen time / app limits | An app limit is on (Screen Time / Digital Wellbeing) | 1. Reach the limit while using the app | The system blocks the app; when it is opened again, it continues in the correct state | P3 | Android, iOS | Real device | |
| CSY-0205 | A third-party keyboard as the default | Gboard / Laban Key / SwiftKey is set as the default | 1. Type in the fields | Typing works correctly; password fields use the system's secure keyboard (iOS) | P2 | Android, iOS | Real device | |

## Re-run on the device matrix

Re-run when each of these settings is on: largest font size, dark mode, reduced motion, battery saving, data saving:
- UAC-0301, UTY-0104, USZ-0302, ISC-0703 (largest font size)
- UCO-0201, UCO-0301, UIC-0501 (dark mode)
- UAC-0601 (reduced motion)
- RRL-0301, RRL-0302 (battery saving, data saving)

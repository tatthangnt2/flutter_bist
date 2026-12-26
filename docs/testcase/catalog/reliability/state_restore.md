# State restoration

*English* · [Tiếng Việt](../../../vi/testcase/catalog/reliability/state_restore.md)

Aspect: Reliability (R) · Code: RRS · Related: RLC (lifecycle), INU-0503 (killed while native UI is open), ISC-04 (scroll position), INV-0503 (reloading a web page)
Checks that the app restores its state when the operating system kills it in the background, when the configuration changes (rotation, language, dark mode), when a web page is reloaded, when the app is reopened.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

How to make the system kill the app: on Android, run `adb shell am kill <app ID>` while the app is in the background, or open many heavy apps. "Don't keep activities" in Developer options only destroys screens and does not end the app process; use it as an extra check.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | The operating system kills the app |
| 02 | Configuration changes |
| 03 | Reopening the app, reloading the page |

## 01. The operating system kills the app

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RRS-0101 | The app is killed while a screen several levels deep is open | A child screen several levels deep is open | 1. Send the app to the background and make the system kill it 2. Come back | The app returns to the correct screen, and Back follows the correct order | P1 | Android | Real device | Android – Saved state |
| RRS-0102 | The app is killed while data is being entered | A form is being filled in | 1. Send the app to the background and make the system kill it 2. Come back | The data being entered is still there (as designed) | P1 | Android | Real device | |
| RRS-0103 | The app is killed while a task is unfinished | An upload / sending is in progress | 1. Send the app to the background and make the system kill it 2. Come back | The task continues / its result is reported, with nothing lost and nothing duplicated | P2 | Android | Real device | Related: RCN |
| RRS-0104 | iOS ends the app in the background | The app has been in the background for a long time, on a device with many apps | 1. Come back | The app reopens on the screen that was being viewed; the saved data is still there | P2 | iOS | Real device | Related: RLC-0102 |

## 02. Configuration changes

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RRS-0201 | Rotating the screen while entering data / with a dialog open | Data is being entered, a dialog is open | 1. Rotate the device | The data, the dialog and the scroll position stay the same | P1 | Android, iOS | Manual | Related: COR |
| RRS-0202 | Changing the device language while the app is running | The app is in the background | 1. Change the device language 2. Come back | No crash; the data is still there; the text changes as designed | P2 | Android, iOS | Manual | Related: CLC |
| RRS-0203 | Changing dark mode or the font size while the app is running | The app is in the background | 1. Change the mode / font size 2. Come back | The UI follows the new mode / font size, without reopening the app; the data being entered is still there | P2 | Android, iOS | Manual | |
| RRS-0204 | Resizing the window / folding the device | A tablet, a foldable | 1. Resize the window / fold and unfold the device | The layout follows the new size; the data and the state of the work in progress stay the same | P2 | Android, iOS | Real device | |

## 03. Reopening the app, reloading the page

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RRS-0301 | Reopening the app after closing it | The app was force-quit while on a child screen | 1. Reopen it | It opens on the app's start screen and does not restore the old screen | P2 | All | Manual | |
| RRS-0302 | Web: reloading the page with unsaved data | Web, data is being entered | 1. Reload the page | If there is unsaved data, the browser asks before reloading | P2 | Web | Manual | Related: INV-0503 |
| RRS-0303 | The playback state is restored | You are in the middle of listening to something | 1. Close the app 2. Reopen it | The listening position is remembered (as designed) | P3 | All | Manual | Related: RAU |

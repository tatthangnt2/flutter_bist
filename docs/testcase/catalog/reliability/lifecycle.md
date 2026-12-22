# App lifecycle

*English* · [Tiếng Việt](../../../vi/testcase/catalog/reliability/lifecycle.md)

Aspect: Reliability (R) · Code: RLC · Related: IKB-07 (keyboard when going to the background), RRS (restoration after being killed), RIR (interruptions), RAU (audio), FPU (notifications)
Checks the app when going to the background, coming back, locking the device, switching apps; unfinished actions when going to the background; receiving events while the app is in the background or closed.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Going to the background, coming back |
| 02 | Locking the device |
| 03 | Unfinished actions when going to the background |
| 04 | Events while the app is in the background / closed |

## 01. Going to the background, coming back

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RLC-0101 | Coming back right away keeps everything the same | Any screen, with entered data | 1. Send the app to the background 2. Come back right away | The same screen, the same entered data, the same scroll position | P0 | Android, iOS | Manual | |
| RLC-0102 | Coming back after a few hours | The app has been in the background for a long time | 1. Come back | The app returns to the screen that was being viewed; an app that locks itself after some time returns to its lock screen; the data is refreshed | P1 | Android, iOS | Real device | Related: SSS |
| RLC-0103 | Switching apps quickly many times | The app is open | 1. Switch back and forth quickly 5 times | No crash, no stuck keyboard / overlay | P2 | Android, iOS | Real device | Related: IKB-0704 |
| RLC-0104 | Data is refreshed when coming back | The data changed while the app was in the background | 1. Come back | The data is updated (automatically / by pull to refresh, as designed) | P2 | All | Manual | |
| RLC-0105 | Web: switching tabs, minimizing the window | Web | 1. Switch to another tab for a long time, then come back 2. Minimize the window for a long time, then restore it | The real-time connection is restored, the data is updated, no error | P2 | Web | Manual | |

## 02. Locking the device

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RLC-0201 | Locking and unlocking the device | The app is open | 1. Lock the device 2. Unlock it | Unlocking returns to the correct screen; the data being entered and the scroll position are kept; the user is not signed out | P1 | Android, iOS | Real device | |
| RLC-0202 | Locking the device during playback / a countdown | Audio is playing / a countdown is running | 1. Lock the device | As designed (continues / stops); after unlocking, the state shown is correct | P1 | Android, iOS | Real device | Related: RAU |
| RLC-0203 | The display does not turn off by itself when it must stay on | A screen that needs the display to stay on (watching a video, a call, meditation) | 1. Leave the device alone for longer than its screen timeout | The display stays on (as designed); after you leave the screen, the display behaves normally again | P2 | Android, iOS | Real device | |

## 03. Unfinished actions when going to the background

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RLC-0301 | Going to the background while sending | Send was tapped, and the app was sent to the background immediately | 1. Come back after a few seconds | Sending has finished / continues / shows a clear error; nothing is lost, nothing is duplicated | P1 | Android, iOS | Real device | Related: RCN |
| RLC-0302 | Going to the background while uploading a large file | An upload is in progress | 1. Send the app to the background 2. Come back | As designed (continues in the background / pauses / shows a message) | P1 | Android, iOS | Real device | Related: RCN |
| RLC-0303 | Going to the background while recording audio / video | Recording is in progress | 1. Send the app to the background | As designed (stops and keeps the recording / continues); no data is lost | P1 | Android, iOS | Real device | Related: RAU |
| RLC-0304 | Going to the background with a dialog / keyboard / sheet open | A layer is open | 1. Send the app to the background 2. Come back | The dialog or sheet is still open, and what was entered is still there; the keyboard and the overlay are not stuck | P1 | Android, iOS | Real device | |

## 04. Events while the app is in the background / closed

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RLC-0402 | An incoming call when the app is closed and the device is locked | The app has been closed, the device is locked | 1. Have another user call this account in the app | The incoming call screen shows / it rings, as is standard on the operating system | P0 | Android, iOS | Real device | |
| RLC-0403 | Periodic background tasks | An app that syncs in the background | 1. Leave the app in the background for a long time, with Doze / battery saving on | The tasks run within the limits of the operating system; no abnormal battery drain | P3 | Android, iOS | Real device | Related: PBT |

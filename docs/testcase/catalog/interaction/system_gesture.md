# System gestures

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/system_gesture.md)

Aspect: Interaction (I) · Code: ISG · Related: INV (Back), ISW-0303 (edge swipe), RLC (going to the background), ITA-0203 (tapping close to the edge)
Checks that the gestures of the operating system are not blocked by the app or triggered by mistake: edge swipe to go back, swiping up from the bottom to the home screen / to switch apps, pulling down the notification center / control center.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Edge swipe to go back |
| 02 | Swiping from the bottom, switching apps |
| 03 | Notification center, control center |

## 01. Edge swipe to go back

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ISG-0101 | Swiping from the left edge goes back (iOS) | A child screen on iOS | 1. Swipe from the left edge | It goes back to the previous screen, following the finger; if the swipe is canceled halfway, it stays on the current screen | P1 | iOS | Real device | Apple HIG |
| ISG-0103 | A screen that deliberately blocks the swipe back | A screen designed not to allow the swipe (recording audio, drawing) | 1. Swipe from the edge | It does not go back; there is still a clear way out (a button) | P2 | Android, iOS | Real device | |
| ISG-0104 | An app swipe area close to the edge does not take over the gesture | A screen with a row that swipes sideways / a map close to the edge | 1. Swipe from the edge | The system gesture wins, except on screens that block it on purpose | P1 | Android, iOS | Real device | Related: ISW-0303 |

## 02. Swiping from the bottom, switching apps

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ISG-0201 | Swiping up from the bottom goes to the home screen | The app is open | 1. Swipe up from the bottom | It goes to the device's home screen; the app's buttons / bottom bar are not activated | P1 | Android, iOS | Real device | Related: RLC |
| ISG-0202 | Swiping sideways at the bottom switches apps | The app is open | 1. Swipe sideways on the bar at the bottom edge | It switches to the previous app; when you come back, the app is in the correct state | P2 | Android, iOS | Real device | Related: IKB-0704 |
| ISG-0203 | The app's bottom bar does not overlap the home indicator | A device with a home indicator | 1. Tap a button close to the bottom | The button is inside the safe area; tapping it does not trigger a system gesture | P1 | iOS | Real device | Related: ULY |

## 03. Notification center, control center

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ISG-0301 | Pulling down the notification center, then closing it | The app is open | 1. Pull down from the top 2. Close it | The app's state does not change strangely; anything that was playing keeps playing | P2 | Android, iOS | Real device | Related: RIR |
| ISG-0302 | Pulling down from the top does not activate a header button | A button close to the top of the screen | 1. Pull down from the top | Only the notification center opens; the button is not activated | P3 | Android, iOS | Real device | |
| ISG-0303 | In full screen (video, image), system gestures need two swipes | Full-screen mode that hides the system bars | 1. Swipe from the bottom / top | As designed: the bars appear first, and only another swipe performs the gesture | P3 | Android, iOS | Real device | |

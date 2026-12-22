# Battery

*English* · [Tiếng Việt](../../../vi/testcase/catalog/performance/battery.md)

Aspect: Performance (P) · Code: PBT · Related: PCP (CPU), RLC-0403 (background tasks), RAU-0103 (playing for a long time), RRL-03 (battery saving)
Measures battery drain: the app in the background, using the main features, using GPS / the camera / a screen that stays on; hardware is not kept in use when it is not needed.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Measure on a real device, with a full battery and a fixed brightness; record the battery percentage before and after.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Battery drain |
| 02 | Keeping hardware in use |

## 01. Battery drain

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PBT-0101 | The app in the background for 1 hour | Signed in, the app is in the background | 1. Leave it for 1 hour 2. Look at the app's battery usage in the settings | Very little drain; the app is not at the top of the battery usage list | P1 | Android, iOS | Real device | Android vitals – excessive wakeups |
| PBT-0102 | Using the main features for 30 minutes | A full battery | 1. Use the main flow for 30 minutes | The drain is acceptable, about the same as in similar apps | P2 | Android, iOS | Real device | |
| PBT-0103 | Heavy features (video call, 3D) | A full battery | 1. Use the feature for 15 minutes | The drain is acceptable; the device does not get too hot (related: PCP-0201) | P3 | Android, iOS | Real device | |

## 02. Keeping hardware in use

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PBT-0201 | The screen is not kept on when it is not needed | You have left a screen that needs the display to stay on | 1. Leave the device alone | The display turns off by itself according to the device settings | P2 | Android, iOS | Real device | Related: RLC-0203 |
| PBT-0202 | GPS, camera and microphone turn off when you leave | The location / camera / microphone has been used | 1. Leave the feature 2. Look at the system icons | The light / icon that shows they are in use is off | P1 | Android, iOS | Real device | |
| PBT-0203 | The device is not woken up all the time | An app with background sync | 1. Look at the number of wakeups / background tasks | Within the limits of the operating system | P3 | Android | Tool | |

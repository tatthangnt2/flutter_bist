# CPU and device heat

*English* · [Tiếng Việt](../../../vi/testcase/catalog/performance/cpu.md)

Aspect: Performance (P) · Code: PCP · Related: PBT (battery), UAN-0202 (animations stop when leaving the screen), PSM-0202 (graphics screens)
Measures the CPU that the app uses: on a static screen, in the background, when a heavy feature is used; whether the device gets hot and its performance is reduced.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | CPU when idle |
| 02 | CPU under heavy load, device heat |

## 01. CPU when idle

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PCP-0101 | A static screen uses almost no CPU | The app is left alone on a screen with no animation | 1. Measure CPU usage for 1 minute | Close to 0; there is no loop that keeps rebuilding the UI | P2 | All | Tool | |
| PCP-0102 | The app uses no CPU in the background | The app is in the background and is not playing anything | 1. Measure CPU usage | Close to 0 (except for background tasks that are part of the design) | P1 | Android, iOS | Tool | Related: PBT |
| PCP-0103 | Web: a hidden tab does no heavy work | The web tab is in the background | 1. Measure CPU usage | Animations and polling connections are reduced / stopped | P3 | Web | Tool | |

## 02. CPU under heavy load, device heat

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PCP-0201 | A heavy feature for 15 minutes | A 3D scene, a video call, recording / processing video | 1. Use it nonstop for 15 minutes | The device does not get too hot; the operating system does not noticeably reduce its performance | P2 | Android, iOS | Real device | |
| PCP-0202 | Scrolling a list nonstop | A long list | 1. Scroll nonstop for 2 minutes and measure | CPU usage is at a reasonable level and does not keep increasing | P3 | All | Tool | |
| PCP-0203 | The app reduces its load when the device is hot (if designed) | The device is hot | 1. Use a heavy feature | The quality / frame rate goes down as designed instead of the app hanging | P3 | Android, iOS | Real device | |

# Smooth scrolling and animations

*English* · [Tiếng Việt](../../../vi/testcase/catalog/performance/smoothness.md)

Aspect: Performance (P) · Code: PSM · Related: ISC-02 (momentum scrolling), UAN (animations), DLG-0101 (very long lists), UIC-0304 (lists with many images)
Measures how smooth scrolling and animations are: dropped frames, stutter, high refresh rate screens, low-end devices.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Measure with a profile build (Flutter DevTools, Android GPU rendering, Xcode Instruments); a frame is slow when it takes more than 16 ms at 60 Hz, 8 ms at 120 Hz.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Scrolling |
| 02 | Animations, graphics screens |

## 01. Scrolling

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PSM-0101 | Scrolling a list with images and video | A feed / library list | 1. Scroll fast and measure the frames | The share of slow frames is low, no visible stutter | P1 | All | Real device, Tool | Android vitals – rendering |
| PSM-0102 | Scrolling on a low-end device | A low-end device | 1. Scroll the main list | Usable, little stutter | P2 | Android | Real device | Related: CDV-0101 |
| PSM-0103 | 120 Hz screen | A ProMotion / 120 Hz device | 1. Scroll | It runs at the high refresh rate and is not locked at 60 Hz unexpectedly | P3 | Android, iOS | Real device, Tool | |
| PSM-0104 | Scrolling on the web | Web, a mid-range computer | 1. Scroll a long page | Smooth, no hitch when images load | P2 | Web | Manual | |

## 02. Animations, graphics screens

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PSM-0201 | Smooth screen transitions and dialog opening | A profile build | 1. Measure the frames during screen transitions and when a dialog opens | No frozen frames (over 700 ms) | P2 | All | Tool | |
| PSM-0202 | 3D scenes, maps, video | A screen with heavy graphics | 1. Use it for 2 minutes and measure the frames | Reaches the target frame rate of the design (e.g. 30 / 60) | P2 | All | Real device, Tool | |
| PSM-0203 | Animations do not stutter the first time | The first run after installing | 1. Run the animations | No hitch (stutter caused by shader compilation) | P3 | Android, iOS | Real device | Flutter – UI performance |

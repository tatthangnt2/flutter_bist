# Startup time

*English* · [Tiếng Việt](../../../vi/testcase/catalog/performance/startup.md)

Aspect: Performance (P) · Code: PST · Related: RIN (correct startup), DLG-0301 (accounts with a lot of data), PSZ (size of the web build)
Measures the time from opening the app until it can be used: cold, warm and hot start; first load and reload on the web.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Measure with a release / profile build on a mid-range real device (record the device name); do not use a debug build or an emulator / simulator. The thresholds are for reference; the project sets its own thresholds in its test suite.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Mobile app |
| 02 | Web |

## 01. Mobile app

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PST-0101 | Cold start | The app has been force-quit (or the device was restarted) | 1. Open the app, measure until the first screen can be used | Below the threshold (reference: under 5 seconds according to Android vitals) | P1 | Android, iOS | Real device, Tool | Android vitals – launch time |
| PST-0102 | Warm start | The app was closed recently, and its process still exists | 1. Reopen it | Below the threshold (reference: under 2 seconds) | P2 | Android, iOS | Real device, Tool | |
| PST-0103 | Hot start | The app is in the background | 1. Come back to it | Almost instant (reference: under 1.5 seconds) | P2 | Android, iOS | Real device | |
| PST-0104 | Content shows early during startup | Slow network | 1. Open the app | Useful content (saved data, skeleton) shows before the new data arrives; the startup screen does not stay for long | P2 | Android, iOS | Real device | |
| PST-0105 | Startup on a low-end device | A low-end device | 1. Do a cold start | Not over the threshold for low-end devices (set by the project) | P2 | Android | Real device | Related: CDV-0101 |

## 02. Web

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PST-0201 | First page load on a slow network | A clean browser, with the network limited to slow 4G speed | 1. Open the page, measure until it can be used | Below the threshold; there is a loading screen that shows progress | P1 | Web | Tool | Web Vitals; Lighthouse |
| PST-0202 | Page reload with a cache | The page was opened before | 1. Reload it | Clearly faster than the first time | P2 | Web | Tool | |
| PST-0203 | Page load after a new version is deployed | A new version has just been deployed | 1. Open the page | The new parts load, the time is close to that of the first load, and there is no error | P3 | Web | Tool | Related: DCH-0201 |

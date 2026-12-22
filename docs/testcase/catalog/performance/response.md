# Response to actions

*English* · [Tiếng Việt](../../../vi/testcase/catalog/performance/response.md)

Aspect: Performance (P) · Code: PRS · Related: ITA-0103 (tap feedback), IIP-0101 (typing text), RER-0203 (no hang during heavy processing), IDB-0202 (single tap delay)
Measures the delay from an action to the response: tapping, typing, dragging, play / pause; the UI thread is not blocked.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Reference thresholds: visual feedback within about 100 ms (Apple); web INP under 200 ms; users notice a hang of 250 ms or more, Android ANR after a hang of 5 seconds.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Action delay |
| 02 | The UI thread is not blocked |

## 01. Action delay

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PRS-0101 | Measuring the tap delay on a low-end device | A low-end device | 1. Tap the main buttons and record slow-motion video to measure | Visual feedback is within the threshold | P2 | Android | Real device, Tool | |
| PRS-0102 | Typing is not delayed in a field with long text, formatting or suggestions | A field with long content / formatting / instant suggestions | 1. Type fast | The text keeps up with the typing and does not appear in chunks | P1 | All | Real device | |
| PRS-0103 | Play / pause, on / off respond at once | A player, a switch | 1. Tap it | The state changes at once | P1 | All | Real device | |
| PRS-0104 | Web: the INP metric | Web | 1. Measure INP on the main flow | Under 200 ms | P2 | Web | Tool | Web Vitals |

## 02. The UI thread is not blocked

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PRS-0201 | Heavy processing runs in the background | Compressing images, decrypting messages or files, reading a large file | 1. Start it 2. Try to scroll and tap while waiting | The UI is still smooth and can be tapped | P1 | All | Real device | |
| PRS-0202 | No ANR / hang warnings | Android vitals / Xcode Organizer | 1. Look at the hang report of the previous version | No new hangs on the screens of the main flow | P2 | Android, iOS | Tool | Android vitals |
| PRS-0203 | The press effect is not delayed when the list is heavy | A list with many images | 1. Tap an item | The press effect appears at once | P3 | All | Real device | |

# Memory

*English* · [Tiếng Việt](../../../vi/testcase/catalog/performance/memory.md)

Aspect: Performance (P) · Code: PME · Related: RRP-0101 (opening / closing many times), RRL-02 (low memory), UIC-0301 (very large images), DLG (large data)
Measures the memory the app uses: baseline, peak when viewing photos / videos, memory leaks when actions are repeated, memory released when leaving a screen.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Measure with Flutter DevTools (Memory), Android Studio Profiler, Xcode Instruments, the browser's tools.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Usage, peak |
| 02 | Memory leaks |

## 01. Usage, peak

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PME-0101 | Baseline memory after startup | The app has just been opened and is on the main screen | 1. Measure the memory | Below the project's threshold | P2 | Android, iOS | Tool | |
| PME-0102 | Peak memory when viewing many large images | A gallery / row of high-resolution images | 1. Browse through 50 images and measure | The threshold is not exceeded; images are decoded at the size they are shown | P1 | All | Tool | |
| PME-0103 | Peak memory during video playback and video calls | A video / call screen | 1. Play a video for 5 minutes and measure 2. Make a video call for 5 minutes and measure | Stable, does not increase gradually | P2 | Android, iOS | Tool | |
| PME-0104 | Memory is released when leaving a heavy screen | A heavy screen has been opened | 1. Leave the screen 2. Measure again | Memory goes down to near the previous level | P2 | All | Tool | |

## 02. Memory leaks

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PME-0201 | Memory does not keep growing when a screen is opened / closed 20 times | Any screen | 1. Measure before 2. Open / close it 20 times 3. Measure after (after garbage collection) | No significant accumulated growth | P1 | All | Tool | Related: RRP-0101 |
| PME-0202 | Animations, timers and connections stop when you leave the screen | A screen with a looping animation, a timer, a real-time connection | 1. Leave the screen 2. Check whether they are still running | They have stopped, and no objects are kept in memory | P2 | All | Tool | Related: UAN-0202 |
| PME-0203 | Web: a tab that stays open for a long time | The web app has been open for 1 hour, with normal use | 1. Measure the memory of the tab | It does not keep growing | P3 | Web | Tool | |

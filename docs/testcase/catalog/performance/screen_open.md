# Screen opening time

*English* · [Tiếng Việt](../../../vi/testcase/catalog/performance/screen_open.md)

Aspect: Performance (P) · Code: PSC · Related: ULD (loading indicator), PLD (loading data), RRP-0101 (opening / closing many times)
Measures the time from switching to a screen until it can be used: normal screens, heavy screens, reopening with a cache, switching tabs.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Measure with a release / profile build on a mid-range real device.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Opening a screen |

## 01. Opening a screen

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PSC-0101 | Normal screens open quickly | A list / details screen | 1. Open it, measure until the content shows | Below the project's threshold (reference: the screen layout shows at once, the content in under 1–2 seconds on a good network) | P1 | All | Real device, Tool | |
| PSC-0102 | Heavy screens have a loading indicator | A map, 3D, video or editor screen | 1. Open it | The app switches to the screen at once, with a loading indicator; the time until it can be used is below the project's threshold | P2 | All | Real device | |
| PSC-0103 | Reopening a screen is faster than the first time | The screen was opened before | 1. Reopen it | Faster (the cache is used) | P3 | All | Real device | Related: DCH-0101 |
| PSC-0104 | Switching tabs without waiting | A tab bar | 1. Switch back and forth between the tabs | The app responds at once, with no hitch | P2 | All | Real device | |
| PSC-0105 | A screen with animations does not stutter the first time it opens | The first run after installing | 1. Open a screen with animations | No clear hitch the first time (stutter caused by shader compilation) | P3 | Android, iOS | Real device | Flutter – UI performance |
| PSC-0106 | Web: opening a screen in a lazy-loaded bundle | Web, the screen is in a lazy-loaded bundle | 1. Open the screen for the first time | There is a loading indicator; below the project's threshold | P3 | Web | Tool | |

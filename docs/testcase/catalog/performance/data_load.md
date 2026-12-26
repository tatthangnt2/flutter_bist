# Data loading speed

*English* · [Tiếng Việt](../../../vi/testcase/catalog/performance/data_load.md)

Aspect: Performance (P) · Code: PLD · Related: ULD (loading indicator), CNW (network types), FPG (pagination), PNW (network usage)
Measures the time to load data from the server: the first page of a list, the main APIs, images, loading more, on a good network and on a slow network. The time to open a detail screen is in PSC.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Loading lists and calling the API |
| 02 | Loading images, loading more |

## 01. Loading lists and calling the API

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PLD-0101 | First page of a list on a good network | Good Wi-Fi | 1. Open the list, measure the time until the data shows | Below the project's threshold | P1 | All | Real device, Tool | |
| PLD-0102 | First page of a list on a slow network | The network is limited to 3G-like speed | 1. Open the list | Below the threshold for slow networks; there is a loading indicator | P2 | All | Tool | |
| PLD-0103 | Response time of the main API calls | A measuring tool (DEV) | 1. Measure the response time of each API in the main flow | Below the project's threshold (e.g. p95) | P2 | All | Expert | |
| PLD-0104 | No unnecessary API calls | A tool that shows requests | 1. Open a screen | The same API is not called several times, and no unused API is called | P2 | All | Expert | Related: PNW |

## 02. Loading images, loading more

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PLD-0201 | Images are loaded in a suitable size | A list with images | 1. Look at the size of the downloaded images | Thumbnails for the list, large images only when viewing the details | P2 | All | Expert | |
| PLD-0202 | Loading more does not cause a hitch | A list with several pages | 1. Keep scrolling to the end | The next page loads before the user reaches the end (as designed), and scrolling does not hitch | P2 | All | Real device | |
| PLD-0203 | Parallel loads do not block each other | A screen with several blocks that load separately | 1. Open the screen | Each block shows as soon as it is ready, without waiting for the slowest block | P3 | All | Manual | |

## Re-run on the device matrix

Measure the thresholds of cluster 01 again on Wi-Fi, 4G and a slow 3G-like network (see `compatibility/network_type.md`).

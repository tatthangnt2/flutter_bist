# Network and mobile data usage

*English* · [Tiếng Việt](../../../vi/testcase/catalog/performance/network_usage.md)

Aspect: Performance (P) · Code: PNW · Related: PLD-0104 (no unnecessary API calls), PLD-0201 (images in the right size), DSY-0205 (retries back off), RRL-0302 (data saving), CNW (network types)
Measures the amount of network data the app uses: downloading again data it already has, images / video in the right size, video autoplay on a mobile network, repeated API calls in the background or after errors.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Amount of data |

## 01. Amount of data

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PNW-0101 | Data used in a normal session | The data statistics of the app have been reset | 1. Use the main flow for 15 minutes 2. Look at the data used | Within the level set by the project | P3 | Android, iOS | Real device | |
| PNW-0102 | What the app already has is not downloaded again | A screen and images have been viewed | 1. Go back to the screen 2. Look at the network requests | The cache is used; not everything is downloaded again | P2 | All | Tool | Related: DCH |
| PNW-0103 | Videos do not autoplay on a mobile network (if designed) | A mobile network, an autoplay setting | 1. Scroll past a video | As set in the settings (no autoplay / low-quality playback) | P2 | Android, iOS | Real device | |
| PNW-0104 | No repeated network calls in the background | The app is in the background | 1. Watch the network requests for 10 minutes | No continuous polling other than what is designed | P2 | All | Tool | |
| PNW-0105 | Retries after an error back off | The server fails for a long time | 1. Watch how often it retries | The gaps get longer and longer, up to a maximum; the server is not flooded | P2 | All | Tool | |
| PNW-0106 | Downloaded and uploaded data is compressed | A tool that shows requests | 1. Look at the compression headers and the size of uploaded images | Text data is compressed; uploaded images are compressed as designed | P3 | All | Expert | |

# Size of the app, the web build and the data on the device

*English* · [Tiếng Việt](../../../vi/testcase/catalog/performance/app_size.md)

Aspect: Performance (P) · Code: PSZ · Related: PST-0201 (first web load), DCH-03 (clearing the cache, limits), DLG-0302 (data that grows over time)
Measures size: the package that is downloaded from the store, the web build, the data that the app stores on the device over time.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | App package, web build |
| 02 | Data on the device |

## 01. App package, web build

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PSZ-0101 | Download size on the store | A release build | 1. Look at the download size (App Store Connect, Play Console) | Within the project's target | P3 | Android, iOS | Tool | |
| PSZ-0102 | No unusual growth between two versions | The new version and the previous version | 1. Compare the sizes | Any increase has a reason (a new feature); an unusually large increase is reviewed (unnecessary resources, unnecessary libraries) | P2 | All | Tool | |
| PSZ-0103 | Size of the web build | The web version | 1. Look at the total size of the first load (compressed) | Within the target; parts that are rarely used are lazy-loaded | P2 | Web | Tool | |
| PSZ-0104 | Resources have the right size | The app package | 1. Go through the images, fonts and sounds in the package | No resource is too large / unused | P3 | All | Expert | |

## 02. Data on the device

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PSZ-0201 | The size of the app is shown correctly | The storage management screen in the app | 1. Compare it with the size that the operating system reports | Approximately the same | P3 | Android, iOS | Manual | |
| PSZ-0202 | Cache size after many days of use | The app has been used for many days, and many photos / videos have been viewed | 1. Watch the size over time | It does not keep growing; it can be cleared | P2 | Android, iOS | Manual | |
| PSZ-0203 | Temporary files are cleaned up | Photos, videos, audio recordings have been sent | 1. Look at the temporary folder (test build) | Temporary files are deleted after sending | P3 | Android, iOS | Expert | |

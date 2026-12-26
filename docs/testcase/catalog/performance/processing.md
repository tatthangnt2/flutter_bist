# Processing speed

*English* · [Tiếng Việt](../../../vi/testcase/catalog/performance/processing.md)

Aspect: Performance (P) · Code: PPR · Related: PRS-0201 (processing runs in the background), ULD-03 (progress), DIE-0205 (exporting a lot of data), DCV-0301 (compressing images)
Measures the time of heavy processing on the device and on the server: compressing and resizing images / video, encryption, importing / exporting files, large calculations.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Processing on the device |
| 02 | Processing on the server |

## 01. Processing on the device

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PPR-0101 | Compressing / resizing many images before sending | The maximum number of images is selected, in high resolution | 1. Send them, measure the processing time | Below the project's threshold; progress is shown | P2 | All | Real device | |
| PPR-0102 | Processing a video before sending | A video whose length is close to the limit | 1. Send it | Below the threshold; progress is shown; it can be canceled | P2 | Android, iOS | Real device | |
| PPR-0103 | Encrypting / decrypting messages and files | End-to-end encrypted messages / files | 1. Open a long conversation, a large file | Decrypting does not make the UI hitch, and the time is acceptable | P2 | All | Real device | |
| PPR-0104 | Web: processing in the browser | Web, a low-end computer | 1. Run a heavy processing task | The tab does not hang | P3 | Web | Manual | |

## 02. Processing on the server

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PPR-0201 | Exporting a large report / file | A lot of data (DEV) | 1. Export it, measure the time | Below the threshold; if it takes too long, it runs in the background and a message shows when it is done | P2 | All | Manual | |
| PPR-0202 | Importing a large file | A file with many rows | 1. Import it, measure the time | Below the threshold; progress is shown | P2 | All | Manual | |
| PPR-0203 | A long-running server task has the correct timeout | A task that takes a long time to process (generating music, converting formats) | 1. Send the request | A processing state and an estimated time are shown; the app does not time out too early | P2 | All | Manual | |

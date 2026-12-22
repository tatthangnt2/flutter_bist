# Load and overload

*English* · [Tiếng Việt](../../../vi/testcase/catalog/performance/load.md)

Aspect: Performance (P) · Code: PLT · Related: SAB (rate limits), DDU-0103 (creating duplicates at the same time), SAP-0203 (page size limit)
Checks the server when many users use it at the same time: normal load, a sudden spike, overload; the app works correctly when the server is slow or rejects requests because of overload.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Run these cases only on a DEV / staging server, by dev / ops with a load testing tool (e.g. k6); do not run them on Production.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Kinds of load |
| 02 | The app when the server is overloaded |

## 01. Kinds of load

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PLT-0101 | Normal load with the expected number of users | A script of the main flow, the expected number of concurrent users | 1. Run it for 15 minutes | The p95 response time is below the threshold, no errors | P2 | All | Expert | |
| PLT-0102 | A sudden spike in load | The load grows many times over within a few seconds (an event, a mass notification) | 1. Run it | The server does not crash; it goes back to normal after the spike | P2 | All | Expert | |
| PLT-0103 | Finding the limit (overload) | The load increases gradually | 1. Run until there are errors | The threshold is known; when overloaded, the server rejects requests in a controlled way (429 / 503), and no data is damaged | P3 | All | Expert | |
| PLT-0104 | Many users write to the same data at the same time | Many users like / comment on / sign up for the same item | 1. Run them at the same time | The counters and the data are correct, with no duplicates and nothing lost | P2 | All | Expert | Related: DIT, DDU |

## 02. The app when the server is overloaded

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PLT-0201 | The server returns 429 / 503 | The DEV server simulates overload | 1. Use the app | A message says that the server is busy and to try again later (Retry-After is respected if it is present); the app does not retry in rapid succession | P2 | All | Manual | Related: PNW-0105 |
| PLT-0202 | Real-time connection with many users | A crowded chat room / live stream (DEV) | 1. Join and send messages | All messages arrive, and the delay is acceptable | P3 | All | Expert | |

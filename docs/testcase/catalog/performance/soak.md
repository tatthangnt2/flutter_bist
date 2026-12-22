# Long running (soak)

*English* · [Tiếng Việt](../../../vi/testcase/catalog/performance/soak.md)

Aspect: Performance (P) · Code: PSK · Related: PME-02 (memory leaks), RRP (repeating many times), RAU-0103 (playing for a long time), RNW-0202 (real-time connection)
Checks the app and the server when they run nonstop for many hours: they do not get slower over time, resources do not leak, connections stay alive.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | The app runs for a long time |
| 02 | The server runs for a long time |

## 01. The app runs for a long time

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PSK-0101 | Using the app nonstop for 1 hour | A real device | 1. Use the main flows nonstop for 1 hour | It does not get slower over time, no crash; memory is stable | P2 | Android, iOS | Real device | |
| PSK-0102 | Leaving the app open all day | A tablet / web page that is left open (a display screen, a device at a counter) | 1. Leave it open for 8 hours and use it now and then | The real-time connection is still alive / reconnects by itself; the session is refreshed correctly; the UI does not freeze | P2 | All | Manual | |
| PSK-0103 | Background playback for many hours | A long playlist is playing | 1. Play for 3 hours | It does not stop abnormally, no memory leak | P3 | Android, iOS | Real device | |

## 02. The server runs for a long time

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| PSK-0201 | Normal load for many hours | A DEV / staging server, a normal level of load | 1. Run for 4–8 hours | The response time does not keep increasing; memory and database connections are stable | P3 | All | Expert | |
| PSK-0202 | Periodic tasks running for many days | Scheduled tasks (paying out money, reminders, data cleanup) | 1. Watch many cycles | Each cycle runs exactly once; none is skipped, none is repeated | P2 | All | Expert | Related: DTZ-04 |

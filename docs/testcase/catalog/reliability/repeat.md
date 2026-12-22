# Repeating many times

*English* · [Tiếng Việt](../../../vi/testcase/catalog/reliability/repeat.md)

Aspect: Reliability (R) · Code: RRP · Related: IRP (rapid actions within a few seconds), PME (memory), PSK (long running)
Checks for errors that build up when an action is repeated many times (10–20 times): getting slower and slower, memory leaks, state errors, duplicate data.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Repeated opening and closing |
| 02 | Repeated data actions |
| 03 | Repeated account and configuration changes |

## 01. Repeated opening and closing

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RRP-0101 | Opening / closing a screen 20 times | Any screen (especially a heavy one: video, map, 3D) | 1. Open it, then go back, 20 times | It does not get slower and slower, it does not crash, memory does not keep growing | P1 | All | Real device, Tool | Related: PME |
| RRP-0102 | Opening / closing a dialog or sheet 20 times | A button that opens a layer | 1. Open and close it 20 times | The overlay does not get stuck, no slowdown | P2 | All | Manual | |
| RRP-0103 | Playing / pausing media many times | A player | 1. Open different media 20 times | No overlapping sound, no memory leak | P2 | All | Real device | Related: RAU |

## 02. Repeated data actions

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RRP-0201 | Creating / deleting many times | A feature to create and delete | 1. Create an item, then delete it, 10 times | The data is correct, the counter is correct, there are no ghost items | P2 | All | Manual | Related: DIT |
| RRP-0202 | Sending many messages / comments in a row | Chat, comments | 1. Send 20 messages one after another (at normal speed, not fast on purpose) | All 20 are there, in the correct order, with no duplicates | P1 | All | Manual | |
| RRP-0203 | Refreshing a list many times | A list | 1. Pull to refresh 20 times | Nothing is duplicated, it does not get slower and slower | P2 | All | Manual | Related: DDU-0202 |

## 03. Repeated account and configuration changes

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RRP-0301 | Signing in / out many times | Two test accounts | 1. Sign in as A, sign out, sign in as B, repeat 5 times | The data of the two accounts is not mixed, no session error, push notifications go to the correct account | P1 | All | Manual | Related: DST-0303, FPU |
| RRP-0302 | Rotating the screen many times | A screen with data | 1. Rotate it 10 times | The data is still there, no slowdown | P3 | Android, iOS | Manual | Related: RRS-0201 |
| RRP-0303 | Changing the language and dark mode many times | The app | 1. Switch back and forth many times | No display error is left behind | P3 | All | Manual | |

# Losing and regaining the network, server errors

*English* · [Tiếng Việt](../../../vi/testcase/catalog/reliability/network_recovery.md)

Aspect: Reliability (R) · Code: RNW · Related: DSY (offline sync), UER-02 (error screens), CNW (network types), ULD-04 (long loading)
Checks the app when the network is lost, is unstable, comes back; when the server returns an error, is slow, drops the connection partway.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

How to cause the errors: airplane mode, turning Wi-Fi off, limiting the bandwidth (Network Link Conditioner, the browser's developer tools); cause server errors only on DEV.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Losing the connection |
| 02 | Back online |
| 03 | Unstable or slow network |
| 04 | Server errors |

## 01. Losing the connection

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RNW-0101 | Losing the connection while a list is loading | Loading is in progress | 1. Turn the network off | Loading stops, an error with a way to retry shows; the data already there is kept | P1 | All | Manual | Related: ULD-0402 |
| RNW-0102 | Losing the connection while sending | Send was tapped | 1. Turn the network off at once | A message says that it could not be sent / it is put in a queue (as designed); the data is not lost | P0 | All | Manual | Related: DSY |
| RNW-0103 | There is an offline indicator | Offline | 1. Look at the app | An offline indicator shows (as designed); actions that need the network show a clear message | P2 | All | Manual | |

## 02. Back online

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RNW-0201 | Reloading works once back online | A network error screen is showing | 1. Turn the network on | It reloads automatically, or the retry button works | P1 | All | Manual | |
| RNW-0202 | The real-time connection is restored | A chat / live screen | 1. Turn the network off 2. Turn it back on | It reconnects and receives all the missed data (as in DSY-0304) | P1 | All | Manual | |
| RNW-0203 | The session is still there when back online | Offline for a long time | 1. Turn the network on | The user is not signed out without a good reason | P2 | All | Manual | Related: SSS |

## 03. Unstable or slow network

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RNW-0301 | Turning the network on and off repeatedly | The app is in use | 1. Turn the network on / off many times within 30 seconds | No crash, no duplicate data, no flood of error messages | P2 | All | Manual | Related: UER-0205 |
| RNW-0302 | Very slow network | Low bandwidth, high latency | 1. Go through the main flow | A loading indicator shows, a message shows when the wait times out, no hang | P1 | All | Manual | |
| RNW-0303 | Switching from Wi-Fi to mobile data partway | Loading / sending is in progress | 1. Move out of Wi-Fi range | Loading / sending does not have to start over from the beginning; no data is lost | P2 | Android, iOS | Real device | Related: CNW-0103 |

## 04. Server errors

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RNW-0402 | The server does not respond (timeout) | The server hangs | 1. Do an action | A message shows when the wait times out, no endless spinner | P1 | All | Manual | |

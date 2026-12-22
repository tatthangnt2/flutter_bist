# Sync and offline

*English* · [Tiếng Việt](../../../vi/testcase/catalog/data/sync.md)

Aspect: Data (D) · Code: DSY · Related: DCF (conflicts), DDU (duplicates), RNW (losing the connection), DCH (cache), DIT (consistency)
Checks data between the device and the server, and between devices: actions done offline are kept and sent again, nothing is duplicated, all devices / the web show the same data.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Actions while offline |
| 02 | Resending when back online |
| 03 | Sync between devices and the web |

## 01. Actions while offline

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DSY-0101 | Offline actions are kept | The app supports offline use; the network is off | 1. Do an action | The action is put in a queue and the UI shows "waiting to send" (as designed) | P1 | All | Manual | |
| DSY-0102 | Offline actions are kept after closing the app | There are actions waiting to be sent | 1. Force-quit the app 2. Reopen it | The queue is still there | P1 | All | Manual | |
| DSY-0103 | An app without offline support says so clearly | The app does not support offline use; the network is off | 1. Try to send | A message says there is no connection; the entered data is not lost | P1 | All | Manual | Related: RNW |
| DSY-0104 | The queue is full | The queue has a limit | 1. Do more offline actions than the limit | A message says the queue is full; the earlier actions are not lost | P3 | All | Manual | |

## 02. Resending when back online

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DSY-0201 | Waiting actions are sent automatically when back online | There are actions waiting to be sent | 1. Turn the network on | Sent automatically; the UI no longer shows "waiting to send" | P1 | All | Manual | |
| DSY-0202 | Resending does not create duplicates | The network is unstable while sending | 1. Send while the network is unstable | The server has only one record for each action | P0 | All | Manual | Related: DDU |
| DSY-0203 | Actions are sent in the correct order | Several waiting actions (create, then edit) | 1. Turn the network on | They are done in the correct order; the final result is correct | P1 | All | Manual | |
| DSY-0204 | The server rejects a waiting action | An action that is no longer valid when it is sent (the record has been deleted) | 1. Turn the network on | The user is told which action could not be sent, and why | P2 | All | Manual | Related: DCF |
| DSY-0205 | Sending is not repeated forever when it fails | The server fails for a long time | 1. Leave the app running | Retries back off with longer and longer gaps; the server is not flooded; no battery drain | P2 | All | Tool | Related: PNW |

## 03. Sync between devices and the web

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DSY-0301 | An edit on one device shows on the other | Signed in with the same account on two devices / on the web | 1. Edit / delete on device A 2. Look at device B | B shows the change (at once if it is real-time, or after a refresh) | P1 | All | Manual | |
| DSY-0302 | Personal status is synced | Items were read, liked, saved on device A | 1. Look at them on device B | The same status | P2 | All | Manual | |
| DSY-0303 | Syncing to the device's calendar and contacts | A feature that adds to the calendar / contacts | 1. Add, edit, delete | The device's calendar / contacts update correctly, with no duplicate entries | P2 | Android, iOS | Real device | |
| DSY-0304 | A real-time connection is lost and restored | A real-time screen (chat, comments) | 1. Turn the network off 2. Have another user send something 3. Turn the network on | All the missed content is shown, with no duplicates | P1 | All | Manual | Related: RNW |

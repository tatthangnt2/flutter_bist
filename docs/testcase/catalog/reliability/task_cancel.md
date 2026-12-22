# Canceling and resuming long tasks

*English* · [Tiếng Việt](../../../vi/testcase/catalog/reliability/task_cancel.md)

Aspect: Reliability (R) · Code: RCN · Related: ULD-03 (progress), ULD-0404 (canceling), RLC-03 (unfinished actions when going to the background), FCA (canceling a business action)
Checks long tasks (uploading, downloading, exporting a file, processing video): canceling partway, resuming after an interruption, leaving the screen while the task is running, reporting the result.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Canceling partway |
| 02 | Resuming after an interruption |
| 03 | Leaving the screen while a task is running |

## 01. Canceling partway

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RCN-0101 | Canceling an upload | A large file is being uploaded | 1. Tap cancel | The upload stops completely; no partial file is left on the server; a message says it was canceled | P1 | All | Manual | |
| RCN-0102 | Canceling a download | A download is in progress | 1. Tap cancel | The download stops; no broken file is left on the device | P2 | All | Manual | |
| RCN-0103 | Canceling processing (compressing, exporting) | Processing is in progress | 1. Tap cancel | Processing stops, the UI goes back to its previous state | P2 | All | Manual | |
| RCN-0104 | Canceling a task, then doing it again | A task has been canceled | 1. Do the same task again | It runs normally, with nothing mixed in from the canceled task | P2 | All | Manual | |

## 02. Resuming after an interruption

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RCN-0201 | Losing the connection during an upload | An upload is in progress | 1. Turn the network off 2. Turn it back on | The upload continues / can be retried (as designed), without having to choose the file again | P1 | All | Manual | Related: RNW |
| RCN-0202 | Going to the background during an upload / download | An upload / download is in progress | 1. Send the app to the background for a few minutes 2. Come back | As designed (continues in the background / pauses), with a clear result | P1 | Android, iOS | Real device | Related: RLC-0302 |
| RCN-0203 | Closing the app during an upload / download | An upload / download is in progress | 1. Force-quit the app 2. Reopen it | The task continues / is reported as failed; it does not hang at "loading" forever | P2 | Android, iOS | Manual | |

## 03. Leaving the screen while a task is running

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RCN-0301 | A task keeps running after you leave the screen | A task designed to run in the background (posting before the photos have finished uploading) | 1. Leave the screen | The task continues; there is an app-wide progress indicator; a message shows when it is done | P1 | All | Manual | |
| RCN-0302 | The app asks first when leaving the screen would cancel a task | A task that does not run in the background | 1. Leave the screen | The app asks before canceling (as designed) | P2 | All | Manual | |
| RCN-0303 | The result arrives when you are already on another screen | The task finishes while the user is on another screen | 1. Wait | The message shows correctly and does not break the current screen | P2 | All | Manual | Related: UFB-0105 |

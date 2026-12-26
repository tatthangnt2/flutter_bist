# Low resources

*English* · [Tiếng Việt](../../../vi/testcase/catalog/reliability/low_resource.md)

Aspect: Reliability (R) · Code: RRL · Related: PME (memory), PBT (battery), CSY (battery saving), CDV (low-end devices), DMD (files)
Checks the app when the device is short of resources: low memory, nearly full disk, low battery, battery / data saving modes.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Nearly full disk |
| 02 | Low memory |
| 03 | Low battery, saving modes |

## 01. Nearly full disk

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RRL-0101 | Saving data when the disk is nearly full | The device storage is nearly full | 1. Save a draft, download a file | A clear message that there is not enough space; existing data is not corrupted | P2 | Android, iOS | Real device | |
| RRL-0102 | Taking photos and recording audio when the disk is nearly full | The device storage is nearly full | 1. Take a photo / record audio | A clear message, no crash | P2 | Android, iOS | Real device | |
| RRL-0103 | Updating the app when the disk is nearly full | The device storage is nearly full | 1. Update from the store, open the app | If the update fails, the old version still works | P3 | Android, iOS | Real device | |

## 02. Low memory

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RRL-0201 | The main flow on a device with little RAM | A low-end device (2–3 GB RAM) | 1. Go through the main flow, view many photos and videos | No crash; the operating system does not kill the app while it is in use | P1 | Android | Real device | Related: CDV, PME |
| RRL-0202 | Many other apps are running | On a child screen with unfinished input; many heavy apps are open at the same time | 1. Come back to the app | No crash; the app returns to the correct screen, and the data being entered is still there | P2 | Android, iOS | Real device | |

## 03. Low battery, saving modes

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RRL-0301 | Battery saving mode | Battery Saver / Low Power Mode is on | 1. Use the app, leave it in the background | It works correctly; animations and background tasks are reduced in line with the operating system; notifications still arrive (as designed) | P2 | Android, iOS | Real device | Related: CSY |
| RRL-0302 | Data saving mode | Data Saver / Low Data Mode is on | 1. Use the app | Videos do not play by themselves, images use less data (as designed) | P3 | Android, iOS | Manual | Related: PNW |
| RRL-0303 | Low battery during a long task | The battery is below 5%, an upload / call is in progress | 1. Wait until the system warns about the low battery | The task continues, or stops with a message and can be continued after the device is charged; no data is lost | P3 | Android, iOS | Real device | |

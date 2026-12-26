# App versions, in-place updates, minimum version

*English* · [Tiếng Việt](../../../vi/testcase/catalog/compatibility/app_upgrade.md)

Aspect: Compatibility (C) · Code: CAV · Related: RIN-0102 (first launch after an update), DST-0302 (data is kept after an update), DCV-0303, DCV-0304 (data between versions), DCH-0202 (a new web version)
Checks what is specific to app versions: installing over the old version, a version that is too old being forced to update, the message about a new version, downgrading, several versions running with the same server.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Installing over the old version, downgrading |
| 02 | Minimum version, message about a new version |

## 01. Installing over the old version, downgrading

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CAV-0101 | Installing over the previous version | Version N − 1 has been used, has data and is signed in | 1. Install version N over it 2. Open the app | No crash; the user is still signed in, and the data and settings are still there | P0 | Android, iOS | Real device | |
| CAV-0102 | Installing over a much older version | The oldest version that still has users | 1. Install the new version over it 2. Open the app | The data is migrated correctly across many versions; no crash | P1 | Android, iOS | Real device | |
| CAV-0103 | Installing the test build over the store build and the other way around | The release build and the test build have the same app ID | 1. Install each one over the other | As designed (it installs / a message says that the signature is different) | P3 | Android | Real device | |
| CAV-0104 | Downgrading (if allowed) | An older version has been installed over the new version | 1. Open the app | The new version's data does not cause a crash; or a message says that the data needs to be cleared | P3 | Android | Real device | |
| CAV-0105 | Uninstalling and reinstalling | The app is installed and has data | 1. Uninstall it 2. Reinstall it | Like a new install; the data on the server can be loaded again | P2 | Android, iOS | Real device | |

## 02. Minimum version, message about a new version

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CAV-0201 | A version below the minimum is forced to update | The server sets a minimum version that is higher than the running version | 1. Open the app | A forced update screen with a button to the store; the app cannot be used any further | P1 | Android, iOS | Manual | |
| CAV-0202 | A new version that is optional | There is a newer version, and it is optional | 1. Open the app | A message shows once and can be skipped; it does not keep coming back | P2 | All | Manual | |
| CAV-0203 | The button that checks for updates | A settings screen with a version item | 1. Tap the button | It correctly says that this is the latest version / that there is a new version | P3 | All | Manual | |
| CAV-0204 | An old version that is still supported calls the new server | The server has been updated; the old app version is still supported | 1. Run the main flow with the old version | It works correctly and ignores the new fields | P1 | Android, iOS | Manual | |
| CAV-0205 | The version number is shown correctly | The About / settings screen | 1. Look at it | The version and the build number are those of the installed package | P3 | All | Manual | |

## Re-run on the device matrix

Re-run after every install over the old version (CAV-0101):
- RIN-0102 (first launch after an update), DST-0302 (the data is still there)
- DCV-0303 (reading data from the old version)
- DCH-0201, DCH-0202 (a new web version)

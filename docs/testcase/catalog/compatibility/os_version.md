# OS versions

*English* · [Tiếng Việt](../../../vi/testcase/catalog/compatibility/os_version.md)

Aspect: Compatibility (C) · Code: COV · Related: CPL (platforms), IKB-09 (keyboard bugs only on iOS 26+), ULY-0203 (edge-to-edge on Android 15+), INV-0108 (predictive back on Android 14+), SOP (notification permission on Android 13+)
Checks the app on the minimum OS version, on the latest version, and on the versions where behavior changed.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Minimum version, latest version |
| 02 | Versions where behavior changed |

## 01. Minimum version, latest version

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| COV-0101 | The minimum OS version the app supports | A device / emulator / simulator with the lowest version | 1. Install the app, open it, run the main flow | It works correctly | P1 | Android, iOS | Manual | |
| COV-0102 | The latest OS version | A device with the newest OS version (including the beta when the final OS version is about to come out) | 1. Run the P0 cases | They pass | P0 | Android, iOS | Real device | |
| COV-0103 | A device below the minimum OS version | A device with a version lower than the minimum | 1. Search in the store / install | The store does not allow the installation, or the app says that an upgrade is needed | P3 | Android, iOS | Manual | |
| COV-0104 | A bug that happens on only one OS version | A known bug that depends on the OS version | 1. Repeat the steps on that version and on other versions | The version with the bug is recorded clearly; the fix works on every version | P1 | Android, iOS | Real device | |

## 02. Versions where behavior changed

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| COV-0201 | Notification permission (Android 13+) | Android 13+, a new install | 1. Open the app | The app asks for the notification permission at the right time; if it is denied, the app handles that correctly (as in SOP) | P1 | Android 13+ | Real device | |
| COV-0204 | The keyboard returns to the old field by itself (iOS 26+) | iOS 26+ | 1. Run IKB-0901–IKB-0907 | They pass | P0 | iOS 26+ | Real device | |
| COV-0206 | Reviewing the release notes of a new OS version | There is a new OS version | 1. Read the list of behavior changes 2. Add cases for the changes that affect the app | The library has cases for the changes that affect the app | P2 | Android, iOS | Manual | Android – Behavior changes; iOS release notes |

## Re-run on the device matrix

Re-run on the minimum and the latest OS version:
- INV-0108 (predictive back, Android 14+)
- ULY-0203 (edge-to-edge, Android 15+)
- INU-0105 (access to only some photos)
- IKB-0901 to IKB-0907 (keyboard after native UI, iOS 26+)

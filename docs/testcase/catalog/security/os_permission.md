# OS permissions

*English* · [Tiếng Việt](../../../vi/testcase/catalog/security/os_permission.md)

Aspect: Security (S) · Code: SOP · Related: INU-0105 (limited photo access), INU-0204 (camera denied), INU-0404 (opening Settings), RIN-0104 (denying permissions on the first launch), FPU-0303 (turning off the notification permission), COV-0201 (notification permission on Android 13+), CBR-0204 (browser permissions)
Checks requesting and using the permissions for the camera, microphone, photos, location, notifications, contacts and Bluetooth: requested at the right moment, explained first, every state covered (allowed / denied / partial / one time), revoked while in use.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Requesting a permission |
| 02 | Permission states |
| 03 | Revoking and changing a permission |

## 01. Requesting a permission

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SOP-0101 | A permission is requested only when it is needed | A new install | 1. Use the app until a permission is needed | Nothing is asked right after the app opens; the camera permission is asked for only after tapping the button for taking a photo, the location permission only after tapping the location button | P1 | Android, iOS | Real device | Apple HIG – Privacy |
| SOP-0102 | An explanation comes before the permission request | A feature that needs a permission | 1. Start the feature | A screen / sentence explains why the permission is needed (as designed); the iOS permission description string is clear and in the correct language | P2 | Android, iOS | Real device | |
| SOP-0103 | Permissions that are not needed are not requested | A list of the features | 1. Use all the main features | No unrelated permission dialog appears | P2 | Android, iOS | Real device | Related: SCF-0105 |

## 02. Permission states

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SOP-0201 | Allowing a permission | The permission dialog is open | 1. Allow it | The feature works at once, with no need to do the action again | P1 | Android, iOS | Real device | |
| SOP-0202 | Denying a permission | The permission dialog is open | 1. Deny it | The feature clearly says that it needs the permission, with a button that opens Settings; the rest of the app can still be used | P0 | Android, iOS | Real device | |
| SOP-0203 | A permission is denied and not asked for again (Android) | The permission has been denied twice | 1. Use the feature again | The app does not keep repeating a useless permission dialog; it tells the user to open Settings | P1 | Android | Real device | |
| SOP-0204 | One-time permission, permission only while using the app | "Only this time" / "While using the app" was chosen | 1. Use the feature 2. Exit the app, reopen it | "Only this time": the permission is asked for again the next time the app is opened; "While using the app": it is not asked for again, but the location is not available while the app is in the background | P2 | Android, iOS | Real device | |
| SOP-0205 | Approximate location | Approximate location is granted | 1. Use a location feature | The feature works with the approximate location; the precise location is asked for only when the feature really needs it | P3 | Android, iOS | Real device | |

## 03. Revoking and changing a permission

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SOP-0301 | Revoking a permission while the app is in the background | The permission has been granted | 1. Go to Settings and revoke it 2. Come back to the app | No crash (Android may restart the app); the feature says that it needs the permission | P1 | Android, iOS | Real device | |
| SOP-0302 | Granting a permission in Settings and coming back | The permission has been denied | 1. Open Settings and grant it 2. Come back | The app gets the new permission, and the feature works | P1 | Android, iOS | Real device | |
| SOP-0303 | The system revokes the permissions of an app that has not been used for a long time | Android automatically revokes the permissions of unused apps | 1. Reopen the app after a long time | The permission is requested again when it is needed, with no error | P3 | Android | Real device | |

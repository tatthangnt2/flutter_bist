# Secure storage on the device

*English* · [Tiếng Việt](../../../vi/testcase/catalog/security/secure_storage.md)

Aspect: Security (S) · Code: SSG · Related: STK-01 (storing tokens), DST-0303 (signing out deletes data), DCH-0103 (the cache is not mixed between accounts), SSD (sensitive data)
Checks sensitive data stored on the device: it is encrypted / in secure storage, does not end up in a backup unexpectedly, cannot be read from outside the app, is deleted when signing out / deleting the account. Tokens have their own file, `security/token.md`.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Where data is stored, backup |
| 02 | App lock |

## 01. Where data is stored, backup

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SSG-0101 | Sensitive data is encrypted on the device | Messages, encryption keys, personal data stored for offline use | 1. Look at the app's files and database (rooted device / test build) | Sensitive data cannot be read as plaintext | P1 | Android, iOS | Expert | OWASP MASVS STORAGE |
| SSG-0102 | Sensitive files are not kept in shared storage | Downloaded files, temporary photos | 1. Look at the shared storage / the photo library | Sensitive files are not in a place that other apps can read (unless the user chose to save them there) | P1 | Android | Expert | |
| SSG-0103 | Device backup | iCloud / Google backup | 1. Check the app's backup configuration | Sensitive data is excluded from the backup (as designed) | P2 | Android, iOS | Expert | |
| SSG-0104 | Data is deleted when the account is deleted | A test account | 1. Delete the account 2. Look at the data on the device | No data of the account is left | P1 | All | Expert | Related: SPV-0201 |

## 02. App lock

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SSG-0201 | App lock with a PIN / biometrics (if available) | App lock is on | 1. Leave the app in the background longer than the set time 2. Come back | The app must be unlocked before the content is visible | P2 | Android, iOS | Manual | |
| SSG-0202 | Entering a wrong app lock code many times | App lock is on | 1. Enter wrong codes until the threshold is reached | A delay / a lock / sign-out, as designed | P2 | Android, iOS | Manual | Related: SAB |
| SSG-0203 | Content is not exposed before unlocking | App lock is on | 1. Open the app from a notification, from the app switcher | The content is not visible before the app is unlocked | P2 | Android, iOS | Manual | Related: SSD-0201 |
| SSG-0204 | App lock does not lose work in progress | App lock is on; you are in the middle of writing and open the photo picker or camera | 1. Choose a photo and return to the app 2. Unlock the app if asked | Back on the screen where you were writing; the text is still there and the photo is received | P1 | Android, iOS | Real device | Near-exception; related: INU-0502 |

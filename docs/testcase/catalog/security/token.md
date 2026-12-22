# Tokens and credentials

*English* · [Tiếng Việt](../../../vi/testcase/catalog/security/token.md)

Aspect: Security (S) · Code: STK · Related: SSS (sessions), SSG (secure storage), SAP-0102 (signing key), SSD-0301 (logs)
Checks the tokens and credentials on the device: where they are stored, that they are deleted when signing out / uninstalling the app, that they are not exposed to the outside, that no secret keys are in the app / repo.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Storing and deleting tokens |
| 02 | The app's keys and secrets |

## 01. Storing and deleting tokens

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| STK-0101 | Tokens are kept in secure storage | The app is signed in (rooted device / test build) | 1. Look at where the token is stored | Keychain / Keystore / encrypted storage; not in a plain file, not in plain preferences | P1 | Android, iOS | Expert | |
| STK-0102 | Signing out deletes the token on the device | Signed in | 1. Sign out 2. Look at the storage | The token is gone | P0 | All | Expert | |
| STK-0103 | Uninstalling the app and installing it again | Signed in, then the app was uninstalled | 1. Install the app again and open it | It does not sign in by itself with the old token (the iOS Keychain may still have the token: as designed, and the app handles it) | P2 | Android, iOS | Real device | |
| STK-0104 | Web: the token cannot be read by other scripts | Web | 1. Check where the token is stored (HttpOnly cookie / memory) | As designed; the token is not kept where a third-party script can read it | P2 | Web | Expert | OWASP ASVS 4.0 V3 |
| STK-0105 | The token is not sent to other servers | Requests to a third-party service (images, CDN) | 1. Look at the request headers | The token is attached only to requests to the app's own server (same origin) | P1 | All | Expert | |

## 02. The app's keys and secrets

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| STK-0201 | Server keys are not embedded in the app | The app package (APK / IPA / web build) | 1. Search for key strings in the package | No secret key of the server is found; there are only public keys that are allowed | P1 | All | Expert | |
| STK-0202 | No secrets in the repo / in committed configuration files | The backend repo, the app repo | 1. Go through the configuration files (print only the key names) | Signing keys and service passwords are in a secret store / in environment variables | P0 | All | Expert | |
| STK-0203 | A leaked key can be rotated | A scenario in which a key has leaked | 1. Rotate the key by following the procedure | Old tokens are no longer valid, and the app can sign in again | P2 | All | Expert | |

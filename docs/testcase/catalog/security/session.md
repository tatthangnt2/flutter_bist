# Sign-in sessions

*English* · [Tiếng Việt](../../../vi/testcase/catalog/security/session.md)

Aspect: Security (S) · Code: SSS · Related: STK (tokens), SAU-0204 (changing the password ends sessions), INV-0106 (Back after signing out), RIN-0301 (the session has expired when the app opens), FPU-0304 (no notifications after signing out)
Checks the session lifecycle: signing out, expiry, refreshing, several devices, an account that is locked / deleted while signed in.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Signing out |
| 02 | Session expiry, refreshing the session |
| 03 | Several devices, changes in account status |

## 01. Signing out

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SSS-0101 | Signing out ends the session on the server | Signed in; a copy of the token has been saved (DEV) | 1. Sign out 2. Call the API with the old token | The old token is rejected | P0 | All | Expert | OWASP ASVS 4.0 V3 |
| SSS-0102 | Signing out deletes the data on the device | There is cached data and there are drafts | 1. Sign out 2. Open the app | The sign-in screen is shown; no data of the previous account is left | P0 | All | Manual | Related: DST-0303 |
| SSS-0103 | Signing out while offline | The network is off | 1. Sign out | The app is still signed out on the device; the server ends the session when the device is back online / when the session expires (as designed) | P2 | All | Manual | |
| SSS-0104 | Web: signing out in one tab | Two tabs with the same session | 1. Sign out in tab A 2. Do something in tab B | Tab B is signed out / says that the session has ended | P2 | Web | Manual | |
| SSS-0105 | Signing out while something is still waiting to be sent | There is still a draft or an action waiting to be sent | 1. Tap Sign out | The user is warned that it will be lost and can go back; nothing is deleted silently | P1 | All | Manual | Exception; related: DSY-0102 |
| SSS-0106 | Signing out stops everything that is running | Music is playing, a file is uploading, a real-time connection is open | 1. Sign out | Everything stops; no more sound, no more uploading, no messages of the previous account are received | P1 | All | Manual | Repeat, slow, error; related: FPU-0304 |

## 02. Session expiry, refreshing the session

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SSS-0201 | The access token expires during use | The token is about to expire (a short lifetime is set on DEV) | 1. Use the app until the token expires | The token is refreshed automatically, and the user notices no interruption; the data being entered is still there | P1 | All | Manual | |
| SSS-0202 | Several requests at the same time when the token has expired | A screen that makes several API calls | 1. Let the token expire 2. Open the screen | The token is refreshed only once; the requests run again correctly | P2 | All | Expert | |
| SSS-0203 | The refresh token has expired | The app has been left unused for longer than the refresh period | 1. Open the app | The app clearly goes back to the sign-in screen | P1 | All | Manual | |
| SSS-0204 | The session lifetime is reasonable | The session configuration | 1. Look up / measure the token lifetime | It fits how sensitive the app is (in a sensitive app, it does not last for many days) | P2 | All | Expert | |

## 03. Several devices, changes in account status

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SSS-0301 | Signing in on several devices | One account on two devices | 1. Use both at the same time | As designed (allowed / the earlier device is signed out) | P2 | All | Manual | |
| SSS-0302 | Viewing the other devices and signing them out | There is a screen for managing sessions | 1. Sign out device B from device A | Device B is signed out at its next request | P2 | All | Manual | |
| SSS-0303 | The account is locked / deleted while signed in | An admin locks the account | 1. Have the user keep using the app | The user is signed out, with a clear message | P1 | All | Manual | |
| SSS-0304 | A result arrives after switching accounts | A slow network; account A has just requested data | 1. Sign out and sign in to account B at once | A's data is not shown and is not saved to account B | P1 | All | Manual | Repeat, slow, error; related: DCH-0103 |

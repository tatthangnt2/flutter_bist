# Startup and initialization

*English* · [Tiếng Việt](../../../vi/testcase/catalog/reliability/init.md)

Aspect: Reliability (R) · Code: RIN · Related: PST (startup time), CAV (app updates), INV-04 (deep links), SSS (sessions), RNW (network)
Checks that the app starts correctly in every situation: first install, after an update, offline, server error, expired session, opened from a link / notification.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | First launch, after an update |
| 02 | Network and server conditions |
| 03 | Account state, ways to open the app |

## 01. First launch, after an update

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RIN-0101 | First launch after installing | A new install | 1. Open the app | The welcome screen, permission requests and sign-in come in the designed order; no crash | P0 | All | Real device | |
| RIN-0102 | First launch after an update | The new version is installed over an old version that has data | 1. Open the app | No crash; the data is still there and the user is still signed in | P0 | Android, iOS | Real device | Related: CAV |
| RIN-0103 | The first-launch tutorial does not show again | The user has already gone through the welcome screen / tutorial | 1. Close the app and reopen it | It does not show again (unless the design says so) | P2 | All | Manual | |
| RIN-0104 | Denying permissions on the first launch | First launch, the permission dialogs show | 1. Deny every permission | The user can still get into the app, and features that need a permission show a clear message | P1 | Android, iOS | Real device | Related: SOP |

## 02. Network and server conditions

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RIN-0201 | Opening the app while offline | The network is off; the user signed in earlier | 1. Open the app | Saved data or an error screen with a way to retry shows; the app is not stuck on the startup screen | P1 | All | Manual | Related: RNW |
| RIN-0202 | Opening the app when the server has an error / is under maintenance | The DEV server returns an error / is in maintenance mode | 1. Open the app | A clear message (maintenance, try again later); the app is not stuck | P1 | All | Manual | |
| RIN-0203 | Opening the app on a very slow network | The network has limited bandwidth | 1. Open the app | There is a loading indicator, the waiting time has a limit, the app is not stuck forever | P2 | All | Manual | Related: ULD-0401 |
| RIN-0204 | Web: loading the page for the first time | Web, a clean browser | 1. Open the page | The startup screen is not stuck at the logo; when loading finishes, the correct screen opens | P1 | Web | Manual | |

## 03. Account state, ways to open the app

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RIN-0301 | The session has expired when the app opens | The token has expired | 1. Open the app | The session is refreshed automatically, or the app clearly goes to the sign-in screen (no repeated errors) | P1 | All | Manual | Related: SSS |
| RIN-0302 | The account is locked / deleted | The account was locked or deleted while the app was closed | 1. Open the app | A clear message, and the app goes to the sign-in screen | P2 | All | Manual | |
| RIN-0303 | Opening from a notification when the app is closed | The app has been force-quit; there is a notification | 1. Tap the notification | The correct screen for the notification opens, no crash | P1 | Android, iOS | Real device | Related: FPU |
| RIN-0305 | Reopening the app quickly again and again | The app | 1. Open the app, force-quit it and reopen it 5 times quickly | No crash, no hang | P3 | Android, iOS | Manual | Related: RRP |

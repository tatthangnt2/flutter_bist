# Tampering with data and the app

*English* · [Tiếng Việt](../../../vi/testcase/catalog/security/tampering.md)

Aspect: Security (S) · Code: STM · Related: SAZ-0202 (changing the user ID in a request), FRU-0104 (rules on the server), SCF (configuration)
Checks that the app and the server protect against changing the data that is sent, changing the data stored on the device, modifying / repackaging the app, running on a rooted / jailbroken device, emulators.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Changing data that is sent or stored on the device |
| 02 | Untrusted environments |

## 01. Changing data that is sent or stored on the device

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| STM-0101 | Changing the price, quantity or points that are sent | A request that contains a price / quantity / points (DEV) | 1. Change the value in the request | The server recalculates / rejects it and does not trust the value sent by the app | P0 | All | Expert | Related: FRU-0104 |
| STM-0102 | Sending an old request again (replay) | A request that has already been carried out (a payment, claiming a reward) | 1. Send exactly the same request again | It is not carried out a second time | P1 | All | Expert | Related: DDU |
| STM-0103 | Changing data stored on the device | Settings / status data stored on the device (rooted device, DEV) | 1. Change the app's files / saved preferences 2. Open the app | The rules cannot be bypassed (e.g. unlocking a paid feature); the app does not crash | P2 | Android | Expert | |
| STM-0104 | Changing the device clock to get around a time limit | A rule based on time (expiry, once a day) | 1. Change the device clock | The limit cannot be bypassed (the server uses its own clock) | P2 | All | Manual | Related: DTZ-0304 |

## 02. Untrusted environments

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| STM-0201 | Running on a rooted / jailbroken device | A rooted / jailbroken device | 1. Open the app and use it | As designed (a warning / sensitive features are blocked / the app is allowed to run) | P3 | Android, iOS | Expert | |
| STM-0202 | Running on an emulator / simulator | An Android emulator / the iOS Simulator | 1. Open the app | As designed | P3 | Android, iOS | Manual | |
| STM-0203 | An app that was modified and signed again | An app package that was signed again with a different key | 1. Install and open it | As designed (detected / the server's services reject it) | P3 | Android | Expert | |
| STM-0204 | The release build does not allow debugging | The store build | 1. Check the debuggable flag / attach a debugger | It cannot be debugged | P2 | Android, iOS | Expert | Related: SCF |

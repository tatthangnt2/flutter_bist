# Errors, exceptions, hangs

*English* · [Tiếng Việt](../../../vi/testcase/catalog/reliability/error_exception.md)

Aspect: Reliability (R) · Code: RER · Related: UER (showing errors), RCR (crashes), RNW (network), DNL-02 (missing data), ULD-0401 (long loading)
Checks that the app survives unexpected errors: the whole app does not crash, it does not hang in a processing state, strange data does not break a screen, errors are recorded for monitoring.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Errors do not crash the app |
| 02 | No hang in a processing state |
| 03 | Error monitoring |

## 01. Errors do not crash the app

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RER-0101 | An error on one screen does not crash the app | A screen that hits an unexpected error | 1. Open the screen | The screen shows a friendly error, and the other screens can still be used | P0 | All | Manual | Android Core app quality |
| RER-0102 | Strange data from the server | A missing field, a wrong type, an unexpected value (on DEV) | 1. Open the screen that shows that data | No crash; a default is shown / the field is hidden (as in DNL-0201) | P1 | All | Manual | |
| RER-0103 | An error while using a native feature | The camera, the microphone or a sensor is taken by another app / fails | 1. Use the feature | A clear message, no crash | P2 | Android, iOS | Real device | |
| RER-0104 | A supporting service fails | A third-party service (maps, payment, social sign-in) fails | 1. Use the app | The rest of the app still works | P2 | All | Manual | |

## 02. No hang in a processing state

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RER-0201 | A processing state always ends | An action that fails partway | 1. Cause the error | It ends with success / an error / a cancellation; no endless spinner | P1 | All | Manual | |
| RER-0202 | An overlay that blocks taps is removed when there is an error | An action with a full-screen overlay | 1. Cause an error | The overlay disappears, and the app can still be used | P1 | All | Manual | Related: ULD-0501 |
| RER-0203 | The UI does not hang during heavy processing | A heavy action (compressing images, encryption) | 1. Do the action | The UI still responds (no ANR / no hang longer than 5 seconds) | P1 | All | Real device | Android vitals; related: PRS |

## 03. Error monitoring

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RER-0301 | Errors are sent to the monitoring system | A build with an error monitoring tool | 1. Cause an error / crash on purpose (test build) | The error appears in the monitoring system with all the information (version, device) | P2 | All | Tool | |
| RER-0302 | The log has no sensitive data | A build with an error monitoring tool | 1. Look at the errors that were sent | No passwords, tokens or personal data | P1 | All | Expert | Related: SSD |

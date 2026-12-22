# Cancel an action

*English* · [Tiếng Việt](../../../vi/testcase/catalog/function/cancel.md)

Aspect: Function (F) · Code: FCA · Related: FCR-03 (leaving while creating), FUP-0202 (canceling an edit), FDL-0102 (canceling a deletion), RCN (canceling long tasks), UDG-02 (closing dialogs)
Checks canceling at every step of a business action: before sending, in the confirmation dialog, while sending; no partial data is left; doing the action again after canceling.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Canceling at each step |

## 01. Canceling at each step

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FCA-0101 | Canceling before sending | An action with several steps, now at a middle step | 1. Tap Cancel | The app leaves the flow and saves nothing; if data has been entered, it asks before discarding it | P1 | All | Manual | |
| FCA-0102 | Canceling in the confirmation dialog | The confirmation dialog of an action | 1. Choose Cancel | The action is not carried out; the app goes back to the correct screen, and the entered data is still there | P1 | All | Manual, BIST | |
| FCA-0103 | Canceling while sending (if allowed) | An action that takes a long time to send and has a cancel button | 1. Cancel while it is being sent | No partial record is created; a clear message says that it was canceled / that it had already been sent | P2 | All | Manual | Related: RCN |
| FCA-0104 | No partial data is left after canceling | An action whose files are partly uploaded | 1. Cancel | No orphaned files / records are left (as designed) | P2 | All | Manual | Related: DIT-0301 |
| FCA-0105 | Doing the action again after canceling | The action was just canceled | 1. Open the action again | If you chose to discard, it starts clean; if you chose to keep a draft, the whole draft is still there; no old data is mixed in | P2 | All | Manual | |
| FCA-0106 | Canceling with Back / close | An action is in progress | 1. Press Back / tap ✕ | Exactly the same as the Cancel button: the app leaves the flow and saves nothing; if data has been entered, it asks before discarding it | P2 | All | Manual | Related: INV-0105 |
| FCA-0107 | Canceling does not affect other actions | Another action is running in the background | 1. Cancel the current action | The other background action keeps running | P3 | All | Manual | |

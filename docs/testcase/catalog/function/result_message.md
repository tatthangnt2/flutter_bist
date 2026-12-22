# Result messages

*English* · [Tiếng Việt](../../../vi/testcase/catalog/function/result_message.md)

Aspect: Function (F) · Code: FNT · Related: UFB (how short messages are shown), UER (showing errors), UTX (text), CLC (language)
Checks the content of the message after each action: it matches the real result, it matches the action, it makes clear what happened. Cases on position and display time are in `ui/feedback_message.md`.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Matching the result and the action |

## 01. Matching the result and the action

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FNT-0101 | A success is reported as a success | An action that succeeds | 1. Do it | The success message matches the action (saved / deleted / sent) | P1 | All | Manual, BIST | |
| FNT-0102 | A failure is not reported as a success | An action that fails (the server rejects it) | 1. Do it | An error is shown; the app does not show "success" first and then the error | P0 | All | Manual | |
| FNT-0103 | An intermediate result is stated clearly | An action that is pending approval / being processed in the background | 1. Do it | The message gives the correct status (pending approval, posting…) and does not say "posted" | P1 | All | Manual | |
| FNT-0104 | The message names the specific object | An action on one object | 1. Do it | The message clearly names the object (e.g. "Unblocked \<name>") if the design has it | P3 | All | Manual | |
| FNT-0105 | There are no unnecessary messages | A frequent action whose result is obvious | 1. Do it many times | No message pops up for every small action (as designed) | P3 | All | Manual | |
| FNT-0106 | Messages are in the right language, with no technical wording | The messages | 1. Change the language, do the actions | The right language; no raw error codes (as in UER-0302) | P2 | All | Manual | |

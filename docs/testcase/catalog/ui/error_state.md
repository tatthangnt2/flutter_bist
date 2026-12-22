# Error state

*English* · [Tiếng Việt](../../../vi/testcase/catalog/ui/error_state.md)

Aspect: UI (U) · Code: UER · Related: DVL-03 (showing input errors), UEM (empty state), ULD-04 (failed loading), RNW (losing the connection), RER (exceptions), SSD (leaked information)
Checks how the app shows errors: field errors, full-screen errors, partial errors, server errors; wording that is easy to understand, a way to fix the problem, no technical details exposed.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Field errors |
| 02 | Full-screen errors, partial errors |
| 03 | Content of error messages |

## 01. Field errors

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UER-0101 | The error shows next to the field | A field with a wrong value | 1. Submit the form / leave the field | The error text is directly below the field, and the border changes color together with an icon / text (details in DVL-0302) | P1 | All | Manual, Widget | |
| UER-0102 | The error is not covered by the keyboard or a button | A field in the lower half of the screen | 1. Cause an error while the keyboard is open | The error text is visible | P1 | All | Manual | Related: IKB-0401 |
| UER-0103 | Long error text does not break the layout | An error with a long sentence / in a language with long text | 1. Cause the error | The text wraps and does not overlap the field below | P2 | All | Manual | Related: UTX-0201 |

## 02. Full-screen errors, partial errors

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UER-0201 | Opening a screen while offline | The network is off | 1. Open a screen that has no saved data yet | The error screen clearly says that there is no connection and has a retry button; retrying when back online loads the screen | P1 | All | Manual | Related: RNW |
| UER-0202 | Server error | The DEV server returns 500 / 503 / times out | 1. Open the screen | A friendly message with a way to retry; no blank screen, no endless spinner | P1 | All | Manual | Related: RER |
| UER-0203 | A partial error does not break the whole screen | One block of the screen fails to load | 1. Open the screen | The failed block shows its own error / is hidden; the rest can be used | P2 | All | Manual | |
| UER-0204 | A failed action shows a short message | An action (Like, Save) fails | 1. Do the action while the server has an error | A clear short message; the state goes back to what it was | P1 | All | Manual | Related: UST-0401, UFB |
| UER-0205 | Errors do not pile up on top of each other | Several requests fail at the same time | 1. While offline, open a screen that makes several requests | One message, not a series of messages on top of each other | P2 | All | Manual | |

## 03. Content of error messages

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UER-0301 | The error says what happened and how to fix it | Different kinds of errors | 1. Cause the error, read the message | It is in words the user understands, gives the cause (when known) and says what to do | P1 | All | Manual | |
| UER-0302 | No technical details are exposed | A server error, an exception | 1. Cause the error | No stack trace, no raw error code, no raw server message, no API path | P1 | All | Manual | Related: SSD, UTX-0105 |
| UER-0303 | Errors are in the user's language | An app with several languages | 1. Change the language 2. Cause an error | The message is in the chosen language | P2 | All | Manual | Related: CLC |
| UER-0304 | Errors do not blame the user | The error messages | 1. Read them | The wording is polite and does not blame the user | P3 | All | Manual | |

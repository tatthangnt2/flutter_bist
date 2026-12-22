# Short messages: snackbar, toast, banner

*English* · [Tiếng Việt](../../../vi/testcase/catalog/ui/feedback_message.md)

Aspect: UI (U) · Code: UFB · Related: FNT (content of result messages), UER (errors), UAC-0203 (the screen reader reads messages), IKB (covered by the keyboard)
Checks how short messages are shown: position, display time, action button (Undo), several messages in a row, no repeats. Cases on whether the content is correct for the business are in `function/result_message.md`.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Position, display time |
| 02 | Action button in the message |
| 03 | Several messages, repeats |

## 01. Position, display time

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UFB-0101 | The message shows in the designed place | An action that shows a message | 1. Trigger the message | It is in the correct position (above the bottom bar, above the keyboard…), not shifted | P2 | All | Manual | |
| UFB-0102 | The message is not covered by the keyboard or the bottom bar | The keyboard is open / the screen has a bottom bar | 1. Trigger the message | The whole message is visible | P1 | All | Manual | |
| UFB-0103 | The message does not cover a button the user needs | The message shows over an area with buttons | 1. Trigger the message 2. Tap the button below it | The message shows above the floating button and the bottom bar; the button can still be tapped | P2 | All | Manual | |
| UFB-0104 | The message stays long enough to read | A message that hides by itself | 1. Trigger the message, measure the time | Long enough to read (usually 4–10 seconds depending on the length); it can be swiped away | P3 | All | Manual | Related: UAC-0603 |
| UFB-0105 | The message is relevant to the current screen | A message caused by the previous screen | 1. Trigger the message, then leave the screen at once | As designed: it still shows on the new screen if it is relevant, and does not show out of context | P3 | All | Manual | Related: IRP-0305 |

## 02. Action button in the message

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UFB-0201 | Undo works correctly | A message with an "Undo" button (after deleting / unblocking) | 1. Tap Undo | The previous state is restored correctly | P1 | All | Manual | Related: FDL |
| UFB-0202 | The button in the message is large enough and stays long enough | A message with an "Undo" button (after deleting / unblocking) | 1. Tap the button when the message is about to hide | The button can be tapped; the touch target is large enough | P2 | All | Manual | |
| UFB-0203 | Leaving the screen while the Undo button is still showing | An item was just deleted and the Undo button is still there | 1. Leave the screen or close the app without tapping Undo 2. Reopen it | The item is really deleted and does not come back | P2 | All | Manual | Repeat, slow, error; related: FDL-0202 |

## 03. Several messages, repeats

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UFB-0301 | Several messages one after another | An action repeated quickly many times | 1. Trigger 3 messages in a row | They queue up / replace each other and do not overlap | P2 | All | Manual | |
| UFB-0302 | The message does not show again when you go back to the screen | A message has been shown | 1. Leave the screen 2. Go back to it | The message does not show again | P2 | All | Manual | |
| UFB-0303 | The message does not get stuck | A processing message ("posting…") | 1. Wait until the work is done | The message closes by itself when the work is done (related: ULD-0501) | P1 | All | Manual | |

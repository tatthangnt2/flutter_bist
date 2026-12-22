# Rapid, repeated and overlapping actions

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/rapid_repeat.md)

Aspect: Interaction (I) · Code: IRP · Related: ITA (tap), IDB (double tap), DDU (duplicates), INV (navigation), ULD (loading), RRP (repeating many times)
Checks actions that repeat or overlap within a few seconds: tapping many times, tapping two buttons at almost the same time, tapping before the previous task has finished. Cases on repeating many times to find errors that build up are in RRP.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Tapping one button many times quickly |
| 02 | Tapping several buttons at almost the same time |
| 03 | Acting before the previous task has finished |
| 04 | Turning on / off quickly |

## 01. Tapping one button many times quickly

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IRP-0101 | Tapping Save / Send many times quickly | A valid form | 1. Tap Save / Send 3–5 times in a row, very quickly | Only one request and one record are created; there is one result message | P0 | All | Manual, Widget | Related: DDU |
| IRP-0102 | Tapping twice on a button that opens a screen | A button / item that opens another screen | 1. Quickly tap twice | Only one screen opens; pressing Back once returns to the previous screen | P1 | All | Manual, Widget | Related: INV |
| IRP-0103 | Tapping twice on a button that opens a dialog | A button that opens a dialog / sheet | 1. Quickly tap twice | Only one dialog / sheet opens | P1 | All | Manual | Related: UDG |
| IRP-0104 | Tapping a like / follow button repeatedly | A button that changes a state and calls the server | 1. Quickly tap 5 times | The final state on the screen matches the server after a reload; the count is correct | P1 | All | Manual | Related: DIT |
| IRP-0105 | Tapping many times on a payment / an action that costs money | A button to pay, send an SMS or buy | 1. Quickly tap many times | Only one transaction is made | P0 | All | Manual | Related: SAB |
| IRP-0106 | Buttons meant for repeated tapping register every tap | A button to increase or decrease a quantity, a counter, a 10-second seek, a backspace | 1. Tap 10 times very quickly | The value changes by exactly 10 steps; no tap is dropped by the protection against repeated taps | P1 | All | Manual, Widget | Exception; related: ILP-0205 |
| IRP-0107 | The button can be used again after an error | A button that is locked while processing; the server fails or the connection is lost | 1. Tap, wait for the error 2. Once back online, tap again | The button unlocks after the error; the next tap runs and succeeds | P1 | All | Manual, Widget | Repeat, slow, error; related: IRP-0301, RER-0201 |
| IRP-0108 | Tapping the back button many times quickly | On a child screen directly above the root screen | 1. Tap the on-screen back button 3 times very quickly | It stops at the root screen; no black or white screen appears | P1 | Android, iOS | Manual, Widget | Repeat, slow, error; related: INV-0103 |

## 02. Tapping several buttons at almost the same time

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IRP-0201 | Tapping two different navigation buttons one right after the other | A screen with two buttons that open two different screens | 1. Tap button A, then button B, very quickly | Only one screen opens (usually the first one); two screens are not stacked | P2 | All | Manual | |
| IRP-0202 | Tapping Save, then Back right away | A form that is being edited | 1. Tap Save 2. Tap Back right away | The data is saved once, and the new data is still there when the form is reopened; if saving fails, there is a message | P1 | All | Manual | |
| IRP-0203 | Tapping Save and Delete at almost the same time | A record with both Save and Delete | 1. Tap Save 2. Tap Delete right away | Only one of the two actions is carried out; the result is consistent | P3 | All | Manual | Related: DIT |
| IRP-0204 | The same task started in two ways at almost the same time | A form that can be sent with both a button and the Enter key | 1. Press Enter, then tap the Send button right away | It is sent only once | P2 | All | Manual | Every variant; related: IRP-0101 |

## 03. Acting before the previous task has finished

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IRP-0301 | The button is blocked while processing | An action that calls the server and takes a few seconds | 1. Tap 2. Watch the button while waiting | The button changes to a processing / disabled state; more taps have no effect | P1 | All | Manual, Widget | Related: ULD, UST |
| IRP-0302 | Changing filters repeatedly while loading | A list with filters | 1. Switch to filter A, then B, then C, very quickly | The final results are those of filter C; mixed results are not shown | P1 | All | Manual | Related: FFL |
| IRP-0303 | Typing quickly in search | A search field that searches as each letter is typed | 1. Quickly type a long word | The final results match the final word; they do not jump back to old results | P1 | All | Manual | Related: FSE |
| IRP-0304 | Switching tabs repeatedly while they are loading | Tabs that each load their own data | 1. Tap back and forth between the tabs very quickly | Each tab shows its own correct data; no error | P2 | All | Manual | |
| IRP-0305 | Closing the screen before a server call has finished | An action has been started and is still waiting for the server | 1. Go back right away | No error when the result arrives later; the result message (if any) does not appear on the wrong screen | P1 | All | Manual, Widget | |

## 04. Turning on / off quickly

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IRP-0401 | Turning a switch on / off repeatedly | A switch that saves to the server | 1. Tap it quickly 5 times | The state saved on the server is the one shown after the last tap | P2 | All | Manual | Related: IIP-0601 |
| IRP-0402 | Tapping play / pause repeatedly | An audio / video player | 1. Quickly tap play / pause many times | The final state is correct; two streams do not play on top of each other | P1 | All | Manual | Related: RAU |
| IRP-0403 | Opening / closing a menu or sheet repeatedly | A button that opens a menu / sheet | 1. Quickly open and close it many times | The overlay does not get stuck; no faded sheet is left on the screen | P2 | All | Manual | |

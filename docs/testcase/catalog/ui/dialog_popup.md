# Dialogs, popups, bottom sheets

*English* · [Tiếng Việt](../../../vi/testcase/catalog/ui/dialog_popup.md)

Aspect: UI (U) · Code: UDG · Related: IKB (keyboard), IFC (focus), INV (Back), ITA-0602 (tapping the backdrop), IRP (repeated opening), URE (screen size)
Checks the layers that appear on top of the screen: dialogs, confirmation dialogs, popups, bottom sheets, full-screen modals. Opening, closing, content, action buttons, keyboard, screen size.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Opening |
| 02 | Closing |
| 03 | Content, action buttons |
| 04 | Bottom sheet |
| 05 | With text fields, keyboard |
| 06 | Screen size, rotation, lifecycle |
| 07 | Tapping the backdrop, Back, swiping: close or stay open |

## 01. Opening

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UDG-0101 | The correct layer opens with the correct content | A button / action that opens a dialog | 1. Trigger it | The layer shows the correct content, has a dimmed backdrop behind it (as designed) and opens with a smooth animation | P1 | All | Manual, Widget | Related: UAN |
| UDG-0102 | Two identical layers do not open on top of each other | A button that opens a dialog | 1. Tap it twice quickly | Only one layer opens | P1 | All | Manual | Related: IRP-0103 |
| UDG-0103 | A dialog that opens by itself opens at the right time | A dialog that appears by itself (announcement, rating, update) | 1. Meet the condition for showing it | It appears at the right time, does not overlap another dialog, and does not appear again after it was closed / "don't ask again" was chosen | P2 | All | Manual | |
| UDG-0104 | Nothing behind an open layer can be tapped | A modal dialog is open | 1. Tap an element behind it | The element behind it is not activated | P1 | All | Manual | Related: ITA-0402 |

## 02. Closing

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UDG-0201 | Closing with the close / cancel button | A dialog is open | 1. Tap ✕ / Cancel | The layer closes and no data changes | P1 | All | Manual, Widget | |
| UDG-0202 | Closing by tapping the backdrop | A dialog is open | 1. Tap the dimmed backdrop | The dialog closes and no action runs; if it requires a choice, has unfinished input or is processing, cluster UDG-07 applies | P1 | All | Manual | Related: ITA-0602 |
| UDG-0203 | Back closes the top layer | A dialog / sheet is open | 1. Press Back / Esc | Only the top layer closes and the screen behind it stays as it was; a dialog that requires a choice does not close (UDG-0701) | P1 | Android, Web | Manual | Related: INV, IHW |
| UDG-0204 | Closing after an action is chosen | A confirmation dialog | 1. Choose the action | The action runs once, the layer closes, and the result is shown (related: FNT) | P1 | All | Manual | |
| UDG-0205 | No overlay is left after a layer closes | The dialog has been closed | 1. Look at the screen | No dimmed backdrop is left, and taps are not blocked | P1 | All | Manual | Related: IRP-0403 |

## 03. Content, action buttons

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UDG-0301 | Long dialog content can be scrolled | A dialog with long content | 1. Open it 2. Scroll | It scrolls to the end; the action buttons can always be seen and tapped | P1 | All | Manual | Related: ISC-0104 |
| UDG-0302 | The title, content and buttons of a dialog are clear | A confirmation dialog | 1. Read it | It says clearly what will happen; the buttons name the action (Delete / Keep), and a dangerous action has a warning color | P2 | All | Manual | Related: UTX-0104 |
| UDG-0303 | The button order follows the platform standard | A dialog with two buttons | 1. Look at the position of the buttons | As designed / as is standard on the platform; consistent across dialogs | P3 | All | Manual | |
| UDG-0304 | No dialog content is hidden | A dialog with an image, long text, enlarged text | 1. Turn on large system text 2. Open the dialog | Nothing is cut off, nothing overflows; the buttons are not pushed out of view | P1 | All | Manual | Related: UAC |

## 04. Bottom sheet

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UDG-0401 | Swiping down closes a sheet | A sheet is open | 1. Swipe down from the drag handle / the top of the sheet | The sheet closes (as designed) | P1 | All | Manual | |
| UDG-0402 | Dragging a sheet changes its height | A sheet that can stop at several heights | 1. Drag it up 2. Drag it down | It stops at the correct height; the content scrolls when the sheet is already at its tallest | P2 | All | Manual | |
| UDG-0403 | Scrolling the content of a sheet does not close it by mistake | A sheet with a list | 1. Scroll the list up and down | The list scrolls; the sheet closes only when the list is already at the top and is dragged down | P1 | All | Manual | Related: ISC |
| UDG-0404 | The system bars do not cover a sheet | A device with a home indicator / navigation bar | 1. Open the sheet | The last button of the sheet is not covered by the home indicator or the navigation bar | P1 | Android, iOS | Manual | Related: ULY |

## 05. With text fields, keyboard

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UDG-0501 | The keyboard does not cover a dialog with a text field | A dialog / sheet with a text field | 1. Tap the field | The layer moves up, and the field and the action button can be seen (details in IKB-0503) | P0 | All | Manual | |
| UDG-0502 | Closing a layer closes the keyboard | A field in the layer has focus | 1. Close the layer | The keyboard closes with it (details in IKB-0504) | P0 | All | Manual | |
| UDG-0503 | Closing a layer with typed text in it | Text was typed in the dialog | 1. Close it | The app asks before discarding the text; if you choose to stay, the text is unchanged | P2 | All | Manual | Related: DST |

## 06. Screen size, rotation, lifecycle

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UDG-0601 | A dialog on a wide screen | A tablet / the web on a wide screen | 1. Open a dialog / sheet | A sensible width (not stretched across the whole screen), centered, as designed | P2 | All | Manual | Related: URE |
| UDG-0602 | A dialog on a small screen | The smallest supported screen | 1. Open a dialog | It is fully visible, can be scrolled, and its buttons can be tapped | P1 | All | Manual | Related: CSZ |
| UDG-0603 | Rotating the screen while a dialog is open | A dialog is open | 1. Rotate the device | The dialog is still open, the layout is correct, and the entered data is still there | P2 | Android, iOS | Manual | Related: COR |
| UDG-0604 | Going to the background while a dialog is open | A dialog is open | 1. Send the app to the background 2. Come back | The dialog is still open and its content is still there; no overlay is left floating | P2 | Android, iOS | Manual | Related: RLC |
| UDG-0605 | Leaving the screen while a dialog is still open | A dialog is open and a push notification leads to another screen | 1. Tap the notification to open the other screen | The dialog of the old screen does not cover the new screen | P2 | All | Manual | |

## 07. Tapping the backdrop, Back, swiping: close or stay open

**General rule:** when a dialog or bottom sheet is open and the user taps the backdrop, presses Back or swipes down, the top layer closes, and this counts as Cancel.

**Exceptions that do not close right away:** a dialog that requires a choice; a layer with unfinished input (ask first); a layer that is processing. An iOS-style confirmation dialog also does not close when the backdrop is tapped; if the app uses this style, record it in the design.

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UDG-0701 | A dialog that requires a choice closes only after a choice is made | A dialog that requires a choice (forced update, accepting the terms) | 1. Tap the backdrop 2. Press Back / Esc 3. Swipe down (if it is a sheet) | The dialog is still open after all three; choosing a button closes it | P1 | All | Manual, Widget | Exception; related: CAV-0201 |
| UDG-0702 | Closing without using a button counts as Cancel | A confirmation dialog for an action (delete, send) | 1. Close it with a backdrop tap, Back, Esc or a swipe | The action does not run and no data changes, the same as tapping Cancel | P1 | All | Manual, Widget | General rule; related: FDL-0102 |
| UDG-0703 | Every way of closing asks first when there is unfinished input | A layer with a text field, where text was typed or a photo was added | 1. Close it with ✕, a backdrop tap, Back and a swipe down, one after the other | Every way asks before discarding; if you choose to stay, all the content is still there | P1 | All | Manual | Every variant; related: UDG-0503 |
| UDG-0704 | Closing a layer while it is processing | The main button was tapped and the server has not answered yet | 1. Tap the backdrop / press Back while waiting | The layer stays as it is until there is a result; the action does not run twice | P1 | All | Manual | Exception; related: IRP-0305, IHW-0103 |
| UDG-0705 | A layer stays open when its action fails | A layer with a text field; the server returns an error or the connection is lost | 1. Tap the main button | The layer stays open, the error is shown inside it, the entered data is still there, and the button can be tapped again | P1 | All | Manual, Widget | Repeat, slow, error; related: DST-0104 |
| UDG-0706 | Tapping an empty area inside a layer does not close it | A layer is open and has empty space around its text and buttons | 1. Tap an empty area inside the layer | The layer stays open | P2 | All | Manual, Widget | Near-exception |
| UDG-0707 | Selecting text and releasing the mouse outside does not close the layer | A layer with a text field, using a mouse | 1. Press in the field and drag to select text 2. Release the mouse over the backdrop | The layer stays open and the text is selected | P2 | Web | Manual | Near-exception |
| UDG-0708 | With two stacked layers, tapping the backdrop closes only the top one | A dialog is open on top of a sheet or another dialog | 1. Tap the backdrop once | Only the top layer closes, and the layer below stays as it was | P2 | All | Manual, Widget | Near-exception; related: UDG-0203 |
| UDG-0709 | Two quick taps on the button that opens a layer do not close it again | The button that opens the layer is in a place that the backdrop will cover | 1. Tap the button twice very quickly | The layer opens and stays open; the second tap does not land on the backdrop and close it | P2 | All | Manual | Repeat, slow, error; related: UDG-0102 |

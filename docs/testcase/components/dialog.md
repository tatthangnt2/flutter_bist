# Dialog: dialogs and bottom sheets shown on top of the screen

*English* · [Tiếng Việt](../../vi/testcase/components/dialog.md)

Use when: a screen has a confirmation dialog, a message dialog, a dialog with a text field or a bottom sheet; a build changes the shared dialog or the way it opens and closes.

Platform: Android, iOS, Web · Real device needed for: the cases marked "Real device" (screen reader; the home indicator in the bottom sheet variant)

Corresponds to: Flutter `AlertDialog`, `SimpleDialog`, `showModalBottomSheet`, `CupertinoAlertDialog`; web `<dialog>`, `role="dialog"`. A project that uses this checklist also records `Class:` and `Code file:` of its shared dialog.

This checklist has only the cases common to every dialog that blocks the screen behind it. Each line links to the cluster that holds the case in the library; find the case row by its code, and do not copy the case text here.

## Design points to record before testing

Record the points below before testing; a case that says "as designed" is checked against them.

- Type: <message | confirmation | with a text field | list of choices | bottom sheet>
- Tap outside: <closes | does not close>
- Back button, Esc key: <closes | does not close>
- Button order, main button: <Cancel first | Cancel last>; dangerous button: <color …>
- Processing after a button is tapped: <spinner in the button | button locked>; the dialog stays open until there is a result (UDG-0704)
- Error handling: shown in the dialog, which stays open (UDG-0705); where: <under the field | at the top of the dialog>
- Closing with unfinished input: always asks first (UDG-0703); choices: <Discard, Stay | Discard, Save draft, Stay>

## 1. Opening

- [UDG-0101. The correct layer opens with the correct content](../catalog/ui/dialog_popup.md#01-opening)
- [UDG-0102. Two identical layers do not open on top of each other](../catalog/ui/dialog_popup.md#01-opening)
- [UDG-0104. Nothing behind an open layer can be tapped](../catalog/ui/dialog_popup.md#01-opening)
- [IFC-0301. Opening a dialog moves focus into it](../catalog/interaction/focus.md#03-opening-and-closing-layers)
- [IKB-0501. Opening a dialog without a text field while typing](../catalog/interaction/keyboard.md#05-dialog-bottom-sheet-menu): opened while the user is typing on the screen behind it
- [PSM-0201. Smooth screen transitions and dialog opening](../catalog/performance/smoothness.md#02-animations-graphics-screens)

## 2. Closing

- [UDG-0201. Closing with the close / cancel button](../catalog/ui/dialog_popup.md#02-closing)
- [UDG-0202. Closing by tapping the backdrop](../catalog/ui/dialog_popup.md#02-closing): per "Tap outside" above
- [UDG-0203. Back closes the top layer](../catalog/ui/dialog_popup.md#02-closing): per "Back button, Esc key" above
- [UDG-0205. No overlay is left after a layer closes](../catalog/ui/dialog_popup.md#02-closing)
- [UDG-0702. Closing without using a button counts as Cancel](../catalog/ui/dialog_popup.md#07-tapping-the-backdrop-back-swiping-close-or-stay-open)
- [UDG-0706. Tapping an empty area inside a layer does not close it](../catalog/ui/dialog_popup.md#07-tapping-the-backdrop-back-swiping-close-or-stay-open)
- [UDG-0708. With two stacked layers, tapping the backdrop closes only the top one](../catalog/ui/dialog_popup.md#07-tapping-the-backdrop-back-swiping-close-or-stay-open)
- [UDG-0709. Two quick taps on the button that opens a layer do not close it again](../catalog/ui/dialog_popup.md#07-tapping-the-backdrop-back-swiping-close-or-stay-open)
- [IFC-0302. Closing a dialog returns focus to where it was](../catalog/interaction/focus.md#03-opening-and-closing-layers)
- [IFC-0303. Esc closes a dialog or menu](../catalog/interaction/focus.md#03-opening-and-closing-layers): web
- [RRP-0102. Opening / closing a dialog or sheet 20 times](../catalog/reliability/repeat.md#01-repeated-opening-and-closing)

## 3. Content, buttons

- [UDG-0302. The title, content and buttons of a dialog are clear](../catalog/ui/dialog_popup.md#03-content-action-buttons)
- [UDG-0303. The button order follows the platform standard](../catalog/ui/dialog_popup.md#03-content-action-buttons): per "Button order, main button" above
- [UDG-0301. Long dialog content can be scrolled](../catalog/ui/dialog_popup.md#03-content-action-buttons): long content
- [UDG-0304. No dialog content is hidden](../catalog/ui/dialog_popup.md#03-content-action-buttons)
- [UDG-0204. Closing after an action is chosen](../catalog/ui/dialog_popup.md#02-closing)
- [IRP-0101. Tapping Save / Send many times quickly](../catalog/interaction/rapid_repeat.md#01-tapping-one-button-many-times-quickly): P0, buttons that call the server; per "Processing after a button is tapped" above
- [RER-0202. An overlay that blocks taps is removed when there is an error](../catalog/reliability/error_exception.md#02-no-hang-in-a-processing-state): per "Error handling" above

## 4. Screen size, rotation, lifecycle

- [UDG-0602. A dialog on a small screen](../catalog/ui/dialog_popup.md#06-screen-size-rotation-lifecycle)
- [UDG-0601. A dialog on a wide screen](../catalog/ui/dialog_popup.md#06-screen-size-rotation-lifecycle): tablet, web
- [UDG-0603. Rotating the screen while a dialog is open](../catalog/ui/dialog_popup.md#06-screen-size-rotation-lifecycle)
- [UDG-0604. Going to the background while a dialog is open](../catalog/ui/dialog_popup.md#06-screen-size-rotation-lifecycle)
- [UDG-0605. Leaving the screen while a dialog is still open](../catalog/ui/dialog_popup.md#06-screen-size-rotation-lifecycle)

## 5. Display mode, screen reader

- [UCO-0201. No hard-coded colors are left in dark mode](../catalog/ui/color.md#02-light-and-dark-mode)
- [UAC-0401. Text has enough contrast](../catalog/ui/accessibility.md#04-color-contrast)
- [UAC-0202. The screen reader does not read covered / hidden elements](../catalog/ui/accessibility.md#02-screen-reader-order-messages-actions)
- [UAC-0205. The screen title is read when the screen opens](../catalog/ui/accessibility.md#02-screen-reader-order-messages-actions): when a dialog opens, the title of the dialog is read
- [IFC-0203. Focus is never trapped](../catalog/interaction/focus.md#02-focus-order): web; it is correct for Tab to cycle inside the dialog, but it must not stay on one button
- [UAC-0601. Reduced motion is respected](../catalog/ui/accessibility.md#06-motion-timing)

## Cases of its own

None yet. Every case needed is already in the library; add a missing case to its subgroup file in `catalog/` first (with a new code), then link to it above.

## Not applicable

- Each button, text field and select inside: run the checklist of that component ([Button](button.md), [Input](input.md)…).
- Short messages that hide by themselves (UFB): they do not block the screen and are not dialogs.
- Permission dialogs of the operating system (SOP, INU): the app does not draw them; checked in the workflow.
- Function (F), Data (D): the result after confirming (delete, save) is checked in the workflow.
- Security (S): no cases of its own for dialogs.
- Compatibility (C): no cases of its own; re-run as listed under "Re-run on the device matrix" in the Compatibility files.

## Notes for variants

Cases that apply to one variant only. There are no variant files yet; a variant file inherits this checklist, then adds or removes cases.

- A button in the dialog calls the server: add UDG-0704, UDG-0705.
- Dialog that confirms a deletion or an action that cannot be undone: add FDL-0101, FDL-0102.
- Dialog with a text field: add UDG-0501, UDG-0502, UDG-0503, UDG-0703, UDG-0705, UDG-0707 (web), IKB-0502, IKB-0507 and run [Keyboard](keyboard.md).
- Bottom sheet: add UDG-0401, UDG-0402, UDG-0403, UDG-0404, ISC-0104; with a text field, also add IKB-0504, IKB-0506, IKB-0509.
- Dialog that opens by itself (rating, update): add UDG-0103, CAV-0201, CAV-0202.
- Dialog that requires a choice: add UDG-0701; drop UDG-0201, UDG-0202, UDG-0203.

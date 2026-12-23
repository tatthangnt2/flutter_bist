# Button: control that runs an action

*English* · [Tiếng Việt](../../vi/testcase/components/button.md)

Use when: a screen has buttons (primary button, secondary button, text button, icon-only button, floating button); a build changes the look of buttons, changes the shared button component, or adds a button that calls the server.

Platform: Android, iOS, Web · Real device needed for: the cases marked "Real device" (vibration, system gestures)

Corresponds to: Flutter `ElevatedButton`, `FilledButton`, `OutlinedButton`, `TextButton`, `IconButton`, `FloatingActionButton`; web `<button>`, `role="button"`. A project that uses this checklist also records `Class:` and `Code file:` of its shared button.

This checklist has only the cases common to every button. Each line links to the cluster that holds the case in the library; find the case row by its code, and do not copy the case text here.

## Design points to record before testing

Record the points below before testing; a case that says "as designed" is checked against them.

- Button type: <primary | secondary | text | icon only | floating>
- Press effect: <ripple | background change | dimming | none>
- Vibration on tap: <yes | no>
- Conditions not met (the form is not valid yet): <disabled | can be tapped, then says what is missing | hidden>
- Processing (calling the server): <spinner inside the button | text changes | disabled | no change>
- More taps while processing: <ignored | queued>
- Minimum size, spacing between two buttons: <the operating system's minimum | the measurements of the design>

## 1. Tap and feedback

- [ITA-0101. A single tap triggers the correct action](../catalog/interaction/tap.md#01-activation-and-feedback): P0, run it for every button on the screen
- [ITA-0102. Pressing gives visual feedback](../catalog/interaction/tap.md#01-activation-and-feedback): per "Press effect" above
- [ITA-0103. The response to a tap is fast](../catalog/interaction/tap.md#01-activation-and-feedback)
- [ITA-0104. Vibration feedback on tap (if the design has it)](../catalog/interaction/tap.md#01-activation-and-feedback): only if the design has vibration
- [ITA-0301. Dragging off the element before lifting the finger does not activate it](../catalog/interaction/tap.md#03-canceling-a-tap)
- [ITA-0302. The action runs when the finger is lifted, not when it touches down](../catalog/interaction/tap.md#03-canceling-a-tap)
- [UST-0405. The pressed state does not get stuck](../catalog/ui/state.md#04-changing-and-keeping-the-state): press the button, open another screen, then come back and look at the button

## 2. Touch target, position

- [ITA-0201. The touch target is large enough](../catalog/interaction/tap.md#02-touch-target): especially icon-only buttons
- [ITA-0202. A tap on one of two elements that are close together does not hit the other](../catalog/interaction/tap.md#02-touch-target): two buttons side by side (Cancel / Save)
- [ITA-0204. The whole visible area of an element can be tapped](../catalog/interaction/tap.md#02-touch-target): buttons with large padding, buttons that fill a whole row
- [ITA-0401. Only the button receives the tap when it is on a layer with gestures](../catalog/interaction/tap.md#04-overlapping-layers-tapping-the-correct-element)
- [ITA-0403. A child element inside a tappable element](../catalog/interaction/tap.md#04-overlapping-layers-tapping-the-correct-element): a button inside a tappable card or list row
- [ISC-0701. On a small screen, every button can still be reached by scrolling](../catalog/interaction/scroll.md#07-scrolling-at-different-screen-sizes-and-orientations): a button at the end of a long screen
- [IKB-0403. Scrolling to the last button while the keyboard is open](../catalog/interaction/keyboard.md#04-scrolling-while-typing): a Save / Send button below a form
- [ISG-0203. The app's bottom bar does not overlap the home indicator](../catalog/interaction/system_gesture.md#02-swiping-from-the-bottom-switching-apps): a button at the very bottom of the screen, a floating button
- [UFB-0103. The message does not cover a button the user needs](../catalog/ui/feedback_message.md#01-position-display-time): a button in the place where short messages show

## 3. Repeated taps, processing

- [IDB-0301. Double-tapping a normal button](../catalog/interaction/double_tap.md#03-double-tapping-an-element-that-has-no-action-for-it)
- [IRP-0101. Tapping Save / Send many times quickly](../catalog/interaction/rapid_repeat.md#01-tapping-one-button-many-times-quickly): Save, Send, Create buttons
- [IRP-0102. Tapping twice on a button that opens a screen](../catalog/interaction/rapid_repeat.md#01-tapping-one-button-many-times-quickly): a button that opens a screen
- [IRP-0103. Tapping twice on a button that opens a dialog](../catalog/interaction/rapid_repeat.md#01-tapping-one-button-many-times-quickly): a button that opens a dialog or bottom sheet
- [IRP-0301. The button is blocked while processing](../catalog/interaction/rapid_repeat.md#03-acting-before-the-previous-task-has-finished): per "Processing" above
- [IRP-0107. The button can be used again after an error](../catalog/interaction/rapid_repeat.md#01-tapping-one-button-many-times-quickly): a button that calls the server
- [UST-0106. Processing state](../catalog/ui/state.md#01-all-display-states)
- [ITA-0502. Tapping while loading](../catalog/interaction/tap.md#05-tapping-when-the-element-is-not-ready)

## 4. Disabled

- [UST-0201. A disabled component clearly looks disabled](../catalog/ui/state.md#02-disabled)
- [ITA-0501. Tapping a disabled element](../catalog/interaction/tap.md#05-tapping-when-the-element-is-not-ready)
- [UST-0203. A disabled component is enabled when the conditions are met](../catalog/ui/state.md#02-disabled): when "Conditions not met" above is "disabled"
- [DNL-0106. The submit button when the form is empty](../catalog/data/empty_null.md#01-empty-fields-only-whitespace): when "Conditions not met" above is "can be tapped, then says what is missing"
- [IFC-0403. The focused element is disabled](../catalog/interaction/focus.md#04-the-focused-element-changes): a button that is disabled right after it is tapped

## 5. Label, text, icon

- [UTX-0104. Button labels say clearly what the button does](../catalog/ui/text_content.md#01-correct-content-spelling-consistency)
- [UTX-0203. Long button label](../catalog/ui/text_content.md#02-long-text-wrapping-truncation-overflow)
- [UIC-0502. Icon-only buttons have a label](../catalog/ui/image_icon.md#05-display-mode-and-accessibility): icon-only buttons
- [UAC-0301. Largest system font size](../catalog/ui/accessibility.md#03-font-size-zoom-content-reflow): the button label is not cut off and the button does not disappear

## 6. Visual states, display modes

- [UST-0101. The normal state is as designed](../catalog/ui/state.md#01-all-display-states): per "Button type" above
- [UCO-0102. Colors are right for their role](../catalog/ui/color.md#01-colors-as-designed-right-for-their-role): primary, secondary and destructive buttons
- [UAC-0401. Text has enough contrast](../catalog/ui/accessibility.md#04-color-contrast): the text on the button background in every state
- [UAC-0402. Contrast of non-text components](../catalog/ui/accessibility.md#04-color-contrast): the border of a secondary button, the icon of an icon-only button
- [UST-0501. Every state in dark mode](../catalog/ui/state.md#05-states-in-each-display-mode)
- [UST-0502. States with increased contrast](../catalog/ui/state.md#05-states-in-each-display-mode)

## 7. Screen reader

- [UAC-0101. Every tappable element has a name the screen reader can read](../catalog/ui/accessibility.md#01-screen-reader-name-role-state)
- [UAC-0102. The screen reader reads the correct role](../catalog/ui/accessibility.md#01-screen-reader-name-role-state): read as "button"
- [UST-0204. The screen reader says that a component is disabled](../catalog/ui/state.md#02-disabled)

## 8. Physical keyboard, mouse (web, tablet)

- [IFC-0102. Focus is visible when using the keyboard](../catalog/interaction/focus.md#01-getting-focus-focus-indicator)
- [IFC-0205. Every clickable element can be reached with the keyboard](../catalog/interaction/focus.md#02-focus-order)
- [IHW-0302. Enter / Space activates the focused element](../catalog/interaction/hardware_key.md#03-physical-keyboard)
- [UST-0103. Hover state](../catalog/ui/state.md#01-all-display-states)
- [IPT-0302. Hand pointer over clickable elements](../catalog/interaction/pointer.md#03-hover-pointer-right-click)
- [IPT-0303. Tooltip on hover](../catalog/interaction/pointer.md#03-hover-pointer-right-click): icon-only buttons

## Cases of its own

None yet. Every case a button needs is already in the library; add a missing case to its subgroup file in `catalog/` first (with a new code), then link to it above.

## Not applicable

- Function (F), Data (D): the result of the action (saved correctly, result message, boundary data) belongs to the screen and the business flow; it is checked in the workflow, not on the button.
- Performance (P): apart from the tap response (ITA-0103), the processing time of the action belongs to the workflow.
- Security (S): hiding / disabling a button by permission (FRU-0103, SAZ-0101) is checked in the workflow, because it depends on the role and the data.
- Compatibility (C): no cases of its own for buttons; buttons are re-run as listed under "Re-run on the device matrix" in the Compatibility files.
- Reliability (R): losing the connection while sending (RNW-0102) and going to the background while sending (RLC-0301) belong to the action; they are recorded under the variant "button that calls the server" and in the workflow.
- Long press, swipe, drag (ILP, ISW, IDR): a normal button takes only taps; a button with a long press is recorded under the variants.

## Notes for variants

Cases that apply to one variant only. There are no variant files yet; a variant file inherits this checklist, then adds or removes cases.

- Icon-only button (`IconButton`): ITA-0201, UIC-0502, IPT-0303 become required (P1).
- Button that calls the server (Save, Send, Pay): add IRP-0105 (actions that cost money), IRP-0202 (tapping Save, then Back), RNW-0102 (losing the connection while sending), RLC-0301 (going to the background while sending).
- On / off button (Like, Follow): add IRP-0104, UAC-0103 (reading the on / off state).
- Button that needs repeated taps (+ / −, seek, backspace): add IRP-0106; if holding it down repeats the action, also add ILP-0205.
- Destructive button (Delete): add the confirmation before deleting (FDL-0101, FDL-0102).
- Button in a dialog: add UDG-0302, UDG-0303 (clear labels, button order as is standard on the platform).
- Floating button (`FloatingActionButton`): ISG-0203, UFB-0103 become required; also check that the button does not cover the last item of the list when scrolling (ISC-0101).

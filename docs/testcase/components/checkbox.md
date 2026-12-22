# Checkbox: control to select or deselect an option

*English* · [Tiếng Việt](../../vi/testcase/components/checkbox.md)

Use when: a screen has a checkbox (agreeing to the terms, selecting several items, turning on an option in a form); a build changes the shared checkbox.

Platform: Android, iOS, Web · Real device needed for: the cases marked "Real device" (screen reader)

Corresponds to: Flutter `Checkbox`, `CheckboxListTile`; web `<input type="checkbox">`. A project that uses this checklist also records `Class:` and `Code file:` of its shared checkbox.

This checklist has only the cases common to every checkbox. Each line links to the cluster that holds the case in the library; find the case row by its code, and do not copy the case text here.

## Design points to record before testing

Record the points below before testing; a case that says "as designed" is checked against them.

- Default value: <not selected | selected>
- Tapping the label: <also changes the checkbox | does not>
- Has a partially selected state: <yes | no>
- Must be selected: <yes, the error shows at … | no>
- Minimum and maximum number of selected items (checkbox group): <… | no limit>
- When to save: <as soon as it is tapped | when Save is tapped>

## 1. Tap and feedback

- [IIP-0601. Turning a switch or checkbox on / off](../catalog/interaction/input.md#06-switches-checkboxes-radio-buttons-sliders): run it for every checkbox on the screen; per "Tapping the label" above
- [ITA-0102. Pressing gives visual feedback](../catalog/interaction/tap.md#01-activation-and-feedback)
- [ITA-0201. The touch target is large enough](../catalog/interaction/tap.md#02-touch-target): small checkboxes; include the part of the label that can be tapped
- [ITA-0202. A tap on one of two elements that are close together does not hit the other](../catalog/interaction/tap.md#02-touch-target): checkboxes placed close together
- [ITA-0303. Touching an element and then scrolling does not activate it](../catalog/interaction/tap.md#03-canceling-a-tap): checkboxes in a scrolling list
- [IRP-0401. Turning a switch on / off repeatedly](../catalog/interaction/rapid_repeat.md#04-turning-on--off-quickly): checkboxes that save as soon as they are tapped
- [UST-0405. The pressed state does not get stuck](../catalog/ui/state.md#04-changing-and-keeping-the-state)

## 2. Value

- [FIN-0201. The default values are correct](../catalog/function/init.md#02-default-values-first-use): per "Default value" above
- [FIN-0202. The defaults are safe for privacy](../catalog/function/init.md#02-default-values-first-use): consent checkboxes, data sharing checkboxes
- [UST-0303. The on / off state matches the data](../catalog/ui/state.md#03-selected-on--off)
- [UST-0403. The state is kept when going back to a screen](../catalog/ui/state.md#04-changing-and-keeping-the-state): per "When to save" above
- [DCV-0203. True / false and yes / no are converted correctly](../catalog/data/conversion.md#02-data-types): checkboxes saved as yes / no
- [DNL-0101. A required field is left empty](../catalog/data/empty_null.md#01-empty-fields-only-whitespace): P0, checkboxes that must be selected

## 3. Visual states

- [UST-0101. The normal state is as designed](../catalog/ui/state.md#01-all-display-states)
- [UST-0301. The selected state is clearly different from the unselected state](../catalog/ui/state.md#03-selected-on--off)
- [UST-0201. A disabled component clearly looks disabled](../catalog/ui/state.md#02-disabled): checkboxes that are sometimes disabled
- [ITA-0501. Tapping a disabled element](../catalog/interaction/tap.md#05-tapping-when-the-element-is-not-ready): checkboxes that are sometimes disabled
- [UST-0105. Error state](../catalog/ui/state.md#01-all-display-states): checkboxes that must be selected
- [UTX-0201. Long text wraps or is truncated with "…"](../catalog/ui/text_content.md#02-long-text-wrapping-truncation-overflow): a long label, e.g. the sentence for agreeing to the terms
- [UAC-0402. Contrast of non-text components](../catalog/ui/accessibility.md#04-color-contrast): the border of the checkbox when it is not selected
- [UST-0501. Every state in dark mode](../catalog/ui/state.md#05-states-in-each-display-mode)
- [UAC-0301. Largest system font size](../catalog/ui/accessibility.md#03-font-size-zoom-content-reflow): the label gets longer and the checkbox is not pushed out of view

## 4. Screen reader

- [UAC-0101. Every tappable element has a name the screen reader can read](../catalog/ui/accessibility.md#01-screen-reader-name-role-state): the label of the checkbox is read too
- [UAC-0102. The screen reader reads the correct role](../catalog/ui/accessibility.md#01-screen-reader-name-role-state): read as "checkbox"
- [UAC-0103. The screen reader reads the state](../catalog/ui/accessibility.md#01-screen-reader-name-role-state): read as selected / not selected
- [UST-0204. The screen reader says that a component is disabled](../catalog/ui/state.md#02-disabled)

## 5. Physical keyboard, mouse (web, tablet)

- [IFC-0102. Focus is visible when using the keyboard](../catalog/interaction/focus.md#01-getting-focus-focus-indicator)
- [IFC-0205. Every clickable element can be reached with the keyboard](../catalog/interaction/focus.md#02-focus-order)
- [IHW-0302. Enter / Space activates the focused element](../catalog/interaction/hardware_key.md#03-physical-keyboard): the Space key changes the checkbox
- [UST-0103. Hover state](../catalog/ui/state.md#01-all-display-states)

## Cases of its own

None yet. Every case needed is already in the library; add a missing case to its subgroup file in `catalog/` first (with a new code), then link to it above.

## Not applicable

- Drag, swipe, long press (IDR, ISW, ILP): a checkbox takes only taps.
- Choosing one of several (IIP-0602, UST-0302): belongs to [Radio](radio.md).
- Function (F): apart from the default value, what happens after selecting (filtering, deleting in bulk) is checked in the workflow.
- Performance (P), Reliability (R), Security (S): no cases of their own for checkboxes.
- Compatibility (C): no cases of its own; re-run as listed under "Re-run on the device matrix" in the Compatibility files.

## Notes for variants

Cases that apply to one variant only. There are no variant files yet; a variant file inherits this checklist, then adds or removes cases.

- Checkbox group with a limit on the number of items: add DBV-0301, DBV-0302.
- "Select all" checkbox: add UST-0304.
- Checkbox in a multi-select list: add UST-0402, ILP-0103, FDL-0201 (deleting several items).
- Checkbox with a link in its label (terms): add ITA-0403, SPV-0104.
- Checkbox that saves as soon as it is tapped: add UST-0401.
- Checkbox that makes another field appear: add IFC-0401, DVL-0403.

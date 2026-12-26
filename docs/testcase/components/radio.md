# Radio: button to choose one of a group

*English* · [Tiếng Việt](../../vi/testcase/components/radio.md)

Use when: a screen has a group of radio buttons (gender, payment method, reason for a report, language); a build changes the shared radio button.

Platform: Android, iOS, Web · Real device needed for: the cases marked "Real device" (screen reader)

Corresponds to: Flutter `Radio`, `RadioListTile`, `SegmentedButton` with a single choice; web `<input type="radio">`. A project that uses this checklist also records `Class:` and `Code file:` of its shared radio button group.

This checklist has only the cases common to every radio button group. Each line links to the cluster that holds the case in the library; find the case row by its code, and do not copy the case text here.

## Design points to record before testing

Record the points below before testing; a case that says "as designed" is checked against them.

- Default value: <item … | none selected>
- Tapping the label: <also selects the item | does not>
- Can be deselected: <no | yes, by …>
- A choice is required: <yes, the error shows at … | no>
- When to save: <as soon as it is tapped | when Save is tapped>

## 1. Selecting

- [IIP-0602. Only one radio button in a group is selected](../catalog/interaction/input.md#06-switches-checkboxes-radio-buttons-sliders): run it for every group on the screen
- [UST-0302. Only one item is selected in a single-choice group](../catalog/ui/state.md#03-selected-on--off)
- [ITA-0102. Pressing gives visual feedback](../catalog/interaction/tap.md#01-activation-and-feedback)
- [ITA-0201. The touch target is large enough](../catalog/interaction/tap.md#02-touch-target): small buttons; include the part of the label that can be tapped
- [ITA-0202. A tap on one of two elements that are close together does not hit the other](../catalog/interaction/tap.md#02-touch-target): buttons placed close together
- [ITA-0303. Touching an element and then scrolling does not activate it](../catalog/interaction/tap.md#03-canceling-a-tap): a group on a scrolling page
- [UST-0405. The pressed state does not get stuck](../catalog/ui/state.md#04-changing-and-keeping-the-state)

## 2. Value

- [FIN-0201. The default values are correct](../catalog/function/init.md#02-default-values-first-use): per "Default value" above
- [UST-0303. The on / off state matches the data](../catalog/ui/state.md#03-selected-on--off)
- [UST-0403. The state is kept when going back to a screen](../catalog/ui/state.md#04-changing-and-keeping-the-state): per "When to save" above
- [DNL-0101. A required field is left empty](../catalog/data/empty_null.md#01-empty-fields-only-whitespace): P0, a group where a choice is required
- [DVL-0404. Changing one field makes a dependent field invalid](../catalog/data/validation.md#04-constraints-between-several-fields): a choice that changes another field

## 3. Visual states

- [UST-0101. The normal state is as designed](../catalog/ui/state.md#01-all-display-states)
- [UST-0301. The selected state is clearly different from the unselected state](../catalog/ui/state.md#03-selected-on--off): the selected item is clearly different, not only by its color
- [UST-0201. A disabled component clearly looks disabled](../catalog/ui/state.md#02-disabled): a group with a disabled item
- [ITA-0501. Tapping a disabled element](../catalog/interaction/tap.md#05-tapping-when-the-element-is-not-ready): a group with a disabled item
- [UST-0105. Error state](../catalog/ui/state.md#01-all-display-states): a group where a choice is required
- [UTX-0201. Long text wraps or is truncated with "…"](../catalog/ui/text_content.md#02-long-text-wrapping-truncation-overflow): a long label
- [UAC-0402. Contrast of non-text components](../catalog/ui/accessibility.md#04-color-contrast): the border of the button when it is not selected
- [UST-0501. Every state in dark mode](../catalog/ui/state.md#05-states-in-each-display-mode)
- [UAC-0301. Largest system font size](../catalog/ui/accessibility.md#03-font-size-zoom-content-reflow)

## 4. Screen reader

- [UAC-0101. Every tappable element has a name the screen reader can read](../catalog/ui/accessibility.md#01-screen-reader-name-role-state): the label of the button is read too
- [UAC-0102. The screen reader reads the correct role](../catalog/ui/accessibility.md#01-screen-reader-name-role-state): read as "radio button"
- [UAC-0103. The screen reader reads the state](../catalog/ui/accessibility.md#01-screen-reader-name-role-state): read as selected / not selected
- [UAC-0201. The reading order makes sense](../catalog/ui/accessibility.md#02-screen-reader-order-messages-actions): the name of the group is read before the items
- [UST-0204. The screen reader says that a component is disabled](../catalog/ui/state.md#02-disabled)

## 5. Physical keyboard, mouse (web, tablet)

- [IFC-0102. Focus is visible when using the keyboard](../catalog/interaction/focus.md#01-getting-focus-focus-indicator)
- [IFC-0205. Every clickable element can be reached with the keyboard](../catalog/interaction/focus.md#02-focus-order)
- [IHW-0302. Enter / Space activates the focused element](../catalog/interaction/hardware_key.md#03-physical-keyboard): the Space key selects the item
- [IHW-0304. Arrow keys in lists, selects and sliders](../catalog/interaction/hardware_key.md#03-physical-keyboard): the arrow keys move between the items in the group
- [UST-0103. Hover state](../catalog/ui/state.md#01-all-display-states)

## Cases of its own

None yet. Every case needed is already in the library; add a missing case to its subgroup file in `catalog/` first (with a new code), then link to it above.

## Not applicable

- Selecting several items (IIP-0504, UST-0304): belongs to [Checkbox](checkbox.md), [Select](select.md).
- Drag, swipe, long press (IDR, ISW, ILP): a radio button takes only taps.
- Function (F): apart from the default value, what happens after selecting is checked in the workflow.
- Performance (P), Reliability (R), Security (S): no cases of their own for radio buttons.
- Compatibility (C): no cases of its own; re-run as listed under "Re-run on the device matrix" in the Compatibility files.

## Notes for variants

Cases that apply to one variant only. There are no variant files yet; a variant file inherits this checklist, then adds or removes cases.

- Group that allows deselecting: add IIP-0505.
- Radio buttons as a segmented control (`SegmentedButton`), single-choice filter chips: add ISC-0103 (scrolling horizontally to the end), UTX-0403.
- Saves as soon as it is tapped: add UST-0401.
- "Other" item with a text field: add DVL-0403, IFC-0401.
- Choosing the language, light / dark mode: add FST-0101 (saves as soon as it is tapped) or FST-0105 (has a Save button), FST-0201.

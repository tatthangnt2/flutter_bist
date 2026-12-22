# Select: field for choosing a value from a drop-down list

*English* · [Tiếng Việt](../../vi/testcase/components/select.md)

Use when: a screen has a select (province or city, category, status, person in charge); a build changes the shared select or the source of the list.

Platform: Android, iOS, Web · Real device needed for: the cases marked "Real device" (screen reader)

Corresponds to: Flutter `DropdownButton`, `DropdownMenu`, `PopupMenuButton`; web `<select>`, `role="combobox"`. A project that uses this checklist also records `Class:` and `Code file:` of its shared select.

This checklist has only the cases common to every single-value select. Each line links to the cluster that holds the case in the library; find the case row by its code, and do not copy the case text here.

## Design points to record before testing

Record the points below before testing; a case that says "as designed" is checked against them.

- Where the list opens: <directly below the field | bottom sheet | separate screen>
- Source of the list: <fixed | loaded from the server>
- Value when nothing is selected: <hint … | "All" | first item>
- Search field: <yes, diacritics matter / do not matter | no>
- Selection can be cleared: <yes | no>
- Selection required: <yes, error shown at … | no>
- Items no longer in use: <hidden | shown dimmed | still shown if currently selected>

## 1. Opening and closing the list

- [ITA-0101. A single tap triggers the correct action](../catalog/interaction/tap.md#01-activation-and-feedback): P0, tap anywhere on the field
- [IIP-0502. The drop-down list opens in the right place and does not overflow the screen](../catalog/interaction/input.md#05-drop-down-lists-multi-select): a field near the bottom, near the edge of the screen
- [IRP-0403. Opening / closing a menu or sheet repeatedly](../catalog/interaction/rapid_repeat.md#04-turning-on--off-quickly)
- [UMN-0105. Closing the menu runs no action](../catalog/ui/menu_tooltip.md#01-menu): closing the list leaves the old value unchanged
- [IKB-0205. Tapping a button or image outside the field](../catalog/interaction/keyboard.md#02-closing-with-basic-actions): tap the select while typing in another field
- [IFC-0303. Esc closes a dialog or menu](../catalog/interaction/focus.md#03-opening-and-closing-layers): web

## 2. Choosing a value

- [IIP-0501. Choosing one value from a drop-down list](../catalog/interaction/input.md#05-drop-down-lists-multi-select): run it for every select on the screen
- [IIP-0506. A long drop-down list can be scrolled](../catalog/interaction/input.md#05-drop-down-lists-multi-select)
- [IPT-0104. The scroll wheel in a drop-down list or small panel](../catalog/interaction/pointer.md#01-scroll-wheel-trackpad-scrolling): web
- [IIP-0503. Searching in a drop-down list](../catalog/interaction/input.md#05-drop-down-lists-multi-select): a select with a search field
- [DLG-0103. A drop-down list with very many values](../catalog/data/large_data.md#01-very-long-lists): a long list
- [IIP-0505. Clearing the choice leaves the field empty (if allowed)](../catalog/interaction/input.md#05-drop-down-lists-multi-select): per "Selection can be cleared" above
- [UST-0302. Only one item is selected in a single-choice group](../catalog/ui/state.md#03-selected-on--off)

## 3. Values

- [FIN-0201. The default values are correct](../catalog/function/init.md#02-default-values-first-use): per "Value when nothing is selected" above
- [DNL-0101. A required field is left empty](../catalog/data/empty_null.md#01-empty-fields-only-whitespace): P0, a required select
- [DNL-0301. An empty list](../catalog/data/empty_null.md#03-empty-lists-and-objects): a list with no items
- [UST-0303. The on / off state matches the data](../catalog/ui/state.md#03-selected-on--off)

## 4. Visual states

- [UST-0101. The normal state is as designed](../catalog/ui/state.md#01-all-display-states)
- [UTX-0201. Long text wraps or is truncated with "…"](../catalog/ui/text_content.md#02-long-text-wrapping-truncation-overflow): a long item name, both in the field and in the list
- [UST-0301. The selected state is clearly different from the unselected state](../catalog/ui/state.md#03-selected-on--off): the selected item when the list is reopened
- [IIP-0802. A disabled field does not respond](../catalog/interaction/input.md#08-fields-in-a-special-state): a select that is sometimes disabled
- [UST-0105. Error state](../catalog/ui/state.md#01-all-display-states)
- [UMN-0103. Disabled items are easy to recognize](../catalog/ui/menu_tooltip.md#01-menu): a list with disabled items; per "Items no longer in use" above
- [UAC-0402. Contrast of non-text components](../catalog/ui/accessibility.md#04-color-contrast): the border of the field, the arrow
- [UST-0501. Every state in dark mode](../catalog/ui/state.md#05-states-in-each-display-mode): both the field and the list
- [UAC-0301. Largest system font size](../catalog/ui/accessibility.md#03-font-size-zoom-content-reflow)

## 5. Screen reader

- [UAC-0101. Every tappable element has a name the screen reader can read](../catalog/ui/accessibility.md#01-screen-reader-name-role-state): it reads the field label and the selected value
- [UAC-0102. The screen reader reads the correct role](../catalog/ui/accessibility.md#01-screen-reader-name-role-state)
- [UAC-0103. The screen reader reads the state](../catalog/ui/accessibility.md#01-screen-reader-name-role-state): the selected item in the list
- [UAC-0202. The screen reader does not read covered / hidden elements](../catalog/ui/accessibility.md#02-screen-reader-order-messages-actions): while the list is open

## 6. Physical keyboard, mouse (web, tablet)

- [IFC-0102. Focus is visible when using the keyboard](../catalog/interaction/focus.md#01-getting-focus-focus-indicator)
- [IFC-0205. Every clickable element can be reached with the keyboard](../catalog/interaction/focus.md#02-focus-order)
- [IHW-0302. Enter / Space activates the focused element](../catalog/interaction/hardware_key.md#03-physical-keyboard): open the list, choose an item
- [IHW-0304. Arrow keys in lists, selects and sliders](../catalog/interaction/hardware_key.md#03-physical-keyboard)
- [UST-0103. Hover state](../catalog/ui/state.md#01-all-display-states)

## Cases of its own

None yet. Every case needed is already in the library; add a missing case to its subgroup file in `catalog/` first (with a new code), then link to it above.

## Not applicable

- Free text entry: belongs to [Input](input.md); a field that allows both typing and choosing is listed under the variants.
- Action menu (Edit, Delete): this is not choosing a value; use the UMN-01 cases directly.
- Function (F): the results of filtering by the selected value or saving it (FFL, FCR) are checked in the workflow.
- Reliability (R), Security (S): no cases of their own for the select; a list that depends on permissions (SAZ-0102) is checked in the workflow.
- Compatibility (C): no cases of its own; re-run as listed under "Re-run on the device matrix" in the Compatibility files.

## Notes for variants

Cases that apply to one variant only. There are no variant files yet; a variant file inherits this checklist, then adds or removes cases.

- Has an "Add new" option: add FCR-0108.
- List loaded from the server: add ULD-0101, ULD-0401, UER-0203, RNW-0101.
- Choosing several values: add IIP-0504, IIP-0507, DBV-0301, DBV-0302; drop UST-0302.
- Selects that depend on each other (province, then commune): add DVL-0404.
- Both typing and choosing: add IIP-0704, IRP-0303, DVL-0205 and run [Keyboard](keyboard.md).
- List that opens in a bottom sheet: run [Dialog](dialog.md) as well, especially UDG-0403.
- Choosing a date and time with a wheel picker: add ISC-0105, IIP-0402.

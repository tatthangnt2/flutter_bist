# Switch: control that turns an option on / off

*English* · [Tiếng Việt](../../vi/testcase/components/switch.md)

Use when: a screen has a switch (notification settings, privacy, turning on a feature); a build changes the shared switch or changes how settings are saved.

Platform: Android, iOS, Web · Real device needed for: the cases marked "Real device" (instant response to a tap, screen reader; in the variants, vibration)

Corresponds to: Flutter `Switch`, `CupertinoSwitch`, `SwitchListTile`; web `role="switch"`. A project that uses this checklist also records `Class:` and `Code file:` of its shared switch.

This checklist has only the cases common to every switch. Each line links to the cluster that holds the case in the library; find the case row by its code, and do not copy the case text here.

## Design points to record before testing

Record the points below before testing; a case that says "as designed" is checked against them.

- Default value: <on | off>
- Tapping anywhere on the row: <also changes the switch | does not>
- When to save: <as soon as it is tapped | when Save is tapped>
- While saving: <changes at once | the switch is locked | spinner>
- Saving fails: <goes back to the old state and shows an error | …>
- Needs confirmation when turning on or off: <yes | no>

## 1. Tap, drag

- [IIP-0601. Turning a switch or checkbox on / off](../catalog/interaction/input.md#06-switches-checkboxes-radio-buttons-sliders): run it for every switch on the screen; per "Tapping anywhere on the row" above
- [IIP-0603. Dragging a switch](../catalog/interaction/input.md#06-switches-checkboxes-radio-buttons-sliders)
- [ITA-0201. The touch target is large enough](../catalog/interaction/tap.md#02-touch-target): include the whole row if the whole row can be tapped
- [ITA-0303. Touching an element and then scrolling does not activate it](../catalog/interaction/tap.md#03-canceling-a-tap): switches in a scrolling list
- [IDB-0302. Double-tapping a switch](../catalog/interaction/double_tap.md#03-double-tapping-an-element-that-has-no-action-for-it)
- [IRP-0401. Turning a switch on / off repeatedly](../catalog/interaction/rapid_repeat.md#04-turning-on--off-quickly)
- [PRS-0103. Play / pause, on / off respond at once](../catalog/performance/response.md#01-action-delay)

## 2. Saving the value

- [FIN-0201. The default values are correct](../catalog/function/init.md#02-default-values-first-use): per "Default value" above
- [FIN-0202. The defaults are safe for privacy](../catalog/function/init.md#02-default-values-first-use): privacy switches
- [UST-0401. The state changes as soon as the user acts](../catalog/ui/state.md#04-changing-and-keeping-the-state): per "While saving" and "Saving fails" above
- [UST-0303. The on / off state matches the data](../catalog/ui/state.md#03-selected-on--off)
- [UST-0404. The state stays in sync between screens](../catalog/ui/state.md#04-changing-and-keeping-the-state): a setting that shows on several screens
- [FST-0101. A setting applies immediately in every place](../catalog/function/settings.md#01-applying-settings): when "When to save" above is "as soon as it is tapped"
- [FST-0105. A setting applies when Save is tapped](../catalog/function/settings.md#01-applying-settings): when "When to save" above is "when Save is tapped"
- [FST-0104. Error while saving a setting](../catalog/function/settings.md#01-applying-settings): per "Saving fails" above
- [FST-0201. Settings are kept after closing the app](../catalog/function/settings.md#02-saving-restoring-platforms)

## 3. Visual states

- [UST-0101. The normal state is as designed](../catalog/ui/state.md#01-all-display-states)
- [UST-0301. The selected state is clearly different from the unselected state](../catalog/ui/state.md#03-selected-on--off): on / off can be told apart without relying on color alone
- [UST-0201. A disabled component clearly looks disabled](../catalog/ui/state.md#02-disabled): switches that are sometimes disabled
- [ITA-0501. Tapping a disabled element](../catalog/interaction/tap.md#05-tapping-when-the-element-is-not-ready): switches that are sometimes disabled
- [UTX-0201. Long text wraps or is truncated with "…"](../catalog/ui/text_content.md#02-long-text-wrapping-truncation-overflow): a long label does not overlap the switch
- [UAC-0402. Contrast of non-text components](../catalog/ui/accessibility.md#04-color-contrast)
- [UST-0501. Every state in dark mode](../catalog/ui/state.md#05-states-in-each-display-mode)
- [UAC-0301. Largest system font size](../catalog/ui/accessibility.md#03-font-size-zoom-content-reflow)

## 4. Screen reader

- [UAC-0101. Every tappable element has a name the screen reader can read](../catalog/ui/accessibility.md#01-screen-reader-name-role-state): the name of the setting is read too
- [UAC-0102. The screen reader reads the correct role](../catalog/ui/accessibility.md#01-screen-reader-name-role-state): read as "switch"
- [UAC-0103. The screen reader reads the state](../catalog/ui/accessibility.md#01-screen-reader-name-role-state): read as on / off
- [IIP-0606. Changing a value with a screen reader or the keyboard](../catalog/interaction/input.md#06-switches-checkboxes-radio-buttons-sliders)
- [UST-0204. The screen reader says that a component is disabled](../catalog/ui/state.md#02-disabled)

## 5. Physical keyboard, mouse (web, tablet)

- [IFC-0102. Focus is visible when using the keyboard](../catalog/interaction/focus.md#01-getting-focus-focus-indicator)
- [IFC-0205. Every clickable element can be reached with the keyboard](../catalog/interaction/focus.md#02-focus-order)
- [IHW-0302. Enter / Space activates the focused element](../catalog/interaction/hardware_key.md#03-physical-keyboard): the Space key changes the switch
- [UST-0103. Hover state](../catalog/ui/state.md#01-all-display-states)

## Cases of its own

None yet. Every case needed is already in the library; add a missing case to its subgroup file in `catalog/` first (with a new code), then link to it above.

## Not applicable

- Whether the setting really takes effect (FST-0102, FPU-0302): belongs to the feature that is turned on, checked in the workflow.
- Long press, swipe (ILP, ISW): a switch takes only taps and dragging the thumb.
- Security (S): whether privacy settings are respected (SPV-0301) is checked in the workflow.
- Performance (P): apart from the response to a tap (PRS-0103), no cases of its own.
- Compatibility (C): no cases of its own; re-run as listed under "Re-run on the device matrix" in the Compatibility files.

## Notes for variants

Cases that apply to one variant only. There are no variant files yet; a variant file inherits this checklist, then adds or removes cases.

- Switch that depends on another switch: add FST-0103.
- Switch that needs a device permission (notifications, location): add SOP-0202, SOP-0203, FPU-0303.
- Switch that needs confirmation: add FCA-0102 and run [Dialog](dialog.md).
- Switch while offline: add RNW-0102.
- Switch with vibration: add ITA-0104.

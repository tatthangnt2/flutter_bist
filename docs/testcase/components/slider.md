# Slider: control for choosing a value within a range

*English* · [Tiếng Việt](../../vi/testcase/components/slider.md)

Use when: a screen has a slider (volume, brightness, price range, playback progress); a build changes the shared slider.

Platform: Android, iOS, Web · Real device needed for: the cases marked "Real device" (the thumb follows the finger, the system back gesture, screen reader)

Corresponds to: Flutter `Slider`, `RangeSlider`, `CupertinoSlider`; web `<input type="range">`. A project that uses this checklist also records `Class:` and `Code file:` of its shared slider.

This checklist has only the cases common to every slider with one thumb. Each line links to the cluster that holds the case in the library; find the case row by its code, and do not copy the case text here.

## Design points to record before testing

Record the points below before testing; a case that says "as designed" is checked against them.

- Value range: <min … max>
- Step: <… | continuous>
- Default value: <…>
- Tapping the track: <jumps to the tapped point | does not jump>
- Value display: <label on the thumb | text next to it | not shown>
- When it applies: <while dragging | on release | when Save is tapped>

## 1. Dragging, tapping

- [IIP-0604. Dragging a slider](../catalog/interaction/input.md#06-switches-checkboxes-radio-buttons-sliders): run it for every slider; per "Step", "Tapping the track", "Value display" above
- [IIP-0605. Dragging a slider to both ends](../catalog/interaction/input.md#06-switches-checkboxes-radio-buttons-sliders): per "Value range" above
- [ITA-0201. The touch target is large enough](../catalog/interaction/tap.md#02-touch-target): the thumb
- [ISC-0304. A map or zoomable image inside a scrolling page](../catalog/interaction/scroll.md#03-nested-scrolling): a slider inside a scrolling page
- [ISW-0303. The app does not take over swipes from the edge of the screen](../catalog/interaction/swipe.md#03-conflicts-with-scrolling-and-other-gestures): a slider that extends close to the edge of the screen
- [PRS-0103. Play / pause, on / off respond at once](../catalog/performance/response.md#01-action-delay): the thumb follows the finger, with no delay

## 2. Values

- [FIN-0201. The default values are correct](../catalog/function/init.md#02-default-values-first-use): per "Default value" above
- [DBV-0201. A number exactly at the minimum or maximum](../catalog/data/boundary.md#02-numbers)
- [DCV-0103. Rounding is consistent](../catalog/data/conversion.md#01-units-money-rounding): values with decimals
- [UST-0403. The state is kept when going back to a screen](../catalog/ui/state.md#04-changing-and-keeping-the-state): per "When it applies" above

## 3. Visual states

- [UST-0101. The normal state is as designed](../catalog/ui/state.md#01-all-display-states)
- [UST-0201. A disabled component clearly looks disabled](../catalog/ui/state.md#02-disabled): a slider that is sometimes disabled
- [ITA-0501. Tapping a disabled element](../catalog/interaction/tap.md#05-tapping-when-the-element-is-not-ready): a slider that is sometimes disabled
- [UAC-0402. Contrast of non-text components](../catalog/ui/accessibility.md#04-color-contrast): the thumb, the filled part, the unfilled part
- [UST-0501. Every state in dark mode](../catalog/ui/state.md#05-states-in-each-display-mode)
- [UAC-0301. Largest system font size](../catalog/ui/accessibility.md#03-font-size-zoom-content-reflow): the value label is not cut off

## 4. Alternatives, screen reader, keyboard

- [UAC-0502. Complex gestures have an alternative](../catalog/ui/accessibility.md#05-touch-targets-gestures-keyboard): there are + / − buttons or a number field
- [UAC-0101. Every tappable element has a name the screen reader can read](../catalog/ui/accessibility.md#01-screen-reader-name-role-state): it reads the name of the slider
- [IIP-0606. Changing a value with a screen reader or the keyboard](../catalog/interaction/input.md#06-switches-checkboxes-radio-buttons-sliders): it reads the new value after each change
- [IFC-0102. Focus is visible when using the keyboard](../catalog/interaction/focus.md#01-getting-focus-focus-indicator)
- [IHW-0304. Arrow keys in lists, selects and sliders](../catalog/interaction/hardware_key.md#03-physical-keyboard)
- [UST-0103. Hover state](../catalog/ui/state.md#01-all-display-states)

## Cases of its own

None yet. Every case needed is already in the library; add a missing case to its subgroup file in `catalog/` first (with a new code), then link to it above.

## Not applicable

- Long press, double tap (ILP, IDB): a slider accepts only dragging and tapping.
- Choosing one of a few named levels (Small, Medium, Large): use [Radio](radio.md) if they are shown as buttons.
- Function (F): apart from the default value, the results of filtering by the value or applying it are checked in the workflow.
- Reliability (R), Security (S): no cases of their own for the slider.
- Compatibility (C): no cases of its own; re-run as listed under "Re-run on the device matrix" in the Compatibility files.

## Notes for variants

Cases that apply to one variant only. There are no variant files yet; a variant file inherits this checklist, then adds or removes cases.

- Slider with two thumbs (price range, age range): add IDR-0201, IDR-0202, FFL-0105.
- Music or video playback progress: add IDR-0204, RAU-0303.
- Volume: add IHW-0201, RAU-0301.
- Settings that are saved (font size, brightness): add FST-0101 (applies at once) or FST-0105 (has a Save button), FST-0201.

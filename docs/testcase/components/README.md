# Component checklists

*English* · [Tiếng Việt](../../vi/testcase/components/README.md)

Each file gathers the cases to run for one UI component, by their codes in the [catalog](../catalog/README.md). Use it when you add a component, change its look or change a shared component.

| Component | What it covers | Linked cases |
|---|---|---|
| [Button](button.md) | Buttons that run an action: primary, secondary, text, icon-only and floating buttons. Checks tapping, touch target, repeated taps, disabled state, label, visual states, screen reader, physical keyboard and mouse | 47 |
| [Text](text.md) | Text shown on the screen. Checks content, long text, fonts, Vietnamese with diacritics, emoji, languages, numbers and dates, system font size | 36 |
| [Input](input.md) | Fields for text, numbers and passwords. Checks typing and editing, length limits, empty values, showing errors, copy and paste, keeping what is being typed | 50 |
| [Image](image.md) | Images on the screen. Checks the right and sharp image, aspect ratio, loading, load errors, images that are too large or too small, descriptions for screen readers, memory | 21 |
| [Icon](icon.md) | Icons. Checks the right icon set, size, color, dark mode, descriptions for screen readers | 13 |
| [Checkbox](checkbox.md) | Checkboxes. Checks tapping the whole label, default value, state that matches the data, disabled state, screen reader | 30 |
| [Switch](switch.md) | On / off switches. Checks tapping and dragging, repeated taps, going back to the old state when saving fails, keeping the value after the app is closed | 32 |
| [Radio](radio.md) | Buttons to choose one of a group. Checks that only one item is selected, default value, required choice, arrow keys | 31 |
| [Select](select.md) | A field to choose a value from a drop-down list. Checks opening and closing the list, choosing, searching, long lists, clearing the choice | 35 |
| [Slider](slider.md) | A slider to choose a value in a range. Checks dragging, both ends, touch target, changing the value without dragging | 22 |
| [Scroll view](scroll_view.md) | An area that scrolls. Checks that all the content can be seen, momentum scrolling, nested scroll areas, keeping the position, scrolling while typing | 29 |
| [List](list.md) | Lists of many items. Checks empty, one and several pages, load more, refresh, duplicate items, tapping an item, smoothness | 50 |
| [Dialog](dialog.md) | Dialogs and bottom sheets. Checks opening, closing, buttons, repeated taps, small screens, rotation, focus | 35 |
| [Progress](progress.md) | Loading indicators and progress bars. Checks that they appear and go away at the right time, loading that takes too long, load errors, screen reader | 20 |
| [Keyboard](keyboard.md) | The on-screen keyboard while typing. Checks opening, closing, covering the field, moving between fields, opening another screen, app lifecycle, leaving the app and coming back, stuck keyboard, hiding or keeping the keyboard when tapping outside, Vietnamese input methods | 84 |

To add a component: copy the [component template](../templates/component.md) to `<name>.md` (lowercase, e.g. `scroll_view.md`), then add a row to the table above.

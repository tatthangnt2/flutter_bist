# Input: field for text, numbers and passwords

*English* · [Tiếng Việt](../../vi/testcase/components/input.md)

Use when: a screen has a text field (form, search field, content editor, password field); a build changes the shared text field or the rules for checking data. With an on-screen keyboard, run [Keyboard](keyboard.md) as well.

Platform: Android, iOS, Web · Real device needed for: the cases marked "Real device" (whether typing is delayed, going to the background and coming back, screen reader; autofill in the variants)

Corresponds to: Flutter `TextField`, `TextFormField`; web `<input>`, `<textarea>`. A project that uses this checklist also records `Class:` and `Code file:` of its shared text field.

This checklist has only the cases common to every text field. Each line links to the cluster that holds the case in the library; find the case row by its code, and do not copy the case text here.

## Design points to record before testing

Record the points below before testing; a case that says "as designed" is checked against them.

- Data type: <text | number | email | phone number | password | …>
- Required: <yes | no | only when …>
- Minimum and maximum length: <… | no limit>; past the maximum, typing is blocked, pasted text is truncated with a message (IIP-0201, IIP-0202)
- Characters not allowed: <… | none>; when entered: <blocked, they do not get into the field (IIP-0204) | an error is shown (DVL-0204)>
- When errors appear: <on leaving the field | on submitting>; no error while typing (DVL-0301), the error goes away as soon as the value is correct (DVL-0303)
- Leading and trailing spaces: <trimmed automatically | kept>
- Has a clear button: <yes | no>; a field with a maximum length must have a character counter (IIP-0201)

## 1. Getting focus, typing, editing

- [IFC-0101. Tapping a field focuses it](../catalog/interaction/focus.md#01-getting-focus-focus-indicator): P0, run it for every field on the screen
- [IIP-0101. Typed text appears correctly in the field](../catalog/interaction/input.md#01-typing-editing-deleting-text): P0
- [IIP-0102. Editing in the middle of the text](../catalog/interaction/input.md#01-typing-editing-deleting-text)
- [IIP-0103. Clearing the field with its clear button](../catalog/interaction/input.md#01-typing-editing-deleting-text): fields with a clear button
- [IKB-1001. Typing Vietnamese with diacritics](../catalog/interaction/keyboard.md#10-input-methods-languages-physical-keyboard): P0, fields that accept Vietnamese text
- [DUC-0201. Single and combined emoji](../catalog/data/text_unicode.md#02-emoji): fields that accept emoji
- [PRS-0102. Typing is not delayed in a field with long text, formatting or suggestions](../catalog/performance/response.md#01-action-delay): fields with suggestions or formatting while typing

## 2. Length and character limits

- [IIP-0201. Typing up to the length limit](../catalog/interaction/input.md#02-length-and-character-limits): per "Minimum and maximum length" above
- [IIP-0202. Pasting text longer than the limit](../catalog/interaction/input.md#02-length-and-character-limits)
- [IIP-0203. The character counter updates](../catalog/interaction/input.md#02-length-and-character-limits): fields with a counter
- [IIP-0204. The field blocks characters that are not allowed](../catalog/interaction/input.md#02-length-and-character-limits): fields that block characters; per "Characters not allowed" above
- [DBV-0101. Text of exactly the maximum length](../catalog/data/boundary.md#01-string-length)
- [DBV-0103. Text at and below the minimum length](../catalog/data/boundary.md#01-string-length): fields with a minimum length
- [DBV-0104. Length is counted in characters as people see them](../catalog/data/boundary.md#01-string-length)
- [DBV-0105. The server has the same limit as the app](../catalog/data/boundary.md#01-string-length)

## 3. Empty values, invalid data

- [DNL-0101. A required field is left empty](../catalog/data/empty_null.md#01-empty-fields-only-whitespace): P0, required fields
- [DNL-0102. A required field has only spaces](../catalog/data/empty_null.md#01-empty-fields-only-whitespace): required fields
- [DNL-0104. An optional field is left empty](../catalog/data/empty_null.md#01-empty-fields-only-whitespace): optional fields
- [DVL-0101. Typical valid values are accepted](../catalog/data/validation.md#01-valid-values): P0
- [DVL-0104. Spaces at the start and end are trimmed](../catalog/data/validation.md#01-valid-values): per "Leading and trailing spaces" above
- [DVL-0202. A value in the wrong format](../catalog/data/validation.md#02-invalid-values): fields with a format (email, phone number, code)
- [DVL-0204. Special characters](../catalog/data/validation.md#02-invalid-values): per "Characters not allowed" above
- [DVL-0301. No error appears when the first character is typed](../catalog/data/validation.md#03-when-and-how-errors-are-shown): per "When errors appear" above
- [DVL-0302. The error is next to the field and says how to fix it](../catalog/data/validation.md#03-when-and-how-errors-are-shown)
- [DVL-0303. The error goes away when the value is corrected](../catalog/data/validation.md#03-when-and-how-errors-are-shown)
- [DVL-0305. The entered data is not lost when there is an error](../catalog/data/validation.md#03-when-and-how-errors-are-shown)
- [UER-0102. The error is not covered by the keyboard or a button](../catalog/ui/error_state.md#01-field-errors)
- [UER-0103. Long error text does not break the layout](../catalog/ui/error_state.md#01-field-errors)

## 4. Selecting, copying and pasting text

- [ICP-0101. Selecting text in a text field](../catalog/interaction/select_copy.md#01-selecting-text)
- [ICP-0104. The text selection menu is not covered and is in the right place](../catalog/interaction/select_copy.md#01-selecting-text)
- [ICP-0201. Copying text, then pasting it](../catalog/interaction/select_copy.md#02-copying-cutting-pasting)
- [ICP-0203. Pasting replaces the selection](../catalog/interaction/select_copy.md#02-copying-cutting-pasting)
- [ICP-0303. Pasting several lines into a single-line field](../catalog/interaction/select_copy.md#03-pasting-special-content): single-line fields
- [ICP-0306. Pasting formatted text into a plain text field](../catalog/interaction/select_copy.md#03-pasting-special-content): plain text fields

## 5. Keeping the content being entered

- [IIP-0106. A typed value is kept while it is not saved yet](../catalog/interaction/input.md#01-typing-editing-deleting-text)
- [IFC-0503. Going to the background and coming back while typing](../catalog/interaction/focus.md#05-losing-focus-clearing-focus)
- [RRS-0201. Rotating the screen while entering data / with a dialog open](../catalog/reliability/state_restore.md#02-configuration-changes)

## 6. Visual states, display mode

- [UST-0101. The normal state is as designed](../catalog/ui/state.md#01-all-display-states): as designed for the field in its normal state and while focused
- [UST-0105. Error state](../catalog/ui/state.md#01-all-display-states)
- [IIP-0802. A disabled field does not respond](../catalog/interaction/input.md#08-fields-in-a-special-state): fields that are sometimes disabled
- [IIP-0804. Field with a default value, field with a placeholder](../catalog/interaction/input.md#08-fields-in-a-special-state): fields with a hint or a default value
- [UTX-0302. The placeholder is correct](../catalog/ui/text_content.md#03-empty-text-missing-text)
- [IIP-0805. Fields are locked while the form is being submitted](../catalog/interaction/input.md#08-fields-in-a-special-state)
- [UAC-0402. Contrast of non-text components](../catalog/ui/accessibility.md#04-color-contrast): the field border
- [UST-0501. Every state in dark mode](../catalog/ui/state.md#05-states-in-each-display-mode)
- [UAC-0301. Largest system font size](../catalog/ui/accessibility.md#03-font-size-zoom-content-reflow): the text in the field is not cut off

## 7. Screen reader, physical keyboard

- [UAC-0104. Text fields have a label, and errors are read out](../catalog/ui/accessibility.md#01-screen-reader-name-role-state)
- [IFC-0102. Focus is visible when using the keyboard](../catalog/interaction/focus.md#01-getting-focus-focus-indicator)
- [IFC-0201. The Tab / Next order makes sense](../catalog/interaction/focus.md#02-focus-order): screens with several fields
- [IFC-0202. Shift+Tab goes backward](../catalog/interaction/focus.md#02-focus-order): web
- [IFC-0203. Focus is never trapped](../catalog/interaction/focus.md#02-focus-order): web

## Cases of its own

None yet. Every case needed is already in the library; add a missing case to its subgroup file in `catalog/` first (with a new code), then link to it above.

## Not applicable

- On-screen keyboard opening, closing, covering the field, getting stuck: belongs to [Keyboard](keyboard.md). Only IKB-1001 is kept here, because it checks the text that goes into the field.
- The Save / Send button of the form: belongs to [Button](button.md).
- Saving correctly, creating, editing (FCR, FUP), several invalid fields at once (DVL-0304), fields that depend on each other (DVL-0402, DVL-0403, DVL-0404): checked in the workflow of the form.
- Security (S): injection through a text field (SIV-0101, SIV-0102) depends on where the text is shown and on the server, checked in the workflow.
- Compatibility (C): no cases of its own; re-run as listed under "Re-run on the device matrix" in the Compatibility files.

## Notes for variants

Cases that apply to one variant only. There are no variant files yet; a variant file inherits this checklist, then adds or removes cases.

- Number, quantity field: add DVL-0201, DBV-0201, DBV-0202, DBV-0203, DBV-0204, DBV-0205, IIP-0205.
- Money field: same as the number field, add DFM-0402.
- Email field: add DFM-0101, DFM-0102, DFM-0103, DFM-0104.
- Phone number field: add DFM-0201, DFM-0202, DFM-0203.
- Password field: add IIP-0803, IIP-0701, IIP-0702, ICP-0401, DFM-0301, DFM-0302, DFM-0303; if there is a field to enter it again, add DVL-0401.
- OTP field: add IIP-0703, ICP-0305, DFM-0503.
- Date and time field: add IIP-0401, IIP-0402, IIP-0403, IIP-0405, IIP-0406, DTZ-0101, DTZ-0102; for choosing a date range, add IIP-0404, DVL-0402.
- Multi-line field: add IIP-0301, IIP-0302, DNL-0103; on the web add IIP-0303; drop ICP-0303.
- Search field: add IRP-0303, FSE-0303, FSE-0305; drop the cases for required fields (DNL-0101, DNL-0102).
- Field with suggestions: add IIP-0704.
- Read-only field: add IIP-0801; drop group 2 and group 3.
- Content editor with formatting: add ICP-0301, ICP-0304, DUC-0204, DUC-0304.

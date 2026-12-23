# Input and value selection

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/input.md)

Aspect: Interaction (I) · Code: IIP · Related: IKB (keyboard), IFC (focus), ICP (copy, paste), DVL (valid values), DBV (boundaries), DFM (formats), DTZ (dates and times)
Checks entering and choosing values: typing, editing, deleting, pasting, length limits, date and time pickers, drop-down lists, switches, sliders, autofill. Cases on valid / invalid data are in the Data aspect.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Typing, editing, deleting text |
| 02 | Length and character limits |
| 03 | Multi-line fields |
| 04 | Date and time pickers |
| 05 | Drop-down lists, multi-select |
| 06 | Switches, checkboxes, radio buttons, sliders |
| 07 | Autofill, suggestions |
| 08 | Fields in a special state |

## 01. Typing, editing, deleting text

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IIP-0101 | Typed text appears correctly in the field | A text field has focus | 1. Type some text | The correct characters appear in the correct order, with no noticeable delay | P0 | All | Manual, Widget, BIST | Related: PRS |
| IIP-0102 | Editing in the middle of the text | A field that already has text | 1. Place the cursor in the middle of the text 2. Type more, delete some | Text is inserted / deleted exactly at the cursor; the cursor does not jump to the end | P1 | All | Manual | |
| IIP-0103 | Clearing the field with its clear button | A field with a ✕ clear button | 1. Tap ✕ | The field is empty; the field still has focus (as designed); a list filtered / searched by this field updates | P2 | All | Manual, Widget | |
| IIP-0104 | Holding the delete key keeps deleting | A field with long text | 1. Hold the delete key | The text is deleted continuously, speeding up as is standard for the keyboard; no hang | P3 | All | Manual | |
| IIP-0105 | Undo and redo | Text has been typed / deleted | 1. Undo: shake the device (iOS) / press Ctrl+Z (web, physical keyboard) 2. Redo: shake the device again and choose redo (iOS) / press Ctrl+Shift+Z (web, physical keyboard) | Undo and redo work as is standard on the operating system | P3 | All | Manual | |
| IIP-0106 | A typed value is kept while it is not saved yet | Text has been typed in a field | 1. Scroll the field off the screen 2. Scroll back | The text is still there | P1 | All | Manual | Related: ISC |

## 02. Length and character limits

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IIP-0201 | Typing up to the length limit | A field with a maximum length | 1. Type exactly up to the limit 2. Type more | The field stops accepting characters exactly at the limit; a character count is shown | P1 | All | Manual, Widget, BIST | Related: DBV |
| IIP-0202 | Pasting text longer than the limit | A field with a maximum length | 1. Paste text longer than the limit | The text is truncated exactly at the limit and a message says it was truncated; no error | P1 | All | Manual | Related: ICP |
| IIP-0203 | The character counter updates | A field with a character counter | 1. Type, delete, paste | The counter is correct after each action, including with emoji and text with diacritics | P2 | All | Manual | Related: DUC |
| IIP-0204 | The field blocks characters that are not allowed | A field that accepts only numbers / text without diacritics; in the design, characters that are not allowed are blocked | 1. Type a character that is not allowed 2. Paste text that contains characters that are not allowed | Characters that are not allowed do not get into the field; the remaining valid text is not lost | P1 | All | Manual, Widget | |
| IIP-0205 | The field formats the value while typing | A money, phone number or card number field that adds separators by itself | 1. Type 2. Edit in the middle of the text | The separators are correct; the cursor does not jump to the wrong place when editing in the middle | P2 | All | Manual | Related: DFM |

## 03. Multi-line fields

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IIP-0301 | New line in a multi-line field | A multi-line field | 1. Type 2. Press Return | A new line starts (nothing is sent), as designed | P1 | All | Manual | |
| IIP-0302 | The field grows with its content | A multi-line field whose height grows by itself | 1. Type many lines | The field gets taller up to its limit, then the text scrolls inside it | P2 | All | Manual | Related: IKB-0404 |
| IIP-0303 | Web: Enter sends, Shift+Enter starts a new line | A message composer on the web | 1. Press Enter 2. Press Shift+Enter | As designed | P2 | Web | Manual | Related: IHW |

## 04. Date and time pickers

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IIP-0401 | Choosing a date with the date picker | A date field | 1. Open the picker 2. Choose a date 3. Confirm | The field shows the chosen date in the correct format | P1 | All | Manual, BIST | Related: DTZ |
| IIP-0402 | Canceling the date picker keeps the old value | A date field that already has a value | 1. Open the picker 2. Change the date 3. Cancel | The old value is unchanged | P2 | All | Manual | |
| IIP-0403 | Dates that cannot be chosen are locked | A picker with an allowed range (e.g. past dates cannot be chosen) | 1. Open the picker 2. Try to choose a date outside the range | Dates outside the range cannot be chosen and clearly look locked | P1 | All | Manual | |
| IIP-0404 | Choosing a range from a start date to an end date | A date range field | 1. Choose the start date 2. Try to choose an end date before the start date 3. Choose an end date after the start date | An end date before the start date cannot be chosen; a valid range is accepted | P1 | All | Manual | |
| IIP-0405 | Choosing a time | A time field | 1. Choose the hour and the minute 2. Confirm | The correct time is shown, in 12 / 24-hour format according to the settings | P2 | All | Manual | Related: CLC |
| IIP-0406 | Typing a date by hand (if allowed) | A date field that allows typing | 1. Type a date in the correct format 2. Type one in the wrong format | The correct format is accepted; the wrong format is reported as invalid | P2 | All | Manual | Related: DFM |

## 05. Drop-down lists, multi-select

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IIP-0501 | Choosing one value from a drop-down list | A select (dropdown) | 1. Open it 2. Choose a value | The list closes and the field shows the chosen value | P1 | All | Manual, BIST | |
| IIP-0502 | The drop-down list opens in the right place and does not overflow the screen | A select near the bottom / edge of the screen | 1. Open the list | The whole list is inside the screen and can be scrolled if it is long | P2 | All | Manual | Related: UMN |
| IIP-0503 | Searching in a drop-down list | A drop-down list with a search field | 1. Type a search term | The list is filtered correctly; searching with / without diacritics works as designed | P2 | All | Manual | Related: FSE |
| IIP-0504 | Selecting several values | A select that allows several values | 1. Select a few values 2. Deselect one | The field shows exactly the values that are selected; deselecting works correctly | P2 | All | Manual | |
| IIP-0505 | Clearing the choice leaves the field empty (if allowed) | An optional select that already has a value | 1. Clear the choice | The field goes back to empty / "All", as designed | P3 | All | Manual | |
| IIP-0506 | A long drop-down list can be scrolled | A list with many values | 1. Open it 2. Scroll by swiping, with the scroll wheel, with the arrow keys | Every value can be reached by scrolling | P1 | All | Manual | Related: ISC-0105 |
| IIP-0507 | A multi-select list does not close after each choice | A select that allows several values | 1. Open it 2. Select 3 values one after another | The list stays open and keeps its scroll position; all 3 values are selected | P1 | All | Manual, Widget | Exception; related: IIP-0501, IIP-0504 |

## 06. Switches, checkboxes, radio buttons, sliders

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IIP-0601 | Turning a switch or checkbox on / off | A switch / checkbox | 1. Tap it 2. Tap it again | The state changes at once on every tap; the label next to it can be tapped too (as designed) | P1 | All | Manual, Widget | |
| IIP-0602 | Only one radio button in a group is selected | A group of radio buttons | 1. Select A 2. Select B | Only B is selected | P1 | All | Manual, Widget | |
| IIP-0603 | Dragging a switch | A switch that supports dragging | 1. Drag the thumb to the other side | The state changes on release, as is standard on the operating system | P3 | Android, iOS | Manual | |
| IIP-0604 | Dragging a slider | A slider | 1. Drag the thumb 2. Tap a point on the track | The value changes to match the position; the thumb stops on the steps (if any); the value is shown (as designed) | P2 | All | Manual | |
| IIP-0605 | Dragging a slider to both ends | A slider | 1. Drag to the min 2. Drag to the max | It reaches exactly the min and the max; it does not go past them | P2 | All | Manual | Related: DBV |
| IIP-0606 | Changing a value with a screen reader or the keyboard | VoiceOver / TalkBack is on, or web | 1. Change a switch and a slider with screen reader gestures / the arrow keys | They can be changed; the screen reader reads the new value | P2 | All | Real device | WCAG 2.5.7; related: UAC |

## 07. Autofill, suggestions

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IIP-0701 | Autofill of the account and password | The password manager of the operating system / browser has a saved account | 1. Tap the account field 2. Choose the autofill suggestion | Both fields are filled in correctly; signing in works | P1 | All | Real device | |
| IIP-0702 | Saving the password after signing in | The first sign-in with a new account | 1. Sign in | The operating system / browser asks whether to save the password (as designed) | P3 | All | Manual | |
| IIP-0703 | Autofill of an OTP code | The OTP arrives by SMS / email | 1. Open the OTP field | The code is suggested / filled in from the correct channel, at the right time; it is not filled into another field | P2 | Android, iOS | Real device | |
| IIP-0704 | Suggestions while typing (autocomplete) | A field with suggestions (address, name, tag) | 1. Type a few letters 2. Choose a suggestion | The suggestions match the typed text; the chosen one is filled in correctly; typing fast does not show old suggestions | P2 | All | Manual | Related: FSE |

## 08. Fields in a special state

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IIP-0801 | A read-only field cannot be edited | A read-only field | 1. Tap it, try to type, try to paste | It cannot be edited; the text can be selected / copied if the design allows it | P1 | All | Manual, Widget | |
| IIP-0802 | A disabled field does not respond | A disabled field | 1. Tap it | No focus, no keyboard; it clearly looks disabled | P1 | All | Manual, Widget | Related: UST |
| IIP-0803 | Hiding / showing the password | A password field with an eye button | 1. Type 2. Tap show 3. Tap hide | The characters are hidden by default; showing / hiding works correctly; the cursor does not disappear | P1 | All | Manual, Widget | |
| IIP-0804 | Field with a default value, field with a placeholder | One field with a default value, one empty field with a placeholder | 1. Open the screen and look at the field with the default value 2. Type in the empty field 3. Delete everything | The default value is correct and can be edited; the placeholder disappears when typing and comes back when everything is deleted | P2 | All | Manual | |
| IIP-0805 | Fields are locked while the form is being submitted | A form being submitted | 1. Tap the submit button 2. Try to type during submission | The fields are locked during submission; the submitted data is exactly what was there when the button was tapped | P2 | All | Manual | Related: IRP |

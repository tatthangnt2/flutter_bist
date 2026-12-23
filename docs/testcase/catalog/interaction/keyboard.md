# Keyboard

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/keyboard.md)

Aspect: Interaction (I) · Code: IKB · Related: IFC (focus), IIP (input), INU (native UI), ISC (scrolling), RLC (lifecycle), UDG (dialogs)
Checks the on-screen keyboard: opening, closing, keyboard type, covering content, opening again by itself, getting stuck, input methods.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version (e.g. iOS 26+).
"Method" column: Manual (a tester on the app), Real device (manual, a real device is required), Widget (widget test), BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Opening the keyboard, keyboard type |
| 02 | Closing with basic actions |
| 03 | Navigation while typing |
| 04 | Scrolling while typing |
| 05 | Dialog, bottom sheet, menu |
| 06 | Several fields, moving between fields |
| 07 | App lifecycle |
| 08 | Abnormal states |
| 09 | Native OS UI and other situations |
| 10 | Input methods, languages, physical keyboard |
| 11 | Leaving the screen or the app, then coming back and continuing |
| 12 | Actions outside the field: hide or keep the keyboard |

## 01. Opening the keyboard, keyboard type

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IKB-0101 | The keyboard opens on the first tap on a field | A screen with a text field, the keyboard is closed | 1. Tap the field once | The field gets focus and the keyboard opens at once, on the very first tap | P0 | All | Manual, Widget | |
| IKB-0102 | A field gets focus by itself when the screen opens | A screen with one main task (search, writing a message) | 1. Open the screen | The main field has focus and the keyboard is open as soon as the screen opens | P2 | All | Manual, Widget | |
| IKB-0103 | Numeric keyboard for a number field | A field that accepts only numbers (quantity, OTP, PIN) | 1. Tap the field | The numeric keyboard opens; letters cannot be typed | P1 | Android, iOS | Manual | |
| IKB-0104 | The right keyboard type for email, URL and phone number | An email / URL / phone number field | 1. Tap each field | The keyboard has an @ key for email and a / key for URL; phone numbers get the phone number keyboard | P2 | Android, iOS | Manual | |
| IKB-0105 | Tapping a date field opens the date picker | A date field with a date picker | 1. Tap the date field | The date picker opens; the keyboard does not open | P1 | All | Manual | |
| IKB-0106 | A password field turns off suggestions and autocorrect | A password field | 1. Tap the field and type a few characters | The characters are hidden; there are no word suggestions and no autocorrect | P1 | All | Manual | Related: SSD |
| IKB-0107 | The Return key label matches the action | A field with a Return key (Search, Send, Next, Done) | 1. Tap the field 2. Look at the Return key | The key label matches the action of the field | P2 | Android, iOS | Manual | |
| IKB-0108 | Emoji keyboard | A field that allows emoji | 1. Open the emoji keyboard 2. Choose a few emoji | The emoji go into the field at the cursor; if the field does not limit emoji, they are not blocked | P2 | Android, iOS | Manual | Related: DUC |
| IKB-0109 | A read-only field does not open the keyboard | A read-only / disabled field | 1. Tap the field | The keyboard does not open; text can be selected if the design allows it | P2 | All | Manual, Widget | |
| IKB-0110 | A form screen does not open the keyboard by itself | A form screen with several fields | 1. Open the screen | No field gets focus by itself; the keyboard does not open | P2 | All | Manual, Widget | Related: IKB-0102, IFC-0104 |

## 02. Closing with basic actions

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IKB-0201 | Closing the keyboard with the Back button | A field has focus, the keyboard is open | 1. Press Back (button or gesture) | The keyboard closes; the screen does not close | P0 | Android | Manual | |
| IKB-0202 | Closing the keyboard with the Done key | A single-line field has focus | 1. Press Done on the keyboard | The keyboard closes if the field is the last one, as designed | P1 | All | Manual | |
| IKB-0203 | Tapping an empty area outside the field | The keyboard is open | 1. Tap an empty area with no button | The field loses focus and the keyboard hides; the typed text is still there | P1 | All | Manual, Widget | Rule and exceptions in cluster 12 |
| IKB-0204 | Pressing Back twice in a row | The keyboard is open | 1. Press Back 2. Press Back again at once | The first press closes the keyboard, the second goes to the previous screen; the keyboard does not open again | P1 | Android | Manual | |
| IKB-0205 | Tapping a button or image outside the field | The keyboard is open | 1. Tap a button, image, switch or list row outside the field | The action runs on that same tap; the field loses focus and the keyboard hides | P1 | All | Manual, Widget | Rule and exceptions in cluster 12 |
| IKB-0206 | There is at least one obvious way to close the keyboard | A multi-line field (Return adds a new line), a screen with many components | 1. Look for a way to close the keyboard without a special key | There is at least one way: dragging the list, tapping an empty area, or a button that hides the keyboard | P1 | iOS | Manual | |
| IKB-0207 | The keyboard of a number field on iOS can be closed | A number / OTP / PIN field has focus on iOS | 1. Tap outside or look for a Done button | The keyboard can be closed (the iOS numeric keyboard has no Return key) | P1 | iOS | Manual | |
| IKB-0208 | Closing the keyboard with the operating system's hide button | A keyboard with a hide button (Gboard, iPad) is open | 1. Tap the button that hides the keyboard 2. Tap the field again | The keyboard closes; tapping the field again opens it at once, and the focus state matches the keyboard | P0 | Android, iOS | Real device | Flutter issue #123523 |

## 03. Navigation while typing

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IKB-0301 | Opening a new screen while typing | The keyboard is open | 1. Tap a button that opens another screen | The keyboard closes before or at the same time as the screen changes; the new screen has no keyboard (unless it focuses a field by itself) | P0 | All | Manual, Widget | |
| IKB-0302 | Going back to the previous screen while typing | The keyboard is open | 1. Tap the back button on the screen | The app goes to the previous screen and the keyboard closes | P0 | All | Manual | |
| IKB-0303 | Opening a new screen, then going back | In the middle of typing in a field | 1. Open another screen 2. Go back | The typed text is still there; the keyboard is closed and opens again only when the field is tapped | P1 | All | Manual | |
| IKB-0304 | Switching tabs while typing | The keyboard is open in one tab | 1. Tap another tab | The keyboard closes; going back to the original tab does not open the keyboard by itself (as designed) | P1 | All | Manual | |
| IKB-0305 | Edge swipe to go back while typing | The keyboard is open | 1. Swipe from the left edge (iOS) / use the Back gesture (Android) | The app goes to the previous screen; the keyboard is gone | P1 | Android, iOS | Real device | Related: ISG |
| IKB-0306 | Going back with unsaved changes | In the middle of typing on a compose screen | 1. Tap back 2. Choose "Discard" / "Save draft" 3. Another time, choose "Keep editing" | Discard / Save: the app goes to the previous screen, the keyboard closes. Keep editing: the cursor returns to the field and typing can continue | P1 | All | Manual | |
| IKB-0307 | Opening a deep link or notification while typing | The keyboard is open | 1. Tap a notification / link that opens another screen | The target screen opens and the keyboard is gone | P2 | Android, iOS | Manual | Related: INV, FPU |

## 04. Scrolling while typing

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IKB-0401 | The field being typed in is not covered by the keyboard | A field in the lower half of the screen | 1. Tap the field | The content scrolls by itself so that the field (and the error below it) is above the keyboard | P0 | All | Manual | |
| IKB-0402 | Dragging the list while typing | A field inside a scrolling list, the keyboard is open | 1. Drag the list | The list scrolls, the keyboard hides, the typed text is still there | P1 | Android, iOS | Manual, Widget | Rule and exceptions in cluster 12 |
| IKB-0403 | Scrolling to the last button while the keyboard is open | A long screen, the keyboard is open | 1. Scroll down to the end | The last button (e.g. Save) can be seen and tapped | P1 | All | Manual | Related: ISC |
| IKB-0404 | The cursor is always visible while typing many lines | A multi-line field | 1. Type until the field is taller than the remaining part of the screen | The line being typed is always above the keyboard | P1 | All | Manual | |
| IKB-0405 | Toolbar above the keyboard | A screen with a toolbar attached to the top of the keyboard | 1. Open the keyboard 2. Close the keyboard | The toolbar moves with the keyboard, is not covered, and is not left floating when the keyboard is closed | P2 | All | Manual | |
| IKB-0406 | The keyboard height changes | The keyboard is open | 1. Switch to the emoji keyboard / an input method with a suggestion bar | The content moves to fit the new height, the field is not covered | P2 | Android, iOS | Manual | |
| IKB-0407 | Scrolling fast many times while typing | The keyboard is open, a long list | 1. Swipe to scroll fast up and down many times | The keyboard does not open again by itself after it has closed; the list does not stutter | P1 | All | Manual | |
| IKB-0408 | Scrolling a list with many text fields | A long form / list with many fields, one field has focus | 1. Scroll past the other fields | Focus does not jump to another field by itself; the field being typed in keeps its text when it is scrolled out of view | P1 | All | Manual, Widget | Flutter issue #160331 |
| IKB-0409 | Scrolling a screen with a collapsing header while typing | A screen with a collapsing header (NestedScrollView) and a text field | 1. Focus the field 2. Scroll so that the header collapses / expands | The keyboard hides once during the drag and does not open again; when the field is tapped again, it is not covered | P1 | All | Manual | |

## 05. Dialog, bottom sheet, menu

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IKB-0501 | Opening a dialog without a text field while typing | The keyboard is open | 1. Open a dialog / confirmation dialog | As designed: the keyboard closes; the dialog is not covered by the keyboard | P1 | All | Manual | |
| IKB-0502 | Closing a dialog and returning to the field | A dialog was opened while typing | 1. Close the dialog | Back on the original screen, the typed text is still there; the keyboard is closed and opens again only when the field is tapped | P1 | All | Manual | |
| IKB-0503 | A dialog with a text field | A dialog / bottom sheet with a text field | 1. Tap the field in the dialog | The keyboard opens, the dialog / sheet moves up, the action buttons are not covered | P0 | All | Manual | Related: UDG |
| IKB-0504 | Closing a bottom sheet while typing in its field | A bottom sheet with a focused field | 1. Swipe down / tap the backdrop to close the sheet | The sheet and the keyboard close together; no keyboard is left on the screen below | P0 | All | Manual | |
| IKB-0505 | Opening a menu while typing | The keyboard is open | 1. Open a ⋯ menu / drop-down menu | The menu appears in the right place and is not covered by the keyboard | P2 | All | Manual | |
| IKB-0506 | Going to the background with a bottom sheet and the keyboard open | A sheet with a focused field | 1. Send the app to the background 2. Come back | The sheet and the keyboard are in the correct state and not out of position | P1 | iOS | Real device | Flutter issue #189263; related: RLC |
| IKB-0507 | Closing a dialog by tapping outside it | A dialog was opened while typing | 1. Tap the area outside the dialog | The dialog closes; the keyboard does not open by itself and opens again only when the field is tapped | P1 | All | Manual | Flutter issue #152001 |
| IKB-0508 | Opening a bottom sheet without a text field while typing | The keyboard is open | 1. Open a bottom sheet that has only options | The keyboard closes; the whole sheet is shown and is not covered by the keyboard | P1 | All | Manual | |
| IKB-0509 | A bottom sheet with a text field | A bottom sheet with a text field | 1. Open the sheet 2. Tap the field | The sheet is pushed up above the keyboard; the field and the sheet's confirm button are not covered | P1 | All | Manual | Related: IKB-0401 |

## 06. Several fields, moving between fields

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IKB-0601 | Moving to the next field with the Next key | A form with several fields | 1. Type in the first field 2. Press Next | Focus moves to the next field in a sensible order; the keyboard type changes to match the new field | P1 | All | Manual | Related: IFC |
| IKB-0602 | Pressing Done in the last field | A long form (3 fields or more), the last field has focus | 1. Press Done | The keyboard closes; the form is not submitted yet | P1 | All | Manual | |
| IKB-0603 | Tapping from one field to another | The keyboard is open for field A | 1. Tap field B | Focus moves to B; the keyboard does not close and open again (no flicker) | P1 | All | Manual | |
| IKB-0604 | Switching between a text field and a number field | Field A is for text, field B is for numbers | 1. Tap A 2. Tap B | The keyboard type changes at once, without closing and opening | P2 | Android, iOS | Manual | |
| IKB-0605 | A field is hidden / deleted while it has focus | The focused field is one that hides under some condition | 1. Make that condition true so the field hides | The keyboard closes; it is not stuck | P1 | All | Manual, Widget | Related: IFC |
| IKB-0606 | Deleting all the text while typing | A focused field with text in it | 1. Delete the characters one by one until none are left | The keyboard stays open, the field keeps focus, typing can continue | P1 | All | Manual | |
| IKB-0607 | Tapping the clear button in a field | A field with a clear button (×), text is being typed | 1. Tap × | All the text is cleared; the field keeps focus, the keyboard stays open, typing can continue | P1 | All | Manual | Exceptions of cluster 12 |
| IKB-0608 | The app moves or clears focus by itself | A screen where the app moves focus by itself (after scanning a code, after choosing an item) | 1. Do the action that makes focus move | The keyboard follows the new field correctly; if focus is cleared, the keyboard closes | P1 | All | Widget, Manual | |
| IKB-0609 | Tapping Send on a form while typing | A form with a field being typed in | 1. Tap Send with valid data 2. Tap Send with invalid data | The keyboard closes; when an error is shown it does not open again by itself, unless the design moves focus to the field with the error | P1 | All | Manual | Related: IFC |
| IKB-0610 | Short form: pressing Send in the last field submits it | A form with one or two fields (sign in, search), the last field has focus | 1. Press Send / Search on the keyboard | The form is submitted as if the main button had been tapped; the keyboard closes | P1 | All | Manual | Related: IKB-0602, IKB-0107 |

## 07. App lifecycle

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IKB-0701 | Going to the background and coming back at once | The keyboard is open | 1. Swipe to the home screen / switch to another app 2. Come back at once | The text is still there; the keyboard is in the correct state (open again with the same field focused, or closed) and is not stuck | P0 | Android, iOS | Real device | Related: RLC |
| IKB-0702 | Leaving the app in the background for a long time | The keyboard is open | 1. Send the app to the background for 1 minute or more 2. Come back | The typed text is still there; the keyboard is open again with the same field focused, or closed; it is not stuck | P1 | Android, iOS | Real device | |
| IKB-0703 | Locking the device while typing | The keyboard is open | 1. Lock the device 2. Unlock it | Unlocking returns to the correct screen, the typed text is still there; the keyboard is open again with the same field focused, or closed; it is not stuck | P1 | Android, iOS | Real device | |
| IKB-0704 | Switching apps quickly many times | The keyboard is open | 1. Switch back and forth between the app and another app 5 times in a row | The keyboard is not stuck and does not flicker | P2 | iOS | Real device | Flutter issue #189051 |
| IKB-0705 | Rotating the screen while typing | The keyboard is open | 1. Rotate the device | The keyboard changes to the new orientation, the field still has focus and is not covered | P2 | Android, iOS | Manual | Related: COR |
| IKB-0706 | An incoming call while typing | The keyboard is open | 1. Receive a call 2. End it and come back to the app | The text is still there; the keyboard is in the correct state | P2 | Android, iOS | Real device | Related: RIR |

## 08. Abnormal states

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IKB-0801 | No keyboard when no field has focus | Any screen | 1. Watch the screen after every action in the clusters above | The keyboard is never seen when no field has focus (no cursor, no border) | P0 | All | Manual | |
| IKB-0802 | The keyboard does not open again by itself | A field has focus, the keyboard is open | 1. Close the keyboard 2. Do something else (scroll, tap a button) | The keyboard does not open again by itself when no field is tapped | P0 | All | Manual | |
| IKB-0803 | The keyboard does not flicker | Moving between fields, opening a dialog | 1. Watch while moving between fields and opening / closing layers | The keyboard does not keep closing and opening | P1 | All | Manual | |
| IKB-0804 | Safety net for an orphaned keyboard | The keyboard was found open with no field focused | 1. Tap an empty area 2. Drag the list 3. Go back to the previous screen | The keyboard closes by itself within about 1 second (if the app has a safety net); the app does not have to be closed | P1 | iOS | Real device | |
| IKB-0805 | Leaving a screen does not carry its keyboard to another screen | The keyboard is open | 1. Leave the screen in every way (button, gesture, notification) | The new screen does not have the keyboard of the old screen | P0 | All | Manual | |
| IKB-0806 | The keyboard is closed but the field still has focus | The keyboard is open | 1. Close the keyboard with the system button / Back 2. Tap the field again | Tapping the field again opens the keyboard at once | P0 | Android, iOS | Real device | Flutter issue #181474 |
| IKB-0807 | Empty space left after the keyboard closes | A screen whose content reaches the bottom edge | 1. Close the keyboard in each way (Back, Done, tapping outside) | The layout returns to what it was; no empty space is left where the keyboard was | P0 | All | Manual, Widget | |
| IKB-0808 | Tapping close repeatedly while the keyboard is opening / closing | The keyboard is playing its opening or closing animation | 1. Tap close many times, very fast | No hang; the screen still responds to taps | P1 | Android, iOS | Real device | |
| IKB-0809 | Opening and closing the keyboard 20 times | A screen with a text field | 1. Tap the field, then close the keyboard, 20 times | No focus errors, the keyboard is not stuck, nothing in the UI is out of place | P1 | All | Manual | |

## 09. Native OS UI and other situations

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IKB-0901 | Opening the photo picker while typing | A field has focus, the keyboard is open | 1. Type a few words 2. Tap the photo button 3. Choose a photo and confirm | Back on the original screen: the keyboard is closed, or the field still has focus and the keyboard can be closed; it is not stuck | P0 | iOS 26+ | Real device | Related: INU |
| IKB-0902 | Canceling the photo picker while typing | A field has focus, the keyboard is open | 1. Tap the photo button 2. Tap Cancel / ✕ | Back on the original screen with no new photo; the keyboard is closed, or the field still has focus and the keyboard can be closed; it is not stuck | P0 | iOS 26+ | Real device | |
| IKB-0903 | Opening the camera while typing | A field has focus, the keyboard is open | 1. Tap the camera button 2. Take a photo and confirm; another time, cancel | Back on the original screen with the photo just taken (or without it, when canceled); the keyboard is closed or the field still has focus; the keyboard is not stuck | P1 | iOS 26+ | Real device | |
| IKB-0904 | Opening the file picker while typing | A field has focus, the keyboard is open | 1. Tap attach file 2. Choose a file or cancel | Back on the original screen with the chosen file (or without it, when canceled); the keyboard is closed or the field still has focus; the keyboard is not stuck | P1 | iOS 26+ | Real device | |
| IKB-0905 | Opening the share sheet or the in-app browser while typing | A field has focus, the keyboard is open | 1. Open the share sheet / a link inside the app 2. Close it | Closing the share sheet / browser returns to the original screen; the keyboard is closed or the field still has focus; the keyboard is not stuck | P1 | iOS 26+ | Real device | |
| IKB-0906 | Opening the system Settings while typing | A field has focus, the keyboard is open | 1. Tap a button that opens Settings (e.g. to grant a permission) 2. Come back to the app | The app comes back to the original screen, the text is still there; the keyboard is closed or the field still has focus; the keyboard is not stuck | P2 | iOS 26+ | Real device | |
| IKB-0907 | Adding a photo, going to the background, then leaving and discarding | Content is being written, the keyboard is open | 1. Type a few words 2. Choose a photo to add 3. Send the app to the background 4. Open it again 5. Leave, choose "Discard" | The app goes to the previous screen, the keyboard is gone | P0 | iOS 26+ | Real device | |
| IKB-0908 | Permission dialog while typing | A feature asks for a permission for the first time while a field has focus | 1. Start the feature 2. Allow / deny | Back on the original screen, the keyboard is not stuck | P2 | Android, iOS | Real device | Related: SOP |
| IKB-0909 | Sending a message while typing | A chat screen, a message is being typed | 1. Tap Send | The message is sent, the field is empty; the field keeps focus and the keyboard stays open so that typing can continue at once | P1 | All | Manual, Widget | Exceptions of cluster 12 |
| IKB-0910 | An error message / short message appears while typing | Text is being typed | 1. Cause a validation error or a short message | The field keeps focus, the keyboard does not close and open; the message is not covered by the keyboard | P1 | All | Manual | Related: UFB |
| IKB-0911 | Receiving a push notification while typing | Text is being typed | 1. Receive a notification and do not tap it | The keyboard and the field stay as they are, typing can continue | P2 | Android, iOS | Real device | Related: FPU |
| IKB-0912 | Turning on item selection mode while typing | A screen with a multi-select mode | 1. Turn on selection mode | The keyboard closes, the field no longer has focus | P2 | All | Manual | |
| IKB-0913 | Selecting text and using the Copy / Paste menu while typing | A field with text in it, text is being typed | 1. Select text 2. Copy, paste | The menu appears in the right place and is not covered by the keyboard; after pasting, the keyboard is still open | P2 | All | Manual | Related: ICP |

## 10. Input methods, languages, physical keyboard

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IKB-1001 | Typing Vietnamese with diacritics | A Vietnamese input method (Telex, VNI, system keyboard) | 1. Type a sentence with diacritics 2. Edit the middle of the sentence | The diacritics are correct, no characters are repeated, no text is lost when editing the middle of the sentence | P0 | All | Manual | Related: DUC |
| IKB-1002 | Switching the input method in the middle of typing | Text is being typed | 1. Switch to a keyboard for another language 2. Keep typing | Typing works correctly in the new language; the text already typed is unchanged | P2 | Android, iOS | Manual | |
| IKB-1003 | Word suggestions, autocorrect | A normal field, a keyboard with suggestions | 1. Type a word and choose a suggestion | The word is replaced correctly, no strange characters are inserted | P2 | Android, iOS | Manual | |
| IKB-1004 | Input method that composes characters (CJK) | A Japanese / Chinese / Korean keyboard | 1. Type, then choose the characters in the candidate list | The characters go into the field only after they are chosen; the length limit does not truncate them while they are being composed | P3 | Android, iOS | Manual | |
| IKB-1005 | A physical keyboard does not open the on-screen keyboard | A tablet / phone connected to a physical keyboard | 1. Tap the field 2. Type on the physical keyboard | Typing works; the on-screen keyboard does not cover the screen (as is standard on the operating system) | P2 | Android, iOS | Real device | Related: IHW, CPH |
| IKB-1006 | Floating or split keyboard on iPad | iPad, floating / split keyboard | 1. Switch to the floating / split keyboard 2. Type | The content does not move to the wrong place, the field is not covered | P3 | iOS | Real device | |
| IKB-1007 | Keyboard on the mobile web | A browser on a phone | 1. Tap the field 2. Type 3. Close the keyboard | The field is not covered; the page does not zoom in and move out of place when the field is tapped; closing the keyboard restores the layout | P1 | Web | Manual | Related: CBR |
| IKB-1008 | Enter does not send while the input method is composing characters | A field where Enter sends, the input method is composing characters (Japanese, Chinese, Korean) | 1. Type part of a word 2. Press Enter to confirm the word | The confirmed word goes into the field, the message is not sent yet; only pressing Enter again sends it | P1 | Web | Manual | Exception; related: IIP-0303, IKB-1004 |

## 11. Leaving the screen or the app, then coming back and continuing

For each way of leaving the screen, start again from the beginning for every action, because the previous action may already have removed a stuck keyboard.

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IKB-1101 | Opening another screen in the app, coming back, pressing Back | A field has focus, the keyboard is open | 1. Tap a button that opens another screen in the app 2. Come back to the screen where you were typing 3. Press Back (on-screen button, gesture, system button) | The keyboard is not stuck: it is never open with no field focused; Back goes to the correct previous screen, and that screen has no keyboard (Android: the first Back may only close the keyboard) | P1 | Android, iOS | Real device | Related: IKB-0303 |
| IKB-1102 | Opening another screen in the app, coming back, scrolling and tapping | A field has focus, the keyboard is open | 1. Tap a button that opens another screen in the app 2. Come back to the screen where you were typing 3. Scroll the content 4. Tap an empty area, tap a button | The keyboard is not stuck: it is never open with no field focused; the list scrolls, scrolling or tapping outside hides the keyboard, the button works | P1 | Android, iOS | Real device | Related: IKB-0303 |
| IKB-1103 | Opening a system screen, coming back, pressing Back | A field has focus, the keyboard is open | 1. Open a system screen from the app (photo picker, camera, file picker, share sheet, Settings), one round for each type 2. Come back to the screen where you were typing 3. Press Back (on-screen button, gesture, system button) | The keyboard is not stuck: it is never open with no field focused; Back goes to the correct previous screen, and that screen has no keyboard (Android: the first Back may only close the keyboard) | P0 | Android, iOS | Real device | Related: IKB-0901–IKB-0906, INU |
| IKB-1104 | Opening a system screen, coming back, scrolling and tapping | A field has focus, the keyboard is open | 1. Open a system screen from the app (photo picker, camera, file picker, share sheet, Settings), one round for each type 2. Come back to the screen where you were typing 3. Scroll the content 4. Tap an empty area, tap a button | The keyboard is not stuck: it is never open with no field focused; the list scrolls, scrolling or tapping outside hides the keyboard, the button works | P0 | Android, iOS | Real device | Related: IKB-0901–IKB-0906, INU |
| IKB-1105 | Opening another app, coming back, pressing Back | A field has focus, the keyboard is open | 1. From the app, open another app (a link that opens the browser, maps, phone, email) 2. Come back to the screen where you were typing 3. Press Back (on-screen button, gesture, system button) | The keyboard is not stuck: it is never open with no field focused; Back goes to the correct previous screen, and that screen has no keyboard (Android: the first Back may only close the keyboard) | P1 | Android, iOS | Real device | Related: IKB-0905 |
| IKB-1106 | Opening another app, coming back, scrolling and tapping | A field has focus, the keyboard is open | 1. From the app, open another app (a link that opens the browser, maps, phone, email) 2. Come back to the screen where you were typing 3. Scroll the content 4. Tap an empty area, tap a button | The keyboard is not stuck: it is never open with no field focused; the list scrolls, scrolling or tapping outside hides the keyboard, the button works | P1 | Android, iOS | Real device | Related: IKB-0905 |
| IKB-1107 | Sending the app to the background, coming back, pressing Back | A field has focus, the keyboard is open | 1. Send the app to the background (go to the home screen, switch to another app); in another round, leave it in the background for 1 minute 2. Open the app again 3. Press Back (on-screen button, gesture, system button) | The keyboard is not stuck: it is never open with no field focused; Back goes to the correct previous screen, and that screen has no keyboard (Android: the first Back may only close the keyboard) | P0 | Android, iOS | Real device | Related: IKB-0701, IKB-0702, RLC |
| IKB-1108 | Sending the app to the background, coming back, scrolling and tapping | A field has focus, the keyboard is open | 1. Send the app to the background (go to the home screen, switch to another app); in another round, leave it in the background for 1 minute 2. Open the app again 3. Scroll the content 4. Tap an empty area, tap a button | The keyboard is not stuck: it is never open with no field focused; the list scrolls, scrolling or tapping outside hides the keyboard, the button works | P0 | Android, iOS | Real device | Related: IKB-0701, IKB-0702, RLC |
| IKB-1109 | Coming back, then tapping the field again to keep typing | A field has focus, the keyboard is open | 1. Leave the screen in each of the ways in IKB-1101, IKB-1103, IKB-1105, IKB-1107 2. Come back 3. Tap the field again and type 4. Close the keyboard | The keyboard opens at once on the first tap, the text goes into the correct field, the earlier text is still there; the keyboard can be closed | P1 | Android, iOS | Real device | Related: IKB-0806 |
| IKB-1110 | Coming back, then going on to another screen or tab | A field has focus, the keyboard is open | 1. Leave the screen in each of the ways in IKB-1101, IKB-1103, IKB-1105, IKB-1107 2. Come back 3. Open another screen or switch tabs | The new screen does not have the keyboard of the old screen and works normally | P1 | Android, iOS | Real device | Related: IKB-0805 |

## 12. Actions outside the field: hide or keep the keyboard

**General rule:** when a field has focus and the user taps or drags outside it (an empty area, a button, an image, a list row, scrolling), the field loses focus and the keyboard hides; the button's action still runs on that same tap.

**Exceptions, keep the keyboard open:** the Send button of the message composer; buttons that serve the very field being typed in (clear, show password, text formatting, mention suggestions); tapping another text field. The product must clearly record any other exception; if it is not recorded, the general rule applies.

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IKB-1201 | Sending several messages in a row | A chat screen, the message field has focus | 1. Type, tap Send 2. Keep typing at once, without tapping the field again 3. Repeat 5 times | The keyboard stays open the whole time and does not flicker; each time, the typed text goes into the field at once; all 5 messages are sent, in the correct order | P1 | All | Manual, Widget | Exception; related: IKB-0909, IKB-0803 |
| IKB-1202 | Sending with the Send key on the keyboard | A chat screen, the Return key is "Send" | 1. Type 2. Press the Send key on the keyboard 3. Keep typing | The message is sent, the keyboard stays open, typing can continue at once | P1 | Android, iOS | Manual, Widget | Exception; related: IKB-0107 |
| IKB-1203 | Sending on a slow network or when sending fails | A chat screen, a message is being typed, slow network / offline | 1. Tap Send 2. Keep typing while the previous message is not sent yet or shows an error | The keyboard stays open while waiting and when the error is shown; the text being typed is not lost | P1 | All | Manual | Exception; related: IKB-0910, CNW |
| IKB-1204 | Every form of the Send button keeps the keyboard open | An app with several types of conversation, or a Send button that has a long-press menu or changes into another button when the field is empty | 1. In each type of conversation, type and then tap Send 2. Repeat with each form of the button | Every type and every form keeps the keyboard open in the same way | P1 | All | Manual, Widget | Exception; easy to miss when only one type of conversation has an extra menu |
| IKB-1205 | Buttons that serve the field being typed in keep the keyboard open | A field has focus, there are buttons for text formatting, mention suggestions, showing the password | 1. Tap each button 2. Keep typing | The button works; the field keeps focus, the keyboard stays open, the cursor is in the right place | P1 | All | Manual, Widget | Exception; related: IKB-0607, IKB-0405 |
| IKB-1206 | A list that scrolls by itself does not hide the keyboard | A chat screen, a message is being typed | 1. Receive a new message 2. Send a message so that the list scrolls to the end by itself | The list scrolls by itself; the keyboard and the field stay as they are because the user did not drag | P1 | All | Manual, Widget | Exception; related: IKB-0402 |
| IKB-1207 | Chat screen: tapping or dragging outside the message composer hides the keyboard | A chat screen, in the middle of typing a message | 1. Drag the message list 2. Tap the field again 3. Tap an empty area or a message | The keyboard hides, following the general rule; the text being typed is still there | P1 | Android, iOS | Manual, Widget | Near-exception; related: IKB-0203, IKB-0402 |
| IKB-1208 | Sending while the keyboard is hidden | A chat screen, the field has text, the keyboard is hidden | 1. Tap Send | The message is sent; the keyboard does not open by itself | P2 | Android, iOS | Manual, Widget | Near-exception; related: IKB-0802 |
| IKB-1209 | The keyboard stays open after sending a comment | The composer for comments and replies under a post, the field has focus | 1. Type, tap Send 2. Keep typing at once, without tapping the field again | The comment is sent; the keyboard stays open, the field is empty and still has focus, typing can continue at once | P1 | All | Manual, Widget | Exception; related: IKB-0909, IKB-1201 |

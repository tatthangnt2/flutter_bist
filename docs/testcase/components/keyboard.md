# Keyboard: on-screen keyboard while typing in a field

*English* · [Tiếng Việt](../../vi/testcase/components/keyboard.md)

Use when: a screen has a text field; a build affects a text field, dialog, bottom sheet, photo picker or camera; a build upgrades the framework, or there is a new iOS or Android version.

Platform: Android, iOS, Web on phones · Real device needed for: the cases marked "Real device" (app lifecycle, iOS native UI, stuck keyboard); an emulator / simulator cannot replace it

Corresponds to: the operating system's keyboard; Flutter controls it through `FocusNode`, `TextInputType`, `TextInputAction`; on web, the `inputmode`, `enterkeyhint` attributes. A project that uses this checklist also records `Class:` and `Code file:` of its shared text field.

This checklist has only the cases common to every screen with a text field. Each line links to the cluster that holds the case in the library; find the case row by its code, and do not copy the case text here.

## Design points to record before testing

Record the points below before testing; a case that says "as designed" is checked against them.

- Opening the screen: <one main task, the main field gets focus by itself (IKB-0102) | a form, no field gets focus by itself (IKB-0110)>
- Tapping or dragging outside the field: hides the keyboard by default; record the buttons and areas that are exceptions and must keep it open: <the chat Send button | formatting buttons | …>
- Return key: <new line | next field | Done | Search | Send>
- Keyboard type of each field: <text | number | email | phone number | …>
- How to close the keyboard on iOS in number fields and multi-line fields: <button above the keyboard | tap outside | drag>

## 1. Opening the keyboard, keyboard type

- [IKB-0101. The keyboard opens on the first tap on a field](../catalog/interaction/keyboard.md#01-opening-the-keyboard-keyboard-type): P0, run it for every field on the screen
- [IKB-0102. A field gets focus by itself when the screen opens](../catalog/interaction/keyboard.md#01-opening-the-keyboard-keyboard-type): screens with one main task; per "Opening the screen" above
- [IKB-0103. Numeric keyboard for a number field](../catalog/interaction/keyboard.md#01-opening-the-keyboard-keyboard-type): number, OTP and PIN fields
- [IKB-0104. The right keyboard type for email, URL and phone number](../catalog/interaction/keyboard.md#01-opening-the-keyboard-keyboard-type): per "Keyboard type of each field" above
- [IKB-0107. The Return key label matches the action](../catalog/interaction/keyboard.md#01-opening-the-keyboard-keyboard-type): per "Return key" above
- [IKB-0109. A read-only field does not open the keyboard](../catalog/interaction/keyboard.md#01-opening-the-keyboard-keyboard-type): screen with a read-only field
- [IKB-0110. A form screen does not open the keyboard by itself](../catalog/interaction/keyboard.md#01-opening-the-keyboard-keyboard-type): form screens; per "Opening the screen" above

## 2. Closing the keyboard

- [IKB-0201. Closing the keyboard with the Back button](../catalog/interaction/keyboard.md#02-closing-with-basic-actions): P0, Android
- [IKB-0202. Closing the keyboard with the Done key](../catalog/interaction/keyboard.md#02-closing-with-basic-actions)
- [IKB-0203. Tapping an empty area outside the field](../catalog/interaction/keyboard.md#02-closing-with-basic-actions): per "Tapping or dragging outside the field" above
- [IKB-0204. Pressing Back twice in a row](../catalog/interaction/keyboard.md#02-closing-with-basic-actions): Android
- [IKB-0205. Tapping a button or image outside the field](../catalog/interaction/keyboard.md#02-closing-with-basic-actions)
- [IKB-0206. There is at least one obvious way to close the keyboard](../catalog/interaction/keyboard.md#02-closing-with-basic-actions): iOS
- [IKB-0208. Closing the keyboard with the operating system's hide button](../catalog/interaction/keyboard.md#02-closing-with-basic-actions): P0
- [IKB-0807. Empty space left after the keyboard closes](../catalog/interaction/keyboard.md#08-abnormal-states): P0
- [IKB-0808. Tapping close repeatedly while the keyboard is opening / closing](../catalog/interaction/keyboard.md#08-abnormal-states)

General rule: an action outside the field hides the keyboard. The cases below check the exceptions and near-exceptions: [Actions outside the field](../catalog/interaction/keyboard.md#12-actions-outside-the-field-hide-or-keep-the-keyboard).

- [IKB-0909. Sending a message while typing](../catalog/interaction/keyboard.md#09-native-os-ui-and-other-situations): chat screen, the keyboard stays open
- [IKB-1201. Sending several messages in a row](../catalog/interaction/keyboard.md#12-actions-outside-the-field-hide-or-keep-the-keyboard): chat screen
- [IKB-1202. Sending with the Send key on the keyboard](../catalog/interaction/keyboard.md#12-actions-outside-the-field-hide-or-keep-the-keyboard): chat screen
- [IKB-1203. Sending on a slow network or when sending fails](../catalog/interaction/keyboard.md#12-actions-outside-the-field-hide-or-keep-the-keyboard): chat screen
- [IKB-1204. Every form of the Send button keeps the keyboard open](../catalog/interaction/keyboard.md#12-actions-outside-the-field-hide-or-keep-the-keyboard): chat screen with several types of conversation
- [IKB-1205. Buttons that serve the field being typed in keep the keyboard open](../catalog/interaction/keyboard.md#12-actions-outside-the-field-hide-or-keep-the-keyboard): field with buttons of its own
- [IKB-1206. A list that scrolls by itself does not hide the keyboard](../catalog/interaction/keyboard.md#12-actions-outside-the-field-hide-or-keep-the-keyboard): chat screen
- [IKB-1207. Chat screen: tapping or dragging outside the message composer hides the keyboard](../catalog/interaction/keyboard.md#12-actions-outside-the-field-hide-or-keep-the-keyboard): chat screen
- [IKB-1208. Sending while the keyboard is hidden](../catalog/interaction/keyboard.md#12-actions-outside-the-field-hide-or-keep-the-keyboard): chat screen
- [IKB-1209. The keyboard stays open after sending a comment](../catalog/interaction/keyboard.md#12-actions-outside-the-field-hide-or-keep-the-keyboard): composer for comments and replies

## 3. The field is not covered, scrolling while typing

- [IKB-0401. The field being typed in is not covered by the keyboard](../catalog/interaction/keyboard.md#04-scrolling-while-typing): P0, field in the lower half of the screen
- [IKB-0402. Dragging the list while typing](../catalog/interaction/keyboard.md#04-scrolling-while-typing): per "Tapping or dragging outside the field" above
- [IKB-0403. Scrolling to the last button while the keyboard is open](../catalog/interaction/keyboard.md#04-scrolling-while-typing)
- [IKB-0406. The keyboard height changes](../catalog/interaction/keyboard.md#04-scrolling-while-typing)
- [IKB-0407. Scrolling fast many times while typing](../catalog/interaction/keyboard.md#04-scrolling-while-typing)
- [IKB-0408. Scrolling a list with many text fields](../catalog/interaction/keyboard.md#04-scrolling-while-typing): screen with several fields
- [UER-0102. The error is not covered by the keyboard or a button](../catalog/ui/error_state.md#01-field-errors)
- [UFB-0102. The message is not covered by the keyboard or the bottom bar](../catalog/ui/feedback_message.md#01-position-display-time)

## 4. Moving between fields

- [IKB-0601. Moving to the next field with the Next key](../catalog/interaction/keyboard.md#06-several-fields-moving-between-fields): screen with several fields
- [IKB-0602. Pressing Done in the last field](../catalog/interaction/keyboard.md#06-several-fields-moving-between-fields): long form
- [IKB-0610. Short form: pressing Send in the last field submits it](../catalog/interaction/keyboard.md#06-several-fields-moving-between-fields): form with one or two fields
- [IKB-0603. Tapping from one field to another](../catalog/interaction/keyboard.md#06-several-fields-moving-between-fields): screen with several fields
- [IKB-0604. Switching between a text field and a number field](../catalog/interaction/keyboard.md#06-several-fields-moving-between-fields): screen with a text field and a number field
- [IKB-0605. A field is hidden / deleted while it has focus](../catalog/interaction/keyboard.md#06-several-fields-moving-between-fields): field that hides under some condition
- [IKB-0606. Deleting all the text while typing](../catalog/interaction/keyboard.md#06-several-fields-moving-between-fields)
- [IKB-0608. The app moves or clears focus by itself](../catalog/interaction/keyboard.md#06-several-fields-moving-between-fields)
- [IKB-0609. Tapping Send on a form while typing](../catalog/interaction/keyboard.md#06-several-fields-moving-between-fields)

## 5. Opening another screen or layer

- [IKB-0301. Opening a new screen while typing](../catalog/interaction/keyboard.md#03-navigation-while-typing): P0
- [IKB-0302. Going back to the previous screen while typing](../catalog/interaction/keyboard.md#03-navigation-while-typing): P0
- [IKB-0303. Opening a new screen, then going back](../catalog/interaction/keyboard.md#03-navigation-while-typing)
- [IKB-0305. Edge swipe to go back while typing](../catalog/interaction/keyboard.md#03-navigation-while-typing)
- [IKB-0307. Opening a deep link or notification while typing](../catalog/interaction/keyboard.md#03-navigation-while-typing)
- [IKB-0501. Opening a dialog without a text field while typing](../catalog/interaction/keyboard.md#05-dialog-bottom-sheet-menu)
- [IKB-0508. Opening a bottom sheet without a text field while typing](../catalog/interaction/keyboard.md#05-dialog-bottom-sheet-menu)
- [IKB-0505. Opening a menu while typing](../catalog/interaction/keyboard.md#05-dialog-bottom-sheet-menu)
- [IKB-0910. An error message / short message appears while typing](../catalog/interaction/keyboard.md#09-native-os-ui-and-other-situations)

## 6. App lifecycle

- [IKB-0701. Going to the background and coming back at once](../catalog/interaction/keyboard.md#07-app-lifecycle): P0
- [IKB-0702. Leaving the app in the background for a long time](../catalog/interaction/keyboard.md#07-app-lifecycle)
- [IKB-0703. Locking the device while typing](../catalog/interaction/keyboard.md#07-app-lifecycle)
- [IKB-0704. Switching apps quickly many times](../catalog/interaction/keyboard.md#07-app-lifecycle): iOS
- [IKB-0705. Rotating the screen while typing](../catalog/interaction/keyboard.md#07-app-lifecycle): app that allows screen rotation
- [IKB-0706. An incoming call while typing](../catalog/interaction/keyboard.md#07-app-lifecycle)
- [IKB-0911. Receiving a push notification while typing](../catalog/interaction/keyboard.md#09-native-os-ui-and-other-situations)

## 7. Leaving the screen or the app, then coming back

Start again from the beginning for each case: leave the screen, come back, continue, and see whether the keyboard is stuck.

- [IKB-1101. Opening another screen in the app, coming back, pressing Back](../catalog/interaction/keyboard.md#11-leaving-the-screen-or-the-app-then-coming-back-and-continuing)
- [IKB-1102. Opening another screen in the app, coming back, scrolling and tapping](../catalog/interaction/keyboard.md#11-leaving-the-screen-or-the-app-then-coming-back-and-continuing)
- [IKB-1103. Opening a system screen, coming back, pressing Back](../catalog/interaction/keyboard.md#11-leaving-the-screen-or-the-app-then-coming-back-and-continuing): P0
- [IKB-1104. Opening a system screen, coming back, scrolling and tapping](../catalog/interaction/keyboard.md#11-leaving-the-screen-or-the-app-then-coming-back-and-continuing): P0
- [IKB-1105. Opening another app, coming back, pressing Back](../catalog/interaction/keyboard.md#11-leaving-the-screen-or-the-app-then-coming-back-and-continuing)
- [IKB-1106. Opening another app, coming back, scrolling and tapping](../catalog/interaction/keyboard.md#11-leaving-the-screen-or-the-app-then-coming-back-and-continuing)
- [IKB-1107. Sending the app to the background, coming back, pressing Back](../catalog/interaction/keyboard.md#11-leaving-the-screen-or-the-app-then-coming-back-and-continuing): P0
- [IKB-1108. Sending the app to the background, coming back, scrolling and tapping](../catalog/interaction/keyboard.md#11-leaving-the-screen-or-the-app-then-coming-back-and-continuing): P0
- [IKB-1109. Coming back, then tapping the field again to keep typing](../catalog/interaction/keyboard.md#11-leaving-the-screen-or-the-app-then-coming-back-and-continuing)
- [IKB-1110. Coming back, then going on to another screen or tab](../catalog/interaction/keyboard.md#11-leaving-the-screen-or-the-app-then-coming-back-and-continuing)

## 8. Stuck or flickering keyboard

The mechanism, how to review the code and how to fix it: [Known issues: keyboard](../known-issues/keyboard.md).

- [IKB-0801. No keyboard when no field has focus](../catalog/interaction/keyboard.md#08-abnormal-states): P0, watch for it during the whole test session
- [IKB-0802. The keyboard does not open again by itself](../catalog/interaction/keyboard.md#08-abnormal-states): P0
- [IKB-0803. The keyboard does not flicker](../catalog/interaction/keyboard.md#08-abnormal-states)
- [IKB-0804. Safety net for an orphaned keyboard](../catalog/interaction/keyboard.md#08-abnormal-states): iOS
- [IKB-0805. Leaving a screen does not carry its keyboard to another screen](../catalog/interaction/keyboard.md#08-abnormal-states): P0
- [IKB-0806. The keyboard is closed but the field still has focus](../catalog/interaction/keyboard.md#08-abnormal-states): P0
- [IKB-0809. Opening and closing the keyboard 20 times](../catalog/interaction/keyboard.md#08-abnormal-states)

## 9. Input methods, other keyboards

- [IKB-1001. Typing Vietnamese with diacritics](../catalog/interaction/keyboard.md#10-input-methods-languages-physical-keyboard): P0
- [IKB-1002. Switching the input method in the middle of typing](../catalog/interaction/keyboard.md#10-input-methods-languages-physical-keyboard)
- [IKB-1003. Word suggestions, autocorrect](../catalog/interaction/keyboard.md#10-input-methods-languages-physical-keyboard)
- [CSY-0205. A third-party keyboard as the default](../catalog/compatibility/system_settings.md#02-other-system-settings)
- [IKB-1005. A physical keyboard does not open the on-screen keyboard](../catalog/interaction/keyboard.md#10-input-methods-languages-physical-keyboard): tablet
- [IKB-1006. Floating or split keyboard on iPad](../catalog/interaction/keyboard.md#10-input-methods-languages-physical-keyboard): iPad
- [IKB-0913. Selecting text and using the Copy / Paste menu while typing](../catalog/interaction/keyboard.md#09-native-os-ui-and-other-situations)

## 10. Web on phones

- [IKB-1007. Keyboard on the mobile web](../catalog/interaction/keyboard.md#10-input-methods-languages-physical-keyboard)
- [CBR-0303. Tapping a text field does not zoom the page](../catalog/compatibility/browser.md#03-embedded-browsers-web-on-phones)

## Cases of its own

None yet. Every case needed is already in the library; add a missing case to its subgroup file in `catalog/` first (with a new code), then link to it above.

## Not applicable

- Text typed into the field, limits, error messages (IIP, DVL, DBV): belongs to [Input](input.md).
- Web on desktop: there is no on-screen keyboard; run the group "Screen reader, physical keyboard" of [Input](input.md).
- Function (F), Data (D), Performance (P), Security (S): no cases of their own for the keyboard; typing lag (PRS-0102) is in [Input](input.md).
- Compatibility (C): besides CSY-0205 and CBR-0303, re-run as listed under "Re-run on the device matrix" in the Compatibility files, especially COV-0204 (iOS 26 or later).

## Notes for variants

Cases that apply to one variant only. There are no variant files yet; a variant file inherits this checklist, then adds or removes cases.

- Number, OTP or PIN field on iOS: IKB-0207 is required (P1), per "How to close the keyboard on iOS" above.
- Multi-line field, compose screen: add IKB-0404, IKB-0405, IKB-0306, IKB-0108.
- Date field: add IKB-0105.
- Password field: add IKB-0106.
- Field with a clear button: add IKB-0607.
- Field in a dialog or bottom sheet: add IKB-0503, IKB-0504, IKB-0506, IKB-0509, IKB-0502, IKB-0507.
- Screen with tabs: add IKB-0304.
- Screen with a collapsing header: add IKB-0409.
- Screen that opens the photo picker, camera, file picker, share sheet or Settings while typing: add IKB-0901, IKB-0902, IKB-0903, IKB-0904, IKB-0905, IKB-0906, IKB-0907, IKB-0908.
- Chat screen: IKB-0909, IKB-1201–IKB-1204, IKB-1206–IKB-1208 are required; add IKB-0405.
- Screen with a multi-select mode: add IKB-0912.
- Japanese, Chinese or Korean keyboard: add IKB-1004; on web where Enter sends, add IKB-1008.

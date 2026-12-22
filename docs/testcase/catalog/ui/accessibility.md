# Accessibility

*English* · [Tiếng Việt](../../../vi/testcase/catalog/ui/accessibility.md)

Aspect: UI (U) · Code: UAC · Related: IFC (focus), UST (states), UCO (color), USZ (touch targets), CSY (system settings), UAN (motion)
Checks that people who are blind, have low vision or have difficulty operating a device can use the app: screen reader, large font sizes, contrast, not relying on color alone, touch targets, keyboard control, reduced motion.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool (e.g. Accessibility Scanner, Accessibility Inspector, Lighthouse), Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Screen reader: name, role, state |
| 02 | Screen reader: order, messages, actions |
| 03 | Font size, zoom, content reflow |
| 04 | Color, contrast |
| 05 | Touch targets, gestures, keyboard |
| 06 | Motion, timing |

## 01. Screen reader: name, role, state

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UAC-0101 | Every tappable element has a name the screen reader can read | VoiceOver / TalkBack / a web screen reader is on | 1. Go through the whole screen | Hearing the name is enough to know what the button, link or text field does; if a button shows "Save", the screen reader also says "Save" | P1 | All | Real device | WCAG 4.1.2, 2.5.3 |
| UAC-0102 | The screen reader reads the correct role | VoiceOver / TalkBack / a web screen reader is on | 1. Go through buttons, links, switches, text fields and headings | It also reads the role (button, switch, heading…) | P2 | All | Real device | WCAG 4.1.2 |
| UAC-0103 | The screen reader reads the state | VoiceOver / TalkBack is on, components that have states (switch, checkbox, disabled button) | 1. Go through switches, checkboxes, tabs, selected items and disabled elements | It reads the current state (on, selected, disabled), and the new state after a change | P1 | All | Real device | Related: UST-0204 |
| UAC-0104 | Text fields have a label, and errors are read out | VoiceOver / TalkBack is on, a form with text fields | 1. Go to a text field 2. Cause an error | The label of the field is read (not only the hint); the error is read when it appears | P1 | All | Real device | |

## 02. Screen reader: order, messages, actions

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UAC-0201 | The reading order makes sense | The screen reader is on | 1. Swipe forward through the elements one by one, from the start to the end of the screen | The order follows the visible layout; it does not jump around and does not skip anything | P1 | All | Real device | WCAG 1.3.2, 2.4.3 |
| UAC-0202 | The screen reader does not read covered / hidden elements | A screen with a button that opens a dialog and with a hidden element | 1. Open the dialog and go through all the elements 2. Close the dialog and go through the whole screen | While the dialog is open only its content is read, not the screen behind it; the hidden element is not read | P1 | All | Real device | Related: IFC-0301 |
| UAC-0203 | Status messages are read out | An action that shows a message (saved, error, loading) | 1. Trigger it | The message is heard as soon as it appears; the user stays exactly where they were working | P2 | All | Real device | WCAG 4.1.3; related: UFB, ULD-0104 |
| UAC-0204 | Every function can be activated with the screen reader | The screen reader is on | 1. Do the main flow with double tap / custom actions | The whole main flow can be done, including swipe, long-press and drag actions (through alternative actions) | P1 | All | Real device | Related: ILP-0402 |
| UAC-0205 | The screen title is read when the screen opens | The screen reader is on | 1. Open a new screen | The screen title is read / focus is at the top of the screen | P2 | All | Real device | |

## 03. Font size, zoom, content reflow

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UAC-0301 | Largest system font size | The system font size is set to the largest (including the accessibility sizes on iOS) | 1. Go through the main screens | The text gets larger; nothing is cut off, nothing overlaps, no button is missing; the screen scrolls to the end | P1 | Android, iOS | Manual | WCAG 1.4.4; related: CSY, ISC-0703 |
| UAC-0302 | Zooming in to 200% on the web | The browser is zoomed to 200% | 1. Go through the main screens | All the text can be read and every button can be clicked, as at 100% | P1 | Web | Manual | WCAG 1.4.4 |
| UAC-0303 | No horizontal scrolling at a width of 320 px | Web, a window 320 px wide (or zoomed to 400%) | 1. Go through the screens | The content reflows into one column, with no need to scroll horizontally (except for tables and maps) | P2 | Web | Manual | WCAG 1.4.10 |
| UAC-0304 | Wider line and letter spacing does not break the layout | Line spacing / letter spacing is increased (tool, settings) | 1. Look at the screens | No text is lost, nothing overlaps | P3 | Web | Tool | WCAG 1.4.12 |
| UAC-0305 | System screen zoom | Screen zoom is on (Zoom, Magnification) | 1. Use the main flow | The app can still be used; important content is not placed only at the edges | P3 | Android, iOS | Manual | |

## 04. Color, contrast

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UAC-0401 | Text has enough contrast | A screen with text on a colored background / an image | 1. Measure the contrast | Normal text ≥ 4.5:1, large text ≥ 3:1, in both light and dark mode | P1 | All | Tool | WCAG 1.4.3; related: UCO |
| UAC-0402 | Contrast of non-text components | Field borders, icons, switches | 1. Measure the contrast | ≥ 3:1 | P2 | All | Tool | WCAG 1.4.11 |
| UAC-0403 | Information is not shown by color alone | Errors, states, charts | 1. View them in grayscale (color off) | In grayscale it is still clear which items have an error and which are done, thanks to text, icons or shapes | P1 | All | Manual | WCAG 1.4.1 |
| UAC-0404 | System color inversion and color filters | Color inversion / a color blindness filter is on | 1. Look at the screens | The screens can still be read; images and videos are not wrongly inverted (as is standard on the operating system) | P3 | Android, iOS | Manual | Related: CSY |

## 05. Touch targets, gestures, keyboard

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UAC-0501 | Touch targets are large enough | A screen with tappable elements | 1. Check it with a scanning tool | No tappable element is smaller than the minimum size | P1 | All | Tool | WCAG 2.5.8; related: ITA-0201 |
| UAC-0502 | Complex gestures have an alternative | Swipe, pinch, drag and long-press actions | 1. Look for a way to do them with a single tap | There is an alternative button / action | P2 | All | Manual | WCAG 2.5.1, 2.5.7 |
| UAC-0503 | The app can be used with the keyboard alone | Web / physical keyboard | 1. Do the main flow with the keyboard only | The whole flow can be done; focus is visible (details in IFC-0205) | P1 | Web | Manual | WCAG 2.1.1 |
| UAC-0504 | Operating the app with Switch Control / by voice | Switch Control / Voice Control / Voice Access is on | 1. Do one main action | Elements can be selected, and their names can be spoken as commands | P3 | Android, iOS | Real device | |
| UAC-0505 | The user does not have to shake or tilt the device | A feature that uses device motion | 1. Look for another way | There is another way to do it; the response to motion can be turned off | P3 | Android, iOS | Manual | WCAG 2.5.4 |

## 06. Motion, timing

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UAC-0601 | Reduced motion is respected | The system's reduced motion setting is on | 1. Go to another screen, open a dialog, watch the animations | Large animations are off / replaced with a fade | P2 | All | Manual | WCAG 2.3.3; related: UAN |
| UAC-0602 | No dangerous flashing | A screen with a flashing effect | 1. Watch it | It does not flash more than 3 times per second | P1 | All | Manual | WCAG 2.3.1 |
| UAC-0603 | Messages that hide by themselves stay long enough to be read | A snackbar / toast with an action button | 1. Turn on the screen reader 2. Trigger the message | There is enough time to read it and tap the button; or there is a way to open it again | P2 | All | Real device | WCAG 2.2.1; related: UFB |
| UAC-0604 | Content that plays by itself can be stopped | A carousel, a video that plays by itself | 1. Look for a way to stop it | There is a stop / pause button | P2 | All | Manual | WCAG 2.2.2 |

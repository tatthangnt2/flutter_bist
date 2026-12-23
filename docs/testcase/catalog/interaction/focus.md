# Focus

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/focus.md)

Aspect: Interaction (I) · Code: IFC · Related: IKB (keyboard), IHW (physical keyboard), UAC (accessibility), UDG (dialogs)
Checks which element receives input: getting focus, the focus indicator, focus order, keeping and returning focus when a layer opens / closes, no focus trap.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Getting focus, focus indicator |
| 02 | Focus order |
| 03 | Opening and closing layers (dialog, sheet, menu) |
| 04 | The focused element changes (hidden, deleted, disabled) |
| 05 | Losing focus, clearing focus |

## 01. Getting focus, focus indicator

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IFC-0101 | Tapping a field focuses it | A screen with a text field | 1. Tap the field | The field shows a focus indicator (border, blinking cursor); only one field has focus | P0 | All | Manual, Widget | |
| IFC-0102 | Focus is visible when using the keyboard | Web / a device with a physical keyboard | 1. Press Tab through the elements | The focused element has a clear indicator (border, background) with enough contrast | P1 | Web, Android, iOS | Manual | WCAG 2.4.7; related: UAC |
| IFC-0103 | The focused element is not covered | An element near the bottom bar, a pinned header or the keyboard | 1. Move focus to that element | The screen scrolls by itself until the focused element can be seen; the bottom bar, pinned header and keyboard do not cover it completely | P1 | All | Manual | WCAG 2.4.11 |
| IFC-0104 | Focus is set when the screen opens | A screen with one main task (search, writing a message) | 1. Open the screen | The main field has focus as soon as the screen opens | P2 | All | Manual, Widget | Related: IKB-0102 |
| IFC-0105 | The screen reader reads the focused element | VoiceOver / TalkBack is on | 1. Move the screen reader focus through the elements | It reads the correct name, role and state of the focused element | P1 | All | Real device | Related: UAC |

## 02. Focus order

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IFC-0201 | The Tab / Next order makes sense | A form with several fields | 1. From the first field, keep pressing Tab (physical keyboard) or Next (on-screen keyboard) | Focus follows the reading order (top to bottom, left to right) and does not jump around | P1 | All | Manual | WCAG 2.4.3; related: IKB-0601 |
| IFC-0202 | Shift+Tab goes backward | Web / physical keyboard | 1. Press Shift+Tab | Focus goes back in the correct order | P2 | Web | Manual | |
| IFC-0203 | Focus is never trapped | Web / physical keyboard | 1. Press Tab through the whole screen, including embedded components (map, video, editor) | Focus can leave every component and never gets stuck in one place | P1 | Web | Manual | WCAG 2.1.2 |
| IFC-0204 | Hidden and disabled elements are skipped | There are hidden / disabled elements between the fields | 1. Press Tab / Next through that area | Focus does not stop on a hidden or disabled element | P2 | All | Manual | |
| IFC-0205 | Every clickable element can be reached with the keyboard | Web / physical keyboard | 1. Press Tab through the whole screen | Every button, link and text field gets focus and can be activated with Enter / Space | P1 | Web | Manual | WCAG 2.1.1; related: IHW |

## 03. Opening and closing layers

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IFC-0301 | Opening a dialog moves focus into it | A screen with a button that opens a dialog | 1. Open the dialog with the keyboard / a screen reader | Focus is inside the dialog; Tab does not reach the elements behind it | P1 | All | Manual | Related: UDG |
| IFC-0302 | Closing a dialog returns focus to where it was | The dialog was opened from a button | 1. Close the dialog | Focus returns to the button that opened the dialog (or to a sensible element) | P2 | All | Manual | |
| IFC-0303 | Esc closes a dialog or menu | Web / physical keyboard, a dialog or menu is open | 1. Press Esc | The top layer closes, as designed | P2 | Web | Manual | Related: IHW |
| IFC-0304 | Closing a sheet that has a focused field | A bottom sheet with a focused field | 1. Close the sheet | The field loses focus; the keyboard is gone; no field on the screen below gets focus unexpectedly | P1 | All | Manual, Widget | Related: IKB-0504 |
| IFC-0305 | Going back to a screen does not focus a field unexpectedly | You left a screen where a field had focus | 1. Go back to that screen | As designed; the keyboard does not open unexpectedly | P1 | All | Manual | Related: IKB-0303 |

## 04. The focused element changes

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IFC-0401 | The focused element is hidden | The focused element is one that hides under some condition | 1. Make that condition true so the element hides | Focus moves to a sensible element; no orphaned keyboard is left | P1 | All | Manual, Widget | Related: IKB-0605 |
| IFC-0402 | The focused item is deleted from the list | A list of 3 or more items; one item has focus | 1. Delete an item in the middle while it has focus 2. Delete the last item while it has focus | Focus moves to the next item; if it was the last one, to the previous item | P2 | All | Manual | |
| IFC-0403 | The focused element is disabled | A field / button has focus | 1. Make true the condition that disables it (e.g. while sending) | It can no longer be typed in / tapped; focus is in a sensible place | P2 | All | Manual | |
| IFC-0404 | Data reloads while a field has focus | A field in a list / form has focus | 1. Let the data refresh (pull to refresh, sync) | The field keeps focus; the typed text and the cursor position are unchanged | P1 | All | Manual | Related: DST |

## 05. Losing focus, clearing focus

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IFC-0501 | Data is checked when leaving the field (if designed) | A field that is checked when it loses focus | 1. Type a wrong value 2. Move to another field | The error appears when leaving the field, not from the first character | P2 | All | Manual, Widget | Related: DVL |
| IFC-0502 | Tapping outside clears focus | A field has focus | 1. Tap an empty area | The field loses focus and the keyboard hides, except for the exceptions in cluster 12 of IKB | P2 | All | Manual | Related: IKB-0203 |
| IFC-0503 | Going to the background and coming back while typing | A field has focus and some text has been typed | 1. Send the app to the background 2. Come back | The keyboard is never open with no field focused; the typed text is still there | P1 | Android, iOS | Real device | Related: IKB-0701, RLC |
| IFC-0504 | Web: the window loses focus and gets it back | Web, a field has focus | 1. Switch to another tab / window 2. Come back | The field still has focus, with the cursor in the same place | P3 | Web | Manual | |

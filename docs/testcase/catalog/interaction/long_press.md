# Long press

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/long_press.md)

Aspect: Interaction (I) · Code: ILP · Related: ITA (tap), IDR (drag), ICP (selecting text), UMN (menus), UAC (accessibility)
Checks the long press: opening a context menu, selection mode, a preview; the time threshold; long-pressing and then dragging; having an alternative.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Triggering a long press |
| 02 | Time threshold, releasing |
| 03 | Long-pressing, then dragging |
| 04 | Alternatives, web |

## 01. Triggering a long press

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ILP-0101 | A long press opens the context menu | An element with a long-press action | 1. Long-press for about 0.5 seconds | The menu / action appears as designed; the menu is in the right place and does not overflow the screen | P1 | All | Manual, Widget | Related: UMN |
| ILP-0102 | There is feedback once the press is long enough | An element with a long-press action | 1. Long-press | There is a light vibration / an effect (the element grows, the background blurs) at the moment it triggers, as designed | P2 | Android, iOS | Real device | |
| ILP-0103 | A long press starts multi-select mode | A list that supports multi-select | 1. Long-press an item 2. Tap other items | Selection mode starts; the first item is selected; tapping other items selects / deselects them; there is a way to leave selection mode | P2 | All | Manual | |
| ILP-0104 | Long-pressing text | Text content that can be selected | 1. Long-press a word | The word is selected and the operating system's copy / paste menu appears | P2 | All | Manual | Related: ICP |
| ILP-0105 | Long-pressing an image or link | An image / link in the content | 1. Long-press | As designed: a menu to save the image, copy the link or show a preview; the link does not open right away | P3 | All | Manual | |
| ILP-0106 | An element with no long-press action | An element with only a tap action | 1. Long-press | No strange action runs; releasing may count as a tap (as is standard on the operating system) | P3 | All | Manual | |

## 02. Time threshold, releasing

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ILP-0201 | Releasing before the threshold is a normal tap | An element with both a tap and a long-press action | 1. Press, then release quickly | The tap action runs; the long-press menu does not open | P1 | All | Manual | Related: ITA-0101 |
| ILP-0202 | Releasing after the menu appears | A long press was made and the menu is already showing | 1. Release | The menu stays open; the tap action does not also run | P1 | All | Manual | |
| ILP-0203 | Long-pressing while scrolling | A list that scrolls, whose items have a long-press action | 1. Drag to scroll 2. Stop on an item without lifting the finger and hold for more than 1 second | The long-press action does not run, because the finger is still scrolling | P3 | All | Manual | Related: ISC |
| ILP-0204 | Holding for a long time does not repeat the action | An element with a long-press action | 1. Hold for a very long time (5 seconds) | The action runs only once, except for buttons designed to repeat (increase / decrease a number) | P2 | All | Manual | |
| ILP-0205 | Buttons that repeat while held (increase, decrease) | A + / − button that repeats while held | 1. Hold the button | The value keeps changing and may speed up; it stops exactly on release and does not go past the limit | P3 | All | Manual | Related: DBV |

## 03. Long-pressing, then dragging

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ILP-0301 | Long-pressing, then dragging to reorder | A list that is reordered by dragging | 1. Long-press an item 2. Drag it to a new position 3. Release | The item moves to the correct place (details in IDR) | P2 | All | Manual | Related: IDR |
| ILP-0302 | Long-pressing, then dragging to choose in the menu | A context menu opened with a long press | 1. Long-press 2. Without releasing, drag to a menu item 3. Release | The menu item under the finger on release runs (as is standard on iOS / as designed) | P3 | iOS | Manual | |
| ILP-0303 | Long-pressing, then dragging outside cancels the action | A button that must be held to do something (e.g. hold to record audio) | 1. Long-press 2. Drag to the cancel area / outside 3. Release | It cancels as designed; the action is not carried out | P1 | All | Manual | |
| ILP-0304 | Hold to record, release to send | A button that is held to record audio / video | 1. Press and hold 2. Release 3. Press and hold again, swipe to the lock icon, then release (if the design has a lock) | It starts when held and ends / sends when released; after swiping to the lock it continues when released and is not sent by itself | P1 | All | Manual | |

## 04. Alternatives, web

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ILP-0401 | There is an alternative to the long press | An action that is opened with a long press | 1. Look for another button (⋯, a button for selecting) for the same action | There is a way to do it with a single tap | P2 | All | Manual | WCAG 2.5.1 |
| ILP-0402 | The screen reader can open the long-press action | VoiceOver / TalkBack is on | 1. Open the element's list of actions | The long-press action is in the screen reader's list of actions | P2 | Android, iOS | Real device | Related: UAC |
| ILP-0403 | Web: right-click replaces the long press | Web, computer; an element that has a long-press menu in the app | 1. Right-click the element | The app's menu appears; the browser's menu does not | P2 | Web | Manual | Related: IPT |
| ILP-0404 | Web on a phone: a long press does not open the browser menu unexpectedly | Web on a phone, an element with a long-press action | 1. Long-press | The app's action runs; the browser's copy / save menu does not get in the way (as designed) | P3 | Web | Manual | |
| ILP-0405 | Web: right-click where the app has no menu | Web, computer; a place where the app has no menu (a paragraph, an empty area) | 1. Right-click there | The browser's menu appears | P2 | Web | Manual | Related: ILP-0403 |

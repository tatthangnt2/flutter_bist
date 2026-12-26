# Navigation

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/navigation.md)

Aspect: Interaction (I) · Code: INV · Related: IHW (hardware Back button), ISG (system gestures), IRP (opening a screen repeatedly), FPU (opening from a notification), RRS (state restoration), SAZ (permissions)
Checks moving between screens: Back, switching tabs, opening / closing screens, deep links, shared links, navigation on the web (URL, the back / forward buttons of the browser).

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Back |
| 02 | Switching tabs |
| 03 | Opening and closing screens |
| 04 | Deep links, notifications, shared links |
| 05 | Navigation on the web |
| 06 | Back, leaving a screen with unfinished work |

## 01. Back

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| INV-0101 | The back button on the screen goes to the previous screen | A child screen is open | 1. Tap the back button on the screen | The app goes back to the correct previous screen, in the correct state | P0 | All | Manual, BIST | |
| INV-0102 | System Back goes to the previous screen | A child screen is open | 1. Use the Android Back button / gesture 2. Swipe from the left edge on iOS | The app goes back to the correct previous screen, in the correct state; it does not exit before the root screen is reached | P0 | Android, iOS | Manual | Android Core app quality; related: ISG |
| INV-0103 | Back on the root screen | The app's main screen is open | 1. Press Back (Android) | The app exits / the device's home screen opens / the app asks before exiting, as designed; it does not go back to the sign-in screen | P1 | Android | Manual | |
| INV-0104 | Back closes the top layer first | A dialog / sheet / menu / keyboard is open | 1. Press Back | Only the top layer closes (details in UDG-0203, IKB-0201) | P1 | Android, Web | Manual | |
| INV-0105 | Back with unsaved changes | An edit is in progress | 1. Press Back | The app asks whether to discard / save a draft / keep editing, as designed | P1 | All | Manual | Related: IKB-0306 |
| INV-0106 | Back after signing out / completing a flow | You have just signed out / just placed an order | 1. Press Back | The app does not return to a screen that needs sign-in / a screen that was already submitted | P1 | All | Manual | Related: SSS |
| INV-0107 | The back button works on every screen | The screens that have a back button | 1. Open each screen and tap the back button | On every screen the back button is visible, not covered, and goes to the previous screen | P1 | All | Manual | |
| INV-0108 | Predictive back previews the correct screen | Android 14+, predictive back is on | 1. Swipe back slowly, without releasing | The preview shows the correct screen that Back will go to; the gesture can be canceled | P3 | Android 14+ | Real device | |

## 02. Switching tabs

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| INV-0201 | Each tab opens the correct screen | A tab bar at the bottom / top | 1. Tap each tab | The correct screen opens and the correct tab is highlighted | P0 | All | Manual, BIST | |
| INV-0202 | Each tab keeps its own state | You are several screens deep in tab A | 1. Go to tab B 2. Go back to tab A | Tab A shows the same screen at the same position as before (as designed) | P2 | All | Manual | Related: ISC-0402 |
| INV-0203 | Tapping the selected tab again | A child screen is open / the content is scrolled in the tab | 1. Tap that tab again | The tab goes to its root screen / scrolls to the top, as designed | P3 | All | Manual | Related: ISC-0403 |
| INV-0204 | Back after switching tabs | You have switched from tab A to tab B | 1. Press Back (Android) 2. Press Back again | The app goes back to tab A (the first tab); only pressing Back once more exits the app | P2 | Android | Manual | |

## 03. Opening and closing screens

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| INV-0301 | Opening a screen from every entry point | A screen with several entry points (menu, button, list) | 1. Open it from each entry point | The correct screen opens with the correct data; Back returns to the exact place it was opened from | P1 | All | Manual | Related: FIN |
| INV-0303 | Closing the screen after saving | An edit screen | 1. Save | The app goes back to the previous screen, and the data on that screen is updated | P1 | All | Manual | Related: FUP |
| INV-0304 | A deep stack of screens | Many screens opened one after another (profile → post → profile → …) | 1. Go 10 screens deep 2. Press Back until the first screen | Back follows the correct order, with no errors, without getting slower | P2 | All | Manual | Related: PME |
| INV-0305 | Opening a screen without permission | A screen that needs a permission the user does not have | 1. Open it | Access is blocked / the user is asked to sign in, as designed | P1 | All | Manual | Related: SAZ |

## 04. Deep links, notifications, shared links

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| INV-0401 | Deep link when the app is closed | The app has been force-quit | 1. Open the link | The app opens directly on the correct screen; Back goes to the app's main screen and does not leave the app | P1 | All | Real device | Related: RIN |
| INV-0402 | Deep link when the app is in the background | The app is in the background | 1. Open the link | The correct screen opens | P1 | All | Real device | |
| INV-0403 | Deep link when not signed in | Not signed in | 1. Open a link to a screen that needs sign-in | After signing in, the app goes to the correct screen for the link | P2 | All | Manual | |
| INV-0404 | Link to content that was deleted or that the user has no permission to see | A link to a record that was deleted / that the user has no permission for | 1. Open the link | A clear message, no blank screen | P2 | All | Manual | Related: FDT |
| INV-0405 | Link when the app is not installed | The app is not installed on the device | 1. Open the link | The web page / the store opens, as designed | P3 | Android, iOS | Real device | Related: FSH |

## 05. Navigation on the web

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| INV-0501 | The URL matches the screen | Web | 1. Go through the screens 2. Copy the URL and open it in a new tab | The URL changes with the screen; opening that URL in a new tab leads to the correct screen | P1 | Web | Manual | |
| INV-0502 | The back / forward buttons of the browser | Web, after visiting a few screens | 1. Click back 2. Click forward | They move in the correct order, like the app's Back | P1 | Web | Manual | |
| INV-0503 | Reloading the page keeps the screen | Web, a child screen is open | 1. Reload the page | The app stays on the correct screen (according to the URL) and does not go to the main screen | P2 | Web | Manual | Related: RRS |
| INV-0504 | Opening a link in a new tab | Web | 1. Middle-click / Ctrl+click a link | A new tab opens on the correct screen (as designed) | P3 | Web | Manual | Related: IPT |

## 06. Back, leaving a screen with unfinished work

**General rule:** Back goes to the previous screen at once, without asking.

**Exception:** with unsaved changes, the app asks (INV-0105); when a layer is open, several items are being selected, a search is open in the screen, or a multi-step flow is at a middle step, Back first goes back one level inside the screen.

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| INV-0601 | Back while selecting several items | A list in multi-select mode | 1. Press Back | Selection mode ends and the same screen stays open; only pressing Back once more goes to the previous screen | P1 | All | Manual, Widget | Exception; related: ILP-0103 |
| INV-0602 | Back while searching inside a screen | The search field is open inside the list screen and has a search term | 1. Press Back (the keyboard is already hidden) | The search closes, the full list is shown again, and the same screen stays open | P2 | All | Manual | Exception; related: FSE-0303 |
| INV-0603 | Back in the middle of a multi-step flow | You are at step 3, with steps 1, 2, 3 filled in | 1. Press Back 2. Go forward again | Back goes one step back and does not exit the whole flow; the data entered in the steps is still there | P1 | All | Manual | Exception; related: FCA-0101 |
| INV-0604 | Back while viewing a web page in the app | A web page screen in the app, after visiting a few pages | 1. Press the system Back | Back goes through the web pages first and closes the screen only when there are no more pages; the ✕ button closes the screen at once | P2 | Android, iOS | Manual | Exception; related: INU-0402 |
| INV-0605 | Every way of leaving the screen asks when there are unsaved changes | An edit is in progress | 1. Leave in turn with the back button, system Back, an edge swipe, switching tabs, tapping a notification, closing the browser tab | Every way asks before discarding, or a draft with all the data is there when the screen is reopened; no way loses data | P1 | All | Manual | Every variant; related: INV-0105, RRS-0302 |
| INV-0606 | Back does not ask when nothing is left unsaved | An edit screen | 1. Edit, then restore the exact old value, press Back 2. Edit, save, press Back | Both times the app goes back to the previous screen at once, without asking | P2 | All | Manual, Widget | Near-exception; related: FCR-0302 |
| INV-0607 | Choosing Save when leaving the screen, but saving fails | An edit is in progress, and the device is offline or the server has an error | 1. Press Back 2. Choose Save | The screen stays open, an error is shown, the data is still there; the screen does not close as if the data had been saved | P1 | All | Manual | Repeat, slow, error; related: DST-0104 |

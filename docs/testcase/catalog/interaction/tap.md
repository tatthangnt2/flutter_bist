# Tap

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/tap.md)

Aspect: Interaction (I) · Code: ITA · Related: IDB (double tap), IRP (rapid actions), UST (states), UAC (accessibility), USZ (size)
Checks a single tap on a tappable element: correct activation, feedback, touch target, canceling a tap, which layer receives the tap.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Activation and feedback |
| 02 | Touch target |
| 03 | Canceling a tap |
| 04 | Overlapping layers, tapping the correct element |
| 05 | Tapping when the element is not ready |
| 06 | Tapping an empty area, the backdrop |

## 01. Activation and feedback

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ITA-0101 | A single tap triggers the correct action | A tappable element in its normal state | 1. Tap once | The correct action runs once, as designed | P0 | All | Manual, Widget, BIST | |
| ITA-0102 | Pressing gives visual feedback | A tappable element | 1. Press the element and keep the finger on it for a moment 2. Release | While pressed, it shows an effect (ripple, background change, dimming) as designed; on release it goes back to normal | P2 | All | Manual | Material States; related: UST |
| ITA-0103 | The response to a tap is fast | A tappable element | 1. Tap 2. Watch how long it takes until there is a response | There is a response (visual or the action itself) within about 100 ms; a long task shows a processing indicator | P1 | All | Manual | Related: PRS, ULD |
| ITA-0104 | Vibration feedback on tap (if the design has it) | An element with vibration feedback | 1. Tap | The device vibrates lightly as designed; with vibration turned off in the system settings, it does not vibrate | P3 | Android, iOS | Real device | |
| ITA-0105 | Clicking with a mouse / trackpad pointer | Web, computer, iPad with a mouse | 1. Click the element | The action is the same as for a tap; the pointer changes to a hand while it is over the element | P2 | Web, iOS | Manual | Related: IPT |

## 02. Touch target

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ITA-0201 | The touch target is large enough | A tappable element that looks small (an icon) | 1. Measure / estimate the touch target 2. Tap at the edge of that area | The touch target is at least 44 × 44 pt (iOS), 48 × 48 dp (Android), 24 × 24 px (web); a tap at its edge still works | P1 | All | Manual, Widget | WCAG 2.5.8; HIG; Material; related: USZ |
| ITA-0202 | A tap on one of two elements that are close together does not hit the other | Two buttons placed close together | 1. Tap the center of each button several times | The button that is tapped is always the one that is activated | P1 | All | Manual | |
| ITA-0203 | Tapping close to the edge of the screen | An element close to the edge of the screen / near a system bar | 1. Tap the element | The element receives the tap; no system gesture is triggered | P2 | Android, iOS | Real device | Related: ISG |
| ITA-0204 | The whole visible area of an element can be tapped | A tappable card or list row | 1. Tap several points on the card (text, image, empty space inside the card) | As designed: the whole card can be tapped, with no dead spots | P2 | All | Manual | |

## 03. Canceling a tap

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ITA-0301 | Dragging off the element before lifting the finger does not activate it | A tappable element | 1. Put a finger on the element 2. Drag off the element 3. Lift the finger | The action does not run; the press feedback goes away | P1 | All | Manual | WCAG 2.5.2 |
| ITA-0302 | The action runs when the finger is lifted, not when it touches down | A tappable element | 1. Touch down and hold | The action does not run until the finger is lifted (except for elements designed to run on touch down) | P2 | All | Manual | WCAG 2.5.2 |
| ITA-0303 | Touching an element and then scrolling does not activate it | An element inside a scrolling list | 1. Put a finger on the element 2. Drag to scroll | The list scrolls; the element is not activated | P1 | All | Manual | Related: ISC |

## 04. Overlapping layers, tapping the correct element

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ITA-0401 | Only the button receives the tap when it is on a layer with gestures | A button placed on an area with gestures (video, map, zoomable image) | 1. Tap the button | Only the button's action runs; the layer below does not receive the tap (no seeking, no zooming) | P1 | All | Manual | |
| ITA-0402 | A covered element does not receive taps | An element covered by another layer (dialog, overlay, message) | 1. Tap where the covered element is | The covered element is not activated | P1 | All | Manual | |
| ITA-0403 | A child element inside a tappable element | A tappable card with child buttons (Like, ⋯) | 1. Tap a child button 2. Tap the rest of the card | Tapping the child button runs only that button's action; tapping the card runs the card's action | P1 | All | Manual | |
| ITA-0404 | Tapping two buttons at the same time with two fingers | Two buttons are visible at the same time | 1. Tap both buttons at the same time with two fingers | Only one action runs; there is no error and two screens do not open | P3 | Android, iOS | Real device | Related: IRP |

## 05. Tapping when the element is not ready

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ITA-0501 | Tapping a disabled element | An element in the disabled state | 1. Tap | No action and no press feedback; there may be a hint that says why it is disabled (as designed) | P1 | All | Manual, Widget | Related: UST |
| ITA-0502 | Tapping while loading | The screen / button is loading | 1. Tap the button during loading | A tap during loading does not run the action again; once loading is finished, the button can be used again | P1 | All | Manual | Related: ULD, IRP |
| ITA-0503 | Tapping a list during momentum scrolling | The list is still moving after a swipe | 1. Tap an item while the list is still moving | The list stops; the item does not open (as is standard on the operating system) | P2 | Android, iOS | Manual | |
| ITA-0504 | Tapping an element while its entrance animation is running | The screen has just opened and the element is sliding / fading in | 1. Tap the element as soon as you see it | The action runs correctly, or the element does not accept taps until the animation is finished; the tap does not hit another element by mistake | P3 | All | Manual | Related: UAN |

## 06. Tapping an empty area, the backdrop

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ITA-0601 | Tapping an empty area does nothing unexpected | A screen with empty space | 1. Tap the empty space | No action runs unexpectedly (except hiding the keyboard or closing a menu, as designed) | P2 | All | Manual | Related: IKB-0203 |
| ITA-0602 | Tapping the backdrop behind a dialog or bottom sheet | A dialog / sheet is open | 1. Tap the dark area behind it | The top layer closes and the screen below does not receive that tap; the cases where it does not close are in cluster UDG-07 | P1 | All | Manual | Related: UDG |
| ITA-0603 | Tapping outside a menu or tooltip | A menu / tooltip is open | 1. Tap outside it | The menu / tooltip closes; the element under the tap is not activated (as designed) | P2 | All | Manual | Related: UMN |

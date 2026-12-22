# Pinch and multi-finger gestures

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/pinch.md)

Aspect: Interaction (I) · Code: IPN · Related: IDB-0104 (double-tap to zoom in), ISC-0304 (gestures inside a scrolling page), ISW (swipe), UAC (accessibility)
Checks multi-finger gestures: spreading two fingers to zoom in, pinching to zoom out; rotating with two fingers; dragging while zoomed in; zoom limits; alternatives.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Zooming in, zooming out |
| 02 | Dragging, rotating while zoomed in |
| 03 | Gesture conflicts, alternatives |

## 01. Zooming in, zooming out

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IPN-0101 | Spreading two fingers zooms in | An image / map / document that can be zoomed | 1. Put two fingers down and spread them | It zooms in smoothly around the midpoint between the two fingers | P1 | Android, iOS | Real device | |
| IPN-0102 | Pinching zooms out | Already zoomed in | 1. Pinch with two fingers | It zooms out; it does not get smaller than the minimum level (usually the size that fits the frame) | P1 | Android, iOS | Real device | |
| IPN-0103 | Zoom level limit | An image that can be zoomed | 1. Zoom in as far as possible | It stops at the maximum level set in the design, with a slight bounce when you go past it; the image is still sharp enough | P2 | Android, iOS | Real device | |
| IPN-0104 | Releasing keeps the zoom level | Zooming is in progress | 1. Lift both fingers | The current zoom level is kept | P2 | Android, iOS | Manual | |
| IPN-0105 | Resetting the zoom level when leaving the image | An image has been zoomed in | 1. Switch to another image / close it and reopen it | As designed (usually reset to fit the frame) | P3 | All | Manual | |

## 02. Dragging, rotating while zoomed in

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IPN-0201 | Dragging with one finger while zoomed in | An image is zoomed in | 1. Drag | The visible area moves; it does not go past the edges of the image | P1 | All | Manual | |
| IPN-0202 | Dragging with two fingers on a map / 3D scene | A map / 3D scene | 1. Drag with two fingers in every direction | It moves / tilts in the direction set in the design, not reversed | P2 | Android, iOS | Real device | |
| IPN-0203 | Rotating with two fingers (if supported) | A map / image that can be rotated | 1. Rotate with two fingers | It rotates with the fingers; there is a way to return to the default orientation | P3 | Android, iOS | Real device | |

## 03. Gesture conflicts, alternatives

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IPN-0301 | Swiping while zoomed in does not switch to another image | A row of images that can be swiped, with the current image zoomed in | 1. Swipe sideways inside the image | The view moves inside the image; the image changes only after the edge is reached (as designed) | P2 | All | Manual | Related: ISW-0201 |
| IPN-0302 | Zooming inside a scrolling page | A zoomable image inside a scrolling page | 1. Pinch on the image 2. Scroll the page outside the image | The pinch controls the image; the page can still be scrolled | P2 | All | Manual | Related: ISC-0304 |
| IPN-0303 | There are zoom in and zoom out buttons as an alternative | A component that can be zoomed | 1. Look for + / − buttons or a double tap | There is a way to zoom that does not need two fingers | P2 | All | Manual | WCAG 2.5.1; related: IDB-0104 |
| IPN-0304 | Web: zooming with Ctrl + scroll wheel / a trackpad pinch | Web, a component that can be zoomed | 1. Ctrl + scroll wheel 2. Pinch on the trackpad | The component zooms (if designed); the whole page does not zoom unexpectedly | P3 | Web | Manual | Related: IPT |

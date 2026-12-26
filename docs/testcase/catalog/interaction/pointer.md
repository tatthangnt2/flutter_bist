# Pointer: mouse, trackpad, scroll wheel, hover

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/pointer.md)

Aspect: Interaction (I) · Code: IPT · Related: ISC (scroll), IDR (drag), UST-0103 (hover), UMN (tooltips), CDP (screen zoom), CBR (browsers)
Checks actions with a mouse, trackpad and scroll wheel on the web, on computers and on iPad / Android with a mouse: scrolling the correct area, horizontal scrolling, dragging, hovering, right-clicking.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Scroll wheel, trackpad: scrolling |
| 02 | Dragging with the mouse |
| 03 | Hover, pointer, right-click |

## 01. Scroll wheel, trackpad: scrolling

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IPT-0101 | The scroll wheel scrolls the area under the pointer | A screen with several scrollable areas | 1. Put the pointer over each area 2. Turn the wheel | Only the area under the pointer scrolls | P1 | Web | Manual | |
| IPT-0102 | Scrolling is correct when the screen is zoomed in | Windows scaled to 125% / a Retina display / the browser zoomed in | 1. Turn the wheel over the areas | Only the area under the pointer scrolls at every zoom level; the scrolling does not shift to the area next to it | P1 | Web | Manual | Related: CDP |
| IPT-0103 | Horizontal scrolling with Shift + scroll wheel and with two fingers on the trackpad | A horizontal list | 1. Shift + scroll wheel 2. Swipe sideways with two fingers on the trackpad | The horizontal list scrolls | P1 | Web | Manual | |
| IPT-0104 | The scroll wheel in a drop-down list or small panel | A date select, an emoji panel | 1. Turn the wheel inside the list | The list can be scrolled | P1 | Web | Manual | |
| IPT-0105 | Rolling the wheel when a child list cannot scroll any further | The child list is already at its end | 1. Keep turning the wheel | As designed (whether or not the parent page scrolls along); if the project has not recorded its choice, the result is "not tested" | P2 | Web | Manual | |

## 02. Dragging with the mouse

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IPT-0201 | Dragging a list or row of images with the mouse | A horizontal list, a row of images | 1. Hold the mouse button and drag | It scrolls with the drag; if it cannot be dragged, there must be arrow buttons or a scrollbar | P2 | Web | Manual | |
| IPT-0203 | Dragging to select text with the mouse | Text content | 1. Drag to select | The correct text is selected (as designed); the page is not dragged | P3 | Web | Manual | Related: ICP |

## 03. Hover, pointer, right-click

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IPT-0302 | Hand pointer over clickable elements | Web / a device with a mouse, a clickable element | 1. Move the pointer over it | The pointer changes to a hand; over a text field it is a text cursor | P3 | Web | Manual | |
| IPT-0303 | Tooltip on hover | An icon with a tooltip | 1. Hover 2. Move away | The tooltip appears after a moment, hides when the pointer leaves, and does not cover the button you need to click | P2 | Web | Manual | Related: UMN |
| IPT-0304 | Content shown only on hover can be reached another way on touch screens | A button that appears only on hover (an edit button on a row) | 1. Use it on a touch device | That button can still be reached (tap, long press) | P2 | All | Manual | |
| IPT-0306 | iPad / Android with a mouse or trackpad | A tablet connected to a mouse | 1. Click, scroll, hover | Works the same as on the web | P3 | Android, iOS | Real device | Apple HIG – Pointing devices |

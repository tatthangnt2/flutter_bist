# Drag and drop

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/drag.md)

Aspect: Interaction (I) · Code: IDR · Related: ILP (long press), ISC (scroll), IIP-06 (sliders), IPT (mouse), UAC (accessibility)
Checks dragging an element to another place: reordering, dragging handles (trimming a clip, resizing), dragging files in, scrolling by itself when dragging near the edge, dropping in the wrong place, alternatives.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Dragging to reorder |
| 02 | Dragging handles |
| 03 | Dragging files, dragging with the mouse |
| 04 | Alternatives |

## 01. Dragging to reorder

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IDR-0101 | Dragging an item to a new position | A list that can be reordered by dragging | 1. Long-press the item / grab its handle 2. Drag 3. Release | The item is in the new position; the other items shift correctly; the item has a shadow / is raised while it is dragged | P1 | All | Manual | |
| IDR-0102 | The new order of the items is saved | The items have been put in a new order | 1. Leave the screen 2. Go back / reload | The new order is still there | P1 | All | Manual | Related: DST |
| IDR-0103 | Dropping outside the allowed area | An item is being dragged | 1. Drag it out of the drop area 2. Release | The item goes back to its old place and is not lost | P2 | All | Manual | |
| IDR-0104 | Dragging near the edge scrolls the list by itself | A list longer than the screen | 1. Drag an item close to the top / bottom edge | The list scrolls by itself so that the item can be dropped at a position off the screen | P2 | All | Manual | Related: ISC |
| IDR-0105 | A drag is interrupted | An item is being dragged | 1. Receive a call / go to the background while dragging | The item goes to a sensible place and is not stuck in the dragging state | P3 | Android, iOS | Real device | Related: RIR |

## 02. Dragging handles

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IDR-0201 | Dragging moves only the end you hold | A trim bar with two handles | 1. Drag the start handle 2. Drag the end handle | Only the end being dragged changes; the other end stays the same | P1 | All | Manual | |
| IDR-0202 | The handles do not pass each other | A trim bar with two handles | 1. Drag the start handle past the end handle | It stops at the minimum gap; the start and the end are not reversed | P2 | All | Manual | |
| IDR-0203 | Dragging to resize or crop an image | A crop / resize frame | 1. Drag the corners and sides | The size changes correctly; the aspect ratio is kept if the design locks it; the frame does not go outside the image | P2 | All | Manual | |
| IDR-0204 | Dragging the playback progress bar | An audio / video player | 1. Drag the thumb of the progress bar | Playback seeks to the position where it is released; the time is shown while dragging | P2 | All | Manual | |

## 03. Dragging files, dragging with the mouse

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IDR-0301 | Dragging a file from the computer to the drop area | Web / computer, an area that accepts files | 1. Drag a file in from a folder | The drop area lights up while the file is dragged over it; dropping the file adds it the same way as choosing a file | P2 | Web | Manual | Related: DMD |
| IDR-0302 | Dragging several files, some of them not allowed | Web / computer, an area that accepts files | 1. Drag several files, some of the wrong type | The valid files are accepted; the invalid files are reported | P2 | Web | Manual | |
| IDR-0303 | Dragging a list / images with the mouse | Web, a horizontal list / row of images | 1. Hold the mouse button and drag 2. Turn the scroll wheel 3. Click the arrow buttons, if there are any | There is at least one way to scroll with the mouse: dragging, the scroll wheel or arrow buttons | P2 | Web | Manual | Related: IPT |
| IDR-0304 | Drag and drop between apps (iPad, Android) | A tablet that supports dragging between apps | 1. Drag an image / text in from another app | It is received correctly (if supported), or nothing happens; no error | P3 | Android, iOS | Real device | |

## 04. Alternatives

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IDR-0401 | There is an alternative to dragging | A feature that uses drag and drop | 1. Look for up / down buttons, a "Move" menu | There is a way to do it with a single tap | P2 | All | Manual | WCAG 2.5.7 |
| IDR-0402 | Reordering works with a screen reader | VoiceOver / TalkBack is on | 1. Use the move action | The item can be moved, and its new position is read | P3 | Android, iOS | Real device | Related: UAC |

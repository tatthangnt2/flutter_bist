# Swipe on an item

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/swipe.md)

Aspect: Interaction (I) · Code: ISW · Related: ISC (scroll), ISG (system gestures), FDL (delete), UAC (accessibility)
Checks swipe gestures on an item or an area: swiping an item to reveal buttons / run an action, swiping to change pages (tabs, images), conflicts with scrolling and system gestures.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Swiping an item to reveal actions |
| 02 | Swiping to change pages, images |
| 03 | Conflicts with scrolling and other gestures |
| 04 | Alternatives |

## 01. Swiping an item to reveal actions

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ISW-0101 | Swiping sideways reveals the action buttons | A list item with swipe actions | 1. Swipe the item sideways | The buttons are revealed as designed (delete, mark as read…), in the correct direction | P1 | All | Manual | |
| ISW-0102 | An item that is not swiped far enough springs back | A list item with swipe actions | 1. Swipe a short distance 2. Release | The item slides back to its place; no action runs | P2 | All | Manual | |
| ISW-0103 | A full swipe runs the main action | An item with a full-swipe action | 1. Swipe all the way | The main action runs once; if it is a deletion, the app asks for confirmation first or offers Undo afterwards | P1 | All | Manual | Related: FDL |
| ISW-0104 | Revealing the buttons of another item closes the previous item | One item has its buttons revealed | 1. Swipe another item | The previous item closes | P2 | All | Manual | |
| ISW-0105 | Tapping outside closes the revealed buttons | One item has its buttons revealed | 1. Tap somewhere else / scroll | The item closes; no action runs unexpectedly at the tapped place | P2 | All | Manual | |

## 02. Swiping to change pages, images

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ISW-0201 | Swiping changes the tab / page | An area with several pages that can be swiped | 1. Swipe left / right | It goes to the correct adjacent page; the page indicator (dots, tabs) updates | P1 | All | Manual | |
| ISW-0202 | Swiping past the first or last page | On the first / last page of a set that does not loop | 1. Swipe past that page | It does not go past the end; there is an edge effect | P2 | All | Manual | |
| ISW-0203 | Swiping to go back / close the viewer | An image or video viewer that closes / goes back with a swipe | 1. Swipe down / right | It closes / goes back as designed | P1 | All | Manual | |
| ISW-0204 | Swiping quickly through many pages | Many pages | 1. Swipe again and again, very fast | Each swipe moves by one page; no page is skipped strangely; it does not get stuck between two pages | P3 | All | Manual | |
| ISW-0205 | Looping set: swiping past the first or last page | A set of pages / images that loops | 1. On the last page, swipe to the next page 2. On the first page, swipe to the previous page | The last page leads to the first page and the first page leads back to the last; the page indicator is correct | P2 | All | Manual | Related: ISW-0202 |

## 03. Conflicts with scrolling and other gestures

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ISW-0301 | Scrolling vertically does not trigger a sideways swipe | A vertical list with items that swipe sideways | 1. Scroll vertically at a slight angle | The list scrolls; no item reveals its buttons | P1 | All | Manual | Related: ISC-0301 |
| ISW-0302 | Swiping sideways does not make the list scroll | A vertical list with items that swipe sideways | 1. Swipe an item sideways | The list does not scroll vertically along with the swipe | P2 | All | Manual | |
| ISW-0303 | The app does not take over swipes from the edge of the screen | A screen with a sideways swipe area close to the edge | 1. Swipe from the left edge (iOS) / use the Back gesture (Android) | The system gesture runs (goes back), except on screens that block it on purpose | P1 | Android, iOS | Real device | Related: ISG |
| ISW-0304 | The swipe direction controls movement correctly | A 3D scene or map controlled by swiping | 1. Swipe in every direction | The direction of movement is as designed, not reversed | P2 | All | Manual | |

## 04. Alternatives

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ISW-0401 | Swipe actions have a button as an alternative | An action that is done by swiping | 1. Look for another way (long press, the ⋯ button, opening the details) | There is a way to do it by tapping | P2 | All | Manual | WCAG 2.5.1 |
| ISW-0402 | The screen reader offers the swipe actions | VoiceOver / TalkBack is on | 1. Open the item's list of actions | The corresponding actions are in the list | P2 | Android, iOS | Real device | Related: UAC |
| ISW-0403 | Web: a mouse drag or the arrow buttons change the page | Web, an area where swiping changes the page | 1. Drag with the mouse / click an arrow | The page changes | P2 | Web | Manual | Related: IPT |

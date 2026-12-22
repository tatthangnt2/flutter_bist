# Scroll

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/scroll.md)

Aspect: Interaction (I) · Code: ISC · Related: IPT (pointer, scroll wheel), IKB (keyboard), FPG (load more), PSM (smoothness), RRS (state restoration), ULY (layout)
Checks scrolling content: reaching the end of the content, momentum scrolling, nested scrolling, keeping the position, refreshing, loading more, the scrollbar.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Scrolling to the end of the content |
| 02 | Fast scrolling, momentum, edges |
| 03 | Nested scrolling |
| 04 | Keeping the scroll position |
| 05 | Refreshing, loading more |
| 06 | Scrollbar, pinned header, back-to-top button |
| 07 | Scrolling at different screen sizes and orientations |
| 08 | Data changes while reading: keep the place or scroll along |

## 01. Scrolling to the end of the content

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ISC-0101 | Scrolling to the end shows all the content | Content longer than the screen | 1. Scroll to the end | The last element is fully visible; it is not covered by the bottom bar, a floating button, the home indicator or the keyboard | P0 | All | Manual | Related: ULY |
| ISC-0102 | Content shorter than the screen does not scroll strangely | Content shorter than the screen | 1. Drag up / down | It does not scroll, or only bounces slightly as is standard on the operating system; no strange empty space appears | P3 | All | Manual | |
| ISC-0103 | Scrolling horizontally to the end | A horizontal list (cards, images, filters) | 1. Swipe horizontally to the end | The last item is fully visible; the item is not cut off at the edge | P1 | All | Manual | |
| ISC-0104 | Content in a dialog or sheet can be scrolled | A dialog / sheet with long content | 1. Scroll inside the dialog | It scrolls to the end; the action buttons can always be tapped | P1 | All | Manual | Related: UDG |
| ISC-0105 | The drop-down list of a select can be scrolled | A select with a long list (day, month, year) | 1. Open the select 2. Scroll | It can be scrolled by swiping, with the scroll wheel, with the keyboard | P1 | All | Manual | |

## 02. Fast scrolling, momentum, edges

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ISC-0201 | A flick scrolls with momentum, then stops correctly | A long list | 1. Flick the list 2. Watch it | The list keeps moving, slows down and stops naturally; no stutter | P2 | All | Real device | Related: PSM |
| ISC-0202 | A tap stops momentum scrolling | The list is still moving with momentum | 1. Tap the list | The list stops at once; the tapped item does not open | P2 | Android, iOS | Manual | Related: ITA-0503 |
| ISC-0203 | The effect when scrolling reaches the edge | Scrolled to the top / bottom | 1. Keep dragging after reaching the edge | A bounce (iOS) or a stretch / glow effect (Android), as is standard; no strange background appears | P3 | Android, iOS | Manual | |
| ISC-0204 | Tapping the status bar scrolls to the top | iOS, a list that is scrolled far down | 1. Tap the status bar | The list scrolls to the top (as designed) | P3 | iOS | Real device | Apple HIG |
| ISC-0205 | Scrolling by page (one item at a time) | A list / images that move one page at a time | 1. Swipe once | It stops exactly on the next page, not between two pages | P2 | All | Manual | |

## 03. Nested scrolling

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ISC-0301 | Horizontal scrolling inside a vertical scroll area | A horizontally scrolling row inside a vertically scrolling page | 1. Swipe horizontally on the row 2. Swipe vertically on the row | A horizontal swipe scrolls only the row; a vertical swipe scrolls the page | P1 | All | Manual | |
| ISC-0302 | A child list that cannot scroll any further | A child list inside a scrolling page, already at its end | 1. Keep scrolling on the child list | As designed: the parent page goes on scrolling, or does not; if the project has not recorded its choice, the result is "not tested" | P2 | All | Manual | |
| ISC-0303 | A page with a collapsing header and a list | A header that shrinks when scrolling, with a list / tabs below it | 1. Scroll up and down several times | The header collapses and expands smoothly; the list does not jump to another position | P2 | All | Manual | |
| ISC-0304 | A map or zoomable image inside a scrolling page | A component with its own gestures inside a scrolling page | 1. Drag on the component 2. Drag outside the component | Dragging on the component controls the component (as designed); dragging outside it scrolls the page | P2 | All | Manual | Related: IPN |
| ISC-0305 | The correct area scrolls when two scroll areas are side by side | A wide screen with two columns that scroll separately | 1. Scroll in the left column 2. Scroll in the right column | Only the column being used scrolls | P1 | Web, iOS | Manual | Related: IPT |

## 04. Keeping the scroll position

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ISC-0401 | Going back from the details keeps the position | The list is scrolled far down | 1. Open the details of an item 2. Go back | The list is at exactly the old position | P1 | All | Manual | |
| ISC-0402 | Switching tabs and coming back keeps the position | Tab A is scrolled | 1. Go to tab B 2. Go back to tab A | Tab A keeps its position (as designed) | P2 | All | Manual | |
| ISC-0403 | Tapping the selected tab again scrolls to the top | The selected tab is scrolled | 1. Tap that tab again | The content scrolls to the top (as designed) | P3 | All | Manual | |
| ISC-0404 | A data update does not make the position jump | You are viewing the middle of the list | 1. Have a new item added at the top (silent refresh, real time) | The item being viewed stays still; there is a "new items" indicator | P2 | All | Manual | Related: DIT |
| ISC-0405 | Going to the background or rotating the screen keeps the position | The content is scrolled far down | 1. Send the app to the background and come back 2. Rotate the screen, then rotate it back | The position is kept both times (as designed) | P2 | Android, iOS | Manual | Related: RRS |

## 05. Refreshing, loading more

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ISC-0501 | Pull down to refresh | The list is at the top | 1. Pull down and release | An indicator shows that the list is refreshing; the new data appears; the indicator goes away when done | P1 | All | Manual | |
| ISC-0502 | Pull to refresh while offline | Offline | 1. Pull to refresh | A clear error, the old data is still there, the loading indicator goes away | P1 | All | Manual | Related: RNW |
| ISC-0503 | Loading more when scrolling to the end | A list with several pages | 1. Scroll to the end | More items load by themselves, with a loading indicator at the end; the new items follow the old ones, no duplicates | P1 | All | Manual | Related: FPG |
| ISC-0504 | Scrolling fast to the end many times | A list with several pages | 1. Flick to the end again and again | No duplicate load requests, no duplicate items | P2 | All | Manual | Related: IRP |

## 06. Scrollbar, pinned header, back-to-top button

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ISC-0601 | The scrollbar has the correct position and length | A long list | 1. Scroll and watch the scrollbar | The scrollbar appears when scrolling, its position and length are in the correct proportion, and it sits directly against the edge (not floating) | P3 | All | Manual | |
| ISC-0602 | Dragging the scrollbar | Web / computer, a long list | 1. Drag the scrollbar | The list scrolls with it | P2 | Web | Manual | |
| ISC-0603 | The pinned header while scrolling | A screen with a pinned header / pinned tabs | 1. Scroll down | The header stays pinned at the top and does not cover the first content when back at the top; its background changes when there is content under it (as designed) | P2 | All | Manual | |
| ISC-0604 | The back-to-top button | A screen that shows a "back to top" button after scrolling far | 1. Scroll far down 2. Tap the button | The button appears after scrolling far, tapping it goes to the top, the button is hidden at the top | P3 | All | Manual | |

## 07. Scrolling at different screen sizes and orientations

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ISC-0701 | On a small screen, every button can still be reached by scrolling | The smallest supported screen / a web window made small | 1. Open the screen 2. Scroll | Every button and tab can be tapped; an area that does not scroll has no content out of sight | P1 | All | Manual | Related: CSZ |
| ISC-0702 | Scrolling still works in landscape | A phone in landscape | 1. Rotate to landscape 2. Scroll | Every button can be reached by scrolling | P1 | Android, iOS | Manual | Related: COR |
| ISC-0703 | With enlarged system text, the content still scrolls to the end | The largest system font size | 1. Open the screen 2. Scroll | The content gets longer but still scrolls to the end and is not cut off | P1 | All | Manual | Related: UAC, CSY |

## 08. Data changes while reading: keep the place or scroll along

**General rule:** when data changes by itself (a new item, an image that finishes loading, a deleted item), the place being read stays still.

**Exception, the list does scroll:** the chat screen is at the end; the user sends a message; the user changes the filter, the sort order or the search term.

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ISC-0801 | A chat that is at the end scrolls along with new messages | A chat screen, at the last message | 1. Receive 3 messages in a row | The list scrolls by itself, and the newest message is always visible | P1 | All | Manual, Widget | Exception; related: IKB-1206 |
| ISC-0802 | A chat where old messages are being read does not scroll to new ones | A chat screen, scrolled up to read old messages | 1. Receive a new message | The place being read stays still; there is a new message indicator, and tapping it goes to the new message | P1 | All | Manual, Widget | Near-exception; related: ISC-0404 |
| ISC-0803 | Sending a message while reading old messages | A chat screen, scrolled up to read old messages | 1. Type and send a message | The list scrolls to the message just sent | P1 | All | Manual, Widget | Exception |
| ISC-0804 | Loading more at the top keeps the place being read | A list that loads more when scrolled up to the top (old messages) | 1. Scroll up to the top and wait for more items to load | The item being viewed stays still, and the older items are added above it | P1 | All | Manual, Widget | General rule |
| ISC-0805 | Images that finish loading above the place being read do not push it | A list with images, slow network | 1. Scroll past an area of images that have not finished loading 2. Wait for the images to finish loading | The item being viewed stays still | P2 | All | Manual | General rule; related: ULY-0104 |
| ISC-0806 | Deleting or hiding an item keeps the place being read | You are in the middle of a long list | 1. Delete or hide an item | That item is gone; the list does not jump to the top | P1 | All | Manual | General rule; related: FDL-0103 |
| ISC-0807 | Changing the filter, sort order or search term goes to the top of the list | The list is scrolled far down | 1. Change the filter, the sort order or the search term | The new list is shown from its first item | P2 | All | Manual, Widget | Exception; related: FPG-0303 |

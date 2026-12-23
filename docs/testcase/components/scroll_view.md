# Scroll view: content area that scrolls

*English* · [Tiếng Việt](../../vi/testcase/components/scroll_view.md)

Use when: a screen has content longer than the display (details, form, terms); a build changes the scroll structure, adds a collapsing header or adds nested scroll areas. For a list of many items, run [List](list.md).

Platform: Android, iOS, Web · Real device needed for: the cases marked "Real device" (momentum scrolling, tapping the status bar, home indicator, scrolling on a low-end device, screen reader)

Corresponds to: Flutter `SingleChildScrollView`, `CustomScrollView`, `NestedScrollView`; web areas with `overflow: auto`. A project that uses this checklist also records `Class:` and `Code file:` of its shared scroll area.

This checklist has only the cases common to every vertical scroll area. Each line links to the cluster that holds the case in the library; find the case row by its code, and do not copy the case text here.

## Design points to record before testing

Record the points below before testing; a case that says "as designed" is checked against them.

- Scroll direction: <vertical | horizontal | both>
- Fixed parts while scrolling: <header | bottom bar | floating button | none>
- Edge effect: <bounce | stretch | none>
- Pull to refresh: <yes | no>
- A child scroll area cannot scroll any further: <the parent page goes on scrolling | it stops> (ISC-0302, IPT-0105)

## 1. Scrolling to the end of the content

- [ISC-0101. Scrolling to the end shows all the content](../catalog/interaction/scroll.md#01-scrolling-to-the-end-of-the-content): P0, run it for every screen that scrolls
- [ISC-0102. Content shorter than the screen does not scroll strangely](../catalog/interaction/scroll.md#01-scrolling-to-the-end-of-the-content): content that is sometimes short
- [ISC-0701. On a small screen, every button can still be reached by scrolling](../catalog/interaction/scroll.md#07-scrolling-at-different-screen-sizes-and-orientations): per "Fixed parts while scrolling" above
- [ISC-0702. Scrolling still works in landscape](../catalog/interaction/scroll.md#07-scrolling-at-different-screen-sizes-and-orientations)
- [ISC-0703. With enlarged system text, the content still scrolls to the end](../catalog/interaction/scroll.md#07-scrolling-at-different-screen-sizes-and-orientations)
- [ULY-0202. Nothing is covered by the home indicator or the navigation bar](../catalog/ui/layout.md#02-safe-area-system-bars)
- [ULY-0302. Floating buttons do not cover information](../catalog/ui/layout.md#03-overlap-covered-content-overflow): screens with a floating button

## 2. Scroll feel

- [ISC-0201. A flick scrolls with momentum, then stops correctly](../catalog/interaction/scroll.md#02-fast-scrolling-momentum-edges)
- [ISC-0202. A tap stops momentum scrolling](../catalog/interaction/scroll.md#02-fast-scrolling-momentum-edges)
- [ISC-0203. The effect when scrolling reaches the edge](../catalog/interaction/scroll.md#02-fast-scrolling-momentum-edges): per "Edge effect" above
- [ISC-0204. Tapping the status bar scrolls to the top](../catalog/interaction/scroll.md#02-fast-scrolling-momentum-edges)
- [ITA-0303. Touching an element and then scrolling does not activate it](../catalog/interaction/tap.md#03-canceling-a-tap): put a finger on a button, then scroll
- [PSM-0102. Scrolling on a low-end device](../catalog/performance/smoothness.md#01-scrolling): Android

## 3. Nested scroll areas, pinned parts

- [ISC-0301. Horizontal scrolling inside a vertical scroll area](../catalog/interaction/scroll.md#03-nested-scrolling): pages with a horizontally scrolling row
- [ISC-0302. A child list that cannot scroll any further](../catalog/interaction/scroll.md#03-nested-scrolling): pages with a child list that scrolls separately; per "A child scroll area cannot scroll any further" above
- [ISC-0304. A map or zoomable image inside a scrolling page](../catalog/interaction/scroll.md#03-nested-scrolling): pages with a map or a zoomable image
- [ISC-0603. The pinned header while scrolling](../catalog/interaction/scroll.md#06-scrollbar-pinned-header-back-to-top-button): pages with a pinned part

## 4. Keeping the position

- [ISC-0401. Going back from the details keeps the position](../catalog/interaction/scroll.md#04-keeping-the-scroll-position)
- [ISC-0405. Going to the background or rotating the screen keeps the position](../catalog/interaction/scroll.md#04-keeping-the-scroll-position)
- [ULY-0104. The layout does not jump when loading finishes](../catalog/ui/layout.md#01-as-designed-aligned): images and data that finish loading do not push the place being read

## 5. While typing

- [IKB-0401. The field being typed in is not covered by the keyboard](../catalog/interaction/keyboard.md#04-scrolling-while-typing): P0, scroll areas with a text field
- [IKB-0402. Dragging the list while typing](../catalog/interaction/keyboard.md#04-scrolling-while-typing)
- [IKB-0403. Scrolling to the last button while the keyboard is open](../catalog/interaction/keyboard.md#04-scrolling-while-typing): scroll areas with a text field

## 6. Mouse, keyboard, screen reader

- [IPT-0101. The scroll wheel scrolls the area under the pointer](../catalog/interaction/pointer.md#01-scroll-wheel-trackpad-scrolling): web
- [IPT-0102. Scrolling is correct when the screen is zoomed in](../catalog/interaction/pointer.md#01-scroll-wheel-trackpad-scrolling): web
- [IPT-0105. Rolling the wheel when a child list cannot scroll any further](../catalog/interaction/pointer.md#01-scroll-wheel-trackpad-scrolling): web; per "A child scroll area cannot scroll any further" above
- [ISC-0601. The scrollbar has the correct position and length](../catalog/interaction/scroll.md#06-scrollbar-pinned-header-back-to-top-button)
- [ISC-0602. Dragging the scrollbar](../catalog/interaction/scroll.md#06-scrollbar-pinned-header-back-to-top-button): web
- [UAC-0201. The reading order makes sense](../catalog/ui/accessibility.md#02-screen-reader-order-messages-actions): the parts not scrolled to yet can be read too

## Cases of its own

None yet. Every case needed is already in the library; add a missing case to its subgroup file in `catalog/` first (with a new code), then link to it above.

## Not applicable

- Loading more, pagination, duplicate items (ISC-0503, ISC-0504, FPG, DDU): belongs to [List](list.md).
- Buttons, text fields inside the scroll area: run the checklist of that component.
- Function (F), Data (D), Security (S): a scroll area has no behavior of its own.
- Reliability (R): going to the background and rotating the screen are already in ISC-0405.
- Compatibility (C): no cases of its own; re-run as listed under "Re-run on the device matrix" in the Compatibility files.

## Notes for variants

Cases that apply to one variant only. There are no variant files yet; a variant file inherits this checklist, then adds or removes cases.

- Horizontal scrolling (a row of cards, filters): add ISC-0103, IPT-0103 (web), IPT-0201 (web), ISW-0303.
- Moving one page at a time (`PageView`): add ISC-0205, ISW-0201, ISW-0202, ISW-0204, ISW-0403 (web); if it loops, use ISW-0205 instead of ISW-0202.
- Collapsing header (`SliverAppBar`, `NestedScrollView`): add ISC-0303; if there is a text field, add IKB-0409.
- Pull to refresh: add ISC-0501, ISC-0502.
- Scroll area in a dialog or sheet: add ISC-0104, UDG-0403.
- Two scroll areas side by side (wide screen): add ISC-0305.
- Back-to-top button: add ISC-0604.

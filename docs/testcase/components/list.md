# List: many items of the same kind

*English* · [Tiếng Việt](../../vi/testcase/components/list.md)

Use when: a screen has a list (feed, messages, notifications, search results, admin list); a build changes the list item, or how loading more or refreshing works. For scrolling in general, run [Scroll view](scroll_view.md) as well.

Platform: Android, iOS, Web · Real device needed for: the cases marked "Real device" (smooth scrolling, loading time, screen reader)

Corresponds to: Flutter `ListView`, `GridView`, `SliverList`; web `<ul>`, `<table>`, virtualized lists. A project that uses this checklist also records `Class:` and `Code file:` of its shared list.

This checklist has only the cases common to every vertically scrolling list that loads more. Each line links to the cluster that holds the case in the library; find the case row by its code, and do not copy the case text here.

## Design points to record before testing

Record the points below before testing; a case that says "as designed" is checked against them.

- One page has: <… items>; more items load by: <automatic loading at the end | a "See more" button | numbered pagination | loading everything at once>
- Default order: <newest first | by name | …>
- Tapping an item: <opens the details | selects it | nothing>
- Swiping an item, long-pressing an item: <… | none>
- First load: <skeleton | spinner>
- When empty: <text, picture, button …>
- New items that arrive while viewing: <inserted at the top | a "New items" button | shown only on refresh>

## 1. Number of items

- [FLS-0101. A list with 0, 1 and many items](../catalog/function/list.md#01-list-content)
- [UEM-0101. An empty list has an explanation](../catalog/ui/empty_state.md#01-no-data-yet): per "When empty" above
- [UEM-0103. The empty state is different from an error](../catalog/ui/empty_state.md#01-no-data-yet)
- [UEM-0301. Deleting the last remaining item](../catalog/ui/empty_state.md#03-empty-after-a-change): lists where items can be deleted
- [FPG-0101. Less than one page of records](../catalog/function/pagination.md#01-number-of-records-around-the-page-boundary): N is the number of items on one page, per "One page has" above
- [FPG-0102. Exactly one page of records](../catalog/function/pagination.md#01-number-of-records-around-the-page-boundary)
- [FPG-0103. One record more than one page](../catalog/function/pagination.md#01-number-of-records-around-the-page-boundary)
- [FPG-0104. Several pages of records](../catalog/function/pagination.md#01-number-of-records-around-the-page-boundary)
- [DLG-0101. Scrolling a list of thousands of items](../catalog/data/large_data.md#01-very-long-lists): lists that can reach thousands of items

## 2. Content, order

- [FLS-0102. Summary information matches the data](../catalog/function/list.md#01-list-content)
- [FLS-0103. Default order of a list](../catalog/function/list.md#01-list-content): per "Default order" above
- [DDU-0204. No object is shown twice on the screen](../catalog/data/duplicate.md#02-showing-duplicate-items): one item that is in several blocks on the same screen
- [DNL-0201. An optional field is null](../catalog/data/empty_null.md#02-returned-data-is-missing-or-null): items with no image or no name
- [UTX-0201. Long text wraps or is truncated with "…"](../catalog/ui/text_content.md#02-long-text-wrapping-truncation-overflow): long titles and names
- [ULY-0102. Components in the same row are aligned](../catalog/ui/layout.md#01-as-designed-aligned): inside each item

## 3. Loading, load errors

- [ULD-0101. An indicator shows when loading takes longer than about 1 second](../catalog/ui/loading.md#01-loading-indicator): per "First load" above
- [UEM-0104. The empty state does not show before loading finishes](../catalog/ui/empty_state.md#01-no-data-yet)
- [UER-0201. Opening a screen while offline](../catalog/ui/error_state.md#02-full-screen-errors-partial-errors)
- [RNW-0101. Losing the connection while a list is loading](../catalog/reliability/network_recovery.md#01-losing-the-connection)
- [ULD-0501. No indicator is left after loading finishes](../catalog/ui/loading.md#05-loading-finished)

## 4. Loading more

- [ISC-0503. Loading more when scrolling to the end](../catalog/interaction/scroll.md#05-refreshing-loading-more)
- [ISC-0504. Scrolling fast to the end many times](../catalog/interaction/scroll.md#05-refreshing-loading-more)
- [ULD-0204. The load-more indicator shows at the end of the list](../catalog/ui/loading.md#02-skeleton-loading-in-parts)
- [DDU-0201. Loading more does not repeat items](../catalog/data/duplicate.md#02-showing-duplicate-items)
- [FPG-0105. Loading stops at the end of the data](../catalog/function/pagination.md#01-number-of-records-around-the-page-boundary)
- [FPG-0302. Error while loading more](../catalog/function/pagination.md#03-data-changes-loading-errors)

## 5. Refreshing, updating

- [ISC-0501. Pull down to refresh](../catalog/interaction/scroll.md#05-refreshing-loading-more)
- [ISC-0502. Pull to refresh while offline](../catalog/interaction/scroll.md#05-refreshing-loading-more)
- [DDU-0202. Refreshing does not duplicate items](../catalog/data/duplicate.md#02-showing-duplicate-items)
- [ISC-0404. A data update does not make the position jump](../catalog/interaction/scroll.md#04-keeping-the-scroll-position): per "New items that arrive while viewing" above
- [UST-0404. The state stays in sync between screens](../catalog/ui/state.md#04-changing-and-keeping-the-state): change it in the details, then go back

## 6. Tapping an item, going back

- [ITA-0101. A single tap triggers the correct action](../catalog/interaction/tap.md#01-activation-and-feedback): P0, per "Tapping an item" above
- [ITA-0102. Pressing gives visual feedback](../catalog/interaction/tap.md#01-activation-and-feedback)
- [ITA-0303. Touching an element and then scrolling does not activate it](../catalog/interaction/tap.md#03-canceling-a-tap)
- [ITA-0403. A child element inside a tappable element](../catalog/interaction/tap.md#04-overlapping-layers-tapping-the-correct-element): items with a button or an image that can be tapped
- [ITA-0503. Tapping a list during momentum scrolling](../catalog/interaction/tap.md#05-tapping-when-the-element-is-not-ready)
- [IRP-0102. Tapping twice on a button that opens a screen](../catalog/interaction/rapid_repeat.md#01-tapping-one-button-many-times-quickly): items that open the details
- [ISC-0401. Going back from the details keeps the position](../catalog/interaction/scroll.md#04-keeping-the-scroll-position)
- [UST-0402. The state is kept after scrolling off the screen](../catalog/ui/state.md#04-changing-and-keeping-the-state): lists with selected items

## 7. Performance

- [PSM-0101. Scrolling a list with images and video](../catalog/performance/smoothness.md#01-scrolling)
- [PLD-0101. First page of a list on a good network](../catalog/performance/data_load.md#01-loading-lists-and-calling-the-api)
- [PLD-0202. Loading more does not cause a hitch](../catalog/performance/data_load.md#02-loading-images-loading-more)
- [PRS-0203. The press effect is not delayed when the list is heavy](../catalog/performance/response.md#02-the-ui-thread-is-not-blocked)
- [UIC-0304. Fast scrolling in a list with many images](../catalog/ui/image_icon.md#03-images-with-unusual-data): items with images

## 8. Screen size, display mode, screen reader

- [ISC-0101. Scrolling to the end shows all the content](../catalog/interaction/scroll.md#01-scrolling-to-the-end-of-the-content): P0, the last item is not covered by the bottom bar or a floating button
- [URE-0104. Wide screen (over 840 dp)](../catalog/ui/responsive.md#01-by-window-size-class): tablets, web on a wide screen
- [UAC-0301. Largest system font size](../catalog/ui/accessibility.md#03-font-size-zoom-content-reflow)
- [UST-0501. Every state in dark mode](../catalog/ui/state.md#05-states-in-each-display-mode)
- [UAC-0101. Every tappable element has a name the screen reader can read](../catalog/ui/accessibility.md#01-screen-reader-name-role-state): a tappable item is read with all its main information
- [UAC-0201. The reading order makes sense](../catalog/ui/accessibility.md#02-screen-reader-order-messages-actions)

## Cases of its own

None yet. Every case needed is already in the library; add a missing case to its subgroup file in `catalog/` first (with a new code), then link to it above.

## Not applicable

- Scroll feel, nested scrolling, scroll wheel (ISC-02, ISC-03, IPT-01): belongs to [Scroll view](scroll_view.md).
- Searching, filtering, sorting (FSE, FFL, FSO, UEM-02): belongs to the function of the screen, checked in the workflow.
- Items the user is allowed to see by permission (FLS-0104, SAZ-0102): P0, but they depend on the account and the data, checked in the workflow.
- Compatibility (C): no cases of its own; re-run as listed under "Re-run on the device matrix" in the Compatibility files.

## Notes for variants

Cases that apply to one variant only. There are no variant files yet; a variant file inherits this checklist, then adds or removes cases.

- Numbered pagination (admin web): add FPG-0201, FPG-0202, FPG-0203; drop group 4 (Loading more).
- Table with many columns (admin web): add FLS-0105, IPT-0103, IPT-0104.
- Loading everything at once: drop FPG-0101, FPG-0102, FPG-0103, FPG-0104 and group 4 (Loading more).
- Items that show buttons when swiped (Delete, Archive): add ISW-0101, ISW-0102, ISW-0103, ISW-0104, ISW-0105, ISW-0301, ISW-0401, ISW-0402.
- Items that open a menu or start multi-select on a long press: add ILP-0101, ILP-0103, ILP-0201, ILP-0401; for multi-select, add FLS-0301, FLS-0302, FLS-0303, FLS-0304, FLS-0305, FLS-0306, INV-0601.
- Drag to reorder: add IDR-0101, IDR-0102, IDR-0103, IDR-0104, IDR-0401.
- Real-time list (chat, notifications): add FLS-0203, DDU-0203, RNW-0202; for chat, add ISC-0801, ISC-0802, ISC-0803, ISC-0804.
- Items can be deleted or hidden, or have images: add ISC-0805, ISC-0806.
- With search, filter, sort: add ISC-0807, FSE-0306.
- With video, voice messages: add RAU-0404, RAU-0405, RAU-0408.
- Image grid: add ULD-0202, PME-0102.
- With saved data available offline: add DCH-0101, DCH-0104.

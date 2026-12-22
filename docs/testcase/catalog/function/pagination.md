# Pagination, load more

*English* · [Tiếng Việt](../../../vi/testcase/catalog/function/pagination.md)

Aspect: Function (F) · Code: FPG · Related: ISC-05 (loading more while scrolling), DDU-0201 (no repeated items), FSO-0106 (keeping the order), ULD-0204 (loading indicator at the end)
Checks pagination with page numbers and loading more while scrolling: the number of records around the page boundary, the end of the data, no duplicates, nothing missing, errors while loading more.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Test data: with a page size of N, prepare N − 1, N, N + 1, 2N + 1 records (e.g. 9 / 10 / 11 / 21 with N = 10).

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Number of records around the page boundary |
| 02 | Pagination controls |
| 03 | Data changes, loading errors |

## 01. Number of records around the page boundary

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FPG-0101 | Less than one page of records | N − 1 records | 1. Open the list | One page, with no next-page control / no loading more | P1 | All | Manual, BIST | |
| FPG-0102 | Exactly one page of records | N records | 1. Open the list, scroll to the end | One page; no empty second page; load more is not called again and again | P1 | All | Manual, BIST | |
| FPG-0103 | One record more than one page | N + 1 records | 1. Go to page 2 / load more | Page 2 has exactly 1 record | P1 | All | Manual, BIST | |
| FPG-0104 | Several pages of records | 2N + 1 records | 1. Go through all the pages | All the records are there, with no duplicates and none missing | P1 | All | Manual, BIST | |
| FPG-0105 | Loading stops at the end of the data | Everything has been loaded | 1. Keep scrolling at the end | Load more is not called; there is a sign that the end has been reached (as designed) | P2 | All | Manual | |

## 02. Pagination controls

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FPG-0201 | First, previous, next and last page buttons | Numbered pagination (admin web) | 1. Tap each button on the first page, a middle page and the last page | The correct page opens; buttons that do not apply are disabled | P2 | All | Manual, BIST | |
| FPG-0202 | Changing the page size | The number of rows per page can be chosen | 1. Change the page size | The correct number of rows shows, and the list goes to a sensible page | P3 | All | Manual | |
| FPG-0203 | Page button tooltip, current page number | Web | 1. Hover over a page button | The tooltip is correct (as in UMN-0201); the current page is clearly marked | P3 | Web | Manual | |

## 03. Data changes, loading errors

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FPG-0302 | Error while loading more | The connection is lost while the next page is loading | 1. Load more | There is a way to retry; the part already loaded is still there | P1 | All | Manual | Related: RNW |
| FPG-0303 | Filtering / searching goes back to the first page | Page 3 is open | 1. Change the filter / search term | The list goes back to the first page of the new results | P2 | All | Manual | |

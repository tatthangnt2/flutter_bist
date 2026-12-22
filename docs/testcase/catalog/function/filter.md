# Filter

*English* · [Tiếng Việt](../../../vi/testcase/catalog/function/filter.md)

Aspect: Function (F) · Code: FFL · Related: FSE (search), FSO (sort), UEM-0202 (a filter with no results), IRP-0302 (changing filters quickly), URE (the filter bar on small screens)
Checks filters: the correct set of results, combining several filters, clearing filters, remembering filters, combining with search and sort.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Filter results |
| 02 | Clearing filters, remembering filters, filter UI |

## 01. Filter results

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FFL-0101 | Each filter gives the correct results | Data of every type | 1. Choose each filter value in turn | Only matching items show; no matching item is missing | P0 | All | Manual, BIST | |
| FFL-0102 | Combining several filters | Several filters | 1. Choose several filters | The results match all the different filters; with several values in the same filter, they match any one of those values | P1 | All | Manual, BIST | |
| FFL-0103 | The "All" filter shows everything | A filter with "All" | 1. Choose "All" | Every item shows | P1 | All | Manual | |
| FFL-0104 | Filter + search + sort | All three are available | 1. Combine them | The results match all three; the sort order is correct | P2 | All | Manual | Related: FSE, FSO |
| FFL-0105 | Filtering by a range (date, price) | A from – to filter | 1. Filter at the ends of the range | Items at the ends are counted correctly (included / not included, as designed) | P2 | All | Manual | Related: DBV, DTZ |

## 02. Clearing filters, remembering filters, filter UI

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FFL-0201 | Clearing the filters brings back the full list | A filter is on | 1. Remove the filters one by one / clear them all | The full list shows again | P1 | All | Manual | |
| FFL-0202 | The filter is remembered when you go back | A filter is on | 1. Open the details of an item 2. Go back | The filter is still on (as designed) | P2 | All | Manual | |
| FFL-0203 | It is clear what is being filtered | A filter is on | 1. Look at the screen | The selected filters are clearly shown, with the number of active filters (as designed) | P2 | All | Manual | |
| FFL-0204 | The filter bar can be used on a small screen | A small screen / a narrow web window | 1. Choose the last filter in the bar | The bar scrolls / wraps, and every filter can be chosen | P1 | All | Manual | |
| FFL-0206 | Creating or editing an item that does not match the active filter | A filter is on | 1. Create or edit an item so that it does not match the filter | A message says it was saved; the item is not mixed into the filtered list, and it shows once the filter is cleared | P2 | All | Manual | Exception; related: FCR-0103 |

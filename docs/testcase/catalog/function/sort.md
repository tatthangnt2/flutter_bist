# Sort

*English* · [Tiếng Việt](../../../vi/testcase/catalog/function/sort.md)

Aspect: Function (F) · Code: FSO · Related: FLS-0103 (default order), DUC-0104 (Vietnamese alphabet), FPG (pagination), FFL (filter)
Checks sorting: ascending / descending by each criterion, items with equal values, Vietnamese text, keeping the order when loading more and filtering.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Correct order |

## 01. Correct order

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FSO-0101 | Sorting ascending / descending by each criterion | A list with several sort criteria | 1. Choose each criterion, ascending and then descending | The order is correct | P1 | All | Manual, BIST | |
| FSO-0102 | Items with equal values keep a stable order | Several items with the same value | 1. Sort 2. Refresh | The order among the items with equal values does not jump around | P3 | All | Manual | |
| FSO-0104 | Numbers and dates are sorted by value | A number column, a date column | 1. Sort | By number / time value, not as text (10 comes after 9) | P1 | All | Manual | |
| FSO-0105 | Sorting items with an empty value | Items without a value to sort by | 1. Sort | The empty items are consistently at the start / end (as designed) | P3 | All | Manual | |
| FSO-0106 | The sort order is kept when loading more | A list with several pages | 1. Sort 2. Load more | The next page continues in the correct order (sorted on the server side, not only the first page) | P1 | All | Manual | Related: FPG |
| FSO-0107 | The sort order is kept when filtering or searching | The list is sorted | 1. Filter / search | The results still follow the chosen order | P2 | All | Manual | |
| FSO-0108 | The sort choice is remembered | A sort order has been chosen | 1. Leave the screen, go back to it | The choice is kept / reset, as designed | P3 | All | Manual | |

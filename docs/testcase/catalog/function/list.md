# View a list

*English* · [Tiếng Việt](../../../vi/testcase/catalog/function/list.md)

Aspect: Function (F) · Code: FLS · Related: FPG (pagination), FSO (sort), UEM (empty state), ISC-05 (refresh), SAZ (permission to view)
Checks lists: 0 / 1 / many items, default order, correct summary information, refresh, only the items the user is allowed to see.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | List content |
| 02 | Updating the list |
| 03 | While several items are selected |

## 01. List content

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FLS-0101 | A list with 0, 1 and many items | An account with 0 / 1 / many items | 1. Open the list | 0: the empty state; 1 and many: shown correctly | P1 | All | Manual, BIST | Related: UEM |
| FLS-0102 | Summary information matches the data | A list with data | 1. Compare each column / row with the details | They match | P1 | All | Manual, BIST | |
| FLS-0103 | Default order of a list | A list | 1. Open it | The order is as documented (newest first…) | P1 | All | Manual | Related: FSO |
| FLS-0104 | Users see only the items they are allowed to see | Two accounts with different permissions | 1. Open the same list with each account | Each account sees only its own items / items shared with it; blocked and private items do not show | P0 | All | Manual | Related: SAZ |
| FLS-0105 | Column labels and titles are correct | A list shown as a table (admin web) | 1. Look at it | As documented | P2 | All | Manual, BIST | |

## 02. Updating the list

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FLS-0203 | Real-time updates of a list (if any) | A real-time list | 1. Have another user make a change | The list updates without a refresh, and the viewing position does not jump (as in ISC-0404) | P2 | All | Manual | |

## 03. While several items are selected

**General rule:** the selected items stay selected when the user scrolls, loads more or refreshes.

**Exception, items are deselected:** the action has finished; the user leaves selection mode; the item no longer exists.

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FLS-0301 | Scrolling, loading more and refreshing keep the selected items | A few items are selected | 1. Scroll and load more 2. Pull to refresh | The selected items are still selected, and the count does not change | P1 | All | Manual | General rule; related: UST-0402 |
| FLS-0302 | Filtering or searching while several items are selected | A few items are selected | 1. Filter so that some of the selected items are out of sight 2. Run the bulk action | The number of items given at the confirmation step is exactly the number of items processed; items out of sight are never processed silently | P1 | All | Manual | Near-exception |
| FLS-0303 | "Select all" makes its scope clear | The list is longer than the number of loaded items | 1. Tap "Select all" | It is clear whether this means every item or only the loaded items; the action applies to exactly that scope | P1 | All | Manual | Every variant |
| FLS-0304 | Selection mode ends when the action has finished | A few items are selected | 1. Run an action (delete, move) | Selection mode is over; the next selection starts from 0 items | P2 | All | Manual, Widget | Exception |
| FLS-0305 | A bulk action partly fails | Some of the selected items cannot be processed | 1. Run the action | A message says how many items are done and how many failed; the failed items are still selected so that they can be tried again | P1 | All | Manual | Repeat, slow, error |
| FLS-0306 | A selected item is deleted somewhere else | 3 items are selected; another device deletes 1 of them | 1. Refresh 2. Run the action | The count is now 2; the action runs for the 2 remaining items, with no error | P2 | All | Manual | Exception; related: DCF-0201 |

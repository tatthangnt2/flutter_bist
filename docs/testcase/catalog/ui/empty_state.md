# Empty state

*English* · [Tiếng Việt](../../../vi/testcase/catalog/ui/empty_state.md)

Aspect: UI (U) · Code: UEM · Related: DNL-03 (empty lists), UER (errors), ULD (loading), FSE (search), FDL (delete)
Checks the screen when there is no data: an explanation and a next step, different from the error screen and the loading screen.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | No data yet |
| 02 | No search or filter results |
| 03 | Empty after a change |

## 01. No data yet

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UEM-0101 | An empty list has an explanation | An account with no data yet | 1. Open the list | An image / text explains why it is empty, as designed; no blank screen | P1 | All | Manual, Widget | |
| UEM-0102 | The empty state suggests a next step | An account with no data yet | 1. Look at the empty state | There is a button / suggested action (Create new, Explore) if the design has it | P2 | All | Manual | |
| UEM-0103 | The empty state is different from an error | An empty list (the server returns 0 items) | 1. Open the list | No "Retry" / error message shows when there is simply no data yet | P1 | All | Manual | |
| UEM-0104 | The empty state does not show before loading finishes | Slow network | 1. Open the list | The loading state shows first; the empty state shows only after loading finishes and the list is really empty | P1 | All | Manual | Related: ULD |
| UEM-0105 | A guest / signed-out user sees an empty state with the right meaning | Not signed in | 1. Open a personal screen (blocked users, saved items) | It invites the user to sign in and does not say "You have no … yet", which is misleading (as designed) | P2 | All | Manual | |

## 02. No search or filter results

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UEM-0201 | A search finds nothing | A search term with no results | 1. Search | It clearly says that nothing was found and shows the search term; it suggests changing the search term (as designed) | P1 | All | Manual | Related: FSE |
| UEM-0202 | A filter leaves no items | A filter with no results | 1. Apply the filter | It says so clearly and has a button to clear the filter | P2 | All | Manual | Related: FFL |

## 03. Empty after a change

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UEM-0301 | Deleting the last remaining item | The list has one item left | 1. Delete it | The list changes to the empty state at once | P2 | All | Manual | Related: FDL |
| UEM-0302 | The empty state goes away when there is new data | The empty state is showing | 1. Create a new item (on this screen / elsewhere) 2. Go back / refresh | The new item shows and the empty state is gone | P2 | All | Manual | |
| UEM-0303 | An empty tab on a screen with several tabs | One tab has no data | 1. Open that tab | The tab has its own empty state, and the other tabs are still correct | P3 | All | Manual | |

# Search

*English* · [Tiếng Việt](../../../vi/testcase/catalog/function/search.md)

Aspect: Function (F) · Code: FSE · Related: DUC-0103 (with / without diacritics), IRP-0303 (typing quickly), UEM-0201 (nothing found), FFL (filter), SAZ (results by permission)
Checks search: correct results, nothing found, text with diacritics / uppercase and lowercase / special characters, searching with part of a word, several criteria, search history. Suggestions while typing are in IIP-0704.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Search results |
| 02 | Special search terms |
| 03 | History, clearing the search term, going back to the results |

## 01. Search results

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FSE-0101 | Searching with a term that has results | The data has matching records | 1. Search | All the matching records show, and no record that does not match | P0 | All | Manual, BIST | |
| FSE-0103 | Searching with part of a word | The data has "Nguyễn Văn An" | 1. Search for "Văn", "an" | As designed (usually it is found) | P2 | All | Manual, BIST | |
| FSE-0104 | Searching by several fields / criteria | A search screen with several fields | 1. Combine the criteria | The results match every criterion | P1 | All | Manual, BIST | |
| FSE-0105 | Search results depend on permissions | Private / blocked data that matches the search term | 1. Search | Items the user is not allowed to see do not show | P0 | All | Manual | Related: SAZ |
| FSE-0106 | The actions in the search results are correct | Results with buttons (follow, add) | 1. Search for your own account | There are no actions for yourself (as in FDT-0103) | P2 | All | Manual | |

## 02. Special search terms

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FSE-0202 | Extra spaces in the search term | A search term with spaces at the start, at the end, in the middle | 1. Search | The results are the same as without the extra spaces | P2 | All | Manual, BIST | |
| FSE-0203 | Special characters in the search term | A search term with %, _, ', ", <, emoji | 1. Search | No error; the characters are searched for literally (not treated as wildcards) | P1 | All | Manual | Related: SIV |
| FSE-0204 | A very long search term / only spaces | A search field | 1. Search for a very long string 2. Search with only spaces | No error; with only spaces, the app does not search / asks for a search term | P2 | All | Manual | |

## 03. History, clearing the search term, going back to the results

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FSE-0301 | Recent search terms are saved | A feature with a search history | 1. Search for a few terms (with every type of search) | The search terms are saved, with the newest at the top and no duplicates | P2 | All | Manual | |
| FSE-0302 | Deleting the search history | There is a search history | 1. Delete the items one by one / delete them all | They are deleted correctly | P3 | All | Manual | |
| FSE-0303 | Clearing the search term brings back the original list | Results are showing | 1. Clear the search term (✕) | The original list / the search history shows; the old results do not show | P2 | All | Manual | |
| FSE-0305 | The keyboard of the search field | A search field | 1. Press the Search key 2. Scroll the results | The Return key says "Search"; the keyboard closes when the results are scrolled (as designed) | P2 | Android, iOS | Manual | Related: IKB |
| FSE-0306 | Opening a search result, then going back | A search has found many results | 1. Open a result 2. Go back | The search term, the results and the viewing position are unchanged | P1 | All | Manual, Widget | Related: ISC-0401, FFL-0202 |

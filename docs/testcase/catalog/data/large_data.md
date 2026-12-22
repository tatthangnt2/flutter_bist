# Large data

*English* · [Tiếng Việt](../../../vi/testcase/catalog/data/large_data.md)

Aspect: Data (D) · Code: DLG · Related: PSM (smoothness), PME (memory), PLD (loading speed), DBV (boundaries), FPG (pagination)
Checks the app with large amounts of data: very long lists, very long content, accounts used for a long time, large files.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Preparation: test data on the DEV server (an account with thousands of items). Do not create large data on Production.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Very long lists |
| 02 | Very long content |
| 03 | Accounts used for a long time, large files |

## 01. Very long lists

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DLG-0101 | Scrolling a list of thousands of items | A list of thousands of items | 1. Scroll and load more many times | Smooth, memory does not keep growing, no crash | P1 | All | Real device | Related: PSM, PME |
| DLG-0102 | Searching and filtering a large list | A list of thousands of items | 1. Search, filter | Correct results, in an acceptable time | P2 | All | Manual | Related: FSE |
| DLG-0103 | A drop-down list with very many values | A select with hundreds of values | 1. Open it, scroll, search | It opens quickly and has a search field (as designed) | P2 | All | Manual | |

## 02. Very long content

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DLG-0201 | A very long post / message | Content up to the maximum limit | 1. Open it, scroll | All of it is shown (with "See more" if designed); the app does not hang | P2 | All | Manual | Related: DBV |
| DLG-0202 | A very long conversation | A conversation with thousands of messages | 1. Open it, scroll to the top, search for an old message | It loads gradually and smoothly; jumping to the old message works | P2 | All | Manual | |
| DLG-0203 | Many photos in one item | An item with the maximum number of photos | 1. Open it, swipe through the photos | Shown correctly; memory does not grow too much | P2 | All | Manual | Related: UIC-0301 |

## 03. Accounts used for a long time, large files

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DLG-0301 | Opening the app with an account that has a lot of data | An account used for a long time | 1. Open the app | It starts within the project's threshold | P2 | All | Real device | Related: PST |
| DLG-0302 | Data stored on the device grows over time | Long use, a lot of cache | 1. Check how much storage the app uses | There is a limit / it can be cleared | P3 | Android, iOS | Manual | Related: PSZ, DCH |
| DLG-0303 | Uploading and downloading large files | A file close to the size limit | 1. Upload it 2. Download it | Progress is shown; the transfer can finish and can be canceled | P1 | All | Manual | Related: ULD-03 |

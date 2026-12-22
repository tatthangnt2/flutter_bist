# Duplicates

*English* · [Tiếng Việt](../../../vi/testcase/catalog/data/duplicate.md)

Aspect: Data (D) · Code: DDU · Related: IRP-01 (tapping many times), DSY-0202 (resending), DVL-0206 (unique values), FPG (pagination)
Checks that no duplicate record is created and no duplicate item is shown: unique keys, repeated sending, lists that load more / refresh, comparing text with diacritics.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Creating duplicate records |
| 02 | Showing duplicate items |
| 03 | Comparing text for duplicates |

## 01. Creating duplicate records

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DDU-0101 | A duplicate of a unique key is rejected | A unique field; the value already exists | 1. Create a record with the same value | A clear message says it is a duplicate (as in DVL-0206); no second record is created | P1 | All | Manual, BIST | |
| DDU-0103 | Two users create a duplicate at the same time | Two accounts, the same unique value | 1. Submit from both at almost the same time | Only one succeeds; the other user gets a message that it is a duplicate | P2 | All | Manual | Related: DCF |

## 02. Showing duplicate items

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DDU-0201 | Loading more does not repeat items | A list with several pages; new items are added at the top while it is being viewed | 1. Scroll to load more | No item appears twice | P1 | All | Manual | Related: FPG |
| DDU-0202 | Refreshing does not duplicate items | A list | 1. Pull to refresh many times | No item is duplicated | P1 | All | Manual | |
| DDU-0203 | Real-time messages are not shown twice | Real-time chat / comments | 1. Send a message 2. Lose the connection, then get it back | Your own message is not shown twice | P1 | All | Manual | Related: DSY-0304 |
| DDU-0204 | No object is shown twice on the screen | A screen with game characters or participants | 1. Go in / leave / go in again | Each object is shown once | P2 | All | Manual | |

## 03. Comparing text for duplicates

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DDU-0301 | Duplicate text with precomposed and decomposed diacritics | The same name entered with two input methods (precomposed / decomposed diacritics) | 1. Create the second record | It is treated as a duplicate (as designed) | P2 | All | Manual | Unicode NFC / NFD; related: DUC |
| DDU-0302 | Duplicate text that differs only in uppercase / lowercase or spaces | Values that differ only in uppercase / lowercase or in extra spaces | 1. Create the record | As designed (for email addresses and usernames it is usually treated as a duplicate) | P2 | All | Manual | Related: DFM-0104 |

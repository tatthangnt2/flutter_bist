# Integrity and consistency

*English* · [Tiếng Việt](../../../vi/testcase/catalog/data/integrity.md)

Aspect: Data (D) · Code: DIT · Related: FUP (editing), FDL (deleting), DSY (sync), UST-0404 (state across screens), RER (errors partway)
Checks that the same data shown in several places matches; that related records are handled correctly when the main record changes; that an action that fails partway does not leave half-finished data.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | The same data in several places |
| 02 | Related records |
| 03 | Actions that fail partway |

## 01. The same data in several places

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DIT-0101 | A change in one place updates the other places | Data shown in a list, the details, another tab, the search field | 1. Edit it in the details 2. Look at the other places | Every place shows the new value | P1 | All | Manual | |
| DIT-0102 | A counter matches the list | A counter (number of comments, unread count, badge) | 1. Add / delete an item 2. Compare the counter with the list | They match, and the counter updates at once | P1 | All | Manual | |
| DIT-0103 | The total matches the details | A screen with a total (money, points) | 1. Add up the detail rows | The sum equals the total shown | P1 | All | Manual | |
| DIT-0104 | The preview matches the content | A list with previews (last message, summary) | 1. Edit / delete / withdraw the original content | The preview updates correctly | P2 | All | Manual | |
| DIT-0105 | Changing a display name changes it everywhere | A user changes their name / photo | 1. Change it 2. View old posts, comments and lists | As designed (every place is updated) | P2 | All | Manual | |
| DIT-0106 | Data frozen at a point in time does not follow later changes | An order, an invoice or a history entry that recorded the price and name at that time | 1. Edit the price or the name in the original record 2. View the old order again | The old order keeps the values that were recorded at that time | P1 | All | Manual | Exception; related: DIT-0101 |

## 02. Related records

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DIT-0201 | Deleting a parent record | A record with children (comments, files) | 1. Delete the parent | The children are deleted / hidden / kept as designed; no orphaned items are left that cause errors | P1 | All | Manual | Related: FDL |
| DIT-0203 | Changing a relationship updates both sides | Follow / unfollow, add a friend | 1. Change it on side A 2. Look at side B | Both sides match | P2 | All | Manual | |

## 03. Actions that fail partway

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DIT-0301 | An error in the middle of an action with several steps | An action with several steps (create a post + upload photos) | 1. Cut off the network partway | No post without its photos / no orphaned photos are left behind silently; a clear message, and it is possible to retry | P1 | All | Manual | Related: RCN |
| DIT-0302 | Closing the app while it is saving | Saving is in progress | 1. Force-quit the app at once | Next time it opens: either everything was saved or nothing was, and nothing is corrupted | P2 | Android, iOS | Real device | Related: RCR |

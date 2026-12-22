# View details

*English* · [Tiếng Việt](../../../vi/testcase/catalog/function/detail.md)

Aspect: Function (F) · Code: FDT · Related: FLS (lists), DIT (consistency), SAZ (permissions), INV-0404 (link to deleted content or content without permission)
Checks the details screen of a record: it matches the data, actions by permission, deleted records / no permission, updates when the data changes.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Content of the details |
| 02 | Records that cannot be viewed |

## 01. Content of the details

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FDT-0101 | The details match the data | A record with every field filled in | 1. Open the details | Every field is correct and matches the list and the data that was entered | P0 | All | Manual, BIST | |
| FDT-0102 | The available actions depend on permissions | Your own record / another user's record | 1. Open the details | Only the allowed actions show (edit and delete only for the owner…) | P1 | All | Manual | Related: SAZ, UMN-0102 |
| FDT-0103 | Actions that do not apply to yourself are hidden | The details screen of your own account is open | 1. Look at the screen | There is no "Follow" or "Message" for yourself (as designed) | P2 | All | Manual | |
| FDT-0104 | The data changes while it is being viewed | Another user edits the record you are viewing | 1. Pull to refresh, or leave the screen and open it again | The new data shows | P2 | All | Manual | Related: DIT |

## 02. Records that cannot be viewed

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FDT-0201 | Opening a record that has been deleted | Opened from an old link / notification | 1. Open it | A message says it no longer exists; no blank screen | P1 | All | Manual | |
| FDT-0202 | No permission to view a record | A private / blocked record | 1. Open it directly | A message says there is no permission; no data is exposed | P0 | All | Manual | Related: SAZ |
| FDT-0203 | A record is deleted while it is being viewed | The record is being viewed; another user deletes it | 1. Do an action on the record | A message says it no longer exists, and the app goes back to the list | P2 | All | Manual | Related: DCF-0201 |

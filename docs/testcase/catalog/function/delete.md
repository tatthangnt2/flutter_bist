# Delete

*English* · [Tiếng Việt](../../../vi/testcase/catalog/function/delete.md)

Aspect: Function (F) · Code: FDL · Related: DIT-02 (related records), UEM-0301 (deleting the last remaining item), UFB-0201 (undo), ISW-0103 (full swipe to delete), SAZ (permission to delete)
Checks deleting a record: confirming, canceling the confirmation, disappearing everywhere, undo, deleting several items, permission to delete.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Deleting one record |
| 02 | Deleting several items, undo, permissions |

## 01. Deleting one record

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FDL-0101 | Deleting with a confirmation | Your own record | 1. Tap delete 2. Confirm | The record is deleted; a message says it was deleted | P0 | All | Manual, BIST | |
| FDL-0102 | Canceling a deletion at the confirmation step | Your own record | 1. Tap delete 2. Cancel | The record is not deleted | P1 | All | Manual, BIST | |
| FDL-0103 | A deleted record disappears everywhere | The record shows in a list, another tab, search results, a counter, a preview | 1. Delete it 2. Look at those places | It no longer shows anywhere; the counter goes down | P1 | All | Manual | Related: DIT |
| FDL-0105 | The message after deleting is correct | Your own record | 1. Delete a record 2. Read the message | The message says correctly what was deleted and appears where the design puts it (as in UFB-0101) | P3 | All | Manual | |

## 02. Deleting several items, undo, permissions

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FDL-0201 | Deleting several items | Multi-select mode | 1. Select a few items 2. Delete them | Exactly the selected items are deleted; a message gives the number | P2 | All | Manual | Related: ILP-0103 |
| FDL-0202 | Undoing a deletion | There is an undo button | 1. Delete 2. Undo | The record is restored in the correct position, with the correct data (as in UFB-0201) | P2 | All | Manual | |
| FDL-0203 | Soft delete, trash | The design uses soft delete | 1. Delete 2. Open the trash 3. Restore / delete permanently | As designed; after the time limit, the record is deleted permanently by itself | P3 | All | Manual | |
| FDL-0204 | No permission to delete | Another user's record | 1. Look for the delete button 2. Call delete directly (DEV) | There is no button; the direct call is rejected | P0 | All | Manual, Expert | Related: SAZ |
| FDL-0205 | Deleting while offline | The network is off | 1. Delete | An error is shown / the deletion is put in a queue (as designed); the record is not shown as deleted if it could not be deleted yet | P2 | All | Manual | Related: RNW |

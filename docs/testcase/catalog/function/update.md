# Edit

*English* · [Tiếng Việt](../../../vi/testcase/catalog/function/update.md)

Aspect: Function (F) · Code: FUP · Related: DIT (consistency), DCF (conflicts), DNL-0105 (clearing a value), DVL (valid values), SAZ (permission to edit)
Checks editing a record: loading the current data, editing each field, saving and updating everywhere, no changes, canceling an edit, permission to edit.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Editing and saving |
| 02 | No changes, canceling, permissions |

## 01. Editing and saving

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FUP-0101 | The edit screen opens with the current data | A record with data | 1. Open it for editing | Every field has its correct current value, including the attachments | P1 | All | Manual, BIST | |
| FUP-0102 | Editing each field and saving | The edit screen | 1. Edit one field 2. Save 3. Read it back | The edited field has changed; the other fields are unchanged | P0 | All | Manual, BIST | |
| FUP-0104 | Adding / removing attachments while editing | A record with files | 1. Remove one file, add one file 2. Save | The files are correct after saving | P1 | All | Manual | |
| FUP-0105 | "Edited" mark (if designed) | Public content | 1. Edit it | "Edited" shows, with the correct edit time | P3 | All | Manual | |

## 02. No changes, canceling, permissions

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FUP-0201 | Saving without changing anything | The edit screen, with no changes | 1. Save | As designed (the save button is disabled / a message says there are no changes / it saves with no error) | P3 | All | Manual | |
| FUP-0202 | Canceling an edit | A few fields have been edited | 1. Tap Cancel / press Back 2. Choose to discard | The old data is unchanged | P1 | All | Manual | Related: FCA |
| FUP-0203 | Editing with wrong data | The edit screen | 1. Enter a wrong value 2. Save | An error is shown (as in DVL), and the old data is not overwritten | P1 | All | Manual | |
| FUP-0204 | No permission to edit | Another user's record | 1. Look for the edit button 2. Open the edit link directly | There is no button; the direct link is rejected | P0 | All | Manual | Related: SAZ |
| FUP-0205 | Editing when editing is no longer allowed | A rule that allows editing only within a certain time / in a certain status | 1. Edit after the time is over, or after the record has moved to a status that does not allow editing | Blocked, with the reason | P2 | All | Manual | Related: FRU |

# Create

*English* · [Tiếng Việt](../../../vi/testcase/catalog/function/create.md)

Aspect: Function (F) · Code: FCR · Related: DVL (valid values), DNL (empty values), DDU (duplicates), IRP-0101 (sending many times), DST-02 (drafts), FNT (messages)
Checks creating a new record: minimum data, full data, showing in the list, errors while creating, leaving partway.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Creating succeeds |
| 02 | Creating fails |
| 03 | Leaving partway |

## 01. Creating succeeds

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FCR-0101 | Creating with the minimum required fields | The create screen | 1. Fill in the required fields 2. Save | The record is created, with a success message | P0 | All | Manual, BIST | |
| FCR-0102 | Creating with every field filled in | The create screen | 1. Fill in every field, add attachments 2. Save | The record is created; everything can be read back (as in DST-0101) | P1 | All | Manual, BIST | |
| FCR-0103 | The new record shows in the right place | A record was just created | 1. Go back to the list | The record shows in the correct position (at the top / by the sort order), with the correct data; the counter goes up | P1 | All | Manual | Related: DIT |
| FCR-0104 | The people involved see the new record | A record that is shared with / sent to another user | 1. Create it 2. View it with the recipient's account | The recipient sees it (and gets a notification, if designed) | P1 | All | Manual | Related: FPU |
| FCR-0105 | Creating a record that is pending approval | A record that needs approval | 1. Create it | A message says it is pending approval; only the creator / the approver sees it (as designed) | P2 | All | Manual | |
| FCR-0106 | Save and add another | The create screen has a "Save and add another" button | 1. Enter the data, tap "Save and add another" | The record is saved; the create screen stays open with empty fields, ready for the next record | P2 | All | Manual | Exception; related: INV-0303 |
| FCR-0107 | Creating a second record shows no data from the previous one | A record with photos and selected options was just created | 1. Open the create screen again | All fields, photos and selections are back to their defaults | P1 | All | Manual | Repeat, slow, error; related: DST-0204, FCA-0105 |
| FCR-0108 | A new item created directly from a select is already selected | A select with an "Add new" entry | 1. Add a new item from the select 2. Save | The app goes back to the same form, the new item is already selected, and the other data is still there | P2 | All | Manual | Exception |

## 02. Creating fails

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FCR-0201 | Creating with missing / wrong data | The create screen | 1. Leave a field empty / enter a wrong value 2. Save | An error is shown (as in DVL, DNL); nothing is created | P0 | All | Manual, BIST | |
| FCR-0202 | Server error while creating a record | The DEV server has an error | 1. Save | An error is shown; the entered data is not lost | P1 | All | Manual | Related: DST-0104 |

## 03. Leaving partway

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FCR-0302 | Leaving the create screen when nothing has been entered | An empty create screen | 1. Leave the screen | The screen closes at once, without asking | P3 | All | Manual | |
| FCR-0303 | Continuing from a draft | There is a draft | 1. Open the create feature again | The draft is suggested / loaded as designed (as in DST-0202) | P2 | All | Manual | |

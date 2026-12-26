# Empty, null, whitespace

*English* · [Tiếng Việt](../../../vi/testcase/catalog/data/empty_null.md)

Aspect: Data (D) · Code: DNL · Related: DVL (valid values), UTX-0301 (empty text), UEM (empty state), RER (unexpected data)
Checks empty values in the input (an empty field, only whitespace) and in the returned data (a missing field, null, an empty list).

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Empty fields, only whitespace |
| 02 | Returned data is missing or null |
| 03 | Empty lists and objects |

## 01. Empty fields, only whitespace

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DNL-0101 | A required field is left empty | A form with a required field | 1. Leave it empty 2. Submit | A message says the field is required; the form is not submitted | P0 | All | Manual, BIST | |
| DNL-0102 | A required field has only spaces | A form with a required field | 1. Enter only spaces 2. Submit | Treated as empty; a message says the field is required | P1 | All | Manual, BIST | |
| DNL-0103 | Only new lines or invisible characters are entered | A multi-line field / a text field | 1. Enter only new lines / invisible characters 2. Submit | Treated as empty (as designed); no empty record is created | P2 | All | Manual | Big List of Naughty Strings; related: DUC |
| DNL-0104 | An optional field is left empty | An optional field | 1. Leave it empty 2. Submit 3. Read it back | It can be saved; it shows as empty / "None yet", not as "null" | P1 | All | Manual | Related: UTX-0301 |
| DNL-0105 | Clearing an existing value | A record that already has a value in an optional field | 1. Edit the record and clear the whole field 2. Save | The value is really deleted (the old value is not kept) | P1 | All | Manual | Related: FUP |
| DNL-0106 | The submit button when the form is empty | An empty form; in the design the submit button can always be tapped | 1. Look at / tap the submit button | The button can be tapped; tapping it shows what is missing at the correct field and does not submit | P2 | All | Manual | Related: UST-0203 |

## 02. Returned data is missing or null

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DNL-0201 | An optional field is null | A record on the server has a missing field (image, description) | 1. Open the list and the details | No error in the app; a default is shown / the field is hidden, as designed | P1 | All | Manual | Related: RER |
| DNL-0202 | An old record does not have a new field | Data created before the new field existed | 1. Open the old record | It can be shown; the new field uses the default value | P1 | All | Manual | Related: CAV |
| DNL-0203 | A null number is different from 0 | A number field that may have no value yet | 1. View a record that has no number yet | It shows "None yet" / "—", not a misleading "0" (as designed) | P2 | All | Manual | |
| DNL-0204 | The related user has been deleted | A record that refers to a deleted user / object | 1. Open the record | It shows "Deleted account" / a default, with no error | P2 | All | Manual | Related: DIT |

## 03. Empty lists and objects

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DNL-0301 | An empty list | An account that has no data yet | 1. Open the list | The empty state is shown (UEM), with no error | P1 | All | Manual | Related: UEM |
| DNL-0302 | An empty child list in the details | A record with no child items (no comments, no photos) | 1. Open the details | The child section is hidden or shown as empty, as designed; if the project has not recorded its choice, the result is "not tested" | P2 | All | Manual | |
| DNL-0303 | A search or filter finds nothing | A search term / filter with no results | 1. Search / filter | A message says there are no results (UEM), with no error | P1 | All | Manual | Related: FSE |
| DNL-0304 | An empty file | Uploading / importing a 0-byte file | 1. Choose the empty file | A clear error is shown; no broken record is created | P2 | All | Manual | Related: DMD, DIE |

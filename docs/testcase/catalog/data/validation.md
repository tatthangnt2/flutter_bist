# Valid and invalid values

*English* · [Tiếng Việt](../../../vi/testcase/catalog/data/validation.md)

Aspect: Data (D) · Code: DVL · Related: DNL (empty values), DBV (boundaries), DFM (formats), IIP (input), UER (showing errors), SIV (security checks on input)
Checks that the app accepts valid values, rejects invalid values and shows errors at the right time and in the right place; values are checked in both the app and the server.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

How to choose data: divide the values into a valid partition and the invalid partitions (wrong type, wrong format, out of range), with one representative for each (equivalence partitioning, ISTQB).

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Valid values |
| 02 | Invalid values |
| 03 | When and how errors are shown |
| 04 | Constraints between several fields |
| 05 | Checks on the server |

## 01. Valid values

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DVL-0101 | Typical valid values are accepted | An empty form | 1. Enter a typical valid value in every field 2. Submit | No errors; saved correctly; the values match when read back | P0 | All | Manual, BIST | |
| DVL-0102 | Only the required fields are filled in | An empty form | 1. Fill in only the required fields 2. Submit | The form can be submitted; the optional fields are correctly saved as empty | P1 | All | Manual, BIST | Related: DNL |
| DVL-0103 | Valid but unusual values | A field with rare valid values (a one-word name, an email address with a +) | 1. Enter such a value 2. Submit | Accepted | P2 | All | Manual | Related: DFM |
| DVL-0104 | Spaces at the start and end are trimmed | A text field | 1. Enter "  abc  " 2. Submit 3. Read it back | "abc" is saved (as designed) | P2 | All | Manual, BIST | |

## 02. Invalid values

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DVL-0201 | The wrong type of data | A number field, a date field | 1. Enter letters in the number / date field (type or paste) | Blocked, or a clear error is shown | P1 | All | Manual, BIST | |
| DVL-0202 | A value in the wrong format | An email, phone number or URL field | 1. Enter a value in the wrong format 2. Submit | A clear error that says what the correct format is | P1 | All | Manual, BIST | Related: DFM |
| DVL-0203 | A value outside the allowed range | A field with a range (age, quantity) | 1. Enter a value outside the range 2. Submit | The error says what the allowed range is | P1 | All | Manual, BIST | Related: DBV |
| DVL-0204 | Special characters | One text field that does not allow special characters, one that does | 1. Enter special characters and emoji in each field | The field that does not allow them: blocked or an error is shown, as designed; the field that allows them: saved correctly; if the project has not recorded its choice, the result is "not tested" | P2 | All | Manual, BIST | Big List of Naughty Strings; related: DUC |
| DVL-0205 | A value that is not in the list | A field where a value is selected from a list but can also be typed | 1. Type an unknown value | A value outside the list is not accepted (as designed) | P2 | All | Manual | |
| DVL-0206 | A duplicate of a value that must be unique | A unique field (code, sign-up email) | 1. Enter a value that already exists 2. Submit | A clear message says it is a duplicate; no confusing message | P1 | All | Manual | Related: DDU |

## 03. When and how errors are shown

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DVL-0301 | No error appears when the first character is typed | A field whose format is checked | 1. Type a few characters in the wrong format 2. Leave the field, then tap the submit button | The error does not appear while typing is unfinished; it appears when leaving the field or when tapping the submit button | P2 | All | Manual, Widget | Related: IFC-0501 |
| DVL-0302 | The error is next to the field and says how to fix it | A field with a wrong value | 1. Submit | The error is directly below / next to the field, and its text says what to fix | P1 | All | Manual | Related: UER |
| DVL-0303 | The error goes away when the value is corrected | An error is shown | 1. Correct the value | The error goes away as soon as the value is correct, without tapping submit again | P1 | All | Manual, Widget | |
| DVL-0304 | Several invalid fields at the same time | A form with several invalid fields | 1. Submit | All the errors are shown; focus moves / the screen scrolls to the first invalid field | P1 | All | Manual | Related: IFC |
| DVL-0305 | The entered data is not lost when there is an error | A form with an error | 1. Submit 2. Look at the form again | Every value that was entered is unchanged | P1 | All | Manual | |
| DVL-0306 | Cancel and Back still work while there are errors | A form with an invalid field | 1. Tap Cancel or Back | The screen can be left; there is no need to fix all the errors first | P2 | All | Manual, Widget | Near-exception |

## 04. Constraints between several fields

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DVL-0401 | The password confirmation must match | A form with a confirmation field | 1. Enter different values in the two fields 2. Submit | A message says they do not match | P1 | All | Manual, BIST | |
| DVL-0402 | The start date must not be after the end date | A date range | 1. Select a start date that is after the end date | The range is not accepted; the user knows which date to choose again | P1 | All | Manual | Related: IIP-0404, DTZ |
| DVL-0403 | A field that is required only under a condition | A field that is required only when an option is selected | 1. Select the option 2. Leave the field empty 3. Clear the option | Required when the condition is met; no longer required when the option is cleared | P2 | All | Manual | Related: FRU |
| DVL-0404 | Changing one field makes a dependent field invalid | Two fields that depend on each other (province → commune) | 1. Choose a province and a commune 2. Change the province | The old commune is cleared / a message asks to choose again | P2 | All | Manual | |

## 05. Checks on the server

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DVL-0501 | The server rejects wrong data when the checks in the app are bypassed | The DEV server, a tool that sends requests | 1. Send wrong data straight to the API (bypassing the app) | The server rejects it with a clear error; nothing is saved | P1 | All | Expert | On DEV only; related: SIV |
| DVL-0502 | An error from the server is shown at the correct field | The server returns a validation error | 1. Submit data that the app lets through but the server rejects | The error is shown at the correct field, or there is a clear message | P2 | All | Manual | Related: UER |
| DVL-0503 | The rules of the app and the server match | Both sides have rules | 1. Try values at the boundary of a rule | The app and the server both accept / both reject them | P2 | All | Manual | Related: DBV |

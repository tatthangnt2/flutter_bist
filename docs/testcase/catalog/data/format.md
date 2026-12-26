# Formats

*English* · [Tiếng Việt](../../../vi/testcase/catalog/data/format.md)

Aspect: Data (D) · Code: DFM · Related: DVL (valid values), IIP-0205 (fields that format themselves), UTX-05 (numbers and dates in text), CLC (region)
Checks data that has its own format: email, phone number, password, money, number, URL, code (OTP, tax ID, national ID). The correct format is accepted, a wrong format is rejected, and data is shown and saved in the correct format.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Email |
| 02 | Phone numbers |
| 03 | Passwords |
| 04 | Money, numbers |
| 05 | URL, identifiers |

## 01. Email

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DFM-0101 | An ordinary valid email address | An email field | 1. Enter `ten@mien.vn` | Accepted | P1 | All | Manual, BIST | |
| DFM-0102 | A valid but unusual email address | An email field | 1. Enter an email address with a +, a dot, a long / new domain name (`a.b+c@x.studio`) | Accepted | P2 | All | Manual, BIST | |
| DFM-0103 | An email address in the wrong format | An email field | 1. Enter an address with no @, one with two @, one with a space, one with no domain name | Reported as the wrong format | P1 | All | Manual, BIST | |
| DFM-0104 | An email address with uppercase letters or extra spaces | An email field | 1. Enter an address with uppercase letters and with spaces at the start and end | The spaces are trimmed; checking for duplicates / signing in is not case-sensitive (as designed) | P2 | All | Manual | Related: DDU |

## 02. Phone numbers

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DFM-0201 | Vietnamese phone numbers in different forms | A phone number field | 1. Enter `0912345678`, `+84912345678`, `84912345678` | Accepted and normalized to one form (as designed) | P1 | All | Manual, BIST | |
| DFM-0202 | A phone number with spaces, dashes, dots | A phone number field | 1. Enter `091 234 5678`, `091-234-5678`, `091.234.5678` | Accepted, and the separators are removed (as designed) | P2 | All | Manual | |
| DFM-0203 | A phone number with a wrong length or a wrong prefix | A phone number field | 1. Enter a number that is too short / too long / has a prefix that does not exist | Reported as invalid | P1 | All | Manual, BIST | |
| DFM-0204 | Foreign phone numbers (if supported) | A field where the country code can be selected | 1. Select a country code 2. Enter a number | Accepted according to the rules of that country | P3 | All | Manual | |

## 03. Passwords

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DFM-0301 | A password that meets the requirements | A strong password rule | 1. Enter a password that meets every requirement | Accepted | P1 | All | Manual, BIST | |
| DFM-0302 | A password that fails one requirement at a time | A strong password rule | 1. Try passwords that each fail one requirement: length, uppercase letter, number, special character | The message names the correct requirement that is not met | P1 | All | Manual, BIST | |
| DFM-0303 | A password with spaces or Unicode characters | A strong password rule | 1. Enter a password with a space, letters with diacritics, an emoji | As designed (accepted / clearly rejected); if it was accepted, signing in again with it works | P2 | All | Manual | |
| DFM-0304 | Password strength indicator | A field with a strength indicator | 1. Type little by little | The indicator changes correctly with the strength | P3 | All | Manual | |

## 04. Money, numbers

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DFM-0401 | Money is shown in the correct format | A screen with amounts of money | 1. View a large amount, a small amount and 0 | The thousands separator, the unit and the decimals are as designed and correct for the language | P1 | All | Manual | Related: UTX-0501 |
| DFM-0402 | Entering money with separators | A money field that accepts whole amounts only (e.g. VND) | 1. Type / paste `1.000.000`, `1,000,000`, `1000000` | All three are read as one million; the field shows the amount with the separator of the current language | P1 | All | Manual | Related: CLC |
| DFM-0403 | Rounding money | A calculation that gives decimals (division, percentage) | 1. Create the calculation | Rounded as the business rule says; the total matches | P1 | All | Manual | Related: DCV |
| DFM-0404 | Percentages and decimal numbers | A percentage / decimal field | 1. Enter a value | The correct decimal separator for the language, the correct number of digits | P2 | All | Manual | |

## 05. URL, identifiers

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DFM-0501 | A URL with / without a protocol | A URL field / content with a link | 1. Enter `vd.vn`, `https://vd.vn/a?b=1` | Recognized correctly; the link can be opened | P2 | All | Manual | |
| DFM-0502 | A URL with Vietnamese or unusual characters | A URL field / content with a link | 1. Enter a URL with diacritics and spaces | Encoded correctly; the correct page opens | P3 | All | Manual | |
| DFM-0503 | OTP and PIN codes | An OTP / PIN field | 1. Enter the correct number of digits 2. Enter too few digits / include letters | Complete: accepted (submitted by itself if designed); incomplete / wrong: blocked | P1 | All | Manual | Related: SAU |
| DFM-0504 | Identifiers (national ID, tax ID, license plate) | A code field that has a rule | 1. Enter the correct format 2. Enter a wrong length / wrong characters | Correct: accepted; wrong: reported as invalid; leading zeros are not lost | P2 | All | Manual | Related: DCV |

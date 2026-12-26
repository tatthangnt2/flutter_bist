# Boundaries and limits

*English* · [Tiếng Việt](../../../vi/testcase/catalog/data/boundary.md)

Aspect: Data (D) · Code: DBV · Related: DVL (valid values), IIP-02 (limits during input), DLG (large data), DMD (files), FRU (business rules)
Checks values at the boundary: string length, numbers, number of items, size, duration. Each limit is tested at three points: just below the boundary, on the boundary, just above the boundary (ISTQB).

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | String length |
| 02 | Numbers |
| 03 | Number of items |
| 04 | File size and duration |

## 01. String length

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DBV-0101 | Text of exactly the maximum length | A field with a maximum length of N | 1. Enter exactly N characters 2. Submit 3. Read it back | Accepted; all N characters are saved, nothing is truncated | P1 | All | Manual, BIST | |
| DBV-0103 | Text at and below the minimum length | A field with a minimum length of M (password) | 1. Enter M − 1 characters 2. Enter M characters | M − 1 is rejected; M is accepted | P1 | All | Manual, BIST | |
| DBV-0104 | Length is counted in characters as people see them | A string with combined emoji and decomposed diacritics | 1. Enter emoji / text with diacritics up to the limit | Counting and truncating do not break a character (no emoji is cut in half); the app and the server count the same way | P2 | All | Manual | Related: DUC |
| DBV-0105 | The server has the same limit as the app | Both sides have a limit | 1. Enter exactly up to the limit the app allows 2. Submit | The server accepts it (no error caused by a lower limit on the server) | P1 | All | Manual | Related: DVL-0503 |

## 02. Numbers

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DBV-0201 | A number exactly at the minimum or maximum | A number field with the range [min, max] | 1. Enter min 2. Enter max | Both are accepted | P1 | All | Manual, BIST | |
| DBV-0202 | A number just outside the range | A number field with the range [min, max] | 1. Enter min − 1 2. Enter max + 1 | Both are rejected with a clear error | P1 | All | Manual, BIST | |
| DBV-0203 | The number 0 and negative numbers | A number field | 1. Enter 0 2. Enter a negative number | As designed (allowed / not allowed) | P1 | All | Manual, BIST | |
| DBV-0204 | Decimal numbers | An integer field / a decimal field | 1. Enter 1,5 / 1.5 2. Enter many digits after the decimal separator | Integer: rejected / rounded as designed; decimal: the correct number of digits, the correct separator for the language | P2 | All | Manual, BIST | Related: DFM, CLC |
| DBV-0205 | Very large numbers | A number field or a money field | 1. Enter a very large number (e.g. 15 digits) | Rejected or saved correctly, with no loss of precision and not shown as 1e+15 | P2 | All | Manual | Related: DCV |

## 03. Number of items

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DBV-0301 | Exactly the maximum number of items | A limit on the number of items (attached photos, tagged people) | 1. Add exactly the maximum | All of them can be added; the add button is locked or a message says the maximum is reached | P1 | All | Manual | |
| DBV-0302 | More than the maximum number of items | A limit on the number of items (attached photos, tagged people) | 1. Select more than the maximum in one go (e.g. select 12 photos when the maximum is 10) | No more than the maximum can be selected; a message gives the maximum; no error | P1 | All | Manual | |
| DBV-0303 | No items, one item | A list / a selection | 1. Try with 0 items 2. Try with 1 item | Shown correctly (singular / plural, empty state) | P2 | All | Manual | Related: DNL-0301 |
| DBV-0304 | A limit per period of time | A limit on the number of times per day (sending an OTP, posting) | 1. Do it exactly the allowed number of times 2. Do it one more time | The extra attempt is blocked, with a message saying when it can be done again | P2 | All | Manual | Related: SAB, FRU |

## 04. File size and duration

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DBV-0401 | A file of exactly the maximum size | A limit on file size | 1. Choose a file of exactly the maximum size | It is accepted and can be uploaded | P1 | All | Manual | Related: DMD |
| DBV-0402 | A file over the maximum size | A limit on file size | 1. Choose a file larger than the limit | A clear message gives the limit before the upload starts | P1 | All | Manual | |
| DBV-0403 | Video / audio at and over the maximum duration | A limit on duration | 1. Choose a video of exactly the maximum duration 2. Choose a longer video | At the limit: accepted; over it: a message is shown / the video is trimmed, as designed | P2 | All | Manual | |
| DBV-0404 | Recording audio / video up to the limit | Audio / video recording with a maximum duration | 1. Record up to the limit | Recording stops by itself, the recorded part is kept, a message says the limit is reached | P2 | All | Manual | |

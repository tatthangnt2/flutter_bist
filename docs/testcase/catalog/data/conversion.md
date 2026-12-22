# Data conversion

*English* · [Tiếng Việt](../../../vi/testcase/catalog/data/conversion.md)

Aspect: Data (D) · Code: DCV · Related: DFM (formats), DBV-0205 (very large numbers), DMD (files), CAV (app versions)
Checks data when its unit, type, format or version changes: no wrong values, no loss of precision, no loss of data.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Units, money, rounding |
| 02 | Data types |
| 03 | File formats, data versions |

## 01. Units, money, rounding

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DCV-0101 | Units are converted correctly | A feature that converts units (kg / g, km / m) | 1. Convert back and forth | The values are correct; converting back and forth does not change them | P2 | All | Manual | |
| DCV-0102 | Currency and rate conversion | A conversion feature | 1. Convert at the current rate | The correct rate, the correct rounding | P2 | All | Manual | |
| DCV-0103 | Rounding is consistent | Totals, averages, percentages | 1. Compare the sum of the rounded parts with the overall total | As the business rule says, with no confusing difference | P1 | All | Manual | Related: DFM-0403 |
| DCV-0104 | Rounding down with a hidden limit | A calculation that rounds down (interest, reward points) | 1. Use a small value | The result is as the business documents say; the hidden limit (upper, lower) is written in those documents | P2 | All | Manual | |

## 02. Data types

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DCV-0201 | A code does not lose its leading zeros | A code made of digits (postal code, national ID) | 1. Enter, save and export it | The leading zeros are kept | P1 | All | Manual | Related: DFM-0504 |
| DCV-0202 | Large numbers do not lose precision | A number with 16 digits or more (a long identifier) | 1. Save it and read it back on the web | It is not rounded | P2 | Web | Manual | |
| DCV-0203 | True / false and yes / no are converted correctly | A true / false field | 1. Save each value | Each value reads back correctly; null is not confused with false | P2 | All | Manual | Related: DNL-0203 |

## 03. File formats, data versions

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DCV-0301 | Compressing and resizing do not damage an image | Image upload with compression | 1. Upload a large image, an image with a transparent background and a HEIC image | After compression the image has the correct orientation and is sharp enough, and a transparent background does not turn black (as designed) | P1 | All | Manual | Related: DMD |
| DCV-0302 | Converting audio and video formats | Audio / video is recorded and then sent | 1. Send it 2. Open it on another platform | It plays on every platform | P1 | All | Manual | |
| DCV-0303 | Data from an old API version | The new app version reads data created by the old version | 1. Open an old record | All of it can be read | P1 | All | Manual | Related: DNL-0202, CAV |
| DCV-0304 | An old app version reads new data | An old app version that is still supported; the data has a new field | 1. Open it with the old app | No crash; unknown fields are ignored | P2 | All | Manual | Related: CAV |

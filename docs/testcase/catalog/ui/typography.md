# Typography

*English* · [Tiếng Việt](../../../vi/testcase/catalog/ui/typography.md)

Aspect: UI (U) · Code: UTY · Related: UTX (text content), UAC-03 (large font sizes), DUC (Unicode), CLC (language)
Checks font, size, weight and line height; Vietnamese text with diacritics is not cut off; fallback fonts; the layout does not jump when a web font finishes loading.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Font, size, weight |
| 02 | Text with diacritics, special characters |
| 03 | Fonts on the web |

## 01. Font, size, weight

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UTY-0101 | The type scale is as designed | There is a type scale (title, body, caption) | 1. Compare the font, size, weight and line height | As designed | P2 | All | Manual, Tool | |
| UTY-0102 | The same type of text is consistent across screens | Several screens | 1. Compare titles, labels and body text | The same style for the same role | P2 | All | Manual | |
| UTY-0103 | Text is readable at the smallest size | Captions, small labels | 1. Look at them on a real device | They can be read and are not too small (as designed, usually ≥ 11 pt / 12 sp) | P2 | All | Real device | |
| UTY-0104 | Text follows the system font size | The system font size was changed | 1. Look at the screens | The text changes with it (except where the design has a reason to keep it fixed) | P1 | Android, iOS | Manual | Related: UAC-0301 |

## 02. Text with diacritics, special characters

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UTY-0201 | Vietnamese diacritics are not cut off | Uppercase letters with diacritics (Ở, Ữ, Ỵ), the dot below | 1. Look at buttons, labels and titles with a small line height | The marks above and below the letters are fully visible | P1 | All | Manual | Related: UTX-0205 |
| UTY-0202 | The font has all Vietnamese characters | The app's own font | 1. Look at a sentence with all the diacritics | No character falls back to another font with strokes that do not match | P1 | All | Manual | |
| UTY-0203 | Emoji and unusual characters have a fallback font | Content with emoji, Chinese characters, symbols | 1. View it | Shown correctly, not as square boxes | P2 | All | Manual | Related: DUC |
| UTY-0204 | Text in other languages is shown correctly | Content in Japanese, Korean, Thai, Khmer, Lao | 1. View it | The correct font, and no marks are cut off (Thai and Khmer have marks high above the letters) | P3 | All | Manual | Related: CLC |

## 03. Fonts on the web

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UTY-0301 | The layout does not jump when a web font finishes loading | Web, slow network, first visit | 1. Open the page | The text is shown in the fallback font and then changes to the web font; the layout does not jump much (as designed) | P3 | Web | Manual | Related: ULY-0104 |
| UTY-0302 | No text is missing while the font has not loaded | Web, font loading is blocked | 1. Open the page | The text is still shown (fallback font), with no square boxes | P2 | Web | Manual | |
| UTY-0303 | The web font is the same as in the app | The web and the app | 1. Compare the same screen | The same font, and an equivalent size | P3 | Web | Manual | Related: CPL |

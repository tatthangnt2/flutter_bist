# Unicode text

*English* · [Tiếng Việt](../../../vi/testcase/catalog/data/text_unicode.md)

Aspect: Data (D) · Code: DUC · Related: IKB-10 (input methods), UTY-02 (showing text with diacritics), DBV-0104 (counting length), DDU-03 (comparing for duplicates), FSE (search)
Checks special text data: Vietnamese with diacritics (precomposed / decomposed), emoji, invisible characters, right-to-left text, text formatting.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Test data: Big List of Naughty Strings (the Unicode part).

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Vietnamese with diacritics |
| 02 | Emoji |
| 03 | Unusual characters, formatting |

## 01. Vietnamese with diacritics

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DUC-0101 | Text with diacritics is saved and shown correctly | A text field | 1. Enter a sentence with all the diacritics 2. Save 3. View it on every platform | Unchanged and shown correctly | P0 | All | Manual | |
| DUC-0102 | Precomposed and decomposed diacritics | The same word entered in the two encodings | 1. Save 2. Search 3. Check for duplicates | Searching for one finds the other; the duplicate check is correct (NFC normalization) | P2 | All | Manual | Unicode TR15; related: DDU-0301 |
| DUC-0103 | Searching with / without diacritics, in uppercase / lowercase | Data with diacritics | 1. Search using text without diacritics, using uppercase text | As designed (usually the data is found) | P1 | All | Manual | Related: FSE |
| DUC-0104 | Sorting by the Vietnamese alphabet | A list of Vietnamese names | 1. Sort A–Z | The correct Vietnamese order (Đ after D…) | P2 | All | Manual | Related: FSO |

## 02. Emoji

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DUC-0201 | Single and combined emoji | A text field that allows emoji | 1. Enter a single emoji, a combined emoji (family, skin tone), a flag 2. Save, view | Each one is shown correctly as one visible character and is not split | P1 | All | Manual | Related: UTY-0203 |
| DUC-0202 | Truncating text that has emoji | Long text with an emoji at the place where it is truncated | 1. Look at the place where the text is truncated with "…" | No emoji is cut in half (no broken character appears) | P2 | All | Manual | |
| DUC-0203 | Deleting an emoji | A field with a combined emoji | 1. Press Backspace once | The whole emoji is deleted | P2 | All | Manual | |
| DUC-0204 | Formatting text that has emoji | An editor with bold / italic | 1. Select a passage with emoji 2. Apply the formatting 3. Select it again, apply it again | No extra characters appear | P2 | All | Manual | |

## 03. Unusual characters, formatting

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DUC-0301 | Invisible characters | A string with non-breaking spaces and zero-width characters | 1. Enter / paste it 2. Save, check for duplicates | The UI does not break; the duplicate check / required check cannot be bypassed (as in DNL-0103) | P2 | All | Manual | Big List of Naughty Strings |
| DUC-0302 | Right-to-left text | An Arabic / Hebrew string mixed with Vietnamese | 1. Enter it 2. View it | Shown in the correct direction; the Vietnamese part is not scrambled | P3 | All | Manual | |
| DUC-0303 | Stacked combining characters (Zalgo) | A string with many stacked marks | 1. Enter it 2. View it in a list | It does not overflow onto other lines (as designed: truncated / limited) | P3 | All | Manual | |
| DUC-0304 | Special characters used for formatting (Markdown, @, #) | An editor that supports mentions, tags, Markdown | 1. Enter special characters that are not meant as formatting | Shown exactly as typed; a mention / tag is made only when the syntax is correct | P2 | All | Manual | |

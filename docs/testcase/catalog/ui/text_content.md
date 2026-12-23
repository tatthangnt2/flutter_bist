# Text content

*English* · [Tiếng Việt](../../../vi/testcase/catalog/ui/text_content.md)

Aspect: UI (U) · Code: UTX · Related: UTY (typography), DUC (Unicode), DFM (formats), CLC (language), UAC (accessibility)
Checks the text that is shown: correct content, spelling, consistency; long text, empty text, untranslated text; numbers, dates and money in the correct format.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Correct content, spelling, consistency |
| 02 | Long text: wrapping, truncation, overflow |
| 03 | Empty text, missing text |
| 04 | Text in each language |
| 05 | Numbers, dates, units in text |

## 01. Correct content, spelling, consistency

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UTX-0101 | Text is the same as in the design and documents | A design / a content document is available | 1. Compare the text on the screen with the design | Correct word for word (titles, labels, buttons, hints) | P1 | All | Manual | |
| UTX-0102 | Correct spelling and punctuation | A screen with text | 1. Read all the text | No mistakes in spelling, punctuation or capital letters; no extra spaces | P2 | All | Manual | |
| UTX-0103 | Wording is consistent across screens | The same concept appears on several screens | 1. Compare what it is called on each screen | The same concept always uses the same word (e.g. always "Delete", never mixed with "Remove") | P2 | All | Manual | |
| UTX-0104 | Button labels say clearly what the button does | An action button | 1. Read the button label | The label is a verb that says clearly what happens (Save, Send), not something vague ("OK" as the label of a cancel action) | P2 | All | Manual | |
| UTX-0105 | Text is written for users, with no technical text exposed | A screen with messages and labels | 1. Read the text, including error messages | No raw error codes, no variable names, no "null" or "undefined", no translation keys | P1 | All | Manual | Related: UER |

## 02. Long text: wrapping, truncation, overflow

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UTX-0201 | Long text wraps or is truncated with "…" | Very long text data (name, title) | 1. View it in a list, on a detail screen and on a button | It does not overflow its container and does not break the layout; the full content can be seen on the detail screen | P1 | All | Manual, Widget | Related: ULY |
| UTX-0202 | One very long word with no spaces | A long string with no spaces (URL, code) | 1. View the string | It is truncated or wrapped in a sensible way and does not overflow | P2 | All | Manual | |
| UTX-0203 | Long button label | A long button label (another language, enlarged text) | 1. Look at the button | The button grows / the text wraps as designed, and the text is not truncated in a way that loses its meaning | P1 | All | Manual | Related: CLC, UAC |
| UTX-0204 | Viewing truncated text in full | Text truncated with "…" | 1. Look for a way to see all of it (tap, "See more", tooltip) | There is a way to see all of it when the text is important (as designed) | P3 | All | Manual | |
| UTX-0205 | Blocks of text do not overlap | Two blocks of text next to each other | 1. Use long data for both | No overlap; Vietnamese text with diacritics is not cut off at the top / bottom | P1 | All | Manual | Related: UTY |

## 03. Empty text, missing text

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UTX-0301 | An empty field does not leave a strange gap | Data with an optional field missing | 1. View a record with a missing field | That row is hidden, or "None yet" is shown, as designed; no label is left on its own, no "null"; if the project has not recorded its choice, the result is "not tested" | P1 | All | Manual | Related: DNL |
| UTX-0302 | The placeholder is correct | An empty text field | 1. Look at the field | The hint is correct, has enough contrast and is not mistaken for a value | P2 | All | Manual | |
| UTX-0303 | The number 0, a list with 0 items | A counter at 0, then 1, then 2 | 1. Look at the counter at each value | At 0, "0" is shown or the counter is hidden, as designed; singular / plural is correct (1 comment, 2 comments); if the project has not recorded its choice, the result is "not tested" | P2 | All | Manual | |

## 04. Text in each language

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UTX-0401 | No untranslated text is left | An app with several languages | 1. Switch to each language 2. Go through the screens | All text is in the selected language; no other language is mixed in, no translation key is exposed | P1 | All | Manual, Widget | Related: CLC |
| UTX-0402 | Text from the server is in the correct language | Messages and content that come from the server | 1. Change the language 2. Trigger a message / an error from the server | The text is in the user's language (as designed) | P2 | All | Manual | |
| UTX-0403 | Long translated text does not break the layout | A language with long text | 1. Change the language 2. Look at the main screens | The text does not overflow, is not cut off in a way that loses its meaning, and does not break the layout | P1 | All | Manual | |

## 05. Numbers, dates, units in text

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UTX-0501 | Numbers and money are in the correct format | A screen with large numbers and money | 1. Look at the numbers | The thousands separator and the currency unit are shown in the correct format for the language | P1 | All | Manual | Related: DFM, CLC |
| UTX-0502 | Shortened numbers | Very large numbers (views, likes) | 1. Look at the numbers | Shortened correctly (1.2K, 3.4M) as designed, and rounded correctly | P2 | All | Manual | |
| UTX-0503 | Dates and times are in the correct format and time zone | A screen with dates and times | 1. Look at the dates and times | The format is correct for the language and the time follows the time zone of the device; relative times ("5 minutes ago") are correct and updated | P1 | All | Manual | Related: DTZ |

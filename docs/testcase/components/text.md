# Text: text shown on the screen (titles, body text, labels, numbers, dates and times)

*English* · [Tiếng Việt](../../vi/testcase/components/text.md)

Use when: a screen has static text or text from data; a build changes the font, the type scale, the translations, or the way numbers, money, dates and times are shown.

Platform: Android, iOS, Web · Real device needed for: the cases marked "Real device" (smallest font size, screen reader)

Corresponds to: Flutter `Text`, `RichText`, `SelectableText`; web `<p>`, `<h1>`–`<h6>`, `<span>`. A project that uses this checklist also records `Class:` and `Code file:` of its shared text component.

This checklist has only the cases common to all read-only text. Each line links to the cluster that holds the case in the library; find the case row by its code, and do not copy the case text here.

## Design points to record before testing

Record the points below before testing; a case that says "as designed" is checked against them.

- Role of the text: <screen title | section title | body | caption | label>
- Maximum number of lines: <1 | 2 | … | no limit>
- When the text is too long: <wrap | truncate with "…" | "See more" | shrink>
- Can be selected and copied: <yes | no>
- When there is no data: <hide the row | show "None yet" | leave it empty>
- The number 0, a list with 0 items: <show "0" | hide> (UTX-0303)
- Follows the system font size: <yes | yes, up to a maximum of … | no, reason …>
- Languages the app supports: <Vietnamese | English | …>

## 1. Correct content

- [UTX-0101. Text is the same as in the design and documents](../catalog/ui/text_content.md#01-correct-content-spelling-consistency): P1, run it for all text on the screen
- [UTX-0102. Correct spelling and punctuation](../catalog/ui/text_content.md#01-correct-content-spelling-consistency)
- [UTX-0103. Wording is consistent across screens](../catalog/ui/text_content.md#01-correct-content-spelling-consistency): compare with the other screens that mention the same concept
- [UTX-0105. Text is written for users, with no technical text exposed](../catalog/ui/text_content.md#01-correct-content-spelling-consistency)

## 2. Long text, empty text

- [UTX-0201. Long text wraps or is truncated with "…"](../catalog/ui/text_content.md#02-long-text-wrapping-truncation-overflow): per "Maximum number of lines", "When the text is too long" above
- [UTX-0202. One very long word with no spaces](../catalog/ui/text_content.md#02-long-text-wrapping-truncation-overflow): URLs, codes, names with no spaces
- [UTX-0204. Viewing truncated text in full](../catalog/ui/text_content.md#02-long-text-wrapping-truncation-overflow): only if the design truncates the text
- [UTX-0205. Blocks of text do not overlap](../catalog/ui/text_content.md#02-long-text-wrapping-truncation-overflow): two blocks of text in the same row (name and time, label and value)
- [USZ-0301. Components grow to fit long text](../catalog/ui/size_spacing.md#03-size-when-the-content-changes)
- [UTX-0301. An empty field does not leave a strange gap](../catalog/ui/text_content.md#03-empty-text-missing-text): per "When there is no data" above

## 3. Font, font size

- [UTY-0101. The type scale is as designed](../catalog/ui/typography.md#01-font-size-weight): per "Role of the text" above
- [UTY-0102. The same type of text is consistent across screens](../catalog/ui/typography.md#01-font-size-weight)
- [UTY-0103. Text is readable at the smallest size](../catalog/ui/typography.md#01-font-size-weight): captions, small labels

## 4. Vietnamese, special characters

- [UTY-0201. Vietnamese diacritics are not cut off](../catalog/ui/typography.md#02-text-with-diacritics-special-characters): uppercase titles, text with a small line height
- [UTY-0202. The font has all Vietnamese characters](../catalog/ui/typography.md#02-text-with-diacritics-special-characters): an app that uses its own font
- [UTY-0203. Emoji and unusual characters have a fallback font](../catalog/ui/typography.md#02-text-with-diacritics-special-characters): text entered by users
- [DUC-0101. Text with diacritics is saved and shown correctly](../catalog/data/text_unicode.md#01-vietnamese-with-diacritics): P0, text from data
- [DUC-0201. Single and combined emoji](../catalog/data/text_unicode.md#02-emoji): text entered by users
- [DUC-0202. Truncating text that has emoji](../catalog/data/text_unicode.md#02-emoji): text truncated with "…" that has an emoji near the cut
- [SIV-0101. A script / HTML string is shown as text](../catalog/security/input_validation.md#01-injection): P0, text entered by users

## 5. Languages, numbers, dates and times

- [UTX-0401. No untranslated text is left](../catalog/ui/text_content.md#04-text-in-each-language): apps with several languages
- [UTX-0403. Long translated text does not break the layout](../catalog/ui/text_content.md#04-text-in-each-language): apps with several languages
- [UTX-0501. Numbers and money are in the correct format](../catalog/ui/text_content.md#05-numbers-dates-units-in-text): text with numbers, money
- [UTX-0503. Dates and times are in the correct format and time zone](../catalog/ui/text_content.md#05-numbers-dates-units-in-text): text with dates and times

## 6. Color, display mode, system font size

- [UCO-0101. Colors are the same as in the design](../catalog/ui/color.md#01-colors-as-designed-right-for-their-role)
- [UCO-0201. No hard-coded colors are left in dark mode](../catalog/ui/color.md#02-light-and-dark-mode): both the text and the background change with dark mode
- [UAC-0401. Text has enough contrast](../catalog/ui/accessibility.md#04-color-contrast): including text on top of images
- [UTY-0104. Text follows the system font size](../catalog/ui/typography.md#01-font-size-weight): per "Follows the system font size" above
- [UAC-0301. Largest system font size](../catalog/ui/accessibility.md#03-font-size-zoom-content-reflow)
- [UAC-0302. Zooming in to 200% on the web](../catalog/ui/accessibility.md#03-font-size-zoom-content-reflow): web
- [UAC-0304. Wider line and letter spacing does not break the layout](../catalog/ui/accessibility.md#03-font-size-zoom-content-reflow): web

## 7. Screen reader

- [UAC-0102. The screen reader reads the correct role](../catalog/ui/accessibility.md#01-screen-reader-name-role-state): a title is read as "heading"
- [UAC-0201. The reading order makes sense](../catalog/ui/accessibility.md#02-screen-reader-order-messages-actions): a label and its value are read one right after the other

## 8. Web

- [UTY-0301. The layout does not jump when a web font finishes loading](../catalog/ui/typography.md#03-fonts-on-the-web): a font loaded from the network
- [UTY-0302. No text is missing while the font has not loaded](../catalog/ui/typography.md#03-fonts-on-the-web): a font loaded from the network
- [UTY-0303. The web font is the same as in the app](../catalog/ui/typography.md#03-fonts-on-the-web): a project with both a web version and an app

## Cases of its own

None yet. Every case needed is already in the library; add a missing case to its subgroup file in `catalog/` first (with a new code), then link to it above.

## Not applicable

- Function (F): text does not run any action; whether the data is right or wrong is checked on the detail and list screens (FDT-0101, FLS-0102).
- Tap, swipe, drag (ITA, ISW, IDR): plain text does not respond to gestures; tappable text is listed under the variants.
- Button labels, text in input fields, error messages: belong to [Button](button.md), [Input](input.md).
- Performance (P), Reliability (R): no cases of their own for text.
- Security (S): apart from SIV-0101, partial masking of sensitive data (SSD-0101) is checked on the screen that has that data.
- Compatibility (C): no cases of its own for text; re-run as listed under "Re-run on the device matrix" in the Compatibility files.

## Notes for variants

Cases that apply to one variant only. There are no variant files yet; a variant file inherits this checklist, then adds or removes cases.

- Selectable text (`SelectableText`): add ICP-0103, ICP-0104, ILP-0104, IPT-0203 (web).
- Text with links, @names, #tags: add ITA-0101, ITA-0201, ILP-0105, IFC-0205 (web), DUC-0304, SIV-0103.
- Formatted text (bold, italic, Markdown): add DUC-0204, DUC-0304, SIV-0103.
- Counts (likes, comments): add UTX-0303, UTX-0502, DIT-0102.
- Relative time ("5 minutes ago"): add DTZ-0404, DTZ-0301.
- Very long content (posts, terms): add DLG-0201.
- Text from the server that depends on the language: add UTX-0402.
- Text in foreign languages, right-to-left text: add UTY-0204, DUC-0302, CLC-0105.

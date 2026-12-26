# Language and region

*English* · [Tiếng Việt](../../../vi/testcase/catalog/compatibility/locale.md)

Aspect: Compatibility (C) · Code: CLC · Related: UTX-04 (text in each language), UTY-0204 (text in other languages), DFM-04 (money, numbers), DTZ-0305 (12 / 24-hour time), FPU-0202 (notifications in the right language)
Checks what is specific to a language and a region: changing the language in the app and on the device, a language that is not supported yet, formats by region, right-to-left writing.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Choosing the language |
| 02 | Formats by region |

## 01. Choosing the language

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CLC-0101 | Changing the language in the app | An app with several languages | 1. Change the language in the app's settings 2. Look at the screens 3. Force-quit the app and reopen it | All text changes at once, without reopening the app; after the app is reopened, it is still in the chosen language | P1 | All | Manual, Widget | |
| CLC-0102 | The default language follows the device | A new install; the device is set to a language the app supports | 1. Open the app | The app uses the language of the device (as designed) | P2 | All | Manual | |
| CLC-0103 | The device is set to a language the app does not support yet | The device is set to French, which the app does not have | 1. Open the app | The fallback language is used (as designed), with no mix of two languages | P2 | All | Manual | |
| CLC-0104 | Every language is fully translated | The app has a list of languages | 1. Check that the translation file has all the keys for each language | No missing keys; no extra keys | P1 | All | Widget, Tool | |
| CLC-0105 | Right-to-left writing (if supported) | Arabic / Hebrew | 1. Change the language 2. Browse the app | The layout is mirrored correctly; icons that have a direction are mirrored; digits and Latin text inside a sentence are not reversed | P3 | All | Manual | W3C Internationalization |
| CLC-0106 | Content entered by users does not change with the language | An app with several languages that already has names and posts | 1. Change the app language | The app's labels change; proper names and content entered by users stay the same | P2 | All | Manual | Exception |

## 02. Formats by region

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CLC-0201 | Numbers and money by region | The device region is changed (Vietnam, US, Germany); the app shows numbers by the device region | 1. View a large number, a decimal number, an amount of money | The separators are correct for the region of the device | P2 | All | Manual | Unicode CLDR |
| CLC-0202 | Dates by region | The device region is changed (Vietnam, US, Germany); the app shows dates by the device region | 1. View a date | The order of day / month / year is correct for the region of the device | P2 | All | Manual | |
| CLC-0203 | Plurals by language | A language with plural rules (English, Russian) | 1. View a counter at 0, 1, 2, 5 | The correct singular / plural form | P3 | All | Manual | Unicode CLDR – plural rules |
| CLC-0204 | The region affects the content | A feature that depends on the region (price, content, legal) | 1. Change the region of the account / device | The content for the region is as designed | P3 | All | Manual | |
| CLC-0205 | Numbers and money when the app uses one format | The device region is changed (Vietnam, US, Germany); the app uses a single format for numbers and money | 1. View a large number, a decimal number, an amount of money | The separators follow the app's format and do not change with the device region | P2 | All | Manual | Related: CLC-0201 |
| CLC-0206 | Dates when the app uses one format | The device region is changed (Vietnam, US, Germany); the app uses a single date format | 1. View a date | The order of day / month / year follows the app's format and does not change with the device region | P2 | All | Manual | Related: CLC-0202 |

## Re-run on the device matrix

Re-run in each language the app supports (and at least one language with long text, such as German, if there is one):
- UTX-0401, UTX-0403 (no untranslated text left, long text does not break the layout)
- UTY-0204 (fonts for other languages)
- UER-0303, FPU-0202 (errors and notifications in the right language)

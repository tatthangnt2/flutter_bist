# Input validation

*English* · [Tiếng Việt](../../../vi/testcase/catalog/security/input_validation.md)

Aspect: Security (S) · Code: SIV · Related: DVL (valid values), DMD-0203 (wrong file extension), DUC-03 (unusual characters), FSE-0203 (special characters in the search term), INV-04 (deep links)
Checks that malicious input does no harm: script / HTML strings, SQL strings, file paths, files with a fake type, deep links with unexpected parameters, content in a WebView.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Test only on a DEV server. Test data: Big List of Naughty Strings (the injection part).

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Injection |
| 02 | Paths, files |
| 03 | Links, WebView |

## 01. Injection

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SIV-0101 | A script / HTML string is shown as text | A field whose content is shown to other users (name, post, comment) | 1. Enter `<script>alert(1)</script>`, `<img src=x onerror=…>` 2. View it in the app, on the web, in an email | It is shown unchanged as text and does not run | P0 | All | Manual | OWASP WSTG – XSS |
| SIV-0102 | An SQL string does not cause a server error | A search field, a text field | 1. Enter `' OR 1=1 --`, `"; DROP …` | It is searched for / saved as ordinary text; no 500 error, no data is exposed | P0 | All | Manual | OWASP WSTG – SQL injection |
| SIV-0103 | Formatting / Markdown cannot be used to insert a malicious link | An editor that supports links and Markdown | 1. Insert a `javascript:` link | The link is removed / does not run | P1 | All | Manual | |
| SIV-0104 | Strings injected into an exported file | Data that starts with `=`, `+`, `-`, `@` | 1. Export to Excel / CSV 2. Open the file | The cell shows text and does not run a formula | P2 | All | Manual | OWASP – CSV injection; related: DIE |

## 02. Paths, files

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SIV-0201 | A file path with `../` is rejected | An API that takes a path to download / read a file | 1. Send a path with `../` (DEV) | Rejected; files outside the allowed folder cannot be read | P0 | All | Expert | |
| SIV-0202 | The real content of an uploaded file is checked | A file whose extension was changed (a script renamed to .jpg) | 1. Upload it 2. Open the file link | Rejected; or returned with a safe content type and does not run | P1 | All | Expert | Related: DMD-0203 |
| SIV-0203 | A file name with special characters | A file name that contains `../`, control characters | 1. Upload the file | The name is cleaned, and nothing is written outside the folder | P1 | All | Expert | |
| SIV-0204 | An image that contains location metadata | An image with GPS data | 1. Upload it as a public image 2. Download it | The location metadata has been removed (as designed) | P2 | All | Manual | Related: SPV |

## 03. Links, WebView

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SIV-0301 | A deep link with unexpected parameters | An app that accepts deep links | 1. Open deep links with wrong parameters, with parameters that are too long, with parameters that contain a script | No crash; screens that are not allowed do not open | P1 | Android, iOS | Real device | |
| SIV-0302 | A WebView opens only trusted sources | A WebView screen | 1. In the WebView, tap a link that leads to an unknown site | It opens in the external browser / is blocked (as designed); an unknown site cannot call the app's JavaScript bridge | P1 | Android, iOS | Expert | OWASP MASVS PLATFORM |
| SIV-0303 | A malicious QR code | A feature that scans QR codes | 1. Scan a QR code that contains an unknown link / a script | The content is shown, and the app asks before opening it; it does not run by itself | P2 | Android, iOS | Real device | |

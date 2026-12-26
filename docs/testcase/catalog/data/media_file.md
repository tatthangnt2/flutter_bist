# Files, images, audio, video

*English* · [Tiếng Việt](../../../vi/testcase/catalog/data/media_file.md)

Aspect: Data (D) · Code: DMD · Related: INU (choosing photos and files), DBV-04 (size), DCV-03 (format conversion), UIC (showing images), SIV-0202 (files with a fake type)
Checks file data: allowed types, corrupted files, 0-byte files, special formats, file information (name, size, duration) that is correct after saving, files that open on every platform.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | File types |
| 02 | Abnormal files |
| 03 | File information, opening files |

## 01. File types

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DMD-0101 | Allowed file types are accepted | A list of allowed file types | 1. Upload each type | All of them are accepted | P1 | All | Manual | |
| DMD-0102 | File types that are not allowed are rejected | A list of allowed file types | 1. Upload a type that is not allowed | A clear message says which types are allowed | P1 | All | Manual | |

## 02. Abnormal files

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DMD-0201 | A corrupted file | A file with corrupted content but the correct extension | 1. Upload / open it | A message says it cannot be read; no crash | P1 | All | Manual | |
| DMD-0203 | A file extension that does not match the content | The file's extension was changed (e.g. `.exe` to `.jpg`) | 1. Upload it | Rejected (the real content is checked) | P1 | All | Manual | Related: SIV-0202 |
| DMD-0204 | Unusual file names | File names: very long, with diacritics, with special characters, without an extension | 1. Upload the file 2. View it, download it | The name is shown correctly (truncated with "…" if it is long); the downloaded file has the correct name | P2 | All | Manual | |
| DMD-0205 | A very long video, a very large image | As in DBV-04, UIC-0301 | 1. Choose it | Handled correctly; the app does not hang | P2 | All | Manual | |

## 03. File information, opening files

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DMD-0301 | File size and duration are shown correctly | A file that was sent / a draft with a file | 1. View the file information, reopen the draft | The size and duration are correct and do not become 0 | P2 | All | Manual | |
| DMD-0302 | A sent file opens on every platform | A file sent from iOS and opened on Android / the web, and the other way around | 1. Open it | It can be opened / played / downloaded | P1 | All | Manual | |
| DMD-0303 | Downloading a file to the device | A download button | 1. Download the file 2. Open it with another app | It is saved in the right place and can be opened | P2 | All | Real device | Related: DIE-0206 |
| DMD-0304 | Previewing a file | A PDF file, an Office file, an image | 1. Tap the file | The content of the file can be viewed, with no error | P2 | All | Manual | |

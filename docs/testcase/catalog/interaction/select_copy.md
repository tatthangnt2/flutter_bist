# Selecting, copying and pasting text

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/select_copy.md)

Aspect: Interaction (I) · Code: ICP · Related: ILP-0104 (long-pressing text), IIP-0202 (pasting text that is too long), DUC (Unicode), SSD (sensitive data)
Checks selecting, copying, cutting, pasting and sharing text: in text fields and in read-only content; pasting special content; blocking the copying of sensitive data.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Selecting text |
| 02 | Copying, cutting, pasting |
| 03 | Pasting special content |
| 04 | Blocking copying |

## 01. Selecting text

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ICP-0101 | Selecting text in a text field | A field with text | 1. Long-press / double-tap a word 2. Drag the handles | The selection is correct, and the handles can be dragged; the text selection menu appears | P1 | All | Manual | |
| ICP-0102 | Selecting all the text in a field | A field with long text | 1. Choose "Select all" / press Ctrl+A | All the text in the field is selected (not the whole page) | P2 | All | Manual | |
| ICP-0103 | Selecting text in read-only content | The content of a post or message that allows selection | 1. Long-press | The text can be selected (as designed); content that does not allow selection is not highlighted | P2 | All | Manual | |
| ICP-0104 | The text selection menu is not covered and is in the right place | Text is being selected near the edge / near the keyboard | 1. Select text at the top of the screen, at the bottom, and close to the left and right edges | The whole menu is visible; it is not covered and does not cover the selected text | P2 | All | Manual | |
| ICP-0105 | Tapping outside clears the selection | Text is selected and the copy menu is showing | 1. Tap somewhere else | The selection and the menu disappear; the text does not change | P3 | All | Manual | |

## 02. Copying, cutting, pasting

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ICP-0201 | Copying text, then pasting it | Text to copy, another field to paste into | 1. Copy 2. Paste into another field / another app | The pasted text is correct and complete, with the correct Vietnamese diacritics | P1 | All | Manual | Related: DUC |
| ICP-0202 | Cutting text | A field with text | 1. Select 2. Cut 3. Paste somewhere else | The text is gone from the old field and appears in the new place | P2 | All | Manual | |
| ICP-0203 | Pasting replaces the selection | A field with text, part of it selected | 1. Paste | The selection is replaced by the pasted text | P2 | All | Manual | |
| ICP-0204 | The app's "Copy" button | A copy button (code, link, account number) | 1. Tap it 2. Paste somewhere else | The correct value is copied; a "Copied" message appears | P1 | All | Manual | Related: UFB |
| ICP-0205 | iOS asks for permission to paste | iOS 16+, an app that reads the clipboard | 1. Paste with the app's button | The system dialog that asks to allow pasting appears; if it is denied, there is no error | P3 | iOS | Real device | |

## 03. Pasting special content

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ICP-0301 | Pasting formatted text | An editor field that supports formatting; text with bold, italic, links and color copied from the web / Word | 1. Paste it into the field | The formatting that the field supports is kept (bold, italic, links) and unsupported formatting is dropped; no strange characters appear | P2 | All | Manual | |
| ICP-0303 | Pasting several lines into a single-line field | Text with several lines has been copied | 1. Paste it into a single-line field | The line breaks are dropped / replaced with spaces, as designed | P2 | All | Manual | |
| ICP-0304 | Pasting an image or file | The clipboard has an image | 1. Paste it into the message / post composer | The image is accepted as an attachment (if supported), or nothing happens; no error | P2 | All | Manual | Related: DMD |
| ICP-0305 | Pasting an OTP code | An OTP code has been copied | 1. Paste it into an OTP input made of several fields | The code fills all the fields | P2 | All | Manual | Related: IIP-0703 |
| ICP-0306 | Pasting formatted text into a plain text field | A plain text field with no formatting support; text with bold, italic, links and color copied from the web / Word | 1. Paste it into the field | Only the plain text is accepted, without formatting; no strange characters appear | P2 | All | Manual | Related: ICP-0301 |

## 04. Blocking copying

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ICP-0401 | Text in a password field cannot be copied | A password field with text | 1. Try to select and copy | It cannot be copied | P1 | All | Manual | Related: SSD |
| ICP-0402 | Copying sensitive content is blocked as designed | A screen with a recovery key or secret code | 1. Try to copy | As designed (blocked, or copying is allowed with a warning and the clipboard is cleared after a while); if the project has not recorded its choice, the result is "not tested" | P2 | All | Manual | Related: SSD |

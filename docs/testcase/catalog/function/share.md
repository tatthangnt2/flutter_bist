# Sharing

*English* · [Tiếng Việt](../../../vi/testcase/catalog/function/share.md)

Aspect: Function (F) · Code: FSH · Related: INU-0401 (system share sheet), INV-04 (opening shared links), SAZ (private content), ICP-0204 (copying a link)
Checks sharing content outside the app and opening shared links: correct content and link; options that fit the type of content; opening a link on a computer; private content. Opening a link in the app or when the app is not installed is in INV-04.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Sharing outside the app |
| 02 | Opening shared links |

## 01. Sharing outside the app

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FSH-0101 | The shared content and link are correct | A share button | 1. Share through an app (messaging, social network) | The content and link are correct; the link preview (title, image) is correct | P1 | All | Real device | |
| FSH-0102 | The share options fit the type of content | Sharing a photo, a video, a text post | 1. Open the share menu of each type | Only the options that apply are there (no "Save photo" for a video) | P2 | All | Manual | |
| FSH-0104 | Sharing private content | Private content / a private group that the app allows sharing; an account that has no permission to view it | 1. Share the content 2. Open what was shared with the account that has no permission | People without permission cannot view the content | P1 | All | Manual | Related: SAZ |
| FSH-0106 | Receiving content shared from another app | The app accepts shared content (photos, links) | 1. Share to the app from another app | The correct compose screen opens with the received content | P2 | Android, iOS | Real device | |

## 02. Opening shared links

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FSH-0203 | Opening a shared link on a computer | A browser on a computer | 1. Open the link | The web page shows the correct content | P1 | Web | Manual | |

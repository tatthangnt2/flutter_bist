# Responsive layout

*English* · [Tiếng Việt](../../../vi/testcase/catalog/ui/responsive.md)

Aspect: UI (U) · Code: URE · Related: CSZ (screen sizes, split screen), COR (rotation), ULY (layout), UAC-0303 (320 px width)
Checks how the layout changes with the window size: small phone, large phone, tablet, computer; resizing the window while the app is in use. Cases that run on specific devices / operating systems are in `compatibility/screen_size.md`.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | By window size class |
| 02 | Resizing while in use |

## 01. By window size class

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| URE-0101 | Narrow screen (under 600 dp) | A phone / a narrow window | 1. Go through the main screens | One column, nothing cut off, no unexpected horizontal scrolling | P0 | All | Manual, Widget | Material 3 – Window size classes |
| URE-0102 | The narrowest supported screen (320–360 px) | A window 320–360 px wide | 1. Go through the screens | Buttons and text do not overflow; the filter bar / tabs can be scrolled | P1 | All | Manual, Widget | Related: UAC-0303 |
| URE-0103 | Medium screen (600–840 dp) | A tablet in portrait / a medium window | 1. Go through the screens | The layout is as designed for the medium size (e.g. two columns, side navigation bar) | P2 | All | Manual | |
| URE-0104 | Wide screen (over 840 dp) | A tablet in landscape / a computer | 1. Go through the screens | The content does not stretch too wide; it uses the space (several columns) as designed; nothing is missing on the right side | P1 | All | Manual | |
| URE-0105 | The same features at every size | Every size | 1. Compare the features available at the small and large sizes | No feature is lost when the size changes (only the arrangement changes) | P1 | All | Manual | |

## 02. Resizing while in use

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| URE-0201 | Resizing the web window by dragging | Web, on a computer | 1. Drag the window gradually narrower, then gradually wider | The layout changes smoothly from one size class to the next and does not break at the breakpoints | P1 | Web | Manual | |
| URE-0202 | Resizing does not lose the data being entered | Data is being entered / a dialog is open | 1. Resize the window / split the screen | The data and the state are unchanged | P1 | All | Manual | Related: RRS |
| URE-0203 | Resizing keeps the screen being viewed | On a detail screen (two-column layout on a wide screen) | 1. Narrow the window to one column | The same content is still showing, and Back behaves sensibly | P2 | All | Manual | |
| URE-0204 | Split screen, Slide Over, Stage Manager | A tablet | 1. Open the app in split screen at different sizes | The layout follows the real size of the window, not the type of device | P2 | Android, iOS | Real device | Related: CSZ |

# Layout, alignment, safe area

*English* · [Tiếng Việt](../../../vi/testcase/catalog/ui/layout.md)

Aspect: UI (U) · Code: ULY · Related: USZ (size), URE (screen sizes), UTX (long text), CSZ (screen sizes), COR (rotation)
Checks the position and order of components: as designed, aligned, not overlapping, not covered by system areas, not overflowing their container.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | As designed, aligned |
| 02 | Safe area, system bars |
| 03 | Overlap, covered content, overflow |

## 01. As designed, aligned

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ULY-0101 | The layout is the same as in the design | The design is available | 1. Compare the position, order and alignment of the components | As designed | P1 | All | Manual | |
| ULY-0102 | Components in the same row are aligned | A row with several components (icon, text, button) | 1. Look at the vertical and horizontal alignment | Aligned as designed (centered / on the text baseline) | P2 | All | Manual | |
| ULY-0103 | The layout is consistent across screens of the same kind | Several list / detail screens | 1. Compare them | The title and the primary button are in the same position, and the margins are the same | P2 | All | Manual | |
| ULY-0104 | The layout does not jump when loading finishes | A screen that loads data / images / fonts | 1. Open the screen on a slow network | Components do not suddenly change position | P2 | All | Manual | Related: ULD-0201 |

## 02. Safe area, system bars

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ULY-0201 | Nothing is covered by the notch, Dynamic Island or punch-hole camera | A device with a notch / Dynamic Island / punch-hole camera | 1. Look at the top of the screen in portrait and in landscape | Content and buttons are inside the safe area | P1 | Android, iOS | Real device | Apple HIG – Layout; related: CDV |
| ULY-0202 | Nothing is covered by the home indicator or the navigation bar | A device with a home indicator / navigation bar | 1. Look at the bottom of the screen, scroll to the end | The last button and the bottom bar are not covered | P1 | Android, iOS | Real device | Related: ISG-0203 |
| ULY-0203 | Edge-to-edge display is correct (Android 15+) | Android 15+ | 1. Look at the screens | The background extends edge to edge; no content is under the status / navigation bar | P1 | Android 15+ | Real device | Android Core app quality |
| ULY-0204 | The status bar color fits the background | A screen with a light / dark / image background | 1. Look at the status bar icons | The icons are readable (light on a dark background, dark on a light background) | P2 | Android, iOS | Manual | Related: UCO |

## 03. Overlap, covered content, overflow

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ULY-0301 | Components do not overlap | Long data, enlarged text | 1. Use the longest data 2. Look at the screens | No overlap | P1 | All | Manual | |
| ULY-0302 | Floating buttons do not cover information | A screen with a floating button / floating layer (Back, ⋯, create button) | 1. Scroll and look at the information under the button | The button does not cover important information | P1 | All | Manual | |
| ULY-0303 | Content does not overflow its container | A block with a border / rounded corners | 1. Use large content (an image, long text) | The content is clipped to the container and is not drawn outside it | P2 | All | Manual | |
| ULY-0304 | No layout overflow warning | A debug build / widget test | 1. Open the screens at a small size | No yellow and black layout overflow stripes | P1 | All | Widget | |
| ULY-0305 | Messages and labels show in the correct position | A screen with short messages and status labels | 1. Trigger the message | They show in the designed position, not shifted | P2 | All | Manual | Related: UFB |

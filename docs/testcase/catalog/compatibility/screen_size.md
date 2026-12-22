# Screen sizes, split screen, foldables

*English* · [Tiếng Việt](../../../vi/testcase/catalog/compatibility/screen_size.md)

Aspect: Compatibility (C) · Code: CSZ · Related: URE (layout by size class), ISC-07 (scrolling by screen size), CDV (devices), COR (rotation)
Checks the app on real screen sizes: the smallest and the largest phone, tablets, split screen, foldables. General layout cases by size class are in `ui/responsive.md`.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Phone and tablet screen sizes |
| 02 | Split screen, foldables |

## 01. Phone and tablet screen sizes

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CSZ-0101 | The smallest supported phone | iPhone SE / a 360 dp Android phone | 1. Go through all the main screens | No content is cut off, every button can be tapped (as in URE-0102) | P1 | Android, iOS | Manual | |
| CSZ-0102 | The largest phone | iPhone Pro Max / an Android phone with a large screen | 1. Go through the screens | The layout does not look strangely empty, and the buttons are within reach | P2 | Android, iOS | Manual | |
| CSZ-0103 | Tablets in portrait and landscape | iPad mini, iPad Pro 13, an Android tablet | 1. Go through the screens in portrait and in landscape | The layout follows the size (as in URE-0103, URE-0104), no content is missing | P1 | Android, iOS | Manual | |
| CSZ-0104 | The web at emulated device sizes | A browser in device emulation mode | 1. Choose each common size | At each device size: no content is cut off, every button can be clicked, the layout fits the size | P2 | Web | Manual | |

## 02. Split screen, foldables

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CSZ-0201 | Split screen | iPad Split View / Android split screen | 1. Open the app in split screen, change the ratio | The layout follows the real size of the window, no data is lost (as in URE-0204) | P2 | Android, iOS | Real device | |
| CSZ-0202 | Slide Over, floating window | iPad / Android floating window | 1. Open the app in a small window | It can be used as on a narrow screen | P3 | Android, iOS | Real device | |
| CSZ-0203 | Stage Manager, free resizing | iPad / Android tablet | 1. Drag to resize the window | The layout changes with the real size of the window while dragging and does not break at the breakpoints; the data being entered is still there | P3 | Android, iOS | Real device | |
| CSZ-0204 | Folding / unfolding a foldable while in use | A foldable | 1. While entering data, fold / unfold the device | The layout changes with the screen, the data is still there | P3 | Android | Real device | Related: RRS-0204 |

## Re-run on the device matrix

Re-run on the smallest phone, the largest phone, a tablet in portrait / landscape, split screen:
- URE-0101, URE-0102, URE-0103, URE-0104 (layout by size class)
- ISC-0701 (scrolling to every button on a small screen)
- UDG-0601, UDG-0602 (dialogs on a wide / small screen)

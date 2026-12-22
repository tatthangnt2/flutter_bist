# Resolution, pixel density, zoom

*English* · [Tiếng Việt](../../../vi/testcase/catalog/compatibility/density.md)

Aspect: Compatibility (C) · Code: CDP · Related: UIC-0102 (sharp images), IPT-0102 (scroll wheel when zoomed in), UAC-0302 (200% zoom on the web)
Checks what is specific to pixel density and the zoom level of the screen: low / high density screens, the display zoom of the operating system, Windows scaling, browser zoom.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Pixel density |
| 02 | Zoom of the operating system and the browser |

## 01. Pixel density

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CDP-0101 | Low-density screen | A low-density Android device (mdpi / hdpi), a 1x computer display | 1. Go through the screens with images, icons and thin lines | 1 px lines do not disappear / blur; images are not shrunk too much | P3 | Android, Web | Manual | |
| CDP-0102 | Very high-density screen | A 3x / 4x device | 1. Go through the screens | Images use a version with a suitable resolution and are not blurry; no image loads a version larger than necessary | P2 | Android, iOS | Real device | Related: PNW |
| CDP-0103 | External display with a different density | A computer connected to two displays with different densities / an iPad connected to an external display | 1. Drag the web / app window to the other display | It is shown sharply and at the correct size on the new display | P3 | Web, iOS | Manual | |

## 02. Zoom of the operating system and the browser

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CDP-0201 | Display scale of 125%, 150% on Windows | A Windows computer with its display scale set to 125% / 150% | 1. Open the web app 2. Tap / click, scroll with the scroll wheel, drag | The click position and the scrolled area match where the pointer is; text and images are not blurry | P1 | Web | Manual | |
| CDP-0202 | Display zoom on a phone | iOS Display Zoom / a large Display size on Android | 1. Set the highest zoom level 2. Go through the main screens | The layout is like that of a device with a narrower screen; no content is cut off, buttons can be tapped | P2 | Android, iOS | Manual | |
| CDP-0203 | Several browser zoom levels | The browser is zoomed to 50%, 90%, 110%, 175% | 1. Go through the screens; click, drag a slider | The layout, click position and dragging are correct at every level | P2 | Web | Manual | |
| CDP-0204 | Changing the zoom level while the page is open | The web app is open | 1. Press Ctrl + / Ctrl − | The page is laid out again at once, and the click position is not shifted | P3 | Web | Manual | |

## Re-run on the device matrix

Re-run the cases below on a low-density screen, a high-density screen and a Windows computer scaled to 125%:
- UIC-0102 (sharp images), UIC-0504 (icon contrast)
- IPT-0101, IPT-0102, IPT-0103 (scrolling with the scroll wheel, trackpad)
- UAC-0302 (200% zoom on the web)

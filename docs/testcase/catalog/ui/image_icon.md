# Images and icons

*English* · [Tiếng Việt](../../../vi/testcase/catalog/ui/image_icon.md)

Aspect: UI (U) · Code: UIC · Related: ULD (loading), DMD (image files), CDP (pixel density), UCO (color), UAC (accessibility), PME (memory)
Checks how images and icons are shown: the correct image, sharp, with the correct aspect ratio and crop; loading images, broken images, default images; consistent icons that have labels.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Images are shown correctly |
| 02 | Loading images, broken images, no image |
| 03 | Images with unusual data |
| 04 | Icons |
| 05 | Images and icons: display mode and accessibility |

## 01. Images are shown correctly

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UIC-0101 | The correct image is shown | A screen with images from data | 1. Compare the image shown with the source data | It is the image of that record; it is not mixed up with the image of another record (even when scrolling a list fast) | P0 | All | Manual | |
| UIC-0102 | Images are sharp on a high-density screen | A device with a high-density screen (Retina, 3x) | 1. Look at images and logos | The images are not blurry and not pixelated | P2 | All | Real device | Related: CDP |
| UIC-0103 | Images keep their aspect ratio | An image whose aspect ratio differs from its frame (portrait, landscape, square) | 1. Look at the image in its frame | The image is not distorted | P1 | All | Manual | |
| UIC-0104 | Images are cropped in a sensible way | An avatar or cover photo that is cropped to fit its frame | 1. Look at it with several kinds of original image | The main part (a face, the middle of the image) is inside the frame, as designed | P2 | All | Manual | |
| UIC-0105 | Images have the correct orientation | A phone photo that has rotation data (EXIF) | 1. Upload a photo taken in portrait / landscape 2. View it | The photo is shown in the correct orientation | P1 | All | Manual | Related: DMD |
| UIC-0106 | Viewing an image zoomed in | An image that can be opened in full view | 1. Tap the image 2. Zoom in | A version that is sharp enough opens; it can be zoomed and dragged; closing it goes back to the same place | P2 | All | Manual | Related: IPN |

## 02. Loading images, broken images, no image

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UIC-0201 | A loading image has a placeholder | Slow network | 1. Open a screen with images | A background / a blurred image holds the space at the correct aspect ratio; the layout does not jump when the image arrives | P2 | All | Manual | Related: ULD-0202 |
| UIC-0202 | A broken image has a fallback image | The image URL is broken / the image was deleted | 1. Open a record with a broken image | A fallback image / error icon is shown; no blank white frame, no crash | P1 | All | Manual, Widget | |
| UIC-0203 | Default avatar | The user has not set an avatar | 1. Look at the avatar | A default image / the first letter of the name is shown, as designed | P1 | All | Manual | |
| UIC-0204 | Losing the connection while an image is loading | An image is loading | 1. Turn the network off 2. Turn it back on | The image shows an error / a placeholder; when back online, it continues loading (as designed) | P2 | All | Manual | Related: RNW |
| UIC-0205 | An image that has been loaded is not loaded again | The image has been viewed | 1. Leave the screen 2. Go back to it | The image appears at once from the cache | P2 | All | Manual | Related: DCH, PNW |

## 03. Images with unusual data

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UIC-0301 | Very large image | An image with a very high resolution (e.g. 8000 px) | 1. Open a screen with the image | The image is shown, the app does not hang, and memory use does not rise too much | P1 | All | Manual | Related: PME, DMD |
| UIC-0302 | Very small image | A very small image (e.g. 20 px) in a large frame | 1. View it | Shown as designed (centered / enlarged), and the layout does not break | P3 | All | Manual | |
| UIC-0303 | Images in special formats | HEIC, WebP, animated GIF and transparent PNG images | 1. View each type | Shown correctly; the GIF plays (as designed); a transparent background does not turn black | P2 | All | Manual | Related: DMD |
| UIC-0304 | Fast scrolling in a list with many images | A long list with images | 1. Scroll up and down fast | Images do not jump into the wrong place; no visible stutter | P2 | All | Manual | Related: PSM |

## 04. Icons

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UIC-0401 | Icons are as designed | A screen with icons | 1. Compare them with the design | Correct shape, size and color | P2 | All | Manual | |
| UIC-0402 | Icons are consistent | Several screens use icons | 1. Compare icons with the same meaning across the screens | Same set, same weight; icons with the same meaning look the same | P2 | All | Manual | |
| UIC-0403 | Icons are not covered and do not overlap | An icon on an image or next to text | 1. View it with long data / light and dark images | The icon can be seen clearly, is not covered, and does not cover information | P1 | All | Manual | |
| UIC-0404 | Directional icons are mirrored correctly | A right-to-left language (if supported) | 1. Change the language | The back / forward arrows are mirrored correctly; icons without a direction stay the same | P3 | All | Manual | Related: CLC |
| UIC-0405 | Badge on an icon | An icon with a number / dot badge | 1. Have 1, 99 and more than 99 items 2. Read them all | The correct number / "99+" / a dot is shown according to the settings; it goes away once they are read | P2 | All | Manual | |

## 05. Display mode and accessibility

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UIC-0501 | Images and icons in dark mode | Dark mode | 1. Look at logos, icons and illustrations | They can be seen clearly, with enough contrast; a logo with a transparent background does not disappear | P2 | All | Manual | Related: UCO |
| UIC-0502 | Icon-only buttons have a label | VoiceOver / TalkBack is on | 1. Move to an icon-only button | A clear label is read (e.g. "Close", "Search"), not the name of the image file | P1 | All | Real device | WCAG 1.1.1; related: UAC |
| UIC-0503 | Images have alt text, and decorative images are skipped | The screen reader is on | 1. Go through content images and decorative images | Content images have a description; decorative images are skipped | P2 | All | Real device | WCAG 1.1.1 |
| UIC-0504 | Icons have enough contrast | An icon that carries information | 1. Measure the contrast with the background | At least 3:1 | P2 | All | Tool | WCAG 1.4.11 |

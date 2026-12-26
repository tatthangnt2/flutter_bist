# Image: images shown on the screen

*English* · [Tiếng Việt](../../vi/testcase/components/image.md)

Use when: a screen has images from data or images built into the app (post images, avatars, cover photos, illustrations); a build changes the way images are loaded, compressed or cached.

Platform: Android, iOS, Web · Real device needed for: the cases marked "Real device" (high-density screen, screen reader; two-finger pinch in a variant)

Corresponds to: Flutter `Image`, `CachedNetworkImage`; web `<img>`, `<picture>`. A project that uses this checklist also records `Class:` and `Code file:` of its shared image component.

This checklist has only the cases common to every image. Each line links to the cluster that holds the case in the library; find the case row by its code, and do not copy the case text here.

## Design points to record before testing

Record the points below before testing; a case that says "as designed" is checked against them.

- Image source: <loaded from the network | built into the app | file on the device>
- Frame aspect ratio: <1:1 | 16:9 | same as the original image | …>
- Image ratio differs from the frame: <cropped to fill the frame | scaled to fit the frame>
- Loading: <background block | blurred image | skeleton | spinner>
- Broken image, no image: <fallback image | error icon | first letter | hidden>
- Supported image types: <JPG | PNG | HEIC | WebP | animated GIF>
- Meaning: <content image, with a description | decorative image>

## 1. Shown correctly

- [UIC-0101. The correct image is shown](../catalog/ui/image_icon.md#01-images-are-shown-correctly): P0, run it for every image from data
- [UIC-0102. Images are sharp on a high-density screen](../catalog/ui/image_icon.md#01-images-are-shown-correctly)
- [UIC-0103. Images keep their aspect ratio](../catalog/ui/image_icon.md#01-images-are-shown-correctly): per "Image ratio differs from the frame" above
- [UIC-0104. Images are cropped in a sensible way](../catalog/ui/image_icon.md#01-images-are-shown-correctly): only if the design crops the image
- [UIC-0105. Images have the correct orientation](../catalog/ui/image_icon.md#01-images-are-shown-correctly): photos taken by users
- [USZ-0104. Images and cards keep their aspect ratio](../catalog/ui/size_spacing.md#01-component-size)

## 2. Loading

- [UIC-0201. A loading image has a placeholder](../catalog/ui/image_icon.md#02-loading-images-broken-images-no-image): per "Loading" above
- [ULD-0202. Images that load gradually have a placeholder](../catalog/ui/loading.md#02-skeleton-loading-in-parts): a screen with many images
- [UIC-0205. An image that has been loaded is not loaded again](../catalog/ui/image_icon.md#02-loading-images-broken-images-no-image)

## 3. Error, no image

- [UIC-0202. A broken image has a fallback image](../catalog/ui/image_icon.md#02-loading-images-broken-images-no-image): per "Broken image, no image" above
- [UIC-0204. Losing the connection while an image is loading](../catalog/ui/image_icon.md#02-loading-images-broken-images-no-image)
- [DCH-0104. The cache while offline](../catalog/data/cache.md#01-cached-data-and-refreshing): images viewed before the connection was lost
- [DCH-0105. An image changes but its URL stays the same](../catalog/data/cache.md#01-cached-data-and-refreshing): images that can be replaced while the URL stays the same

## 4. Unusual images

- [UIC-0301. Very large image](../catalog/ui/image_icon.md#03-images-with-unusual-data)
- [UIC-0302. Very small image](../catalog/ui/image_icon.md#03-images-with-unusual-data)
- [UIC-0303. Images in special formats](../catalog/ui/image_icon.md#03-images-with-unusual-data): per "Supported image types" above

## 5. Display mode, screen size

- [UIC-0501. Images and icons in dark mode](../catalog/ui/image_icon.md#05-display-mode-and-accessibility): illustrations, images with a transparent background
- [USZ-0304. Components on a wide screen do not stretch too far](../catalog/ui/size_spacing.md#03-size-when-the-content-changes): tablet, web on a wide screen

## 6. Screen reader

- [UIC-0503. Images have alt text, and decorative images are skipped](../catalog/ui/image_icon.md#05-display-mode-and-accessibility): per "Meaning" above

## 7. Performance

- [PLD-0201. Images are loaded in a suitable size](../catalog/performance/data_load.md#02-loading-images-loading-more)
- [PME-0102. Peak memory when viewing many large images](../catalog/performance/memory.md#01-usage-peak): a screen with many large images

## Cases of its own

None yet. Every case needed is already in the library; add a missing case to its subgroup file in `catalog/` first (with a new code), then link to it above.

## Not applicable

- Icons (UIC-04, UIC-0504): belong to [Icon](icon.md); the label of an icon-only button (UIC-0502): belongs to [Button](button.md).
- Choosing photos, taking photos, uploading photos (INU-01, INU-02, ULD-0301, DMD, DBV-04): belong to the photo posting flow, checked in the workflow.
- Compressing and resizing images before sending (DCV-0301, PPR-0101): checked in the workflow.
- Permission to view private images (SAZ-0204), the location stored in an image (SIV-0204): they depend on the data and the server, checked in the workflow.
- Tap, swipe, zoom in: a plain image is only for viewing; images that can be tapped or zoomed are listed under the variants.
- Compatibility (C): no cases of its own; re-run as listed under "Re-run on the device matrix" in the Compatibility files.

## Notes for variants

Cases that apply to one variant only. There are no variant files yet; a variant file inherits this checklist, then adds or removes cases.

- Image built into the app (`AssetImage`): drop group 2 (Loading), group 3 (Error, no image), UIC-0105, PLD-0201.
- Image from the network (`NetworkImage`): run the whole checklist; add PNW-0102 (images the app already has are not loaded again).
- Avatar: add UIC-0203.
- Tappable image (opens the details): add ITA-0101, ITA-0102, UAC-0101.
- Image that can be zoomed in: add UIC-0106, IPN-0101, IPN-0102, IPN-0103, IPN-0104, IPN-0105, IPN-0201, IPN-0303, IDB-0104; on the web, also add IPN-0304.
- Row of images that is swiped sideways: add ISW-0201, ISW-0202, IPN-0301, ISW-0403 (web), DLG-0203; if it loops, use ISW-0205 instead of ISW-0202.
- Images in a long list: add UIC-0304, PSM-0101.
- Animated image, carousel that plays by itself: add UAC-0604, UAN-0202.

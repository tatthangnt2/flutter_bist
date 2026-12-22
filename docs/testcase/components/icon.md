# Icon: icons on the screen

*English* · [Tiếng Việt](../../vi/testcase/components/icon.md)

Use when: a screen has icons (on buttons, next to text, for a state, in the tab bar); a build changes the icon set or the colors, or adds dark mode.

Platform: Android, iOS, Web · Real device needed for: the cases marked "Real device" (screen reader)

Corresponds to: Flutter `Icon`, `ImageIcon`; web `<svg>`, icon font. A project that uses this checklist also records `Class:` and `Code file:` of its shared icon component.

This checklist has only the cases common to every icon. Each line links to the cluster that holds the case in the library; find the case row by its code, and do not copy the case text here.

## Design points to record before testing

Record the points below before testing; a case that says "as designed" is checked against them.

- Icon set: <Material Symbols | SF Symbols | the project's own set>
- Style, weight: <outlined | filled | …>; when selected: <changes to filled | changes color>
- Size: <16 | 20 | 24 | …>
- Meaning: <carries information, must be read out | decorative>
- Has a badge: <number | dot | no>

## 1. Shown correctly

- [UIC-0401. Icons are as designed](../catalog/ui/image_icon.md#04-icons): per "Size", "Style, weight" above
- [UIC-0402. Icons are consistent](../catalog/ui/image_icon.md#04-icons): compare with the other screens that use the same icon
- [UIC-0403. Icons are not covered and do not overlap](../catalog/ui/image_icon.md#04-icons): an icon on an image or next to long text
- [ULY-0102. Components in the same row are aligned](../catalog/ui/layout.md#01-as-designed-aligned): an icon in the same row as text
- [USZ-0204. Spacing between text and icon, text and border](../catalog/ui/size_spacing.md#02-spacing-margins): an icon next to text

## 2. Color, display mode

- [UCO-0102. Colors are right for their role](../catalog/ui/color.md#01-colors-as-designed-right-for-their-role): warning, success and danger icons
- [UIC-0501. Images and icons in dark mode](../catalog/ui/image_icon.md#05-display-mode-and-accessibility)
- [UIC-0504. Icons have enough contrast](../catalog/ui/image_icon.md#05-display-mode-and-accessibility): an icon that carries information
- [UAC-0403. Information is not shown by color alone](../catalog/ui/accessibility.md#04-color-contrast): icons that differ only in color

## 3. Screen reader

- [UIC-0503. Images have alt text, and decorative images are skipped](../catalog/ui/image_icon.md#05-display-mode-and-accessibility): per "Meaning" above: an icon that carries information has a description, a decorative one is skipped
- [UMN-0204. Important information is not only in a tooltip](../catalog/ui/menu_tooltip.md#02-tooltip): an icon whose meaning is explained only in a tooltip

## 4. Font size, screen density

- [USZ-0302. Sizes follow the system font size](../catalog/ui/size_spacing.md#03-size-when-the-content-changes): an icon inside a line of text
- [CDP-0101. Low-density screen](../catalog/compatibility/density.md#01-pixel-density): especially icons that are bitmap images, not vector drawings

## Cases of its own

None yet. Every case needed is already in the library; add a missing case to its subgroup file in `catalog/` first (with a new code), then link to it above.

## Not applicable

- Tapping, touch target, label of an icon-only button (ITA, UIC-0502): belong to [Button](button.md).
- Loading, load errors (ULD, UIC-02): icons are built into the app; for icons loaded from the network, run [Image](image.md) as well.
- Function (F), Data (D), Performance (P), Security (S), Reliability (R): icons have no behavior of their own.
- Compatibility (C): apart from CDP-0101, re-run as listed under "Re-run on the device matrix" in the Compatibility files.

## Notes for variants

Cases that apply to one variant only. There are no variant files yet; a variant file inherits this checklist, then adds or removes cases.

- Icon with a number or dot badge: add UIC-0405, DIT-0102.
- Icon with a direction (arrow, back) in an app written from right to left: add UIC-0404.
- Icon that changes with the state (heart, bookmark, selected tab): add UST-0301, UST-0303, UAC-0103.
- Icon with a tooltip: add UMN-0201, UMN-0202, UMN-0203; on the web, also add IPT-0303.
- Animated icon: add UAN-0202, UAC-0601, UAC-0602.

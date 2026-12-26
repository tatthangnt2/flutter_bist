# Progress: loading indicators and progress bars

*English* · [Tiếng Việt](../../vi/testcase/components/progress.md)

Use when: a screen has a spinner, progress bar or skeleton; a build changes how loading is shown or adds file upload / download.

Platform: Android, iOS, Web · Real device needed for: the cases marked "Real device" (screen reader; in the variants, going to the background during an upload / download)

Corresponds to: Flutter `CircularProgressIndicator`, `LinearProgressIndicator`, skeleton (shimmer); web `<progress>`, `role="progressbar"`. A project that uses this checklist also records `Class:` and `Code file:` of its shared loading indicator.

This checklist has only the cases common to every loading indicator. Each line links to the cluster that holds the case in the library; find the case row by its code, and do not copy the case text here.

## Design points to record before testing

Record the points below before testing; a case that says "as designed" is checked against them.

- Type: <spinner | bar without a percentage | bar with a percentage | skeleton>
- Position: <center of the screen | inside a button | top of the screen | end of the list | overlay on the whole screen>
- Shows after: about 1 second for a spinner (ULD-0102); other types: <no delay | … seconds>
- While loading: <the screen can still be used | the screen is blocked>; leaving: <possible | not possible>
- Loading takes too long: <after … seconds, show a message and offer a retry>
- Can be canceled: <yes | no>

## 1. Showing

- [ULD-0101. An indicator shows when loading takes longer than about 1 second](../catalog/ui/loading.md#01-loading-indicator): per "Shows after" above
- [ULD-0102. The indicator does not flicker when loading is fast](../catalog/ui/loading.md#01-loading-indicator): spinners; per "Shows after" above
- [ULD-0103. The indicator is in the right place](../catalog/ui/loading.md#01-loading-indicator): per "Position" above
- [ULY-0104. The layout does not jump when loading finishes](../catalog/ui/layout.md#01-as-designed-aligned): when the indicator shows and when it goes away

## 2. Going away at the right time

- [ULD-0501. No indicator is left after loading finishes](../catalog/ui/loading.md#05-loading-finished): including the overlay on the whole screen
- [ULD-0402. The indicator goes away when loading fails](../catalog/ui/loading.md#04-long-loading-failed-loading-canceling)
- [ULD-0503. The empty / error state after loading is correct](../catalog/ui/loading.md#05-loading-finished)
- [RER-0201. A processing state always ends](../catalog/reliability/error_exception.md#02-no-hang-in-a-processing-state)
- [RER-0202. An overlay that blocks taps is removed when there is an error](../catalog/reliability/error_exception.md#02-no-hang-in-a-processing-state): an indicator with an overlay on the whole screen

## 3. Long loading, leaving

- [ULD-0401. Loading that takes too long shows a message and a retry](../catalog/ui/loading.md#04-long-loading-failed-loading-canceling): per "Loading takes too long" above
- [ULD-0403. The user can leave while loading](../catalog/ui/loading.md#04-long-loading-failed-loading-canceling): per "While loading" above
- [ITA-0502. Tapping while loading](../catalog/interaction/tap.md#05-tapping-when-the-element-is-not-ready)
- [RNW-0302. Very slow network](../catalog/reliability/network_recovery.md#03-unstable-or-slow-network)
- [RNW-0402. The server does not respond (timeout)](../catalog/reliability/network_recovery.md#04-server-errors)

## 4. Appearance, motion

- [UCO-0101. Colors are the same as in the design](../catalog/ui/color.md#01-colors-as-designed-right-for-their-role)
- [UAC-0402. Contrast of non-text components](../catalog/ui/accessibility.md#04-color-contrast): the spinner and progress bar against the background
- [UCO-0201. No hard-coded colors are left in dark mode](../catalog/ui/color.md#02-light-and-dark-mode)
- [UAN-0202. Looping animations stop when you leave the screen](../catalog/ui/animation.md#02-decorative-and-looping-animations)
- [UAC-0601. Reduced motion is respected](../catalog/ui/accessibility.md#06-motion-timing)

## 5. Screen reader

- [ULD-0104. The screen reader announces loading](../catalog/ui/loading.md#01-loading-indicator)

## Cases of its own

None yet. Every case needed is already in the library; add a missing case to its subgroup file in `catalog/` first (with a new code), then link to it above.

## Not applicable

- Tap, drag, focus (ITA, IDR, IFC): a loading indicator takes no input; ITA-0502 checks the rest of the screen.
- Spinner inside a button (UST-0106, IRP-0301): belongs to [Button](button.md).
- Whether the loading time meets the target (PSC, PLD): belongs to the screen, checked in the workflow.
- Data (D), Security (S): a loading indicator holds no data.
- Compatibility (C): no cases of its own; re-run as listed under "Re-run on the device matrix" in the Compatibility files.

## Notes for variants

Cases that apply to one variant only. There are no variant files yet; a variant file inherits this checklist, then adds or removes cases.

- Skeleton: add ULD-0201.
- Bar with a percentage for file upload: add ULD-0301, RNW-0102, RLC-0302, RCN-0201.
- Bar with a percentage for file download: add ULD-0302, RCN-0202.
- Several files at the same time: add ULD-0303.
- Several steps (compressing, uploading, processing): add ULD-0304.
- With a cancel button: add ULD-0404, RCN-0101, RCN-0102, RCN-0104.
- Load more at the end of a list: add ULD-0204.
- Old data stays while refreshing: add ULD-0203.

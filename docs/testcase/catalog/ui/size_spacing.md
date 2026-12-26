# Size and spacing

*English* · [Tiếng Việt](../../../vi/testcase/catalog/ui/size_spacing.md)

Aspect: UI (U) · Code: USZ · Related: ULY (layout), ITA-0201 (touch target), URE (screen sizes), UAC (accessibility)
Checks the size of components and the spacing between them: as designed, consistent, enough room to tap, keeping the proportions when the content changes.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Component size |
| 02 | Spacing, margins |
| 03 | Size when the content changes |

## 01. Component size

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| USZ-0101 | Sizes are as designed | The design is available | 1. Compare the height, width and corner radius of the components | As designed (any difference is within the allowed tolerance) | P2 | All | Manual, Tool | |
| USZ-0102 | Components of the same kind have the same size | Several buttons / cards of the same kind on different screens | 1. Compare their sizes | The same size and the same corner radius | P2 | All | Manual | |
| USZ-0104 | Images and cards keep their aspect ratio | A card with an image of a fixed aspect ratio | 1. View it with an image of a different aspect ratio | The frame keeps the designed aspect ratio, and the image is not distorted | P2 | All | Manual | Related: UIC-0103 |

## 02. Spacing, margins

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| USZ-0201 | Spacing follows one consistent rhythm | A screen with several blocks | 1. Measure the spacing between the blocks | It follows the rhythm of the design (e.g. multiples of 4 / 8) and is consistent across screens | P3 | All | Manual, Tool | |
| USZ-0202 | The margins on both sides are equal | A screen with content | 1. Compare the left and right margins | They are equal, as designed; the content is not too close to the edge | P2 | All | Manual | |
| USZ-0203 | Spacing between tappable elements | Two buttons / links close to each other | 1. Measure the spacing | Enough to avoid tapping the wrong one (related: ITA-0202) | P2 | All | Manual | WCAG 2.5.8 |
| USZ-0204 | Spacing between text and icon, text and border | A button with an icon and text | 1. Look at it | Evenly spaced, as designed; the text is not too close to the border | P3 | All | Manual | |

## 03. Size when the content changes

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| USZ-0301 | Components grow to fit long text | A button / label with long text | 1. Use long text / a language with long text | No overflow, and the text is not cut off in a way that loses its meaning | P1 | All | Manual | Related: UTX-0203 |
| USZ-0302 | Sizes follow the system font size | A large system font size | 1. Look at the buttons, text fields and cards | They get taller with the text, and the text is not cut off | P1 | All | Manual | Related: UAC-0301 |
| USZ-0303 | The size does not jump when the state changes | A button that changes to processing / selected | 1. Change the state | The size stays the same and does not push the surrounding elements | P2 | All | Manual | Related: UST-0106 |
| USZ-0304 | Components on a wide screen do not stretch too far | A tablet, web on a wide screen | 1. Look at the buttons, text fields and cards | They have a sensible maximum width, as designed | P2 | All | Manual | Related: URE |

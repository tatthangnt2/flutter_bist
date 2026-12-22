# Menus and tooltips

*English* · [Tiếng Việt](../../../vi/testcase/catalog/ui/menu_tooltip.md)

Aspect: UI (U) · Code: UMN · Related: ILP (long press), IPT-03 (hover), ITA-0603 (tapping outside), IFC (focus), UDG (dialogs)
Checks menus (⋯ menu, context menu, drop-down menu) and tooltips: opening in the right place, no overflow, correct items, disabled items, closing, keyboard.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Menu |
| 02 | Tooltip |

## 01. Menu

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UMN-0101 | The menu opens in the right place and fully on the screen | Menu buttons in the middle, close to the edge and close to the bottom of the screen | 1. Open the menu | The whole menu is on the screen, near the button that opened it | P1 | All | Manual | |
| UMN-0102 | The menu items fit the context | A menu with items that depend on permissions / data | 1. Open the menu on your own record and on another user's record | Only the items that apply are shown (e.g. no "Delete" on another user's post) | P1 | All | Manual | Related: FRU, SAZ |
| UMN-0103 | Disabled items are easy to recognize | A menu with a disabled item | 1. Open the menu | The disabled item is dimmed and cannot be selected | P2 | All | Manual | Related: UST-02 |
| UMN-0104 | Choosing an item runs the right action and closes the menu | The menu is open | 1. Choose an item | The right action runs and the menu closes | P1 | All | Manual, Widget | |
| UMN-0105 | Closing the menu runs no action | The menu is open | 1. Tap outside / press Back / press Esc | The menu closes and no action runs (related: ITA-0603) | P2 | All | Manual | |
| UMN-0106 | A long menu can be scrolled | A menu with many items | 1. Open it on a small screen | It can be scrolled to the last item | P2 | All | Manual | |
| UMN-0107 | A menu inside a horizontal scroll area / a container that clips | The menu opens from an element inside a horizontal scroll area or a container that clips its overflow | 1. Open the menu | The menu is not cut off by the container | P2 | Web | Manual | |
| UMN-0108 | A menu with one item | A menu that has only one item | 1. Look at it | As designed (consider replacing it with a direct button) | P3 | All | Manual | |
| UMN-0109 | Controlling the menu with the keyboard | Web / physical keyboard | 1. Open it with Enter 2. Choose with the arrow keys 3. Press Enter / Esc | It works correctly; when the menu closes, focus returns to the button that opened it | P2 | Web | Manual | Related: IFC-0302 |

## 02. Tooltip

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UMN-0201 | The tooltip shows on hover / long press | An element with a tooltip | 1. Hover over it (web) / long-press it (phone) | The tooltip shows the correct content, near the element | P2 | All | Manual | |
| UMN-0202 | The tooltip hides at the right time | The tooltip is showing | 1. Move the pointer away / lift the finger / scroll | The tooltip hides | P3 | All | Manual | |
| UMN-0203 | The tooltip does not cover a button the user needs and does not overflow the screen | An element close to the edge of the screen, near another button | 1. Trigger the tooltip | The whole tooltip is on the screen and does not cover the button the user needs | P3 | All | Manual | |
| UMN-0204 | Important information is not only in a tooltip | A touchscreen | 1. Look for the information that the tooltip holds | There is a way to see it on a touch device (related: IPT-0304) | P2 | All | Manual | |

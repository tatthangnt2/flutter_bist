# Component states

*English* · [Tiếng Việt](../../../vi/testcase/catalog/ui/state.md)

Aspect: UI (U) · Code: UST · Related: ITA (tap), IFC (focus), IPT (hover), UCO (color), UAC (accessibility)
Checks that a component shows every state correctly: normal, pressed, hovered, focused, selected, disabled, error, processing; the state changes at the right time and is kept correctly.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | All display states |
| 02 | Disabled |
| 03 | Selected, on / off |
| 04 | Changing and keeping the state |
| 05 | States in each display mode |

## 01. All display states

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UST-0101 | The normal state is as designed | A component in the normal state | 1. Open the screen and look at it | The color, border, text and icon are as designed | P1 | All | Manual | |
| UST-0103 | Hover state | Web / a device with a mouse | 1. Move the pointer over the component | The hover state is shown as designed; the pointer changes shape | P2 | Web | Manual | Related: IPT |
| UST-0105 | Error state | A component that has an error state (a field with a wrong value) | 1. Put the component into the error state | An error border / color together with text or an icon, not color alone | P1 | All | Manual, Widget | WCAG 1.4.1; related: UER |
| UST-0106 | Processing state | A button that calls the server | 1. Tap it 2. Watch it while waiting | The button shows that it is processing (a spinner in the button, changed text), and its size does not jump | P1 | All | Manual | Related: ULD, IRP-0301 |

## 02. Disabled

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UST-0201 | A disabled component clearly looks disabled | A disabled component | 1. Look at it | It is clearly different from the normal state (faded, gray), but the text can still be read | P1 | All | Manual | |
| UST-0203 | A disabled component is enabled when the conditions are met | In the design the button is disabled until the form is valid | 1. Fill in everything correctly 2. Clear a required field | The button is enabled as soon as the form is complete; it is disabled again when something is missing | P1 | All | Manual, Widget | Related: DNL-0106 |
| UST-0204 | The screen reader says that a component is disabled | VoiceOver / TalkBack is on | 1. Move to a disabled component | It also reads "disabled" / "unavailable" | P2 | Android, iOS | Real device | Related: UAC |

## 03. Selected, on / off

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UST-0301 | The selected state is clearly different from the unselected state | Tabs, filter chips, list items, radio buttons | 1. Select an item | The selected item looks clearly different, not only by color | P1 | All | Manual | WCAG 1.4.1 |
| UST-0302 | Only one item is selected in a single-choice group | A single-choice group | 1. Select A 2. Select B | Only B is shown as selected | P1 | All | Manual, Widget | |
| UST-0303 | The on / off state matches the data | A switch, a checkbox, a like button | 1. Change the state 2. Reload the screen | The state shown matches the saved data | P1 | All | Manual | Related: DIT |
| UST-0304 | Partially selected state | A parent checkbox whose children are partially selected | 1. Select some of the children | The parent checkbox is in the partially selected state (as designed) | P3 | All | Manual | |

## 04. Changing and keeping the state

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UST-0401 | The state changes as soon as the user acts | A component that changes state when tapped | 1. Tap it | The state changes at once (optimistically); if the server rejects the change, it goes back to the old state and an error is shown | P1 | All | Manual | Related: PRS |
| UST-0402 | The state is kept after scrolling off the screen | A selected item in a long list | 1. Scroll the item off the screen 2. Scroll back | It is still selected | P2 | All | Manual | Related: ISC |
| UST-0403 | The state is kept when going back to a screen | The value of a component was changed (switch, checkbox, slider); the screen was scrolled, another tab selected, a filter set | 1. Open another screen 2. Go back with Back | The changed value, the scroll position, the selected tab and the filters are unchanged | P2 | All | Manual | |
| UST-0404 | The state stays in sync between screens | The same data is shown on two screens (list, details) | 1. Change it on the detail screen 2. Go back to the list | The list shows the new state | P1 | All | Manual | Related: DIT |
| UST-0405 | The pressed state does not get stuck | A tappable component | 1. Press it, then drag off it / switch screens while pressing | It is not stuck in the pressed state when you go back | P3 | All | Manual | |

## 05. States in each display mode

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UST-0501 | Every state in dark mode | Dark mode | 1. Look at the states of the component | All states are clearly different from each other and have enough contrast | P2 | All | Manual | Related: UCO |
| UST-0502 | States with increased contrast | The system's increased contrast / bold text setting is on | 1. Look at the states | They can still be told apart, as designed | P3 | Android, iOS | Manual | Related: CSY |

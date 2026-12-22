# Double tap

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/double_tap.md)

Aspect: Interaction (I) · Code: IDB · Related: ITA (tap), IRP (rapid actions), IPN (pinch, zoom in), UAN (animations)
Checks two taps in quick succession: an action of its own (Like, zoom in, seek), telling it apart from a single tap, double-tapping an element that has no double-tap action.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Double-tap action |
| 02 | Telling a single tap from a double tap |
| 03 | Double-tapping an element that has no action for it |

## 01. Double-tap action

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IDB-0101 | A double tap runs its own action | An element with a double-tap action (Like, zoom in, seek) | 1. Double-tap | The double-tap action runs once | P1 | All | Manual | |
| IDB-0102 | The animation appears exactly where you tap | A double-tap action with an animation (heart, flying leaves) | 1. Double-tap in several places | The animation appears exactly at the tapped place | P3 | All | Manual | Related: UAN |
| IDB-0103 | Double-tapping many times in a row | An element with a double-tap action | 1. Double-tap, and repeat this many times in a row | Every double tap is received and shows its animation; the state (liked) is not reversed unless the design says so | P2 | All | Manual | |
| IDB-0104 | Double-tapping zooms an image in / out | An image or map that can be zoomed | 1. Double-tap 2. Double-tap again | It zooms in around the tapped point; the second time it goes back to the previous size (as designed) | P2 | All | Manual | Related: IPN |
| IDB-0105 | Double-tapping the left / right side to seek | A video player that seeks with a double tap | 1. Double-tap the right side 2. Double-tap the left side | It seeks forward / backward by the number of seconds set in the design; the number of seconds is shown | P2 | All | Manual | |

## 02. Telling a single tap from a double tap

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IDB-0201 | A double tap does not run the single-tap action | An element with both a tap and a double-tap action | 1. Double-tap | Only the double-tap action runs, or as designed (e.g. a single-tap action that shows the controls is still allowed); if the project has not recorded its choice, the result is "not tested" | P1 | All | Manual | |
| IDB-0202 | A single tap still responds quickly | An element with both a tap and a double-tap action | 1. Tap once | The single-tap action runs after a short delay (no more than about 300 ms) | P2 | All | Manual | Related: PRS |
| IDB-0203 | Two taps far apart in time | An element with a double-tap action | 1. Tap 2. Wait about 1 second 3. Tap | They count as two single taps | P2 | All | Manual | |
| IDB-0204 | Two taps far apart in position | A large element with a double-tap action | 1. Tap one place, then tap another place far from it | They do not count as a double tap (as is standard on the operating system) | P3 | All | Manual | |

## 03. Double-tapping an element that has no action for it

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IDB-0301 | Double-tapping a normal button | A button with only a single-tap action | 1. Quickly tap twice | The action does not run twice (e.g. it does not send twice or open two screens) | P1 | All | Manual, Widget | Related: IRP-0101, IRP-0102 |
| IDB-0302 | Double-tapping a switch | A switch / checkbox | 1. Quickly tap twice | The state is the same as before (it changed twice); what is shown and the data match | P3 | All | Manual | |
| IDB-0303 | Double-tapping text in a text field | A text field with text | 1. Double-tap a word | That word is selected (as is standard on the operating system) | P3 | All | Manual | Related: ICP |
| IDB-0304 | Web: a double-click does not select text unexpectedly | Web, a button / card | 1. Double-click | The text of the button / card is not selected, as designed | P3 | Web | Manual | Related: IPT |

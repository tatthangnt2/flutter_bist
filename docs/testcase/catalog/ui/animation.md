# Animations

*English* · [Tiếng Việt](../../../vi/testcase/catalog/ui/animation.md)

Aspect: UI (U) · Code: UAN · Related: UAC-06 (reduced motion, flicker), PSM (smoothness), PCP (CPU), ITA-0504 (tapping during an animation)
Checks screen transitions, the animation of opening / closing layers, and decorative animations: correct direction, smooth, no flicker, stopping when you leave the screen, respecting reduced motion.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Screen transitions, opening layers |
| 02 | Decorative and looping animations |
| 03 | Reduced motion |

## 01. Screen transitions, opening layers

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UAN-0101 | Screen transitions have the correct direction and style | A screen from which a child screen and a modal can be opened | 1. Open the child screen 2. Go back 3. Open the modal | As is standard on the platform / as designed (slides sideways, slides up) | P3 | All | Manual | |
| UAN-0102 | Animations are smooth | A mid-range device; a screen from which a child screen and a modal can be opened | 1. Open the child screen 2. Go back 3. Open the modal | No visible stutter, no hitch the first time | P2 | All | Real device | Related: PSM |
| UAN-0103 | Animations do not slow actions down | A screen from which a child screen and a modal can be opened | 1. Open the child screen, go back and open the modal again and again without pausing | The animation is short (usually under 400 ms) and does not block the next action | P3 | All | Manual | |

## 02. Decorative and looping animations

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UAN-0201 | No flicker, no dangerous flashing | A screen with lighting effects or color-changing effects | 1. Watch it for a long time | No unexpected flicker; no more than 3 flashes per second | P1 | All | Manual | WCAG 2.3.1 |
| UAN-0202 | Looping animations stop when you leave the screen | A screen with a looping animation (loading, flying leaves, music waveform) | 1. Leave the screen / send the app to the background | The animation stops (no CPU or battery use) | P2 | All | Manual, Tool | Related: PCP, PBT |
| UAN-0203 | The feedback animation plays every time | An animation that plays on an action (heart, flying leaves) | 1. Keep repeating the action without pausing | The animation plays every time; none is missing, none overlaps in a broken way | P3 | All | Manual | |
| UAN-0204 | An animation does not show before its state starts | An animation tied to a state (e.g. the sound wave while recording) | 1. Open the screen 2. Start that state | No animation when the screen opens; it appears only when the state starts | P2 | All | Manual | |

## 03. Reduced motion

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UAN-0302 | Turning animations off does not lose information | Reduced motion is on / animations are off (Android) | 1. Use a feature whose animation carries meaning (countdown, progress) | The information is still visible (in a static form) | P3 | All | Manual | |

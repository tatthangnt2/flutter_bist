# Hardware buttons and physical keyboard

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/hardware_key.md)

Aspect: Interaction (I) · Code: IHW · Related: INV (Back), IFC (focus), IKB-1005 (physical keyboard), RAU (audio), RLC (locking the device), CPH (peripherals)
Checks hardware buttons and the physical keyboard: the hardware Back button on Android, volume buttons, the power button, the Tab / Enter / Esc / arrow keys / shortcuts.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Hardware Back button (Android) |
| 02 | Volume buttons, power button |
| 03 | Physical keyboard |

## 01. Hardware Back button (Android)

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IHW-0102 | Back while playing in full screen | A full-screen video | 1. Press Back | It leaves full screen first; the screen itself does not close | P2 | Android | Manual | |
| IHW-0103 | Back while a task is running | An upload / audio recording is in progress | 1. Press Back | The app asks / continues in the background / cancels, as designed; no data is lost silently | P1 | Android | Manual | Related: RCN |

## 02. Volume buttons, power button

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IHW-0201 | The volume buttons adjust the correct stream | Audio / a video is playing / a call is in progress | 1. Press volume up / down | The volume of the stream that is playing changes (media / call) | P2 | Android, iOS | Real device | Related: RAU |
| IHW-0202 | The volume buttons take a photo (if designed) | The app's camera screen | 1. Press a volume button | A photo is taken, as designed | P3 | Android, iOS | Real device | |
| IHW-0203 | Pressing the power button in the middle of an action | Entering data, playing media or in a call | 1. Press the power button to lock the device 2. Unlock it | As in RLC (lifecycle); the call is not cut off | P2 | Android, iOS | Real device | Related: RLC |

## 03. Physical keyboard

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| IHW-0302 | Enter / Space activates the focused element | An element has focus | 1. Press Enter / Space | It is activated as if it were tapped | P1 | All | Manual | WCAG 2.1.1 |
| IHW-0304 | Arrow keys in lists, selects and sliders | The component has focus | 1. Press the arrow keys | The position / value changes correctly | P2 | All | Manual | |
| IHW-0305 | Keyboard shortcuts | An app with keyboard shortcuts (Ctrl+Enter to send, / to search) | 1. Use the shortcuts | They work correctly; they do not conflict with the shortcuts of the browser / operating system | P3 | Web | Manual | |
| IHW-0306 | Typing with a physical keyboard on a tablet | An iPad / Android tablet connected to a keyboard | 1. Type, delete, press Enter | The typed text is correct; Enter works as designed (send / new line) | P2 | Android, iOS | Real device | Related: IKB-1005 |

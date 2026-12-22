# Interruptions

*English* · [Tiếng Việt](../../../vi/testcase/catalog/reliability/interruption.md)

Aspect: Reliability (R) · Code: RIR · Related: RLC (lifecycle), RAU (audio), ISG-03 (notification center), CPH (peripherals)
Checks the app when an outside event interrupts it: calls, notifications, system dialogs, alarms, plugging in / unplugging the charger, headphones.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Calls |
| 02 | Notifications, system dialogs |
| 03 | Hardware changes |

## 01. Calls

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RIR-0101 | A phone call while the app is in use | Something is being entered / viewed / played | 1. Receive a call and answer it 2. End it and come back | The data is still there; playback pauses, then continues as designed | P1 | Android, iOS | Real device | |
| RIR-0102 | Declining a call | Something is being entered / viewed / played, and a call comes in | 1. Decline the call | The app does not get into a strange state | P2 | Android, iOS | Real device | |
| RIR-0103 | A call from another app during a call in the app | A voice / video call is in progress in the app | 1. Receive another call | It is handled in the standard way (hold / end / switch), and the sound is not lost when you come back | P1 | Android, iOS | Real device | |
| RIR-0104 | A call while recording audio / video | Recording is in progress | 1. Receive a call | Recording stops, and the part already recorded is kept (as designed) | P1 | Android, iOS | Real device | Related: RAU |

## 02. Notifications, system dialogs

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RIR-0201 | A notification from another app shows on top | The app is open | 1. Receive a notification from another app 2. Ignore it | The app's state does not change | P3 | Android, iOS | Real device | |
| RIR-0202 | Tapping another app's notification, then coming back | You are in the middle of entering something | 1. Tap a notification from another app 2. Come back | The app comes back on the correct screen; the text being entered and the scroll position are kept | P2 | Android, iOS | Real device | |
| RIR-0203 | System dialog (low battery, update) | The app is open | 1. Let a system dialog appear 2. Close it | The app continues normally | P3 | Android, iOS | Real device | |
| RIR-0204 | The device's alarm or timer rings | Audio is playing | 1. Let the alarm ring 2. Turn it off | The app's audio pauses, then continues as designed | P3 | Android, iOS | Real device | Related: RAU |
| RIR-0205 | Siri / voice assistant | The app is open | 1. Start the assistant 2. Exit the assistant | Leaving the assistant returns to the correct screen; the data being entered is still there | P3 | Android, iOS | Real device | |

## 03. Hardware changes

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RIR-0301 | Plugging in / unplugging the charger | The app is open | 1. Plug in / unplug the charger | No effect (except for battery saving mode) | P3 | Android, iOS | Real device | |
| RIR-0302 | Unplugging the headphones during playback | Audio is playing through headphones | 1. Unplug the headphones | Playback stops (as is standard on the operating system) | P2 | Android, iOS | Real device | Related: RAU |
| RIR-0303 | Connecting / disconnecting Bluetooth | Something is playing / a call is in progress | 1. Connect / disconnect Bluetooth headphones | The sound moves to the correct device | P2 | Android, iOS | Real device | Related: CPH |
| RIR-0304 | Turning airplane mode on / off, changing networks | The app is in use | 1. Turn airplane mode on 2. Turn it off 3. Switch from Wi-Fi to mobile data | The app clearly says there is no connection; once back online it reloads by itself or retrying works; the entered data is still there | P1 | Android, iOS | Real device | Related: RNW |

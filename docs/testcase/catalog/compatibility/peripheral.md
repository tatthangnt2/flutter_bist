# Peripherals

*English* · [Tiếng Việt](../../../vi/testcase/catalog/compatibility/peripheral.md)

Aspect: Compatibility (C) · Code: CPH · Related: IHW-03 (physical keyboard), IPT (mouse, trackpad), RIR-03 (headphones, Bluetooth), RAU (audio)
Checks what is specific to connecting external devices: stylus, different kinds of headphones, external speakers, screen sharing / AirPlay / Cast, printer, external camera.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | External input |
| 02 | Audio and video output |

## 01. External input

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CPH-0101 | Stylus (Apple Pencil, S Pen) | A tablet with a stylus | 1. Tap, scroll, draw (if available) with the stylus 2. Write by hand in a text field (Scribble) | Tapping and scrolling work as with a finger; handwriting in the field is turned into text (as is standard on the operating system) | P3 | Android, iOS | Real device | |
| CPH-0102 | External camera, code reader | A USB camera / code scanner is connected | 1. Use the feature that takes photos / scans codes | The device is recognized or a message says it is not supported (as designed); if the project has not recorded its choice, the result is "not tested" | P3 | All | Real device | |
| CPH-0103 | Disconnecting a device while it is in use | A physical keyboard / mouse / stylus is in use | 1. Disconnect the device | The app goes back to touch, and the on-screen keyboard shows again when a field is tapped | P2 | Android, iOS | Real device | |

## 02. Audio and video output

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CPH-0201 | Headphones with a microphone (calls, audio recording) | Wired / Bluetooth headphones with a microphone | 1. Make a call, record audio | The microphone of the headphones is used; the sound comes out of the headphones | P2 | Android, iOS | Real device | |
| CPH-0202 | Control buttons on headphones | Headphones with a play / pause button | 1. Press the button during playback | Play / pause / changing tracks works correctly | P3 | Android, iOS | Real device | |
| CPH-0203 | AirPlay, Chromecast | Video / audio that supports casting | 1. Cast it to a TV / speaker | It plays on the external device; it can be controlled from the phone or tablet (as designed) | P3 | Android, iOS | Real device | |
| CPH-0204 | Screen sharing, screen recording | The screen is being shared in a call / recorded | 1. Open a sensitive screen | The sensitive content is hidden (as designed) | P2 | Android, iOS | Real device | Related: SSD |
| CPH-0205 | Printing (if available) | A print feature | 1. Print through AirPrint / a network printer | The printout has the correct content and the correct paper size | P3 | All | Real device | |

## Re-run on the device matrix

Re-run when a physical keyboard, a mouse or Bluetooth headphones are connected:
- IFC-0201, IHW-0302, IHW-0306, IKB-1005 (physical keyboard)
- IPT-0306 (mouse, trackpad on a tablet)
- RIR-0302, RIR-0303, IHW-0201 (headphones, Bluetooth, volume)

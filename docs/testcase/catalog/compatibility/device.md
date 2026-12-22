# Devices and manufacturers

*English* · [Tiếng Việt](../../../vi/testcase/catalog/compatibility/device.md)

Aspect: Compatibility (C) · Code: CDV · Related: RRL-0201 (devices with little RAM), FPU-0104 (manufacturers that close background apps), ULY-0201 (notch), CSZ (screen sizes)
Checks the app on different kinds of devices: low-end devices, manufacturers that customize the system heavily, devices with a notch / punch-hole, devices that lack some hardware (camera, biometrics).

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Device specs, manufacturers |
| 02 | Hardware that is present / missing |

## 01. Device specs, manufacturers

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CDV-0101 | Low-end devices | An Android device with 2–3 GB RAM / the oldest supported iPhone | 1. Run the main flow | Usable, no crash (animations may be reduced) | P1 | Android, iOS | Real device | Related: RRL-0201, PSM |
| CDV-0102 | Devices customized by their manufacturer close background apps | Xiaomi, Oppo, Vivo, Samsung | 1. Leave the app in the background for a long time 2. Check notifications and sync | Notifications arrive and the data is in sync when the app is reopened; or there are instructions for turning on the permission to run in the background | P1 | Android | Real device | Related: FPU-0104 |
| CDV-0104 | Tablets | An iPad, an Android tablet | 1. Run the main flow | The layout for large screens is as designed (several columns, maximum width); no content is missing at the edges | P2 | Android, iOS | Real device | |

## 02. Hardware that is present / missing

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CDV-0201 | A device without a camera / microphone | An emulator / simulator, a computer without a camera | 1. Use a feature that needs the camera / microphone | A clear message, no crash | P2 | All | Manual | Related: INU-0204 |
| CDV-0202 | A device without biometrics | A device without fingerprint / face recognition | 1. Open the settings for biometric sign-in | The setting is hidden / a message says it is not supported | P2 | Android, iOS | Real device | Related: SAU |
| CDV-0203 | A device without GPS / sensors | A device that lacks the sensor | 1. Use a feature that needs the location / a sensor | A message shows / another way is used | P3 | Android, iOS | Real device | |
| CDV-0204 | A device without Google services | An Android device without Google Play (Huawei) | 1. Install the app, sign in, receive a notification | As designed (supported / a message says it is not supported) | P3 | Android | Real device | |

## Re-run on the device matrix

Re-run on representative devices (a low-end device, a device customized by its manufacturer, a device with a notch / Dynamic Island, a tablet, a foldable):
- ULY-0201, ULY-0202 (safe area)
- CSZ-0204 (folding / unfolding a foldable)
- FPU-0104 (notifications on devices customized by their manufacturer)
- PSM-0102, PST-0105 (low-end devices)

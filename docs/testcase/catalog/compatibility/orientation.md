# Screen rotation

*English* · [Tiếng Việt](../../../vi/testcase/catalog/compatibility/orientation.md)

Aspect: Compatibility (C) · Code: COR · Related: ISC-0702 (scrolling in landscape), RRS-0201 (keeping data when rotating), IKB-0705 (keyboard when rotating), UDG-0603 (dialogs when rotating), URE (layout by size)
Checks what is specific to screen orientation: landscape layout, orientation lock, rotating in the middle of an action, full-screen video, the device in landscape when the app opens.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Landscape layout, orientation lock |
| 02 | Rotating while in use |

## 01. Landscape layout, orientation lock

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| COR-0101 | Landscape layout on a phone | A phone in landscape | 1. Go through the main screens | Nothing overlaps; the notch at the side does not cover content; every button can be tapped | P1 | Android, iOS | Manual | |
| COR-0102 | A screen with a locked orientation keeps its orientation | A screen designed for portrait only / landscape only | 1. Rotate the device | The screen does not rotate; after going to another screen that is not locked, it rotates normally | P2 | Android, iOS | Manual | |
| COR-0103 | The orientation is locked only where the design says so | A tablet | 1. Rotate the device on every screen | Every screen rotates (except screens with a reason not to), and the layout is correct | P2 | Android, iOS | Manual | WCAG 1.3.4 |
| COR-0104 | Opening the app while the device is in landscape | The device is in landscape, rotation lock is off | 1. Open the app | The startup screen and the first screen show in the correct orientation, not distorted | P3 | Android, iOS | Manual | |
| COR-0105 | The system's rotation lock is respected | Rotation lock is turned on in the control center | 1. Rotate the device | The app stays in portrait (except for full-screen video, as designed) | P3 | Android, iOS | Manual | |

## 02. Rotating while in use

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| COR-0201 | Full-screen video follows the orientation | A video is being watched | 1. Tap full screen 2. Rotate to landscape / portrait | Landscape: the video fills the screen in landscape; portrait: it returns to portrait with the correct aspect ratio; in both, the controls are in the right place, not in the middle of the screen | P2 | Android, iOS | Manual | |
| COR-0202 | Rotating quickly again and again | A screen with data | 1. Rotate back and forth quickly 5 times | No stutter, no crash, the final layout is correct | P3 | Android, iOS | Manual | |
| COR-0203 | Rotating while an animation is running / while loading | A screen transition is running / loading is in progress | 1. Rotate the device before it finishes | No error, it finishes correctly | P3 | Android, iOS | Manual | |
| COR-0204 | 3D scenes, maps and the camera when rotating | A screen with a 3D scene, a map or the camera | 1. Rotate | The picture has the correct aspect ratio; the controls turn with the screen | P2 | Android, iOS | Real device | |
| COR-0205 | Leaving full screen restores the previous orientation | The device is held in portrait, a video is playing in full screen in landscape | 1. Leave full screen | Back in portrait; the system bars show again, the layout is correct | P1 | Android, iOS | Manual | Exception; related: COR-0201 |

## Re-run on the device matrix

Re-run the cases below in landscape (phone and tablet):
- ISC-0702 (scrolling to every button in landscape)
- RRS-0201 (keeping the data and the dialog when rotating)
- IKB-0705 (keyboard when rotating)
- UDG-0603 (dialogs when rotating)
- ULY-0201 (safe area, notch in landscape)

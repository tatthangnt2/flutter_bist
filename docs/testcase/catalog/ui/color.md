# Color, light and dark mode

*English* · [Tiếng Việt](../../../vi/testcase/catalog/ui/color.md)

Aspect: UI (U) · Code: UCO · Related: UAC-04 (contrast), UST (states), UIC-0501 (images in dark mode), CSY (system settings)
Checks that colors are as designed and right for their role; light / dark mode; switching the mode while the app is in use; not relying on color alone.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Colors as designed, right for their role |
| 02 | Light and dark mode |
| 03 | Switching the mode while the app is in use |

## 01. Colors as designed, right for their role

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UCO-0101 | Colors are the same as in the design | The design / color palette is available | 1. Compare the colors of the background, text, buttons and borders | The color codes are the ones in the design | P2 | All | Manual, Tool | |
| UCO-0102 | Colors are right for their role | Success, error and warning messages; primary, secondary and destructive buttons | 1. Make each kind appear | Each has the color of its role, consistent across screens | P2 | All | Manual | Material 3 – Color roles |

## 02. Light and dark mode

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UCO-0201 | No hard-coded colors are left in dark mode | Dark mode is on | 1. Go through every screen, dialog, sheet and menu | There is no hard-coded white background / black text left that looks out of place; text is readable | P1 | All | Manual | Apple HIG – Dark Mode |
| UCO-0204 | Native system components follow the mode | Dark mode is on | 1. Open a date picker, the keyboard and a permission dialog | They have the same tone as the app and are not glaring | P3 | Android, iOS | Manual | |
| UCO-0205 | The app's mode is different from the device's mode | The app has the options Light / Dark / System default | 1. Choose each option | Each option is applied correctly; "System default" changes with the device | P2 | All | Manual | Related: FST |
| UCO-0206 | QR codes and images are not recolored in dark mode | Dark mode is on; a screen with a QR code and photos | 1. Look at the screen 2. Scan the QR code with another device | Images have their original colors; the QR code has a light background and can be scanned | P1 | All | Manual | Exception; related: UIC-0501 |

## 03. Switching the mode while the app is in use

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| UCO-0301 | Switching the device's mode while the app is open | The app is open in light mode | 1. Switch the device to dark mode (iOS: Control Center; Android: Quick Settings) 2. Come back to the app | The app switches at once, with no need to reopen it; the data being entered is not lost | P2 | Android, iOS | Manual | Related: RRS |
| UCO-0302 | Switching automatically by the time of day | Automatic dark mode is set on the device | 1. Wait until the switching time has passed | The app switches too | P3 | Android, iOS | Manual | |
| UCO-0303 | Web follows the mode of the operating system | Web | 1. Switch the mode of the operating system / browser | The page switches too (as designed) | P3 | Web | Manual | |

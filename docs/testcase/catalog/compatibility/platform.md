# Platforms

*English* · [Tiếng Việt](../../../vi/testcase/catalog/compatibility/platform.md)

Aspect: Compatibility (C) · Code: CPL · Related: COV (OS versions), CBR (browsers), every subgroup with a Platform column
Checks that the same feature works correctly on Android, iOS and the web (and in the desktop app, if there is one); intended differences; platform-specific features.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

The matrix of platforms to run on is recorded in the test suite; the library does not duplicate cases for each platform.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | The same feature on every platform |
| 02 | Platform-specific features |

## 01. The same feature on every platform

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CPL-0101 | The main flow works on every platform | The Android, iOS and web versions | 1. Run the P0 cases of the main flow on each platform | They pass on every platform | P0 | All | Manual | |
| CPL-0102 | Data created on one platform shows correctly on another | Posts, messages and files created on iOS | 1. View them on Android and the web | Everything is shown, and shown correctly (text, images, files, audio) | P1 | All | Manual | Related: DMD-0302 |
| CPL-0103 | Intended differences are recorded in the design | A feature that differs between platforms | 1. Compare it with the documentation | Every difference is in the documentation, there are no unexpected differences | P2 | All | Manual | |
| CPL-0104 | The UI follows the platform standard (if designed) | A component with a platform-specific style (switch, date picker, dialog) | 1. Compare it on Android and iOS | As designed (follows the platform or is the same everywhere); if the project has not recorded its choice, the result is "not tested" | P3 | Android, iOS | Manual | |

## 02. Platform-specific features

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CPL-0201 | A feature that is missing on one platform | A feature that only the app has (phone calls, sensors) | 1. Open it on the web | It is hidden / there is a clear message, and there is no button that does nothing | P1 | Web | Manual | |
| CPL-0203 | Blocking / detecting screenshots | A sensitive screen | 1. Take a screenshot on Android and iOS | Android blocks it; iOS detects it / hides the content (as designed) | P2 | Android, iOS | Real device | Related: SSD |
| CPL-0204 | Desktop app (if available) | The macOS / Windows version | 1. Run the main flow 2. Resize the window, use the mouse and the keyboard | It works correctly, like the web / app | P2 | All | Manual | Related: IPT, IHW |
| CPL-0205 | The web app runs like an installed app (PWA, if available) | The web app was added to the home screen | 1. Open it from its icon | It opens correctly, and the address bar does not show (as designed) | P3 | Web | Manual | |

## Re-run on the device matrix

Re-run the P0 cases of the main flow on Android, iOS and the web; add the cases whose behavior is specific to a platform:
- IIP-0703 (OTP autofill)
- SSD-0202 (blocking / detecting screenshots)
- INV-0501, INV-0502 (navigation on the web)

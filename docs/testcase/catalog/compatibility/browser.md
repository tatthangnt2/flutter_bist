# Browsers

*English* · [Tiếng Việt](../../../vi/testcase/catalog/compatibility/browser.md)

Aspect: Compatibility (C) · Code: CBR · Related: CPL (platforms), RIN-0204 (first web load), DCH-02 (newly deployed version), RAU-0305 (autoplay blocking), IKB-1007 (keyboard on mobile web)
Checks what is specific to browsers: Chrome, Safari, Firefox, Edge; Safari on iOS / iPadOS; private mode; blocking of cookies and ads; browsers embedded in other apps.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Main browsers |
| 02 | Browser modes and settings |
| 03 | Embedded browsers, web on phones |

## 01. Main browsers

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CBR-0101 | New versions of Chrome and Edge | Computer | 1. Load the page and run the main flow | It loads, with no console error that blocks a function | P0 | Web | Manual | MDN – Cross browser testing |
| CBR-0102 | Safari on macOS | Mac | 1. Load the page and run the main flow | It loads; fonts, scrolling, uploading and downloading files, and sound work | P1 | Web | Manual | |
| CBR-0103 | Safari on iPad and iPhone | iPad / iPhone | 1. Load the page | It gets past the startup screen and is not stuck at the logo; the main flow runs | P0 | Web | Real device | |
| CBR-0104 | Firefox | Computer | 1. Run the main flow | It loads and works correctly (at the chosen level of support) | P2 | Web | Manual | |
| CBR-0105 | Old / unsupported browser | A browser version below the supported level | 1. Open the page | A message says that the browser is not supported and suggests an update; no blank page | P3 | Web | Manual | Can I use |

## 02. Browser modes and settings

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CBR-0201 | Private / incognito mode | A private window | 1. Sign in and use the app | It works; closing the window ends the session (as designed) | P2 | Web | Manual | |
| CBR-0202 | Blocking third-party cookies, blocking tracking | Blocking is on | 1. Sign in (including through a social network) and use the app | It works, or a message says that cookies must be allowed | P2 | Web | Manual | |
| CBR-0203 | Ad blocker | The ad blocker is on | 1. Use the app | The main functions are not blocked by mistake | P3 | Web | Manual | |
| CBR-0204 | Browser permissions (notifications, camera, microphone, location) | The permission is requested for the first time | 1. Allow / block it | Works like the operating system permission; if blocked, a message says how to turn it back on in the browser settings | P2 | Web | Manual | Related: SOP |
| CBR-0205 | The app is open in several tabs | Two tabs with the same account | 1. Do something in tab A 2. Look at tab B | No session error; the data updates as designed | P2 | Web | Manual | |

## 03. Embedded browsers, web on phones

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CBR-0301 | Opening a link in the Zalo or Facebook browser | A link sent through Zalo / Facebook | 1. Open the link in that app | The page works; signing in and downloading files work, or there is a button to open the page in an external browser | P2 | Web | Real device | |
| CBR-0302 | Chrome on Android | An Android phone | 1. Run the main flow by touch | It works correctly; the address bar hiding / showing does not shift the layout | P1 | Web | Real device | |
| CBR-0303 | Tapping a text field does not zoom the page | Web on a phone | 1. Tap a text field | The page does not zoom in and shift by itself (the font size of the field is large enough) | P2 | Web | Real device | |

## Re-run on the device matrix

Re-run the cases below on Chrome, Safari (macOS, iPad, iPhone), Firefox, Edge:
- INV-0501, INV-0502, INV-0503 (URL, back / forward, reload)
- IPT-0101, IPT-0103 (scroll wheel, horizontal scrolling)
- DCH-0201 (newly deployed version)
- IKB-1007 (keyboard on mobile web), RAU-0305 (autoplay blocking)

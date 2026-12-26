# Network types

*English* · [Tiếng Việt](../../../vi/testcase/catalog/compatibility/network_type.md)

Aspect: Compatibility (C) · Code: CNW · Related: RNW (losing the connection, unstable network, server errors), PNW (data usage), PLD (loading speed)
Checks what is specific to each type of network: Wi-Fi, 4G / 5G, slow 3G, Wi-Fi that needs sign-in, VPN / proxy, networks that block domains, IPv6. Cases on losing the connection and unstable networks are in `reliability/network_recovery.md`.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Connection types |
| 02 | Networks with special conditions |

## 01. Connection types

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CNW-0101 | 4G / 5G mobile network | Wi-Fi is off | 1. Run the main flow, load images and videos | It works correctly; images and videos have the quality designed for mobile networks | P1 | Android, iOS | Real device | |
| CNW-0102 | Slow 3G-like network | The bandwidth is limited to 3G-like speed | 1. Run the main flow | It can be used; there is a loading indicator; a message shows when the wait times out | P2 | All | Manual | Network Link Conditioner, browser tools |
| CNW-0103 | Switching Wi-Fi ↔ mobile network during an upload, a download or a call | A file is being uploaded or downloaded / a video call is in progress | 1. Move out of Wi-Fi range | The transfer / call does not have to start over from the beginning; no data is lost | P2 | Android, iOS | Real device | |
| CNW-0104 | Mobile data is restricted for the app | Mobile data is turned off for this app only | 1. Open the app when only a mobile network is available | A clear message says there is no connection; the app does not hang | P3 | Android, iOS | Real device | |

## 02. Networks with special conditions

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| CNW-0201 | Wi-Fi that needs sign-in (captive portal) | Coffee shop / hotel Wi-Fi, not signed in yet | 1. Open the app | A clear message says there is no connection / a clear error shows; the Wi-Fi sign-in page is not mistaken for data | P3 | Android, iOS | Real device | |
| CNW-0202 | VPN, proxy | A company VPN / proxy is on | 1. Run the main flow | It works correctly; if it is blocked, a clear error shows | P2 | All | Manual | |
| CNW-0203 | The network blocks third-party domains | A network that blocks secondary services (fonts, maps, analytics) | 1. Open the app | The main functions still work | P3 | All | Manual | |
| CNW-0204 | IPv6-only network | An IPv6-only network (an App Store requirement) | 1. Run the main flow | The app can connect to the server | P2 | iOS | Expert | Apple – IPv6 |

## Re-run on the device matrix

Re-run on Wi-Fi, 4G and a slow 3G-like network:
- RNW-0101, RNW-0102, RNW-0201 (losing the connection / back online)
- PLD (data loading speed)

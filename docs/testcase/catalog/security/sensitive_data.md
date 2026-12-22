# Sensitive data

*English* · [Tiếng Việt](../../../vi/testcase/catalog/security/sensitive_data.md)

Aspect: Security (S) · Code: SSD · Related: SSG (secure storage), SPV (privacy), ICP-04 (blocking copying), CPL-0203 (screenshots by platform), FPU-0203 (notifications on the lock screen), RER-0302 (error logs)
Checks that sensitive data (passwords, codes, national ID, account numbers, private messages) is not exposed: when it is displayed, in the app switcher snapshot, in screenshots / screen recordings, logs, a URL, notifications, the clipboard.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | When displayed |
| 02 | App switcher snapshot, screenshots / screen recording |
| 03 | Logs, URL, clipboard |

## 01. When displayed

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SSD-0101 | Sensitive data is partly masked | A screen with a card number, phone number or national ID | 1. Look at it | Masked as designed (e.g. only the last 4 digits are shown); there is a button to show it in full if the design allows it | P1 | All | Manual | |
| SSD-0102 | Passwords and codes are hidden by default | A field for a password, recovery code or key | 1. Open the screen | Hidden by default; shown only when the user chooses to | P1 | All | Manual | |
| SSD-0103 | Another user's data is shown only when allowed | Another user's profile that has an email address and a phone number | 1. View the profile | As set in that user's privacy settings | P1 | All | Manual | Related: SPV |

## 02. App switcher snapshot, screenshots / screen recording

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SSD-0201 | App switcher snapshot of a sensitive screen | A sensitive screen is open | 1. Open the app switcher | The content of the snapshot is hidden (as designed) | P2 | Android, iOS | Real device | OWASP MASVS PLATFORM |
| SSD-0202 | Taking a screenshot of a sensitive screen | A screen with a recovery key, a password or a sign-in QR code | 1. Take a screenshot | Android: blocked; iOS: detected / hidden, as designed | P1 | Android, iOS | Real device | |
| SSD-0203 | Screen recording, screen sharing | The screen is being recorded / shared | 1. Open a sensitive screen | The content is hidden (as designed) | P2 | Android, iOS | Real device | |

## 03. Logs, URL, clipboard

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SSD-0301 | Sensitive data is not written to the log | A release build, with the device log open (adb logcat, Console) | 1. Sign in and do sensitive actions 2. Look at the log | No password, token, OTP or personal data | P1 | Android, iOS | Expert | OWASP MASVS STORAGE |
| SSD-0302 | Sensitive data is not put in the URL | Web / deep link | 1. Do sensitive actions 2. Look at the URL and the browser history | No token, password or code in the URL | P1 | All | Manual | |
| SSD-0303 | The clipboard is cleared after sensitive data is copied | Copying a recovery code / account number (if copying is allowed) | 1. Copy it 2. Wait for the time set by the design | The clipboard is cleared (as designed) | P3 | All | Manual | |
| SSD-0304 | The error tracking system does not receive sensitive data | A build that sends errors / analytics | 1. Cause an error on a sensitive screen 2. Look at the report | It contains no sensitive data | P1 | All | Expert | |

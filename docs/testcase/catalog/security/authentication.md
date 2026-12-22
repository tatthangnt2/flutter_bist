# Authentication

*English* · [Tiếng Việt](../../../vi/testcase/catalog/security/authentication.md)

Aspect: Security (S) · Code: SAU · Related: SSS (sessions), STK (tokens), SAB (brute-force protection, limits), DFM-03 (passwords), IIP-0701 (autofill), CDV-0202 (devices without biometrics)
Checks sign-in, sign-up, forgotten passwords, OTP, biometrics, signing in with an external account / a QR code.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Test only on a DEV server with test accounts; do not try brute-force password guessing on Production.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Sign-in |
| 02 | Forgotten password, changing the password |
| 03 | OTP |
| 04 | Biometrics, external sign-in, QR codes |

## 01. Sign-in

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SAU-0101 | Signing in with the correct details | A test account | 1. Enter the correct details 2. Sign in | The app opens, signed in to the correct account | P0 | All | Manual, BIST | |
| SAU-0102 | Wrong password, account that does not exist | A test account | 1. Enter a wrong password 2. Enter an account that does not exist | A generic message (it does not reveal whether the account exists, as designed) | P1 | All | Manual | OWASP ASVS 4.0 V2 |
| SAU-0103 | Entering a wrong password many times | A test account | 1. Keep entering a wrong password | A temporary lock / a captcha / a delay after the threshold | P1 | All | Manual | Related: SAB |
| SAU-0104 | An account that is locked / not activated yet | A locked / unverified account | 1. Sign in | A clear message gives the account status and what to do about it | P2 | All | Manual | |
| SAU-0105 | The password is not exposed when it is sent | A tool that shows requests (DEV) | 1. Sign in | The password is sent only over HTTPS in the request body, not in the URL, not in a log | P1 | All | Expert | Related: SEN, SSD |

## 02. Forgotten password, changing the password

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SAU-0201 | A forgotten password can be changed only after verification | The forgotten password feature | 1. Request a password reset with the email address / phone number of another user | The current password does not change until the account owner completes verification (OTP / link) | P0 | All | Manual | |
| SAU-0202 | A reset link / code expires and can be used only once | A reset link / code has been received | 1. Use it a second time 2. Use it after it has expired | Rejected | P1 | All | Manual | |
| SAU-0203 | Changing the password requires the old password | Signed in | 1. Change the password, entering a wrong old password | Rejected | P1 | All | Manual | |
| SAU-0204 | Changing the password ends the other sessions | Signed in on two devices | 1. Change the password on device A | Device B is signed out (as designed) | P2 | All | Manual | Related: SSS |
| SAU-0205 | A new password must follow the rules | The screen for setting a password | 1. Set a weak password / the same password as the old one | Rejected according to the rules (as designed) | P2 | All | Manual | Related: DFM-0302 |
| SAU-0206 | Setting the first password for an external account | An account created with Google or Apple that has no password yet | 1. Open the change password screen | The old password is not asked for; the account owner is verified in another way before a password can be set | P2 | All | Manual | Exception; related: SAU-0203 |
| SAU-0207 | The device where the password is changed can still be used | Signed in on two devices | 1. Change the password on device A | Device A can still be used and is not signed out in the middle of use | P2 | All | Manual | Exception; related: SAU-0204 |

## 03. OTP

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SAU-0301 | An OTP is tied to its recipient | Two accounts both request an OTP | 1. Use A's OTP for B | Rejected | P0 | All | Manual | |
| SAU-0302 | An OTP can be used only once | The OTP has been used | 1. Use it again | Rejected | P0 | All | Manual | |
| SAU-0303 | An expired OTP | The expiry time has passed | 1. Enter the OTP | Rejected, with a resend button | P1 | All | Manual | |
| SAU-0304 | The number of wrong OTP attempts is limited | The OTP screen is open | 1. Keep entering a wrong code until the limit is reached | That OTP is locked, and a new code must be requested | P1 | All | Manual | Related: SAB |
| SAU-0305 | Resending an OTP is limited | The OTP screen | 1. Keep tapping the resend button | There is a waiting time between two sends, and the number of sends is limited | P1 | All | Manual | Related: SAB |

## 04. Biometrics, external sign-in, QR codes

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SAU-0401 | Turning biometric sign-in on / off | A device with fingerprint / face recognition | 1. Turn it on 2. Sign in with biometrics 3. Turn it off | Works; once it is off, it can no longer be used | P2 | Android, iOS | Real device | |
| SAU-0402 | Adding a new fingerprint / face on the device | Biometrics is turned on in the app | 1. Add a new fingerprint in the device settings 2. Open the app | The app asks for the password again (as designed) | P2 | Android, iOS | Real device | OWASP MASVS AUTH |
| SAU-0403 | Signing in with an external account | Google / Apple / Zalo | 1. Sign in 2. Cancel halfway | The correct account; canceling goes back to the sign-in screen with no error | P1 | All | Real device | |
| SAU-0404 | Signing in with a QR code scanned by another device | A signed-in device scans the code on the new device | 1. Scan the code 2. Confirm / reject | The new device is signed in only after confirmation; the code expires quickly; after a rejection, the new device cannot get in | P1 | All | Real device | |
| SAU-0405 | Signing out of an external account | Signed in with Google | 1. Sign out of the app 2. Sign in again | The user can choose an account again (as designed) | P3 | All | Manual | |

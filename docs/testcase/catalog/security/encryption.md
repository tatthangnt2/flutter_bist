# Encryption and secure connections

*English* · [Tiếng Việt](../../../vi/testcase/catalog/security/encryption.md)

Aspect: Security (S) · Code: SEN · Related: SSG (secure storage), STK (tokens), SAU-0105 (the password when it is sent), CNW-0202 (VPN, proxy)
Checks that connections are always secure (HTTPS, certificates) and checks the end-to-end encryption feature (if any): device keys, signing in on a new device, key recovery, security codes.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Secure connections |
| 02 | End-to-end encryption |

## 01. Secure connections

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SEN-0101 | Every connection uses HTTPS | A tool that shows traffic (a proxy on DEV) | 1. Go through the main flow | No plain HTTP requests (including images, fonts, analytics) | P0 | All | Expert | OWASP MASVS NETWORK |
| SEN-0102 | An invalid certificate is rejected | A proxy with a self-signed certificate that is not trusted | 1. Open the app through the proxy | The app does not connect and shows an error; the certificate check is not skipped | P1 | All | Expert | |
| SEN-0103 | Certificate pinning (if designed) | An app that uses certificate pinning | 1. Use a proxy with a certificate that the device trusts | Rejected | P3 | Android, iOS | Expert | |
| SEN-0104 | The real-time connection is secure | Chat / a live stream that uses WebSocket | 1. Look at the connection | It uses wss / TLS | P1 | All | Expert | |

## 02. End-to-end encryption

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SEN-0201 | Signing in on a new device with encrypted messages | An account with encrypted messages, a new device | 1. Sign in on the new device | There is a clear step to recover the key; the app does not hang at "preparing encryption" | P1 | All | Manual | |
| SEN-0202 | Recovering with a recovery code / PIN | There is a recovery code | 1. Enter the correct code 2. Enter a wrong code | Correct: the old messages can be read; wrong: an error is shown, and the number of attempts is limited | P1 | All | Manual | |
| SEN-0203 | The server cannot read the content | Encrypted messages | 1. Look at the data stored on the server (DEV) | There is only ciphertext | P1 | All | Expert | |
| SEN-0204 | Verifying the security code | Two people in an encrypted conversation | 1. Compare the security codes 2. One of them changes devices | The codes match; after the device change, a message says that the key has changed | P2 | All | Manual | |
| SEN-0205 | Sending when the recipient's device has no key yet | The recipient has not set up encryption yet | 1. Send a message | As designed (the app waits / shows a message); plaintext is not sent unexpectedly | P1 | All | Manual | |

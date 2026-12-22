# Abuse protection, rate limits

*English* · [Tiếng Việt](../../../vi/testcase/catalog/security/abuse_rate_limit.md)

Aspect: Security (S) · Code: SAB · Related: SAU-0103 (wrong password many times), SAU-0304, SAU-0305 (OTP), DBV-0304 (limits per period of time), SAZ-0103 (features that work without signing in), PLT (load capacity)
Checks features that can be abused: sending SMS / email / OTP, sign-up, posting, mass messaging, reporting, blocking; costly features can be called only after authentication and have limits.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Test only on a DEV server, with test phone numbers / email addresses; do not send in bulk to real people.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Costly features |
| 02 | Spam, harmful content |

## 01. Costly features

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SAB-0101 | Sending SMS / email requires authentication | An API that sends SMS or email (DEV) | 1. Call it without signing in 2. Call it with a number / content of your choice | Rejected; it is not possible to send content of your choice to a number of your choice | P0 | All | Expert | |
| SAB-0102 | Rate limit per user / device / IP | The features for sending a code and signing up | 1. Call them repeatedly, past the threshold | Blocked temporarily, with a message saying when to try again; the limit is not lost when the server restarts | P1 | All | Expert | |
| SAB-0103 | The limit cannot be bypassed with a forged header | A limit per IP | 1. Change the X-Forwarded-For header (DEV) | The limit still applies correctly | P2 | All | Expert | |
| SAB-0104 | Captcha when there are signs of automation | Sign-up, sign-in, sending a code | 1. Do the action quickly many times | A captcha / verification step appears (as designed) | P2 | All | Manual | |
| SAB-0105 | The feature can be used again when the temporary block is over | The user has just been blocked temporarily because of too many actions | 1. Wait exactly as long as the message said 2. Do the action again | It works, and the counter starts again from the beginning | P2 | All | Manual | Near-exception; related: SAB-0102 |

## 02. Spam, harmful content

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SAB-0201 | Posting and messaging in bulk | A test account | 1. Keep posting / sending messages | The account is limited after the threshold | P2 | All | Manual | |
| SAB-0202 | Creating many accounts | Repeated sign-ups on the same device | 1. Sign up many times | Limited / verification is required (as designed) | P3 | All | Manual | |
| SAB-0203 | Reporting content | The report feature | 1. Report a piece of content 2. Report it again | The report is recorded once, and the user gets feedback; the same content cannot be reported repeatedly | P2 | All | Manual | |
| SAB-0204 | Blocking a user takes effect at once | The block feature | 1. Block a user 2. Have the blocked user try to make contact | Contact is not possible (as in SAZ-0205); unblocking restores it correctly | P1 | All | Manual | |
| SAB-0205 | Content that is filtered / pending approval | Banned words, sensitive content (if there is a filter) | 1. Post content that contains a banned word | Blocked / pending approval / a warning, as designed | P2 | All | Manual | |

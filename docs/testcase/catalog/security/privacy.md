# Privacy

*English* · [Tiếng Việt](../../../vi/testcase/catalog/security/privacy.md)

Aspect: Security (S) · Code: SPV · Related: SSD (sensitive data), SAZ-0205 (blocking users), FIN-0202 (safe defaults), SIV-0204 (location metadata), SOP (OS permissions)
Checks the privacy of users: private by default, consent before collecting / making public, withdrawing consent, account deletion, privacy policy, blocking.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Defaults, consent |
| 02 | Deleting the account and data |
| 03 | What other users can see |

## 01. Defaults, consent

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SPV-0101 | Options that make something public are off by default / the app asks first | A feature that makes the user's name, location or activity public | 1. Use it for the first time | Private by default, or the app asks and the user agrees before anything is sent | P0 | All | Manual | |
| SPV-0102 | Consent comes before data collection and tracking | The app has analytics, ads, tracking | 1. Open the app for the first time | The app asks for consent (iOS: App Tracking Transparency if it tracks); if the user refuses, nothing is collected | P1 | All | Manual | Vietnam's Personal Data Protection Law 91/2025/QH15, Decree 356/2025/ND-CP |
| SPV-0103 | Withdrawing consent | Consent has been given | 1. Withdraw it in the settings | Collection stops; this applies at once | P2 | All | Manual | |
| SPV-0104 | The privacy policy and terms can be opened | The sign-up / settings screen | 1. Open the links | The correct page opens, in the correct language, in the latest version | P2 | All | Manual | |
| SPV-0105 | The data declared on the store matches reality | The App Privacy / Data safety declaration | 1. Compare it with the data the app really sends | They match | P2 | Android, iOS | Expert | Apple App Privacy, Google Data safety |

## 02. Deleting the account and data

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SPV-0201 | Deleting the account in the app | A test account on DEV | 1. Find the account deletion option and delete the account | The option is in the app (Apple requires it); there is a confirmation; after that, it is not possible to sign in | P1 | All | Manual | |
| SPV-0202 | Data after the account is deleted | A test account on DEV | 1. Look at the posts, comments and messages that the account had | They are deleted / anonymized as the policy says and within its time limit | P2 | All | Manual | |
| SPV-0203 | Downloading your own data (if available) | A feature that exports personal data | 1. Request the export | You receive all of your own data, with no data of other users | P3 | All | Manual | |

## 03. What other users can see

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SPV-0301 | The settings for who can see what are respected | A profile / post is set to friends only / only me | 1. View it from different kinds of other accounts | Only the chosen audience can see it (including through search, sharing, notifications) | P1 | All | Manual | |
| SPV-0302 | Online status and seen status | An option that hides the status | 1. Turn on the option 2. Look from another account | The status is not exposed | P2 | All | Manual | |
| SPV-0303 | The location is shared only when the user chooses to | A feature that involves location | 1. Use the feature | The location is sent only when the user chooses to send it; public photos do not carry a location | P1 | All | Manual | |

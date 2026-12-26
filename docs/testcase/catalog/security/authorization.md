# Authorization

*English* · [Tiếng Việt](../../../vi/testcase/catalog/security/authorization.md)

Aspect: Security (S) · Code: SAZ · Related: FIN-0104 (not enough permission), FUP-0204, FDL-0204 (editing, deleting another user's record), FDT-0202 (viewing a record without permission), FRU-0301 (rules by role), SAP (API)
Checks that users can do only what they have permission to do: by role, by ownership, by blocked / private status; permission is checked on the server, not only by hiding the button.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Run the cases that call the API directly only on a DEV server with test accounts.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Permissions by role |
| 02 | Access to other users' data |
| 03 | Permissions that change during use |

## 01. Permissions by role

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SAZ-0101 | Every feature checks permissions on the server | A list of the features that need a permission | 1. Call the API of the feature with an account that does not have enough permission (DEV) | Rejected (403); hiding the button in the app is not the only protection | P0 | All | Expert | |
| SAZ-0102 | The role × feature matrix | Several roles | 1. Sign in with each role 2. Try each feature | As in the permission matrix in the documents | P1 | All | Manual | |
| SAZ-0103 | Only public features work without signing in | A list of every API that does not require sign-in | 1. Go through the list 2. Call each API without a token (DEV) | Only an API designed to be public returns data; no personal data is exposed, and there are no write actions / costly actions | P0 | All | Expert | |
| SAZ-0104 | Access is denied by default | A new endpoint that has no permission assigned yet | 1. Call it without a token | Rejected (the server has a default policy that requires sign-in) | P1 | All | Expert | OWASP ASVS 4.0 V4 |

## 02. Access to other users' data

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SAZ-0201 | Changing the record ID to view another user's record (IDOR) | You know the ID of a record that belongs to account B | 1. Sign in as A 2. Open a URL / open a deep link / call the API with the ID of B's record | Rejected | P0 | All | Manual, Expert | OWASP WSTG – IDOR |
| SAZ-0202 | Changing the user ID in a write request | An edit request that contains a user ID | 1. Send the edit request with the ID of another user (DEV) | The server uses the signed-in user, not the ID that was sent | P0 | All | Expert | |
| SAZ-0203 | Looking up personal data by an identifier | A feature that looks up data by national ID / phone number / email | 1. Look up data with the identifier of another user | Authentication is required, and only your own data is returned | P0 | All | Manual, Expert | |
| SAZ-0204 | Private attachments | A link to a file of a private record | 1. Open the file link while not signed in / with another account | Rejected, or the link expires and cannot be guessed | P1 | All | Manual | |
| SAZ-0205 | A blocked user cannot view or contact the user who blocked them | A has blocked B | 1. As B, search for A, view A's profile, send A a message, comment on A's content | As designed for blocking | P1 | All | Manual | Related: SPV |

## 03. Permissions that change during use

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SAZ-0301 | A permission is removed while the feature is open | An admin removes the permission of a user who is using the feature | 1. As that user, keep using the feature | Rejected at the next request; the UI updates | P1 | All | Manual | Related: DCF-0203 |
| SAZ-0302 | A new permission is granted | An admin grants an additional permission | 1. As that user, refresh / reopen the app | The new feature is visible (as designed; no need to sign in again if the design says so) | P2 | All | Manual | |
| SAZ-0303 | Leaving a group / being removed from a group | A member of a private group | 1. Have the member removed from the group 2. As that member, open the group's content | New content cannot be viewed; old links are rejected | P1 | All | Manual | |

# API access

*English* · [Tiếng Việt](../../../vi/testcase/catalog/security/api_access.md)

Aspect: Security (S) · Code: SAP · Related: SAZ (authorization), SSS (sessions), SIV (input), UER-0302 (no technical error details are exposed), SAB (rate limits)
Checks the API side: authentication is required, no extra data is returned, error messages do not expose internal details, CORS, documentation / debugging tools are not exposed to the outside.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Run these cases only on a DEV server; do not scan Production and do not send test data to it. Only SAP-0302 opens a few known paths on Production, to look at them, not to scan.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Request authentication |
| 02 | Returned data, error messages |
| 03 | API-side configuration |

## 01. Request authentication

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SAP-0101 | A request with no token / an invalid token | An API that requires sign-in | 1. Call it without a token 2. Call it with a token in the wrong format / with a wrong signature | 401, no data is returned | P0 | All | Expert | OWASP API Security Top 10 |
| SAP-0102 | A forged token signed with a guessable key | An API that uses JWT | 1. Sign a token with a default key / a key found in open-source code 2. Call the API with that token | Rejected (the signing key is secret and is not in the repo) | P0 | All | Expert | |
| SAP-0103 | A token from another environment | A DEV token used on a different server | 1. Make the call | Rejected | P2 | All | Expert | |

## 02. Returned data, error messages

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SAP-0201 | No extra fields are returned | An API that returns a list of users / a user profile | 1. Look at the response | No password hash, no token, no email address / phone number of another user beyond what the design allows | P0 | All | Expert | OWASP API3 |
| SAP-0202 | Errors do not expose internal details | A server error is caused on purpose (DEV) | 1. Look at the error response | No stack trace, SQL statement, file path or raw `ex.Message` | P1 | All | Expert | |
| SAP-0203 | Pagination has a page size limit | A list API | 1. Call it with a very large page size | The server limits the page size | P2 | All | Expert | Related: PLT |

## 03. API-side configuration

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SAP-0301 | CORS allows only permitted origins | Web | 1. Call the API from a page on an unknown origin | The browser blocks it (the server does not allow all origins) | P1 | Web | Expert | |
| SAP-0302 | API documentation and debug pages are not public | The Production version | 1. Try the path of the API documentation / the technical admin page | It cannot be accessed from outside (as designed) | P1 | All | Expert | Related: SCF |
| SAP-0303 | Unused HTTP methods are turned off | An API | 1. Send an HTTP method that is not supported | 405, no 500 error | P3 | All | Expert | |

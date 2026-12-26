# Security configuration

*English* · [Tiếng Việt](../../../vi/testcase/catalog/security/config.md)

Aspect: Security (S) · Code: SCF · Related: STM-0204 (debugging is not allowed), SAP-0302 (API documentation), STK-02 (keys, secrets)
Checks the configuration of the release build: no test tools are left, the server is correct, there are no default accounts, no more permissions are requested than needed.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Release build |

## 01. Release build

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| SCF-0101 | No test menu or option to switch servers is left | The store build | 1. Look for a test menu, a button that switches servers, a secret gesture | There are none (unless they are kept on purpose for testers and are protected) | P0 | All | Manual | |
| SCF-0102 | The app points to the correct Production server | The store build | 1. Look at the host in the log / in the requests | It is the correct Production server; the test build points to DEV | P0 | All | Manual | |
| SCF-0103 | Verbose logging is off | The store build | 1. Look at the device log | No verbose log is printed, no sensitive data is printed | P1 | Android, iOS | Expert | Related: SSD-0301 |
| SCF-0104 | There is no default account / password | A newly installed system / a release build | 1. Try a default account (admin / admin) | It cannot be used to sign in | P0 | All | Expert | |
| SCF-0105 | Only the permissions that are needed are declared | The files that declare permissions (AndroidManifest, Info.plist) | 1. Compare the declared permissions with the features that use them | No unnecessary permission is declared; every iOS permission has an explanation string | P2 | Android, iOS | Expert | Related: SOP |
| SCF-0106 | The network configuration does not allow plain HTTP | The app's network security configuration | 1. Look at the configuration | The option that allows plain HTTP is not turned on (apart from exceptions that have a reason) | P1 | Android, iOS | Expert | Related: SEN-0101 |
| SCF-0107 | The server defaults are secure | The server configuration | 1. Go through the default authentication policy, CORS, the security headers | Blocked by default; only what is needed is open (as designed) | P1 | All | Expert | |

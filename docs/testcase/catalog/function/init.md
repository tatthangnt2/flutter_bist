# Initialization, opening a feature

*English* · [Tiếng Việt](../../../vi/testcase/catalog/function/init.md)

Aspect: Function (F) · Code: FIN · Related: INV-03 (opening screens), RIN (app startup), SAZ (permissions), FST (settings)
Checks opening a feature: from every entry point, with the correct data, with the correct permissions, default values, first-time guide.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Entry points, permissions |
| 02 | Default values, first use |

## 01. Entry points, permissions

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FIN-0102 | The screen name and labels are correct | The feature is open | 1. Look at the title and labels | As documented / designed | P2 | All | Manual, BIST | |
| FIN-0103 | Opening a feature when not signed in / as a guest | Not signed in | 1. Open a feature that needs an account | Access is blocked / the user is asked to sign in, as designed; after signing in, the app goes back to the feature | P1 | All | Manual | Related: SAZ |
| FIN-0104 | Opening a feature without enough permission | An account without the required permission / role | 1. Open the feature | The entry point is hidden; opening it directly (link) shows a message that there is no permission | P1 | All | Manual | Related: SAZ |
| FIN-0105 | A feature turned off by configuration | The feature is turned off (remote configuration, by region, by version) | 1. Look for the entry point | It is hidden / a message shows, as designed; no error | P2 | All | Manual | |

## 02. Default values, first use

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FIN-0201 | The default values are correct | A create / filter / settings screen | 1. Open it | The default values are as documented | P1 | All | Manual | |
| FIN-0202 | The defaults are safe for privacy | An option to make something public / share it | 1. Open it | The default is the safe choice (as in SPV) | P1 | All | Manual | |
| FIN-0203 | First-time guide | A feature with a guide | 1. Open it for the first time 2. Open it for the second time | The guide shows the first time, can be skipped, and does not show again | P3 | All | Manual | |
| FIN-0204 | Opening a feature when the required data is not there yet | Data the feature needs first is missing (no profile yet, no organization chosen yet) | 1. Open the feature | The app guides the user to add the missing data; no error | P2 | All | Manual | |

# Conditions and business rules

*English* · [Tiếng Việt](../../../vi/testcase/catalog/function/business_rule.md)

Aspect: Function (F) · Code: FRU · Related: DVL-04 (constraints between fields), DBV-0304 (limits per period of time), DTZ-04 (expiry), SAZ (permissions), DCF-0202 (the status has changed)
Template cases for checking every business rule: each rule has cases where it is met / not met, combinations of conditions (decision table), status changes, limits by role and time. The content of a specific rule goes into separate cases in the flow's test suite.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Met / not met, combinations of conditions |
| 02 | Status changes |
| 03 | Roles, time, configuration |

## 01. Met / not met, combinations of conditions

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FRU-0101 | Each rule has a case that meets it and a case that does not | The list of rules from the documents | 1. For each rule, do the action once with the rule met and once with the rule not met | Met: the action is allowed; not met: the action is blocked, with the reason | P0 | All | Manual | |
| FRU-0102 | Combinations of several conditions (decision table) | A rule that depends on several conditions | 1. Make a decision table 2. Run each column | The result of each column is as documented | P1 | All | Manual | |
| FRU-0103 | An action that does not apply is hidden / disabled | A rule makes an action not applicable | 1. Look at the screen | The action is hidden / disabled, with an explanation (as designed) | P2 | All | Manual | Related: UST-02 |
| FRU-0104 | Rules are applied both in the app and on the server | An important rule | 1. Get around the rule by calling the API directly (DEV) | The server blocks it | P1 | All | Expert | Related: DVL-0501 |
| FRU-0105 | Hidden limits are written in the documents | A calculation with an upper limit / a lower limit / rounding | 1. Compare the code / the result with the documents | Every limit is written in the business documents | P2 | All | Manual | |

## 02. Status changes

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FRU-0201 | Every valid status change | A record with a lifecycle (draft → pending approval → published → closed) | 1. Go through each status change | The status changes correctly, and the right users are allowed to change it | P1 | All | Manual | |
| FRU-0202 | An invalid status change is blocked | A record with a lifecycle (draft → pending approval → published → closed) | 1. Try to skip a step / go back when that is not allowed | Blocked | P1 | All | Manual | |
| FRU-0203 | The available actions depend on the status | Each status | 1. Look at the actions that can be done | As documented (e.g. a closed record cannot be edited) | P2 | All | Manual | |

## 03. Roles, time, configuration

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FRU-0301 | Rules by role | Several roles | 1. Do the same action with each role | Each role has exactly the permissions given in the documents | P1 | All | Manual | Related: SAZ |
| FRU-0302 | Rules by time | A rule tied to a point in time (deadline, opening time) | 1. Do the action before, exactly at and after that time | As documented | P1 | All | Manual | Related: DTZ |
| FRU-0304 | Changing the configuration of a rule | A rule that can be configured (admin) | 1. Change the configuration 2. Do the action | The new rule applies, from the point in time set by the design | P2 | All | Manual | Related: DCF-0204 |

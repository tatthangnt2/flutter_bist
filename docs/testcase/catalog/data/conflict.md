# Conflicts when several places edit

*English* · [Tiếng Việt](../../../vi/testcase/catalog/data/conflict.md)

Aspect: Data (D) · Code: DCF · Related: DSY (sync), DDU-0103 (creating duplicates at the same time), DIT (consistency), SAZ (permission changes)
Checks what happens when two devices / two users edit the same data, when deleted data is edited, or when data is edited offline while the version on the server has changed.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Two places edit the same data |
| 02 | Editing data whose status has changed |

## 01. Two places edit the same data

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DCF-0101 | Two devices edit the same record | The edit screen of the same record is open on devices A and B, and both edit the same field | 1. Save on A 2. Then save on B | B is told that the data has changed and chooses which version to keep; A's data is not lost without a message | P1 | All | Manual | |
| DCF-0102 | The conflict message is easy to understand | Devices A and B are editing the same record, and A has already saved | 1. Save on B | It says clearly who made the change / when it was made, and there is a way to reload without losing what B entered | P2 | All | Manual | Related: UER-0301 |
| DCF-0103 | Two users edit different fields | Two users edit two different fields of the same record | 1. Have both users save | As designed (merged, or a conflict is reported); the other user's field is not lost silently; if the project has not recorded its choice, the result is "not tested" | P2 | All | Manual | |
| DCF-0104 | Editing offline when the server data has changed | Edited while offline; in the meantime the version on the server was edited | 1. Go back online | As designed (a conflict is reported / an overwrite rule applies); the user knows the result; if the project has not recorded its choice, the result is "not tested" | P2 | All | Manual | Related: DSY |

## 02. Editing data whose status has changed

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DCF-0201 | Editing a record that has been deleted | The edit screen is open; another user deletes the record | 1. Save | A message says the record no longer exists; it is not created again unexpectedly | P1 | All | Manual | |
| DCF-0202 | Acting on a record whose status has changed | The record was changed to approved / closed somewhere else | 1. Do an action that fits the old status | Rejected with a clear reason; the screen updates to the new status | P1 | All | Manual | Related: FRU |
| DCF-0203 | Permission is revoked while editing | Editing is in progress; the permission is removed | 1. Save | Rejected, with a message that the user no longer has permission | P2 | All | Manual | Related: SAZ |
| DCF-0204 | An old version of the configuration | An action based on an old configuration (a price or rule that has just changed) | 1. Submit | As designed (the rule in force at the time of the action applies / a message says a reload is needed) | P3 | All | Manual | |

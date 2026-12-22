# Crash and reopen

*English* · [Tiếng Việt](../../../vi/testcase/catalog/reliability/crash_restart.md)

Aspect: Reliability (R) · Code: RCR · Related: RER (errors), RRS (restoration), DIT-0302 (closing the app while it is saving), RIN (startup)
Checks the app after a crash or after it was stopped completely: it can be reopened, it does not crash again and again, saved data is still there; actions that used to cause a crash no longer do.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Reopening after a crash / a complete stop |
| 02 | Re-checking actions that used to cause a crash |

## 01. Reopening after a crash / a complete stop

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RCR-0101 | Reopening after a crash does not crash again | The app has just crashed (a test build with a button that causes a crash, or a known bug that was reproduced) | 1. Reopen the app | It opens normally and does not crash right away | P0 | All | Real device | |
| RCR-0102 | Saved data is still there after a crash | There is saved data and an automatically saved draft | 1. Cause a crash 2. Reopen the app | The saved data is still there; the draft is still there (as designed) | P1 | All | Real device | Related: DST |
| RCR-0103 | Force-stopping the app, then reopening it | The app is in use | 1. Force stop the app / swipe it away 2. Reopen it | It reopens normally, no crash; saved data and automatically saved drafts are still there | P1 | Android, iOS | Manual | |
| RCR-0104 | Restarting the device | The app has notifications and background tasks | 1. Restart the device | The app receives notifications again, and scheduled tasks are still there (as designed) | P2 | Android, iOS | Real device | Related: FPU |
| RCR-0105 | Web: the browser discards the tab / the tab crashes | Web, the tab has been in the background for a long time | 1. Go back to the tab, which then reloads | The page reloads on the correct screen according to the URL; the sign-in session is still there | P3 | Web | Manual | |

## 02. Re-checking actions that used to cause a crash

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RCR-0201 | Repeating the steps of a crash that was fixed | A list of fixed crashes (known issues, issue tracker) | 1. Repeat exactly the same steps | It no longer crashes | P0 | All | Real device | |
| RCR-0202 | Crashes reported by the monitoring system | The error monitoring system has new crashes | 1. Look at the most frequent crashes of the previous version | They are fixed in the new version or have their own test cases | P1 | All | Tool | Related: RER-0301 |

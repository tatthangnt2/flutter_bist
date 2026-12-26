# User settings

*English* · [Tiếng Việt](../../../vi/testcase/catalog/function/settings.md)

Aspect: Function (F) · Code: FST · Related: DST-0103 (saving settings), UCO-0205 (the app's light / dark mode), FPU-0302 (turning off notifications), CLC (language), SPV (privacy)
Checks the settings that users change themselves: applied at once in every related place, kept after closing the app / signing in again / changing devices, restoring the defaults, right for the platform.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Applying settings |
| 02 | Saving, restoring, platforms |

## 01. Applying settings

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FST-0101 | A setting applies immediately in every place | A settings screen with no Save button (switches, badge style, language, the app's font size) | 1. Change a setting 2. Look at the related screens | It applies at once on every related screen, with no need to tap Save | P1 | All | Manual | |
| FST-0102 | Settings that apply to notifications and the server | A setting that affects the server side (receiving notifications, privacy) | 1. Change it 2. Check from another account / with a notification | It is applied correctly on the server side | P1 | All | Manual | Related: FPU, SPV |
| FST-0103 | Settings that depend on each other | A child setting that has an effect only when its parent setting is on | 1. Turn the parent off | The child setting is disabled / hidden, as designed | P2 | All | Manual | |
| FST-0104 | Error while saving a setting | The server has an error | 1. Change the setting | An error is shown, and the state goes back to what it was (as in UST-0401) | P2 | All | Manual | |
| FST-0105 | A setting applies when Save is tapped | A settings screen with a Save button | 1. Change a setting, leave the screen and choose to discard the change, look at the related screens 2. Change it again, tap Save, look at the related screens | Nothing is applied before Save is tapped; after Save is tapped, the setting applies at once on every related screen | P1 | All | Manual | Related: FST-0101 |

## 02. Saving, restoring, platforms

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FST-0201 | Settings are kept after closing the app | A setting has been changed | 1. Force-quit the app, reopen it | The setting is kept | P1 | All | Manual | Related: DST-0103 |
| FST-0202 | Settings are kept after signing in again / changing devices | A setting that is stored on the server | 1. Sign out and sign in again 2. Sign in on another device | The setting is kept both times | P2 | All | Manual | |
| FST-0203 | Restoring the default settings | There is a restore button | 1. Tap it | The settings go back to exactly the documented default values | P3 | All | Manual | Related: FIN-0201 |
| FST-0204 | Only the settings that apply to the platform are shown | A setting that only makes sense in the app (saving to the device, vibration) | 1. Open the settings on the web | Options that do not apply are not shown / are disabled | P3 | Web | Manual | |
| FST-0205 | The settings items can be found | A settings item you need to use | 1. Look for it on the settings screen | It is in a sensible place; no item that the documents mention is missing | P2 | All | Manual | |
| FST-0206 | The settings of one account do not apply to another account | Two accounts share one device | 1. With account A, change a personal setting 2. Sign in with account B | B keeps B's own settings | P1 | All | Manual | Near-exception |
| FST-0207 | Settings that belong to the device are kept after signing out | A language and a light / dark mode have been chosen | 1. Sign out | The sign-in screen still uses the chosen language and mode | P2 | All | Manual | Exception; related: SSS-0102 |

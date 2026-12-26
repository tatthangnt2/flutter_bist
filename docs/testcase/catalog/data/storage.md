# Saving and reading back

*English* · [Tiếng Việt](../../../vi/testcase/catalog/data/storage.md)

Aspect: Data (D) · Code: DST · Related: DSY (sync), DCH (cache), SSG (secure storage), RRS (state restoration), CAV (app updates)
Checks that saved data is read back correctly: after closing the app, updating the app, signing out; drafts; leaving a screen without saving.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Saving and reading back |
| 02 | Drafts, leaving a screen without saving |
| 03 | After closing the app, updating, signing out |

## 01. Saving and reading back

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DST-0101 | Every field is read back | A record was saved with every field filled in | 1. Reopen the details and the edit screen | Every field has the value that was saved | P0 | All | Manual, BIST | |
| DST-0102 | Saving special characters and long text | Data with diacritics, emoji, new lines, a long string | 1. Save it 2. Read it back | Unchanged, no characters are lost, no strange characters are added | P1 | All | Manual | Related: DUC |
| DST-0103 | User settings are saved | A setting is changed | 1. Change it 2. Close the app, reopen it | The setting is still there | P1 | All | Manual | Related: FST |
| DST-0104 | The entered data is not lost when saving fails | The server has an error during saving | 1. Save | An error is shown; the entered data is still there to try again | P1 | All | Manual | Related: DVL-0305 |

## 02. Drafts, leaving a screen without saving

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DST-0201 | Leaving a screen without saving | Data has been partly entered | 1. Leave the screen (Back, switching tabs, a notification) | The app asks / saves a draft by itself, as designed; nothing is lost silently | P1 | All | Manual | |
| DST-0202 | A reopened draft has all its data | There is a draft with text, photos, an audio recording | 1. Open the draft | All the text and attachments are there, with the correct size / duration | P1 | All | Manual | |
| DST-0203 | Drafts are not mixed up between posts | Several drafts / several fields for writing | 1. Write a draft in two places | Each place keeps its own draft | P2 | All | Manual | |
| DST-0204 | The draft is deleted after sending | Sending from a draft | 1. Send it successfully | The draft is deleted | P2 | All | Manual | |
| DST-0205 | A discarded draft does not come back | Something is partly written, and the app asks when leaving the screen | 1. Leave the screen 2. Choose Discard 3. Reopen the compose screen | The compose screen is empty | P2 | All | Manual, Widget | Exception; related: DST-0201 |

## 03. After closing the app, updating, signing out

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DST-0301 | Data stored on the device is kept after force-quitting the app | Data stored on the device (offline data, settings) | 1. Force-quit the app 2. Reopen it | The data is still there | P1 | All | Manual | |
| DST-0302 | Data is kept after an app update | The old version has data on the device | 1. Install the new version over the old version 2. Open it | The data is still there and can be read | P0 | Android, iOS | Real device | Related: CAV |
| DST-0303 | Signing out deletes the account's data | Signed in, with data on the device | 1. Sign out 2. Sign in with another account | No data of the previous account is shown | P0 | All | Manual | Related: SSG, SSD |
| DST-0304 | Clearing the app data / uninstalling | There is data on the device | 1. Clear the app data (Android) / uninstall and reinstall the app | The app works as if it were new, with no errors; the data on the server can be loaded again | P2 | Android, iOS | Real device | |
| DST-0305 | Web: the browser data is cleared | Web, the site data is cleared / private mode | 1. Reopen the page | It goes back to the signed-out state, with no errors | P2 | Web | Manual | Related: CBR |

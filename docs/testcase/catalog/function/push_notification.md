# Push notifications

*English* · [Tiếng Việt](../../../vi/testcase/catalog/function/push_notification.md)

Aspect: Function (F) · Code: FPU · Related: RLC-04 (events while the app is in the background), INV-04 (opening from a notification), SOP (notification permission), UIC-0405 (badge), CDV (manufacturers that close background apps)
Checks receiving and opening push notifications: by app state (foreground, background, closed), content, opening the correct screen, badge, on / off, signing out, several devices.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Push notifications need a real device (the iOS Simulator can receive simulated notifications, but does not replace a real device).

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Receiving by app state |
| 02 | Content, opening the correct screen |
| 03 | Badge, on / off, accounts |
| 04 | When to notify and when not to |

## 01. Receiving by app state

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FPU-0101 | Receiving a notification while the app is open (in the foreground) | The app is on any screen | 1. Trigger an event that creates a notification | As designed: a notification inside the app / a system banner; no duplicates | P1 | Android, iOS, Web | Real device | Firebase Cloud Messaging |
| FPU-0102 | Receiving a notification while the app is in the background | The app is in the background | 1. Trigger an event | A system notification shows | P0 | Android, iOS, Web | Real device | |
| FPU-0103 | Receiving a notification when the app has been force-quit | The app was swiped away in the app switcher / the device was just restarted | 1. Trigger an event | The notification appears; only an app stopped with Force stop in Android Settings gets none until it is opened again | P0 | Android, iOS | Real device | Related: RCR-0104 |
| FPU-0104 | Notifications on devices whose manufacturer customizes battery saving | Xiaomi, Oppo… in the default mode | 1. Leave the app in the background for a long time 2. Trigger an event | The notification arrives (or the app shows how to turn on the permission to run in the background) | P2 | Android | Real device | Related: CDV |
| FPU-0105 | Web: receiving a notification with the tab closed and the browser open | Web, with the notification permission granted | 1. Close the tab 2. Trigger an event | The notification shows (as designed) | P2 | Web | Manual | |

## 02. Content, opening the correct screen

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FPU-0201 | The notification content is correct | A notification with a person's name and content | 1. Read it | The content is correct; the name shown is the one the recipient has for that person (nickname) | P1 | All | Real device | |
| FPU-0202 | The notification content is in the recipient's language | The recipient uses a different language from the sender | 1. Read it | In the recipient's language | P2 | All | Real device | Related: CLC |
| FPU-0203 | Sensitive content is not exposed in notifications | An encrypted message / private content | 1. Look at the notification on the lock screen | No sensitive content shows (as designed) | P1 | Android, iOS | Real device | Related: SSD |
| FPU-0204 | Tapping a notification opens the correct screen | A notification | 1. Tap it with the app in the foreground / background / closed | The correct screen opens with the correct data; Back goes to a sensible place | P0 | All | Real device | |
| FPU-0205 | Actions on a notification | A notification with buttons (reply, mark as read) | 1. Tap a button on the notification | The action works correctly, with no need to open the app (as designed) | P2 | Android, iOS | Real device | |
| FPU-0206 | Grouping notifications | Many notifications from the same source | 1. Trigger many notifications | They are grouped correctly; no spam | P3 | Android, iOS | Real device | |

## 03. Badge, on / off, accounts

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FPU-0301 | Badge on the app icon | There are unread notifications | 1. Look at the app icon 2. Read them all | A number / dot shows according to the settings; it goes away once they are read | P2 | Android, iOS | Real device | |
| FPU-0302 | Turning off notifications in the app | The notification settings of the app | 1. Turn off one type 2. Trigger an event of that type | No notification of that type arrives; other types still arrive | P1 | All | Real device | Related: FST |
| FPU-0303 | Turning off the system notification permission | Notifications are turned off in the device settings | 1. Trigger an event 2. Turn the permission back on | No notification arrives; once the permission is back on, notifications arrive | P1 | Android, iOS | Real device | Related: SOP |
| FPU-0304 | No notifications after signing out | Signed out | 1. Trigger an event for the previous account | The device does not receive a notification | P0 | All | Real device | Related: SSS |
| FPU-0305 | Notifications on several devices, after switching accounts | An account is signed in on two devices; a device has switched accounts | 1. Trigger an event | The notification goes to exactly the devices that are signed in to the correct account | P1 | All | Real device | Related: RRP-0301 |
| FPU-0306 | No notification for your own actions | You do the action yourself | 1. Do it | You get no notification about yourself (as designed) | P2 | All | Manual | |

## 04. When to notify and when not to

**General rule:** the user is notified exactly once of each event that concerns them.

**Exception, no notification:** the user's own actions (FPU-0306); that exact content is being viewed; notifications are turned off (FPU-0302).

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| FPU-0401 | No notification for the conversation that is being viewed | Conversation A is open | 1. Receive a new message in A | The message shows on the screen; no extra notification shows, and the unread count does not go up | P1 | All | Manual | Exception |
| FPU-0402 | A notification still shows while another conversation is being viewed | Conversation A is open | 1. Receive a new message in B | There is a notification for B; tapping it opens B | P1 | All | Manual | Near-exception |
| FPU-0403 | A notification still shows when the app is in the background with the conversation open | Conversation A is open | 1. Send the app to the background or lock the device 2. Receive a new message in A | There is a system notification | P1 | Android, iOS | Real device | Near-exception |
| FPU-0404 | One event that matches several reasons gives only one notification | The recipient both follows the author and is tagged | 1. Have the author publish a post that tags the recipient | One single notification, which gives the most relevant reason | P1 | All | Manual | General rule |
| FPU-0405 | Being mentioned in a group whose notifications are turned off | Group notifications are turned off; the project has recorded whether a mention gives a notification or not | 1. Have another user mention you in the group | As in the choice the project recorded; if the project has not recorded one, the result is "not tested" | P1 | All | Manual | Near-exception; related: FPU-0302 |
| FPU-0406 | Editing content notifies only the people who were newly added | A post that already tags A | 1. Edit the post, also tag B | B gets a notification; A does not get one again | P1 | All | Manual | Repeat, slow, error |
| FPU-0407 | When content is withdrawn, its old notification goes away too | A notification about a tag or a message has been received | 1. Have the sender remove the tag or delete the content 2. Open the list of notifications | That notification is gone; if the old notification is tapped anyway, a message says the content is no longer available, with no error | P2 | All | Manual | Repeat, slow, error; related: INV-0404 |
| FPU-0408 | A notification already read on another device | Two devices with the same account both receive the notification | 1. Read it on device A 2. Look at device B | The unread count on device B goes down too | P2 | All | Real device | Every variant; related: DSY-0302 |

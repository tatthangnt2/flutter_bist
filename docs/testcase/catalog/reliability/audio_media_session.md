# Audio and video sessions

*English* · [Tiếng Việt](../../../vi/testcase/catalog/reliability/audio_media_session.md)

Aspect: Reliability (R) · Code: RAU · Related: RLC (going to the background, locking the device), RIR (calls, headphones), IHW-0201 (volume buttons), IRP-0402 (tapping play / pause quickly)
Checks audio and video playback in every situation: background playback, lock screen, another app playing, headphones, silent mode, leaving the screen, the playback state in sync between screens.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Background playback, lock screen |
| 02 | Audio conflicts |
| 03 | On / off, leaving the screen, sync |
| 04 | Leaving the screen or changing the content during playback: stop or keep playing |

## 01. Background playback, lock screen

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RAU-0101 | Going to the background during playback | A video, an audio preview or other audio is playing | 1. Send the app to the background | Videos and audio previews stop; audio that is allowed to play in the background follows RAU-0402 | P1 | Android, iOS | Real device | |
| RAU-0102 | Controls on the lock screen and in the control center | Background playback | 1. Lock the device 2. Use the play / pause / seek buttons on the lock screen | They work correctly; the title and image of the track are shown correctly | P2 | Android, iOS | Real device | |
| RAU-0103 | Playing for a long time in the background | A long playlist is playing in the background | 1. Let it play for at least 1 hour | It does not stop abnormally, no abnormal battery drain | P3 | Android, iOS | Real device | Related: PBT |

## 02. Audio conflicts

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RAU-0201 | Another app plays music | The app is playing something | 1. Open another music app and play something | The app pauses (as is standard); after you come back, it continues as designed | P2 | Android, iOS | Real device | |
| RAU-0202 | Opening the app while another app is playing | Another music app is playing | 1. Open the app and go to a screen with audio | As designed (the other music stops / is mixed in / gets quieter) | P2 | Android, iOS | Real device | |
| RAU-0204 | Silent mode (iOS) | The silent switch is on | 1. Play a video / audio / an alert sound | As designed (media still plays, alert sounds are off) | P2 | iOS | Real device | Related: IHW |

## 03. On / off, leaving the screen, sync

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RAU-0301 | Turning sound off in the app makes it completely silent | A setting that turns off background sound / sound effects | 1. Turn everything off 2. Use the screens | There is no sound at all | P1 | All | Manual | |
| RAU-0302 | Leaving a screen that is playing | Something is playing on a screen | 1. Leave the screen | Playback stops; long audio and calls follow RAU-0401, RAU-0403; two streams never play on top of each other | P1 | All | Manual | Related: IRP-0402 |
| RAU-0303 | The playback state is in sync between screens | An item is playing in a list and its details are opened | 1. Look at the play button and the progress | The same state and the same position on every screen | P1 | All | Manual | |
| RAU-0304 | The ringtone and alert sounds are correct | An incoming call, an incoming message | 1. Receive it | The ringtone / alert sound plays according to the settings; it is not silenced by mistake | P1 | Android, iOS | Real device | |
| RAU-0305 | Web: the browser blocks autoplay | Web, no interaction with the page yet | 1. Open a screen that plays audio by itself | No error; there is a button that the user can click to start playback | P2 | Web | Manual | Related: CBR |

## 04. Leaving the screen or changing the content during playback: stop or keep playing

**General rule:** leaving the screen, sending the app to the background or playing other content stops whatever is playing.

**Exception, keeps playing:** music, talks and long audio that the product allows in the background; calls; a video in a picture-in-picture window.

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| RAU-0401 | Long audio keeps playing when you leave the screen | The app allows background playback; music or a talk is playing | 1. Go to another screen in the app | It keeps playing without a break; there is a mini player to pause it and go back to it | P1 | All | Manual | Exception; related: RAU-0302 |
| RAU-0402 | Long audio keeps playing in the background and when the device is locked | The app allows background playback; music or a talk is playing | 1. Send the app to the background 2. Lock the device | It keeps playing; it can be controlled from the lock screen | P1 | Android, iOS | Real device | Exception; related: RAU-0101, RAU-0102 |
| RAU-0403 | A call is not cut off when you leave the call screen | A voice call or a video call is in progress | 1. Go to another screen in the app 2. Send the app to the background 3. Come back | The call continues; there is always a way back to the call screen | P0 | All | Real device | Exception |
| RAU-0404 | Playing another item stops the one that is playing | Several voice messages or audio previews in one list | 1. Play item A 2. Play item B | A stops, and its button goes back to the not-playing state; only B is heard | P1 | All | Manual | General rule; related: IRP-0402 |
| RAU-0405 | Leaving the screen while the content is still loading | Slow network, play was just tapped | 1. Leave the screen before any sound starts 2. Wait until loading finishes | No sound starts by itself after you have left the screen | P1 | All | Manual | Repeat, slow, error; related: IRP-0305 |
| RAU-0406 | Playback that the user paused does not start again by itself | Pause was tapped | 1. Send the app to the background, then come back 2. Answer a call, then end it | Still paused, at the same position as before | P2 | Android, iOS | Real device | Near-exception; related: RIR-0101 |
| RAU-0407 | Opening a menu or sheet on a screen that is playing does not stop playback | Something is playing on a screen | 1. Open a menu or sheet of that same screen 2. Close it | It keeps playing without a break | P2 | All | Manual | Near-exception; related: ISG-0301 |
| RAU-0408 | A video in a list stops when it is scrolled off the screen | A list of posts with a video playing | 1. Scroll until the video is completely out of sight | The video and its sound stop | P1 | All | Manual | Every variant |

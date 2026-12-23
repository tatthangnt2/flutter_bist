# Loading and progress

*English* · [Tiếng Việt](../../../vi/testcase/catalog/ui/loading.md)

Aspect: UI (U) · Code: ULD · Related: UST (states), UEM (empty state), UER (errors), IRP (repeated actions), PLD (loading speed), RNW (network)
Checks how the app tells the user that it is loading or processing: loading indicator, skeleton, progress, blocking repeated actions, long loading, end of loading.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

Tip: use a slow network (limit the bandwidth in Developer options or with the browser's tools) to see the loading state clearly.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Loading indicator |
| 02 | Skeleton, loading in parts |
| 03 | Progress with a percentage |
| 04 | Long loading, failed loading, canceling |
| 05 | Loading finished |

## 01. Loading indicator

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ULD-0101 | An indicator shows when loading takes longer than about 1 second | Slow network | 1. Open a screen / tap an action that calls the server | A loading indicator shows (spinner, bar, skeleton) | P1 | All | Manual | |
| ULD-0102 | The indicator does not flicker when loading is fast | Fast network | 1. Open a screen | No spinner shows for work that finishes in less than about 1 second | P3 | All | Manual | |
| ULD-0103 | The indicator is in the right place | Only part of the screen is loading | 1. Reload one part (e.g. the comments) | The indicator is on the part that is loading, and the rest can be used | P2 | All | Manual | |
| ULD-0104 | The screen reader announces loading | VoiceOver / TalkBack is on | 1. Start an action that loads something | The screen reader reads the loading / loaded state | P2 | Android, iOS | Real device | WCAG 4.1.3; related: UAC |

## 02. Skeleton, loading in parts

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ULD-0201 | The skeleton has the same layout as the real content | A screen that uses a skeleton | 1. Open the screen on a slow network 2. Wait until loading finishes | The layout does not jump when the real data replaces the skeleton | P2 | All | Manual | Web Vitals CLS; related: ULY |
| ULD-0202 | Images that load gradually have a placeholder | Images loaded from the network | 1. Open a screen with many images on a slow network | Each image has a background / a blurred image as a placeholder with the correct aspect ratio, and the layout does not jump | P2 | All | Manual | Related: UIC |
| ULD-0203 | Saved data shows before the refresh | The screen was opened before (there is saved data) | 1. Reopen the screen on a slow network | The old data shows at once, with a refreshing indicator (as designed) | P2 | All | Manual | Related: DCH |
| ULD-0204 | The load-more indicator shows at the end of the list | A list with several pages | 1. Scroll to the end | The loading indicator is at the end, does not cover the content and does not block scrolling | P2 | All | Manual | Related: ISC-0503 |

## 03. Progress with a percentage

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ULD-0301 | File upload progress | Uploading a large file | 1. Choose the file, send it | A percentage / progress bar shows and grows in line with the real progress; it does not stay at 99% for too long | P1 | All | Manual | Related: RCN |
| ULD-0302 | Download progress | Downloading a large file | 1. Tap download | The progress shows; when it finishes, a message says so and the file can be opened | P2 | All | Manual | |
| ULD-0303 | Several progress indicators at the same time | Uploading several files, one of which will fail while uploading (e.g. larger than the server accepts) | 1. Choose several files 2. Wait until the uploads finish | It is clear which tasks are still running and which ones failed | P2 | All | Manual | |
| ULD-0304 | Progress of an action with several steps | An action with several steps (compressing, uploading, processing) | 1. Send | The current step shows (as designed); the user knows what they are still waiting for | P3 | All | Manual | |

## 04. Long loading, failed loading, canceling

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ULD-0401 | Loading that takes too long shows a message and a retry | Very slow network / the server does not respond | 1. Open a screen and wait | After some time (set by the design), a message that it is taking too long and a retry button show; no endless spinner | P1 | All | Manual | Related: RER |
| ULD-0402 | The indicator goes away when loading fails | The connection is lost during loading | 1. Turn the network off while loading | The loading indicator goes away and an error with a way to retry shows (related: UER) | P1 | All | Manual | Related: RNW |
| ULD-0403 | The user can leave while loading | The whole screen is loading | 1. Tap Back / close | The user can leave; the screen is not blocked | P1 | All | Manual | |
| ULD-0404 | Canceling a long task | A long task with a cancel button | 1. Tap cancel | The task stops, the indicator goes away, and a message says it was canceled | P2 | All | Manual | Related: RCN |

## 05. Loading finished

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| ULD-0501 | No indicator is left after loading finishes | An action that shows a loading indicator | 1. Run the action and wait until loading finishes | Every loading indicator disappears, including the dimmed overlay | P1 | All | Manual | |
| ULD-0502 | A message about finished work does not show again | A "posting / posted" message has been shown | 1. Leave the screen 2. Go back to it | The processing message is gone and does not show again | P2 | All | Manual | Related: UFB |
| ULD-0503 | The empty / error state after loading is correct | Loading finishes with no data / with an error | 1. Load | The correct empty state (UEM) or error state (UER) shows; the screen is not left blank | P1 | All | Manual | |

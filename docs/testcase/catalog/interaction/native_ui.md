# Native OS UI

*English* · [Tiếng Việt](../../../vi/testcase/catalog/interaction/native_ui.md)

Aspect: Interaction (I) · Code: INU · Related: IKB-09 (keyboard when opening native UI), SOP (permissions), DMD (files), FSH (sharing), RLC (lifecycle)
Checks the operating system screens that the app opens: photo picker, camera, file picker, share sheet, in-app browser, permission dialogs, opening Settings, opening another app (maps, phone, email). Choosing, canceling and returning in the correct state.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Photo and video picker |
| 02 | Camera |
| 03 | Choosing files |
| 04 | Sharing, in-app browser, opening another app |
| 05 | Returning from native UI |

## 01. Photo and video picker

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| INU-0101 | Choosing one photo | A button that opens the photo picker | 1. Open the picker 2. Choose a photo and confirm | The correct photo is added to the app, in the correct orientation | P0 | All | Real device | Related: UIC-0105 |
| INU-0102 | Canceling the photo picker | A button that opens the photo picker | 1. Open the picker 2. Cancel | Back in the app, nothing has changed, no error | P1 | All | Real device | |
| INU-0104 | A photo on iCloud / Google Photos that is not downloaded yet | A photo that is only in the cloud | 1. Choose that photo | Download progress is shown; when done, the photo is added to the app; if it fails, a message says so | P2 | Android, iOS | Real device | |
| INU-0105 | Photo permission for selected photos only | iOS 14+ / Android 14+, access to only some photos is granted | 1. Open the app's picker | Only the granted photos are shown; there is a way to choose more photos | P2 | Android, iOS | Real device | Related: SOP |
| INU-0106 | Choosing a long video or an animated image | The photo library has a long video, a Live Photo and a GIF | 1. Choose them | They are handled correctly (trimmed, a message about the limit, a still image used), no hang | P2 | All | Real device | Related: DMD |

## 02. Camera

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| INU-0201 | Taking a photo and using it | A camera button | 1. Open the camera 2. Take a photo 3. Use the photo | The photo is added to the app in the correct orientation | P1 | Android, iOS | Real device | |
| INU-0202 | Retaking a photo, canceling | A camera button | 1. Take a photo 2. Retake it 3. Cancel | Back in the app with no photo, no error | P2 | Android, iOS | Real device | |
| INU-0203 | Recording a video and using it | A camera that records video | 1. Record 2. Tap the button that uses the video (OK / Use Video) | The video is added to the app; no crash | P1 | Android, iOS | Real device | |
| INU-0204 | The device has no camera / the permission is denied | An emulator or simulator without a camera / the permission is denied | 1. Tap the camera button | A clear message, with a button that opens Settings; no crash | P1 | All | Manual | Related: SOP |

## 03. Choosing files

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| INU-0301 | Choosing a file from the device / the cloud | A button that attaches a file | 1. Open the file picker 2. Choose a file from the device storage, Drive, iCloud | The file is added to the app with the correct name and the correct size | P1 | All | Real device | |
| INU-0302 | Filtering by file type | The app accepts only some file types | 1. Open the picker | Only the allowed file types can be chosen in the picker | P2 | All | Manual | Related: DMD |
| INU-0303 | The file picker on the web | Web | 1. Click the attach button 2. Choose / cancel | The file is added to the app with the correct name and size, and only allowed types can be chosen; canceling causes no error | P1 | Web | Manual | |

## 04. Sharing, in-app browser, opening another app

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| INU-0401 | The system share sheet | A share button | 1. Open the share sheet 2. Choose the app that receives the content 3. Another time, cancel | The shared content is correct; canceling returns to the app normally | P1 | All | Real device | Related: FSH |
| INU-0402 | Opening a link in the in-app browser | An external link | 1. Open it 2. Close the browser | The page is shown; closing returns to the correct screen | P2 | Android, iOS | Real device | |
| INU-0403 | Opening another app (maps, phone, email) | A button for directions, calling or sending an email | 1. Tap it | The correct app opens with the correct data; if the device does not have the app, a message says so / a web page opens | P2 | Android, iOS | Real device | |
| INU-0404 | Opening the app's page in Settings | An "Open Settings" button (to grant a permission) | 1. Tap it 2. Change the permission 3. Come back | The correct Settings page of the app opens; after coming back, the app gets the new permission | P2 | Android, iOS | Real device | Related: SOP |

## 05. Returning from native UI

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| INU-0501 | The keyboard is not stuck after returning | You are typing in a field when native UI opens | 1. Open any native UI 2. Return | The keyboard is never open with no field focused (details in IKB-0901–IKB-0907) | P0 | iOS 26+ | Real device | |
| INU-0502 | The data being entered is still there after returning | You are in the middle of writing something | 1. Open native UI 2. Return | All the text and photos already added are still there | P1 | All | Real device | Related: DST |
| INU-0503 | The operating system kills the app while native UI is open | A device with little memory, the camera stays open for a long time | 1. Open the camera, leave it open for a long time / take a photo 2. Return | The app restores the correct screen and gets the photo or shows a message; the data being written is not lost | P2 | Android | Real device | Related: RRS |

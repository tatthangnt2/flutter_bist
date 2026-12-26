# Known issues: keyboard

*English* · [Tiếng Việt](../../vi/testcase/known-issues/keyboard.md)

This file collects every on-screen keyboard bug seen so far: the keyboard does not close, gets stuck, opens again by itself, covers the field… Each bug has a code `KB-<letter>`: symptoms, mechanism, how to review the code, how to prevent it. The test cases are in the library (codes `IKB-…`); this file only points to their codes. When you find a new keyboard bug, add it here; do not create another file.

| Code | Bug | Platform |
|---|---|---|
| KB-A | Orphaned keyboard: iOS native UI (photo picker, camera, file picker, share sheet…) is opened while a field has focus; after coming back, the field has lost focus but the keyboard is still shown, and it is stuck until the app is closed | iOS 26 or later, seen on iOS 27.2.x; Flutter 3.47.5 |
| KB-B | The keyboard is hard to close while typing in a scrolling list | All platforms, most noticeable on iOS |
| KB-C | Tapping a button that must keep the keyboard open (the chat Send button) still hides the keyboard | Flutter, seen on Android |

## 1. Symptoms

| Code | What the user sees | Severity |
|---|---|---|
| KB-A | **The keyboard is stuck**: the field no longer has focus (no cursor, no border) but the keyboard is still shown; after leaving the screen and going to another one, the keyboard is still there. Tapping or dragging anywhere does not close it; the app must be force-quit and reopened. How to reproduce (iPhone, iOS 27.2.x): open the post compose screen, type a few words, tap the Photo button (the keyboard is still up) → the iOS photo picker → choose a photo → ✓ → back on the post compose screen: the field has lost focus, the keyboard is still there | High: blocks use of the app |
| KB-B | **The keyboard is hard to close while typing**: dragging the list does not close it; the Return key only adds a new line; a tap outside lands on a button or an image, so the keyboard is still there | Medium |
| KB-C | **The keyboard is gone after sending**: every time Send is tapped the keyboard hides, and the field must be tapped again before the next message can be typed. It may happen only in some types of conversation | Medium |

## 2. Mechanism

### 2.1. KB-A: orphaned keyboard

1. A text field has focus, the keyboard is up. The user taps a button that opens **iOS native UI** (a `UIViewController` presented on top of Flutter): the photo picker (PHPicker), camera, file picker, share sheet, in-app browser (SFSafariViewController), Quick Look; or swipes to another app.
   - That button is usually in the field's region (the post composer toolbar) or is something tappable, so the "tapping outside clears focus" mechanism does not run. A `NavigatorObserver` that clears focus when a page opens does not run either, because native UI does not go through Flutter's Navigator.
2. The native UI takes "first responder": Flutter's text input view loses it, the engine reports `TextInputClient.onConnectionClosed`, the framework clears the field's focus and treats the connection as closed (it does not send `TextInput.clearClient` / `TextInput.hide`).
3. The native UI closes. **From iOS 26, UIKit gives first responder back to the old text input view by itself**: the keyboard appears again. The Flutter engine (before the fix in Flutter PR #191781) does not report this to the framework, so **no field has focus but the keyboard is up**.
4. From here:
   - tapping outside has no effect, because this mechanism works through the focused field, and no field is focused anymore;
   - dragging the list (`keyboardDismissBehavior.onDrag`) only calls `unfocus` on the current focus, and that focus is not a text field;
   - closing the page does not send "hide the keyboard" either, because no field is disposed while it has focus.

   → The only way left is to close the app.

**Reproduced** (iPhone 17 Simulator, iOS 27.2, Flutter 3.47.5, image_picker 1.2.3, physical keyboard off): type → Photo button → choose a photo → ✓, and the keyboard is 328 pt high with no field focused; leaving the screen, dragging and tapping all fail to close it. Clearing focus + `clearClient` + `hide` before opening the picker (6.1): passed. The safety net needs only `TextInput.hide` (6.2): passed.

Related: Flutter issue #189051 (switching apps quickly), Flutter issue #189263 (leaving the app in the background while the keyboard is up in a sheet). The engine fix (Flutter PR #191781) is in Flutter's main branch, not yet in Flutter 3.47.

**Tried and ruled out** (iOS 27.2 Simulator): closing the page right after the confirmation dialog "Save draft?" → "Discard". After the dialog closes, Flutter returns focus to the field while the page is sliding out, so the keyboard does pop up briefly (about 55 pt) and goes down again, but it got stuck 0/72 times (3 ways of doing it, 24 times each). This flow does not cause KB-A; clearing focus before opening the dialog (6.4) is still worth doing, to avoid the keyboard popping up.

### 2.2. KB-B: the keyboard is hard to close while typing

- `ListView` / `SingleChildScrollView` default to `keyboardDismissBehavior: manual`: dragging does not close the keyboard.
- Multi-line field (`maxLines: null`): the Return key inserts a new line; the iOS keyboard has no "Done" button. The iOS numeric keyboard does not even have a Return key.
- The "tapping outside closes the keyboard" mechanism is usually written to ignore taps that land on something tappable (a button, an image, a row). A post compose screen has a tall field, attached photos and a toolbar, so there is almost no empty area left to tap.

### 2.3. KB-C: a button in the field's region still hides the keyboard

- Flutter treats a tap on `TextFieldTapRegion` (in the same group as the text field) as a tap inside the field, so wrapping the Send button in this widget keeps the keyboard as it is.
- `TextFieldTapRegion` knows about a tap only when the child widget inside it reports a hit. `MouseRegion(opaque: false)` always reports **no hit** to its parent (`RenderMouseRegion.hitTest` returns `super.hitTest(...) && _opaque`), even though the button inside still works.
- So, when a layer with `MouseRegion(opaque: false)` (e.g. a layer that opens a right-click menu) is added between `TextFieldTapRegion` and the button, the text field thinks the user tapped outside, calls `unfocus`, and the keyboard hides. The person who adds this layer changes nothing in the text field, so it is very easy to miss.

## 3. Summary by situation (while the keyboard is open)

| Situation | What the system does | Is there a bug? | Prevention |
|---|---|---|---|
| Tap outside the field | Closes the keyboard if the tap is on an empty area; keeps it open if the tap lands on something tappable or on the field's region (toolbar, "@" / "#" suggestions) | KB-B on a long post compose screen with photos | 6.3; a button that hides the keyboard if needed |
| Tap Send in a chat, or a button that serves the field | Keeps the keyboard open if the button is inside `TextFieldTapRegion` and reports a hit to its parent | **KB-C** when there is a blocking layer in between | 6.6 |
| Scroll / drag | Closes the keyboard only when the list sets `onDrag` | KB-B in every list left at the default | 6.3 |
| Open a new page on top | The field gives up focus (this needs a custom `NavigatorObserver`; Flutter does not do it by default) | No, if the observer is already there | Keep the observer |
| Switch bottom tabs (`IndexedStack`) | Flutter 3.47 wraps hidden tabs in `ExcludeFocus`, the field loses focus by itself | No | |
| Close a page normally (after sending, or going back before typing) | The field is disposed, "hide" is sent once | No | |
| **Open iOS native UI** (photo picker, camera, file picker, share sheet, in-app browser, Quick Look, opening another app: external browser, Settings, a file viewer app) while a field has focus | UIKit takes the keyboard and then brings it back by itself; Flutter has already cleared the field's focus | **KB-A** (reproduced on an iPhone and the iOS 27.2 Simulator) | 6.1, 6.2 |
| Close a page right after a confirmation dialog ("Discard", "Save draft") | When the dialog closes, focus returns to the field, the keyboard pops up briefly while the page is closing, then "hide" is sent | Not stuck (0/72 times on the iOS 27.2 Simulator); it only pops up a little | 6.4 |
| Open a Flutter dialog, bottom sheet or menu | It is a route, so it takes focus: when it opens the keyboard closes, when it closes Flutter gives focus back to the field and the keyboard comes up again | Yes, with the default behavior: after closing, the keyboard must stay closed until the field is tapped again (IKB-0502, IKB-0507) | Clear focus before opening and do not focus again after closing; only the confirmation dialog before leaving a page focuses again, when the user chooses to stay (6.4) |
| Open an overlay that is not a route ("@" suggestions, emoji panel, snackbar) | It does not take focus, the keyboard stays as it is | No (intended) | |
| Switch to another app and come back quickly; leave the app in the background for a long time | UIKit may bring the keyboard up again by itself with no field focused | KB-A (according to Flutter issues #189051, #189263) | 6.2 |
| A field in a WebView (in-app browser, 3D scene) | The web page opens the keyboard, Flutter does not manage it | Not seen yet | 6.2 must skip this case |

## 4. Test cases

The cases are in the library: [Keyboard](../catalog/interaction/keyboard.md) and [Native OS UI](../catalog/interaction/native_ui.md). For KB-A run IKB-0901–IKB-0907, IKB-0701, IKB-0702, IKB-0804, IKB-1101–IKB-1110; for KB-B run IKB-0203, IKB-0205, IKB-0206, IKB-0207, IKB-0402; for KB-C run IKB-0909, IKB-1201–IKB-1206, IKB-1209.

Run them on a real iPhone and the iOS Simulator with **iOS 27.2.x**; add an iOS 18 device for comparison if there is one. The Simulator must have its physical keyboard turned off (I/O > Keyboard > Connect Hardware Keyboard) so that the on-screen keyboard appears. After each case, on the target screen, try tapping an empty area and dragging the list. Places that are often missed: the attach button in the chat field and the comment field; changing the avatar while typing in the profile form; the button that opens Settings to grant a permission.

Automated tests (integration tests on the iOS Simulator): IKB-0701 and IKB-0702 can be automated by letting the test wait while `xcrun simctl launch <device> com.apple.Preferences` runs, then opening the app again; the photo picker has to be operated by hand or with a tool that controls the simulator. After each return, wait 2.5 seconds, then measure `viewInsets.bottom` of the `View` (do not take it from the `MediaQuery` of the `Scaffold`) and check whether the current focus belongs to an `EditableText`. A keyboard with no field focused = a bug. The tests run with `IntegrationTestWidgetsFlutterBinding` and do not register `testTextInput`, so that the real iOS keyboard is called.

## 5. Reviewing the code

| What to look for | Command / keyword | Suspicious when |
|---|---|---|
| Opening native UI | Command 1 below the table | It is called when a field may have focus and focus is not cleared first; ideally every opening goes through one shared wrapper function |
| Confirmation dialog before leaving a page | Command 2 below the table | After the `await` on the confirmation dialog comes a `pop`, with no `unfocus` earlier (the keyboard pops up briefly, it does not get stuck) |
| Shared widget that keeps the page open when there is text (it asks before discarding what is being typed) | The name of the project's shared widget | One fix there covers every screen that uses it |
| Lists that contain text fields | `grep -rn "keyboardDismissBehavior" lib`, compared with the list of files that have `TextField(` | A file has a text field in a scrolling list but does not set `onDrag`, and the shared `ScrollBehavior` has not set a default |
| Multi-line fields, number fields | `maxLines: null`, `minLines`, `TextInputType.number`, `TextInputType.phone` | There is no way to close the keyboard other than tapping an empty area |
| Buttons that must keep the keyboard open | Command 3 below the table | The Send button or a formatting button is not inside `TextFieldTapRegion`; or there is a `MouseRegion(opaque: false)` between the two layers, even inside a shared wrapper widget |
| Code that requests focus by itself | `requestFocus(`, `autofocus: true` | It is called in a listener, in `didChangeDependencies` or after an `await`, without checking that the page is still on top |
| Direct calls to the keyboard channel | `TextInput.hide`, `TextInput.show`, `SystemChannels.textInput` | "show" is called when no field has focus |

Commands 1, 2 and 3 (kept out of the table because `|` ends a table cell):

```bash
# 1. Opening native UI
grep -rnE "ImagePicker|pickImage|pickMultipleMedia|FilePicker|pickFiles|SharePlus|Share\.|launchUrl|SafariViewController|QuickLook|OpenFilex|openFile" lib
# 2. Confirmation dialog before leaving a page
grep -rnE "showDialog|PopScope|onPopInvoked" lib
# 3. Buttons that must keep the keyboard open
grep -rnE "TextFieldTapRegion|opaque: false|onTapOutside|onTapUpOutside" lib
```

## 6. Prevention and removal

### 6.1. Root fix for KB-A: clear focus before opening native UI

Make every call that opens native UI (photo picker, camera, file picker, share sheet, in-app browser, Quick Look) go through **one shared wrapper function**. This function clears the field's focus and closes the keyboard connection **before** opening, so that UIKit has nothing left to give back when the native UI closes:

```dart
Future<T> withNativeUi<T>(Future<T> Function() open) async {
  final field = FocusManager.instance.primaryFocus;
  final typing = field?.context?.findAncestorStateOfType<EditableTextState>() != null;
  if (typing) {
    field!.unfocus();
    await SystemChannels.textInput.invokeMethod<void>('TextInput.clearClient');
    await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
  }
  try {
    return await open();
  } finally {
    // depends on the screen: to keep typing at once, request focus again; the
    // framework opens a new connection, so Flutter manages the keyboard again
    // if (typing && field!.context != null) field.requestFocus();
  }
}
```

If there is already a function that wraps every picker (e.g. a function that allows only one picker to be open at a time), add this there: one fix covers every screen. Calls to native UI that do not go through that function (sharing, browser) must be moved into it.

Clear focus only when the element that has focus really is a text field (`primaryFocus` is inside an `EditableText`); if no field has focus, send nothing, so that the page or the physical keyboard does not lose focus.

Make sure later calls also go through the wrapper function: add a test that scans `lib/` for direct calls (e.g. `SharePlus.instance.share(`, `launchUrl(`, `OpenFilex.open(`, photo and file pickers) that are not inside the wrapper function; if there are any, the test fails.

Test: a widget test intercepts the `SystemChannels.textInput` channel and checks that `TextInput.clearClient` / `TextInput.hide` come before `open` runs; IKB-0901–IKB-0906, IKB-0701, IKB-0702 pass on iOS 27.2.x.

### 6.2. Safety net: detect and remove an orphaned keyboard

A `WidgetsBindingObserver` attached when the app starts (no widget wrapped around the pages). Check when an event happens, do not run a timer all the time:
- `didChangeMetrics` (the keyboard height changes);
- after every page change (a `NavigatorObserver`, check after the transition has finished);
- when the app comes back to the foreground (`AppLifecycleState.resumed`) and when native UI closes (the photo picker takes the app through `inactive` and then `resumed`): check a few more times in the first 2 seconds, because UIKit may bring the keyboard up late;
- if you want a periodic check: run a timer (e.g. 2 seconds) only **when** the keyboard is up, the app is in the foreground and no field has focus; cancel the timer when these conditions no longer hold.

Orphaned = `View.viewInsets.bottom > 0`, the current focus does not belong to an `EditableText` (`primaryFocus?.context?.findAncestorStateOfType<EditableTextState>() == null`), and this lasts longer than about 600 ms. Skip it when the focus is inside a platform view (WebView): a field on the web page opens the keyboard by itself.

Remove it in steps, stop at the step where the keyboard has closed, at most 2 times for each orphaned keyboard:
1. `SystemChannels.textInput.invokeMethod('TextInput.clearClient')`, then `invokeMethod('TextInput.hide')` (the way to remove it given in Flutter issue #189263).
2. If it is still there: open a temporary connection (`TextInput.attach` with an empty client), `show()`, then `close()` + `TextInput.hide`, so that the engine takes the new view as first responder and then releases it.

Measure: for each orphaned keyboard, send **one** error / analytics event with no user content (event name, page path pattern, the page that was just closed, the step that removed it, OS version), to know which screens are still missed.

### 6.3. KB-B: dragging closes the keyboard

- Set the default for the whole app: the shared `ScrollBehavior` class overrides `getKeyboardDismissBehavior(context)` and returns `ScrollViewKeyboardDismissBehavior.onDrag`. A list that sets its own value (e.g. a chat view where the keyboard follows the finger, as in iMessage) keeps its own way.
- `onDrag` closes the keyboard only when the focused field is in the same `FocusScope` as the list (normally: the same page or the same sheet).
- Compose screens for long content: consider a button on the toolbar that hides the keyboard (this changes the UI).

### 6.4. Confirmation dialog before leaving a page

It does not cause a stuck keyboard, but the keyboard pops up briefly while the page closes. Clear focus before `showDialog`; if the user chooses to stay, focus the field again:

```dart
Future<bool> askDiscard(BuildContext context) async {
  final field = FocusManager.instance.primaryFocus;
  field?.unfocus();
  final discard = await showDialog<bool>(context: context, builder: _buildDialog) ?? false;
  if (!discard && field != null && field.context != null) field.requestFocus();
  return discard;
}
```

### 6.5. Upgrading Flutter

The engine fix (Flutter PR #191781, "Restore Flutter text focus after native responder recovery") is in Flutter's main branch. When upgrading to a stable version that has this fix, run all of section 4 again. Keep 6.1 and 6.2 because they do not depend on the engine.

### 6.6. KB-C: buttons that must keep the keyboard open

- Wrap the button in `TextFieldTapRegion`. Do not fix it by calling `requestFocus` after sending, because the keyboard would hide and then appear again (flicker).
- A wrapper layer inside it uses `MouseRegion(hitTestBehavior: HitTestBehavior.deferToChild)` and leaves `opaque` at its default; do not use `opaque: false`.
- Test: a widget test focuses the field, taps the Send button, checks that the field still has focus; run it for each form of the button (with and without a long-press menu). A test that only calls the send function directly does not catch this bug; `tester.tap` must be used.

## 7. References

- Flutter issue #189263: [iOS: framework never sends TextInput.clearClient after platform-initiated TextInputClient.onConnectionClosed](https://github.com/flutter/flutter/issues/189263)
- Flutter PR #191781: [[iOS] Restore Flutter text focus after native responder recovery](https://github.com/flutter/flutter/pull/191781)

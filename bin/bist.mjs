/**
 * BIST – write, check, bundle and export test scripts in TypeScript. A single file:
 * - **Script-writing library**: `import { BistScript, BistSuite, BistCase, tap, expect, … } from 'flutter_bist'` (resolves to this file / `bist.mjs`).
 * - **Tools**: `transpile`, `typecheck`, `bundleMjs` (shared by `editor.html` and the command line).
 * - **Editor page**: `npm run build` (in tools/editor) embeds this file into `bin/editor.html` – opens with a double click.
 * - **Export from the command line**: `node bin/bist.mjs <scripts dir> <JSON dir> [--mjs <dir>]`:
 *   `<id>.ts` → type check → standalone `<id>.mjs` (library embedded) → `node <id>.mjs` prints JSON → validate → `<id>.json` → app.
 *   The app only receives JSON (it never runs downloaded code). Needs the `typescript` package (installed here or globally).
 *
 * The JSON format (BIST format 1.0: the root is a BistScript) is identical to the Dart model (`lib/src/unit.dart`, `script.dart`, `action.dart`, exported by `package:flutter_bist/flutter_bist.dart`) – the in-app runner reads it with `BistScript.fromJson`.
 * The old format (schema 4, root BistSuite / BistSequence) is still read; `migrate(json)` converts it (the editor does it when opening a file).
 * When changing commands / validation rules here, change the Dart model too. After editing this file run `npm run build` to regenerate `bin/bist.mjs`, `bin/bist.d.ts`.
 *
 * ```ts
 * import { BistScript, BistCase, WidgetType, input, tap, expect, printJson } from 'flutter_bist';
 *
 * const login = (user: string, pass: string) => [
 *   input(user, { label: 'Username' }),
 *   input(pass, { label: 'Password' }),
 *   tap({ label: 'SIGN IN', type: WidgetType.button }),
 * ];
 *
 * printJson(BistScript({ id: 'login', name: 'Login', appIds: { 'android:com.example.app': '1.2.0' }, units: [
 *   BistCase({ name: 'Missing fields', steps: [...login('', ''), expect({ label: 'Please enter your username and password.' })] }),
 * ] }));
 * ```
 */
// Written by tools/update_testcase.py from docs/testcase: do not edit
/** The files of docs/testcase/catalog */
const CASE_FILES = ["interaction/tap.md", "interaction/double_tap.md", "interaction/long_press.md", "interaction/swipe.md", "interaction/drag.md", "interaction/scroll.md", "interaction/pinch.md", "interaction/keyboard.md", "interaction/focus.md", "interaction/navigation.md", "interaction/input.md", "interaction/select_copy.md", "interaction/hardware_key.md", "interaction/system_gesture.md", "interaction/native_ui.md", "interaction/rapid_repeat.md", "interaction/pointer.md", "ui/layout.md", "ui/size_spacing.md", "ui/color.md", "ui/typography.md", "ui/image_icon.md", "ui/text_content.md", "ui/state.md", "ui/loading.md", "ui/empty_state.md", "ui/error_state.md", "ui/dialog_popup.md", "ui/menu_tooltip.md", "ui/responsive.md", "ui/accessibility.md", "ui/feedback_message.md", "ui/animation.md", "data/validation.md", "data/empty_null.md", "data/boundary.md", "data/format.md", "data/datetime.md", "data/conversion.md", "data/storage.md", "data/sync.md", "data/duplicate.md", "data/integrity.md", "data/conflict.md", "data/large_data.md", "data/import_export.md", "data/cache.md", "data/text_unicode.md", "data/media_file.md", "reliability/init.md", "reliability/lifecycle.md", "reliability/interruption.md", "reliability/network_recovery.md", "reliability/error_exception.md", "reliability/crash_restart.md", "reliability/state_restore.md", "reliability/repeat.md", "reliability/task_cancel.md", "reliability/low_resource.md", "reliability/audio_media_session.md", "function/init.md", "function/create.md", "function/list.md", "function/detail.md", "function/update.md", "function/delete.md", "function/search.md", "function/filter.md", "function/sort.md", "function/pagination.md", "function/business_rule.md", "function/result_message.md", "function/cancel.md", "function/push_notification.md", "function/settings.md", "function/share.md", "compatibility/platform.md", "compatibility/os_version.md", "compatibility/device.md", "compatibility/screen_size.md", "compatibility/density.md", "compatibility/orientation.md", "compatibility/browser.md", "compatibility/app_upgrade.md", "compatibility/network_type.md", "compatibility/locale.md", "compatibility/system_settings.md", "compatibility/peripheral.md", "security/authentication.md", "security/authorization.md", "security/session.md", "security/api_access.md", "security/sensitive_data.md", "security/encryption.md", "security/input_validation.md", "security/tampering.md", "security/token.md", "security/privacy.md", "security/secure_storage.md", "security/config.md", "security/os_permission.md", "security/abuse_rate_limit.md", "performance/startup.md", "performance/screen_open.md", "performance/response.md", "performance/data_load.md", "performance/processing.md", "performance/smoothness.md", "performance/memory.md", "performance/cpu.md", "performance/battery.md", "performance/network_usage.md", "performance/load.md", "performance/soak.md", "performance/app_size.md"];
/** Every case: [index in CASE_FILES, name, given, steps, expected result] */
const CASES = {
    ITA_0101: [0, "A single tap triggers the correct action", "A tappable element in its normal state", "1. Tap once", "The correct action runs once, as designed"],
    ITA_0102: [0, "Pressing gives visual feedback", "A tappable element", "1. Press the element and keep the finger on it for a moment 2. Release", "While pressed, it shows an effect (ripple, background change, dimming) as designed; on release it goes back to normal"],
    ITA_0103: [0, "The response to a tap is fast", "A tappable element", "1. Tap 2. Watch how long it takes until there is a response", "There is a response (visual or the action itself) within about 100 ms; a long task shows a processing indicator"],
    ITA_0104: [0, "Vibration feedback on tap (if the design has it)", "An element with vibration feedback", "1. Tap", "The device vibrates lightly as designed; with vibration turned off in the system settings, it does not vibrate"],
    ITA_0105: [0, "Clicking with a mouse / trackpad pointer", "Web, computer, iPad with a mouse", "1. Click the element", "The action is the same as for a tap; the pointer changes to a hand while it is over the element"],
    ITA_0201: [0, "The touch target is large enough", "A tappable element that looks small (an icon)", "1. Measure / estimate the touch target 2. Tap at the edge of that area", "The touch target is at least 44 × 44 pt (iOS), 48 × 48 dp (Android), 24 × 24 px (web); a tap at its edge still works"],
    ITA_0202: [0, "A tap on one of two elements that are close together does not hit the other", "Two buttons placed close together", "1. Tap the center of each button several times", "The button that is tapped is always the one that is activated"],
    ITA_0203: [0, "Tapping close to the edge of the screen", "An element close to the edge of the screen / near a system bar", "1. Tap the element", "The element receives the tap; no system gesture is triggered"],
    ITA_0204: [0, "The whole visible area of an element can be tapped", "A tappable card or list row", "1. Tap several points on the card (text, image, empty space inside the card)", "As designed: the whole card can be tapped, with no dead spots"],
    ITA_0301: [0, "Dragging off the element before lifting the finger does not activate it", "A tappable element", "1. Put a finger on the element 2. Drag off the element 3. Lift the finger", "The action does not run; the press feedback goes away"],
    ITA_0302: [0, "The action runs when the finger is lifted, not when it touches down", "A tappable element", "1. Touch down and hold", "The action does not run until the finger is lifted (except for elements designed to run on touch down)"],
    ITA_0303: [0, "Touching an element and then scrolling does not activate it", "An element inside a scrolling list", "1. Put a finger on the element 2. Drag to scroll", "The list scrolls; the element is not activated"],
    ITA_0401: [0, "Only the button receives the tap when it is on a layer with gestures", "A button placed on an area with gestures (video, map, zoomable image)", "1. Tap the button", "Only the button's action runs; the layer below does not receive the tap (no seeking, no zooming)"],
    ITA_0402: [0, "A covered element does not receive taps", "An element covered by another layer (dialog, overlay, message)", "1. Tap where the covered element is", "The covered element is not activated"],
    ITA_0403: [0, "A child element inside a tappable element", "A tappable card with child buttons (Like, ⋯)", "1. Tap a child button 2. Tap the rest of the card", "Tapping the child button runs only that button's action; tapping the card runs the card's action"],
    ITA_0404: [0, "Tapping two buttons at the same time with two fingers", "Two buttons are visible at the same time", "1. Tap both buttons at the same time with two fingers", "Only one action runs; there is no error and two screens do not open"],
    ITA_0501: [0, "Tapping a disabled element", "An element in the disabled state", "1. Tap", "No action and no press feedback; there may be a hint that says why it is disabled (as designed)"],
    ITA_0502: [0, "Tapping while loading", "The screen / button is loading", "1. Tap the button during loading", "A tap during loading does not run the action again; once loading is finished, the button can be used again"],
    ITA_0503: [0, "Tapping a list during momentum scrolling", "The list is still moving after a swipe", "1. Tap an item while the list is still moving", "The list stops; the item does not open (as is standard on the operating system)"],
    ITA_0504: [0, "Tapping an element while its entrance animation is running", "The screen has just opened and the element is sliding / fading in", "1. Tap the element as soon as you see it", "The action runs correctly, or the element does not accept taps until the animation is finished; the tap does not hit another element by mistake"],
    ITA_0601: [0, "Tapping an empty area does nothing unexpected", "A screen with empty space", "1. Tap the empty space", "No action runs unexpectedly (except hiding the keyboard or closing a menu, as designed)"],
    ITA_0602: [0, "Tapping the backdrop behind a dialog or bottom sheet", "A dialog / sheet is open", "1. Tap the dark area behind it", "The top layer closes and the screen below does not receive that tap; the cases where it does not close are in cluster UDG-07"],
    ITA_0603: [0, "Tapping outside a menu or tooltip", "A menu / tooltip is open", "1. Tap outside it", "The menu / tooltip closes; the element under the tap is not activated (as designed)"],
    IDB_0101: [1, "A double tap runs its own action", "An element with a double-tap action (Like, zoom in, seek)", "1. Double-tap", "The double-tap action runs once"],
    IDB_0102: [1, "The animation appears exactly where you tap", "A double-tap action with an animation (heart, flying leaves)", "1. Double-tap in several places", "The animation appears exactly at the tapped place"],
    IDB_0103: [1, "Double-tapping many times in a row", "An element with a double-tap action", "1. Double-tap, and repeat this many times in a row", "Every double tap is received and shows its animation; the state (liked) is not reversed unless the design says so"],
    IDB_0104: [1, "Double-tapping zooms an image in / out", "An image or map that can be zoomed", "1. Double-tap 2. Double-tap again", "It zooms in around the tapped point; the second time it goes back to the previous size (as designed)"],
    IDB_0105: [1, "Double-tapping the left / right side to seek", "A video player that seeks with a double tap", "1. Double-tap the right side 2. Double-tap the left side", "It seeks forward / backward by the number of seconds set in the design; the number of seconds is shown"],
    IDB_0201: [1, "A double tap does not run the single-tap action", "An element with both a tap and a double-tap action", "1. Double-tap", "Only the double-tap action runs, or as designed (e.g. a single-tap action that shows the controls is still allowed); if the project has not recorded its choice, the result is \"not tested\""],
    IDB_0202: [1, "A single tap still responds quickly", "An element with both a tap and a double-tap action", "1. Tap once", "The single-tap action runs after a short delay (no more than about 300 ms)"],
    IDB_0203: [1, "Two taps far apart in time", "An element with a double-tap action", "1. Tap 2. Wait about 1 second 3. Tap", "They count as two single taps"],
    IDB_0204: [1, "Two taps far apart in position", "A large element with a double-tap action", "1. Tap one place, then tap another place far from it", "They do not count as a double tap (as is standard on the operating system)"],
    IDB_0301: [1, "Double-tapping a normal button", "A button with only a single-tap action", "1. Quickly tap twice", "The action does not run twice (e.g. it does not send twice or open two screens)"],
    IDB_0302: [1, "Double-tapping a switch", "A switch / checkbox", "1. Quickly tap twice", "The state is the same as before (it changed twice); what is shown and the data match"],
    IDB_0303: [1, "Double-tapping text in a text field", "A text field with text", "1. Double-tap a word", "That word is selected (as is standard on the operating system)"],
    IDB_0304: [1, "Web: a double-click does not select text unexpectedly", "Web, a button / card", "1. Double-click", "The text of the button / card is not selected, as designed"],
    ILP_0101: [2, "A long press opens the context menu", "An element with a long-press action", "1. Long-press for about 0.5 seconds", "The menu / action appears as designed; the menu is in the right place and does not overflow the screen"],
    ILP_0102: [2, "There is feedback once the press is long enough", "An element with a long-press action", "1. Long-press", "There is a light vibration / an effect (the element grows, the background blurs) at the moment it triggers, as designed"],
    ILP_0103: [2, "A long press starts multi-select mode", "A list that supports multi-select", "1. Long-press an item 2. Tap other items", "Selection mode starts; the first item is selected; tapping other items selects / deselects them; there is a way to leave selection mode"],
    ILP_0104: [2, "Long-pressing text", "Text content that can be selected", "1. Long-press a word", "The word is selected and the operating system's copy / paste menu appears"],
    ILP_0105: [2, "Long-pressing an image or link", "An image / link in the content", "1. Long-press", "As designed: a menu to save the image, copy the link or show a preview; the link does not open right away"],
    ILP_0106: [2, "An element with no long-press action", "An element with only a tap action", "1. Long-press", "No strange action runs; releasing may count as a tap (as is standard on the operating system)"],
    ILP_0201: [2, "Releasing before the threshold is a normal tap", "An element with both a tap and a long-press action", "1. Press, then release quickly", "The tap action runs; the long-press menu does not open"],
    ILP_0202: [2, "Releasing after the menu appears", "A long press was made and the menu is already showing", "1. Release", "The menu stays open; the tap action does not also run"],
    ILP_0203: [2, "Long-pressing while scrolling", "A list that scrolls, whose items have a long-press action", "1. Drag to scroll 2. Stop on an item without lifting the finger and hold for more than 1 second", "The long-press action does not run, because the finger is still scrolling"],
    ILP_0204: [2, "Holding for a long time does not repeat the action", "An element with a long-press action", "1. Hold for a very long time (5 seconds)", "The action runs only once, except for buttons designed to repeat (increase / decrease a number)"],
    ILP_0205: [2, "Buttons that repeat while held (increase, decrease)", "A + / − button that repeats while held", "1. Hold the button", "The value keeps changing and may speed up; it stops exactly on release and does not go past the limit"],
    ILP_0301: [2, "Long-pressing, then dragging to reorder", "A list that is reordered by dragging", "1. Long-press an item 2. Drag it to a new position 3. Release", "The item moves to the correct place (details in IDR)"],
    ILP_0302: [2, "Long-pressing, then dragging to choose in the menu", "A context menu opened with a long press", "1. Long-press 2. Without releasing, drag to a menu item 3. Release", "The menu item under the finger on release runs (as is standard on iOS / as designed)"],
    ILP_0303: [2, "Long-pressing, then dragging outside cancels the action", "A button that must be held to do something (e.g. hold to record audio)", "1. Long-press 2. Drag to the cancel area / outside 3. Release", "It cancels as designed; the action is not carried out"],
    ILP_0304: [2, "Hold to record, release to send", "A button that is held to record audio / video", "1. Press and hold 2. Release 3. Press and hold again, swipe to the lock icon, then release (if the design has a lock)", "It starts when held and ends / sends when released; after swiping to the lock it continues when released and is not sent by itself"],
    ILP_0401: [2, "There is an alternative to the long press", "An action that is opened with a long press", "1. Look for another button (⋯, a button for selecting) for the same action", "There is a way to do it with a single tap"],
    ILP_0402: [2, "The screen reader can open the long-press action", "VoiceOver / TalkBack is on", "1. Open the element's list of actions", "The long-press action is in the screen reader's list of actions"],
    ILP_0403: [2, "Web: right-click replaces the long press", "Web, computer; an element that has a long-press menu in the app", "1. Right-click the element", "The app's menu appears; the browser's menu does not"],
    ILP_0404: [2, "Web on a phone: a long press does not open the browser menu unexpectedly", "Web on a phone, an element with a long-press action", "1. Long-press", "The app's action runs; the browser's copy / save menu does not get in the way (as designed)"],
    ILP_0405: [2, "Web: right-click where the app has no menu", "Web, computer; a place where the app has no menu (a paragraph, an empty area)", "1. Right-click there", "The browser's menu appears"],
    ISW_0101: [3, "Swiping sideways reveals the action buttons", "A list item with swipe actions", "1. Swipe the item sideways", "The buttons are revealed as designed (delete, mark as read…), in the correct direction"],
    ISW_0102: [3, "An item that is not swiped far enough springs back", "A list item with swipe actions", "1. Swipe a short distance 2. Release", "The item slides back to its place; no action runs"],
    ISW_0103: [3, "A full swipe runs the main action", "An item with a full-swipe action", "1. Swipe all the way", "The main action runs once; if it is a deletion, the app asks for confirmation first or offers Undo afterwards"],
    ISW_0104: [3, "Revealing the buttons of another item closes the previous item", "One item has its buttons revealed", "1. Swipe another item", "The previous item closes"],
    ISW_0105: [3, "Tapping outside closes the revealed buttons", "One item has its buttons revealed", "1. Tap somewhere else / scroll", "The item closes; no action runs unexpectedly at the tapped place"],
    ISW_0201: [3, "Swiping changes the tab / page", "An area with several pages that can be swiped", "1. Swipe left / right", "It goes to the correct adjacent page; the page indicator (dots, tabs) updates"],
    ISW_0202: [3, "Swiping past the first or last page", "On the first / last page of a set that does not loop", "1. Swipe past that page", "It does not go past the end; there is an edge effect"],
    ISW_0203: [3, "Swiping to go back / close the viewer", "An image or video viewer that closes / goes back with a swipe", "1. Swipe down / right", "It closes / goes back as designed"],
    ISW_0204: [3, "Swiping quickly through many pages", "Many pages", "1. Swipe again and again, very fast", "Each swipe moves by one page; no page is skipped strangely; it does not get stuck between two pages"],
    ISW_0205: [3, "Looping set: swiping past the first or last page", "A set of pages / images that loops", "1. On the last page, swipe to the next page 2. On the first page, swipe to the previous page", "The last page leads to the first page and the first page leads back to the last; the page indicator is correct"],
    ISW_0301: [3, "Scrolling vertically does not trigger a sideways swipe", "A vertical list with items that swipe sideways", "1. Scroll vertically at a slight angle", "The list scrolls; no item reveals its buttons"],
    ISW_0302: [3, "Swiping sideways does not make the list scroll", "A vertical list with items that swipe sideways", "1. Swipe an item sideways", "The list does not scroll vertically along with the swipe"],
    ISW_0303: [3, "The app does not take over swipes from the edge of the screen", "A screen with a sideways swipe area close to the edge", "1. Swipe from the left edge (iOS) / use the Back gesture (Android)", "The system gesture runs (goes back), except on screens that block it on purpose"],
    ISW_0304: [3, "The swipe direction controls movement correctly", "A 3D scene or map controlled by swiping", "1. Swipe in every direction", "The direction of movement is as designed, not reversed"],
    ISW_0401: [3, "Swipe actions have a button as an alternative", "An action that is done by swiping", "1. Look for another way (long press, the ⋯ button, opening the details)", "There is a way to do it by tapping"],
    ISW_0402: [3, "The screen reader offers the swipe actions", "VoiceOver / TalkBack is on", "1. Open the item's list of actions", "The corresponding actions are in the list"],
    ISW_0403: [3, "Web: a mouse drag or the arrow buttons change the page", "Web, an area where swiping changes the page", "1. Drag with the mouse / click an arrow", "The page changes"],
    IDR_0101: [4, "Dragging an item to a new position", "A list that can be reordered by dragging", "1. Long-press the item / grab its handle 2. Drag 3. Release", "The item is in the new position; the other items shift correctly; the item has a shadow / is raised while it is dragged"],
    IDR_0102: [4, "The new order of the items is saved", "The items have been put in a new order", "1. Leave the screen 2. Go back / reload", "The new order is still there"],
    IDR_0103: [4, "Dropping outside the allowed area", "An item is being dragged", "1. Drag it out of the drop area 2. Release", "The item goes back to its old place and is not lost"],
    IDR_0104: [4, "Dragging near the edge scrolls the list by itself", "A list longer than the screen", "1. Drag an item close to the top / bottom edge", "The list scrolls by itself so that the item can be dropped at a position off the screen"],
    IDR_0105: [4, "A drag is interrupted", "An item is being dragged", "1. Receive a call / go to the background while dragging", "The item goes to a sensible place and is not stuck in the dragging state"],
    IDR_0201: [4, "Dragging moves only the end you hold", "A trim bar with two handles", "1. Drag the start handle 2. Drag the end handle", "Only the end being dragged changes; the other end stays the same"],
    IDR_0202: [4, "The handles do not pass each other", "A trim bar with two handles", "1. Drag the start handle past the end handle", "It stops at the minimum gap; the start and the end are not reversed"],
    IDR_0203: [4, "Dragging to resize or crop an image", "A crop / resize frame", "1. Drag the corners and sides", "The size changes correctly; the aspect ratio is kept if the design locks it; the frame does not go outside the image"],
    IDR_0204: [4, "Dragging the playback progress bar", "An audio / video player", "1. Drag the thumb of the progress bar", "Playback seeks to the position where it is released; the time is shown while dragging"],
    IDR_0301: [4, "Dragging a file from the computer to the drop area", "Web / computer, an area that accepts files", "1. Drag a file in from a folder", "The drop area lights up while the file is dragged over it; dropping the file adds it the same way as choosing a file"],
    IDR_0302: [4, "Dragging several files, some of them not allowed", "Web / computer, an area that accepts files", "1. Drag several files, some of the wrong type", "The valid files are accepted; the invalid files are reported"],
    IDR_0303: [4, "Dragging a list / images with the mouse", "Web, a horizontal list / row of images", "1. Hold the mouse button and drag 2. Turn the scroll wheel 3. Click the arrow buttons, if there are any", "There is at least one way to scroll with the mouse: dragging, the scroll wheel or arrow buttons"],
    IDR_0304: [4, "Drag and drop between apps (iPad, Android)", "A tablet that supports dragging between apps", "1. Drag an image / text in from another app", "It is received correctly (if supported), or nothing happens; no error"],
    IDR_0401: [4, "There is an alternative to dragging", "A feature that uses drag and drop", "1. Look for up / down buttons, a \"Move\" menu", "There is a way to do it with a single tap"],
    IDR_0402: [4, "Reordering works with a screen reader", "VoiceOver / TalkBack is on", "1. Use the move action", "The item can be moved, and its new position is read"],
    ISC_0101: [5, "Scrolling to the end shows all the content", "Content longer than the screen", "1. Scroll to the end", "The last element is fully visible; it is not covered by the bottom bar, a floating button, the home indicator or the keyboard"],
    ISC_0102: [5, "Content shorter than the screen does not scroll strangely", "Content shorter than the screen", "1. Drag up / down", "It does not scroll, or only bounces slightly as is standard on the operating system; no strange empty space appears"],
    ISC_0103: [5, "Scrolling horizontally to the end", "A horizontal list (cards, images, filters)", "1. Swipe horizontally to the end", "The last item is fully visible; the item is not cut off at the edge"],
    ISC_0104: [5, "Content in a dialog or sheet can be scrolled", "A dialog / sheet with long content", "1. Scroll inside the dialog", "It scrolls to the end; the action buttons can always be tapped"],
    ISC_0105: [5, "The drop-down list of a select can be scrolled", "A select with a long list (day, month, year)", "1. Open the select 2. Scroll", "It can be scrolled by swiping, with the scroll wheel, with the keyboard"],
    ISC_0201: [5, "A flick scrolls with momentum, then stops correctly", "A long list", "1. Flick the list 2. Watch it", "The list keeps moving, slows down and stops naturally; no stutter"],
    ISC_0202: [5, "A tap stops momentum scrolling", "The list is still moving with momentum", "1. Tap the list", "The list stops at once; the tapped item does not open"],
    ISC_0203: [5, "The effect when scrolling reaches the edge", "Scrolled to the top / bottom", "1. Keep dragging after reaching the edge", "A bounce (iOS) or a stretch / glow effect (Android), as is standard; no strange background appears"],
    ISC_0204: [5, "Tapping the status bar scrolls to the top", "iOS, a list that is scrolled far down", "1. Tap the status bar", "The list scrolls to the top (as designed)"],
    ISC_0205: [5, "Scrolling by page (one item at a time)", "A list / images that move one page at a time", "1. Swipe once", "It stops exactly on the next page, not between two pages"],
    ISC_0301: [5, "Horizontal scrolling inside a vertical scroll area", "A horizontally scrolling row inside a vertically scrolling page", "1. Swipe horizontally on the row 2. Swipe vertically on the row", "A horizontal swipe scrolls only the row; a vertical swipe scrolls the page"],
    ISC_0302: [5, "A child list that cannot scroll any further", "A child list inside a scrolling page, already at its end", "1. Keep scrolling on the child list", "As designed: the parent page goes on scrolling, or does not; if the project has not recorded its choice, the result is \"not tested\""],
    ISC_0303: [5, "A page with a collapsing header and a list", "A header that shrinks when scrolling, with a list / tabs below it", "1. Scroll up and down several times", "The header collapses and expands smoothly; the list does not jump to another position"],
    ISC_0304: [5, "A map or zoomable image inside a scrolling page", "A component with its own gestures inside a scrolling page", "1. Drag on the component 2. Drag outside the component", "Dragging on the component controls the component (as designed); dragging outside it scrolls the page"],
    ISC_0305: [5, "The correct area scrolls when two scroll areas are side by side", "A wide screen with two columns that scroll separately", "1. Scroll in the left column 2. Scroll in the right column", "Only the column being used scrolls"],
    ISC_0401: [5, "Going back from the details keeps the position", "The list is scrolled far down", "1. Open the details of an item 2. Go back", "The list is at exactly the old position"],
    ISC_0402: [5, "Switching tabs and coming back keeps the position", "Tab A is scrolled", "1. Go to tab B 2. Go back to tab A", "Tab A keeps its position (as designed)"],
    ISC_0403: [5, "Tapping the selected tab again scrolls to the top", "The selected tab is scrolled", "1. Tap that tab again", "The content scrolls to the top (as designed)"],
    ISC_0404: [5, "A data update does not make the position jump", "You are viewing the middle of the list", "1. Have a new item added at the top (silent refresh, real time)", "The item being viewed stays still; there is a \"new items\" indicator"],
    ISC_0405: [5, "Going to the background or rotating the screen keeps the position", "The content is scrolled far down", "1. Send the app to the background and come back 2. Rotate the screen, then rotate it back", "The position is kept both times (as designed)"],
    ISC_0501: [5, "Pull down to refresh", "The list is at the top", "1. Pull down and release", "An indicator shows that the list is refreshing; the new data appears; the indicator goes away when done"],
    ISC_0502: [5, "Pull to refresh while offline", "Offline", "1. Pull to refresh", "A clear error, the old data is still there, the loading indicator goes away"],
    ISC_0503: [5, "Loading more when scrolling to the end", "A list with several pages", "1. Scroll to the end", "More items load by themselves, with a loading indicator at the end; the new items follow the old ones, no duplicates"],
    ISC_0504: [5, "Scrolling fast to the end many times", "A list with several pages", "1. Flick to the end again and again", "No duplicate load requests, no duplicate items"],
    ISC_0601: [5, "The scrollbar has the correct position and length", "A long list", "1. Scroll and watch the scrollbar", "The scrollbar appears when scrolling, its position and length are in the correct proportion, and it sits directly against the edge (not floating)"],
    ISC_0602: [5, "Dragging the scrollbar", "Web / computer, a long list", "1. Drag the scrollbar", "The list scrolls with it"],
    ISC_0603: [5, "The pinned header while scrolling", "A screen with a pinned header / pinned tabs", "1. Scroll down", "The header stays pinned at the top and does not cover the first content when back at the top; its background changes when there is content under it (as designed)"],
    ISC_0604: [5, "The back-to-top button", "A screen that shows a \"back to top\" button after scrolling far", "1. Scroll far down 2. Tap the button", "The button appears after scrolling far, tapping it goes to the top, the button is hidden at the top"],
    ISC_0701: [5, "On a small screen, every button can still be reached by scrolling", "The smallest supported screen / a web window made small", "1. Open the screen 2. Scroll", "Every button and tab can be tapped; an area that does not scroll has no content out of sight"],
    ISC_0702: [5, "Scrolling still works in landscape", "A phone in landscape", "1. Rotate to landscape 2. Scroll", "Every button can be reached by scrolling"],
    ISC_0703: [5, "With enlarged system text, the content still scrolls to the end", "The largest system font size", "1. Open the screen 2. Scroll", "The content gets longer but still scrolls to the end and is not cut off"],
    ISC_0801: [5, "A chat that is at the end scrolls along with new messages", "A chat screen, at the last message", "1. Receive 3 messages in a row", "The list scrolls by itself, and the newest message is always visible"],
    ISC_0802: [5, "A chat where old messages are being read does not scroll to new ones", "A chat screen, scrolled up to read old messages", "1. Receive a new message", "The place being read stays still; there is a new message indicator, and tapping it goes to the new message"],
    ISC_0803: [5, "Sending a message while reading old messages", "A chat screen, scrolled up to read old messages", "1. Type and send a message", "The list scrolls to the message just sent"],
    ISC_0804: [5, "Loading more at the top keeps the place being read", "A list that loads more when scrolled up to the top (old messages)", "1. Scroll up to the top and wait for more items to load", "The item being viewed stays still, and the older items are added above it"],
    ISC_0805: [5, "Images that finish loading above the place being read do not push it", "A list with images, slow network", "1. Scroll past an area of images that have not finished loading 2. Wait for the images to finish loading", "The item being viewed stays still"],
    ISC_0806: [5, "Deleting or hiding an item keeps the place being read", "You are in the middle of a long list", "1. Delete or hide an item", "That item is gone; the list does not jump to the top"],
    ISC_0807: [5, "Changing the filter, sort order or search term goes to the top of the list", "The list is scrolled far down", "1. Change the filter, the sort order or the search term", "The new list is shown from its first item"],
    IPN_0101: [6, "Spreading two fingers zooms in", "An image / map / document that can be zoomed", "1. Put two fingers down and spread them", "It zooms in smoothly around the midpoint between the two fingers"],
    IPN_0102: [6, "Pinching zooms out", "Already zoomed in", "1. Pinch with two fingers", "It zooms out; it does not get smaller than the minimum level (usually the size that fits the frame)"],
    IPN_0103: [6, "Zoom level limit", "An image that can be zoomed", "1. Zoom in as far as possible", "It stops at the maximum level set in the design, with a slight bounce when you go past it; the image is still sharp enough"],
    IPN_0104: [6, "Releasing keeps the zoom level", "Zooming is in progress", "1. Lift both fingers", "The current zoom level is kept"],
    IPN_0105: [6, "Resetting the zoom level when leaving the image", "An image has been zoomed in", "1. Switch to another image / close it and reopen it", "As designed (usually reset to fit the frame)"],
    IPN_0201: [6, "Dragging with one finger while zoomed in", "An image is zoomed in", "1. Drag", "The visible area moves; it does not go past the edges of the image"],
    IPN_0202: [6, "Dragging with two fingers on a map / 3D scene", "A map / 3D scene", "1. Drag with two fingers in every direction", "It moves / tilts in the direction set in the design, not reversed"],
    IPN_0203: [6, "Rotating with two fingers (if supported)", "A map / image that can be rotated", "1. Rotate with two fingers", "It rotates with the fingers; there is a way to return to the default orientation"],
    IPN_0301: [6, "Swiping while zoomed in does not switch to another image", "A row of images that can be swiped, with the current image zoomed in", "1. Swipe sideways inside the image", "The view moves inside the image; the image changes only after the edge is reached (as designed)"],
    IPN_0302: [6, "Zooming inside a scrolling page", "A zoomable image inside a scrolling page", "1. Pinch on the image 2. Scroll the page outside the image", "The pinch controls the image; the page can still be scrolled"],
    IPN_0303: [6, "There are zoom in and zoom out buttons as an alternative", "A component that can be zoomed", "1. Look for + / − buttons or a double tap", "There is a way to zoom that does not need two fingers"],
    IPN_0304: [6, "Web: zooming with Ctrl + scroll wheel / a trackpad pinch", "Web, a component that can be zoomed", "1. Ctrl + scroll wheel 2. Pinch on the trackpad", "The component zooms (if designed); the whole page does not zoom unexpectedly"],
    IKB_0101: [7, "The keyboard opens on the first tap on a field", "A screen with a text field, the keyboard is closed", "1. Tap the field once", "The field gets focus and the keyboard opens at once, on the very first tap"],
    IKB_0102: [7, "A field gets focus by itself when the screen opens", "A screen with one main task (search, writing a message)", "1. Open the screen", "The main field has focus and the keyboard is open as soon as the screen opens"],
    IKB_0103: [7, "Numeric keyboard for a number field", "A field that accepts only numbers (quantity, OTP, PIN)", "1. Tap the field", "The numeric keyboard opens; letters cannot be typed"],
    IKB_0104: [7, "The right keyboard type for email, URL and phone number", "An email / URL / phone number field", "1. Tap each field", "The keyboard has an @ key for email and a / key for URL; phone numbers get the phone number keyboard"],
    IKB_0105: [7, "Tapping a date field opens the date picker", "A date field with a date picker", "1. Tap the date field", "The date picker opens; the keyboard does not open"],
    IKB_0106: [7, "A password field turns off suggestions and autocorrect", "A password field", "1. Tap the field and type a few characters", "The characters are hidden; there are no word suggestions and no autocorrect"],
    IKB_0107: [7, "The Return key label matches the action", "A field with a Return key (Search, Send, Next, Done)", "1. Tap the field 2. Look at the Return key", "The key label matches the action of the field"],
    IKB_0108: [7, "Emoji keyboard", "A field that allows emoji", "1. Open the emoji keyboard 2. Choose a few emoji", "The emoji go into the field at the cursor; if the field does not limit emoji, they are not blocked"],
    IKB_0109: [7, "A read-only field does not open the keyboard", "A read-only / disabled field", "1. Tap the field", "The keyboard does not open; text can be selected if the design allows it"],
    IKB_0110: [7, "A form screen does not open the keyboard by itself", "A form screen with several fields", "1. Open the screen", "No field gets focus by itself; the keyboard does not open"],
    IKB_0201: [7, "Closing the keyboard with the Back button", "A field has focus, the keyboard is open", "1. Press Back (button or gesture)", "The keyboard closes; the screen does not close"],
    IKB_0202: [7, "Closing the keyboard with the Done key", "A single-line field has focus", "1. Press Done on the keyboard", "The keyboard closes if the field is the last one, as designed"],
    IKB_0203: [7, "Tapping an empty area outside the field", "The keyboard is open", "1. Tap an empty area with no button", "The field loses focus and the keyboard hides; the typed text is still there"],
    IKB_0204: [7, "Pressing Back twice in a row", "The keyboard is open", "1. Press Back 2. Press Back again at once", "The first press closes the keyboard, the second goes to the previous screen; the keyboard does not open again"],
    IKB_0205: [7, "Tapping a button or image outside the field", "The keyboard is open", "1. Tap a button, image, switch or list row outside the field", "The action runs on that same tap; the field loses focus and the keyboard hides"],
    IKB_0206: [7, "There is at least one obvious way to close the keyboard", "A multi-line field (Return adds a new line), a screen with many components", "1. Look for a way to close the keyboard without a special key", "There is at least one way: dragging the list, tapping an empty area, or a button that hides the keyboard"],
    IKB_0207: [7, "The keyboard of a number field on iOS can be closed", "A number / OTP / PIN field has focus on iOS", "1. Tap outside or look for a Done button", "The keyboard can be closed (the iOS numeric keyboard has no Return key)"],
    IKB_0208: [7, "Closing the keyboard with the operating system's hide button", "A keyboard with a hide button (Gboard, iPad) is open", "1. Tap the button that hides the keyboard 2. Tap the field again", "The keyboard closes; tapping the field again opens it at once, and the focus state matches the keyboard"],
    IKB_0301: [7, "Opening a new screen while typing", "The keyboard is open", "1. Tap a button that opens another screen", "The keyboard closes before or at the same time as the screen changes; the new screen has no keyboard (unless it focuses a field by itself)"],
    IKB_0302: [7, "Going back to the previous screen while typing", "The keyboard is open", "1. Tap the back button on the screen", "The app goes to the previous screen and the keyboard closes"],
    IKB_0303: [7, "Opening a new screen, then going back", "In the middle of typing in a field", "1. Open another screen 2. Go back", "The typed text is still there; the keyboard is closed and opens again only when the field is tapped"],
    IKB_0304: [7, "Switching tabs while typing", "The keyboard is open in one tab", "1. Tap another tab", "The keyboard closes; going back to the original tab does not open the keyboard by itself (as designed)"],
    IKB_0305: [7, "Edge swipe to go back while typing", "The keyboard is open", "1. Swipe from the left edge (iOS) / use the Back gesture (Android)", "The app goes to the previous screen; the keyboard is gone"],
    IKB_0306: [7, "Going back with unsaved changes", "In the middle of typing on a compose screen", "1. Tap back 2. Choose \"Discard\" / \"Save draft\" 3. Another time, choose \"Keep editing\"", "Discard / Save: the app goes to the previous screen, the keyboard closes. Keep editing: the cursor returns to the field and typing can continue"],
    IKB_0307: [7, "Opening a deep link or notification while typing", "The keyboard is open", "1. Tap a notification / link that opens another screen", "The target screen opens and the keyboard is gone"],
    IKB_0401: [7, "The field being typed in is not covered by the keyboard", "A field in the lower half of the screen", "1. Tap the field", "The content scrolls by itself so that the field (and the error below it) is above the keyboard"],
    IKB_0402: [7, "Dragging the list while typing", "A field inside a scrolling list, the keyboard is open", "1. Drag the list", "The list scrolls, the keyboard hides, the typed text is still there"],
    IKB_0403: [7, "Scrolling to the last button while the keyboard is open", "A long screen, the keyboard is open", "1. Scroll down to the end", "The last button (e.g. Save) can be seen and tapped"],
    IKB_0404: [7, "The cursor is always visible while typing many lines", "A multi-line field", "1. Type until the field is taller than the remaining part of the screen", "The line being typed is always above the keyboard"],
    IKB_0405: [7, "Toolbar above the keyboard", "A screen with a toolbar attached to the top of the keyboard", "1. Open the keyboard 2. Close the keyboard", "The toolbar moves with the keyboard, is not covered, and is not left floating when the keyboard is closed"],
    IKB_0406: [7, "The keyboard height changes", "The keyboard is open", "1. Switch to the emoji keyboard / an input method with a suggestion bar", "The content moves to fit the new height, the field is not covered"],
    IKB_0407: [7, "Scrolling fast many times while typing", "The keyboard is open, a long list", "1. Swipe to scroll fast up and down many times", "The keyboard does not open again by itself after it has closed; the list does not stutter"],
    IKB_0408: [7, "Scrolling a list with many text fields", "A long form / list with many fields, one field has focus", "1. Scroll past the other fields", "Focus does not jump to another field by itself; the field being typed in keeps its text when it is scrolled out of view"],
    IKB_0409: [7, "Scrolling a screen with a collapsing header while typing", "A screen with a collapsing header (NestedScrollView) and a text field", "1. Focus the field 2. Scroll so that the header collapses / expands", "The keyboard hides once during the drag and does not open again; when the field is tapped again, it is not covered"],
    IKB_0501: [7, "Opening a dialog without a text field while typing", "The keyboard is open", "1. Open a dialog / confirmation dialog", "As designed: the keyboard closes; the dialog is not covered by the keyboard"],
    IKB_0502: [7, "Closing a dialog and returning to the field", "A dialog was opened while typing", "1. Close the dialog", "Back on the original screen, the typed text is still there; the keyboard is closed and opens again only when the field is tapped"],
    IKB_0503: [7, "A dialog with a text field", "A dialog / bottom sheet with a text field", "1. Tap the field in the dialog", "The keyboard opens, the dialog / sheet moves up, the action buttons are not covered"],
    IKB_0504: [7, "Closing a bottom sheet while typing in its field", "A bottom sheet with a focused field", "1. Swipe down / tap the backdrop to close the sheet", "The sheet and the keyboard close together; no keyboard is left on the screen below"],
    IKB_0505: [7, "Opening a menu while typing", "The keyboard is open", "1. Open a ⋯ menu / drop-down menu", "The menu appears in the right place and is not covered by the keyboard"],
    IKB_0506: [7, "Going to the background with a bottom sheet and the keyboard open", "A sheet with a focused field", "1. Send the app to the background 2. Come back", "The sheet and the keyboard are in the correct state and not out of position"],
    IKB_0507: [7, "Closing a dialog by tapping outside it", "A dialog was opened while typing", "1. Tap the area outside the dialog", "The dialog closes; the keyboard does not open by itself and opens again only when the field is tapped"],
    IKB_0508: [7, "Opening a bottom sheet without a text field while typing", "The keyboard is open", "1. Open a bottom sheet that has only options", "The keyboard closes; the whole sheet is shown and is not covered by the keyboard"],
    IKB_0509: [7, "A bottom sheet with a text field", "A bottom sheet with a text field", "1. Open the sheet 2. Tap the field", "The sheet is pushed up above the keyboard; the field and the sheet's confirm button are not covered"],
    IKB_0601: [7, "Moving to the next field with the Next key", "A form with several fields", "1. Type in the first field 2. Press Next", "Focus moves to the next field in a sensible order; the keyboard type changes to match the new field"],
    IKB_0602: [7, "Pressing Done in the last field", "A long form (3 fields or more), the last field has focus", "1. Press Done", "The keyboard closes; the form is not submitted yet"],
    IKB_0603: [7, "Tapping from one field to another", "The keyboard is open for field A", "1. Tap field B", "Focus moves to B; the keyboard does not close and open again (no flicker)"],
    IKB_0604: [7, "Switching between a text field and a number field", "Field A is for text, field B is for numbers", "1. Tap A 2. Tap B", "The keyboard type changes at once, without closing and opening"],
    IKB_0605: [7, "A field is hidden / deleted while it has focus", "The focused field is one that hides under some condition", "1. Make that condition true so the field hides", "The keyboard closes; it is not stuck"],
    IKB_0606: [7, "Deleting all the text while typing", "A focused field with text in it", "1. Delete the characters one by one until none are left", "The keyboard stays open, the field keeps focus, typing can continue"],
    IKB_0607: [7, "Tapping the clear button in a field", "A field with a clear button (×), text is being typed", "1. Tap ×", "All the text is cleared; the field keeps focus, the keyboard stays open, typing can continue"],
    IKB_0608: [7, "The app moves or clears focus by itself", "A screen where the app moves focus by itself (after scanning a code, after choosing an item)", "1. Do the action that makes focus move", "The keyboard follows the new field correctly; if focus is cleared, the keyboard closes"],
    IKB_0609: [7, "Tapping Send on a form while typing", "A form with a field being typed in", "1. Tap Send with valid data 2. Tap Send with invalid data", "The keyboard closes; when an error is shown it does not open again by itself, unless the design moves focus to the field with the error"],
    IKB_0610: [7, "Short form: pressing Send in the last field submits it", "A form with one or two fields (sign in, search), the last field has focus", "1. Press Send / Search on the keyboard", "The form is submitted as if the main button had been tapped; the keyboard closes"],
    IKB_0701: [7, "Going to the background and coming back at once", "The keyboard is open", "1. Swipe to the home screen / switch to another app 2. Come back at once", "The text is still there; the keyboard is in the correct state (open again with the same field focused, or closed) and is not stuck"],
    IKB_0702: [7, "Leaving the app in the background for a long time", "The keyboard is open", "1. Send the app to the background for 1 minute or more 2. Come back", "The typed text is still there; the keyboard is open again with the same field focused, or closed; it is not stuck"],
    IKB_0703: [7, "Locking the device while typing", "The keyboard is open", "1. Lock the device 2. Unlock it", "Unlocking returns to the correct screen, the typed text is still there; the keyboard is open again with the same field focused, or closed; it is not stuck"],
    IKB_0704: [7, "Switching apps quickly many times", "The keyboard is open", "1. Switch back and forth between the app and another app 5 times in a row", "The keyboard is not stuck and does not flicker"],
    IKB_0705: [7, "Rotating the screen while typing", "The keyboard is open", "1. Rotate the device", "The keyboard changes to the new orientation, the field still has focus and is not covered"],
    IKB_0706: [7, "An incoming call while typing", "The keyboard is open", "1. Receive a call 2. End it and come back to the app", "The text is still there; the keyboard is in the correct state"],
    IKB_0801: [7, "No keyboard when no field has focus", "Any screen", "1. Watch the screen after every action in the clusters above", "The keyboard is never seen when no field has focus (no cursor, no border)"],
    IKB_0802: [7, "The keyboard does not open again by itself", "A field has focus, the keyboard is open", "1. Close the keyboard 2. Do something else (scroll, tap a button)", "The keyboard does not open again by itself when no field is tapped"],
    IKB_0803: [7, "The keyboard does not flicker", "Moving between fields, opening a dialog", "1. Watch while moving between fields and opening / closing layers", "The keyboard does not keep closing and opening"],
    IKB_0804: [7, "Safety net for an orphaned keyboard", "The keyboard was found open with no field focused", "1. Tap an empty area 2. Drag the list 3. Go back to the previous screen", "The keyboard closes by itself within about 1 second (if the app has a safety net); the app does not have to be closed"],
    IKB_0805: [7, "Leaving a screen does not carry its keyboard to another screen", "The keyboard is open", "1. Leave the screen in every way (button, gesture, notification)", "The new screen does not have the keyboard of the old screen"],
    IKB_0806: [7, "The keyboard is closed but the field still has focus", "The keyboard is open", "1. Close the keyboard with the system button / Back 2. Tap the field again", "Tapping the field again opens the keyboard at once"],
    IKB_0807: [7, "Empty space left after the keyboard closes", "A screen whose content reaches the bottom edge", "1. Close the keyboard in each way (Back, Done, tapping outside)", "The layout returns to what it was; no empty space is left where the keyboard was"],
    IKB_0808: [7, "Tapping close repeatedly while the keyboard is opening / closing", "The keyboard is playing its opening or closing animation", "1. Tap close many times, very fast", "No hang; the screen still responds to taps"],
    IKB_0809: [7, "Opening and closing the keyboard 20 times", "A screen with a text field", "1. Tap the field, then close the keyboard, 20 times", "No focus errors, the keyboard is not stuck, nothing in the UI is out of place"],
    IKB_0901: [7, "Opening the photo picker while typing", "A field has focus, the keyboard is open", "1. Type a few words 2. Tap the photo button 3. Choose a photo and confirm", "Back on the original screen: the keyboard is closed, or the field still has focus and the keyboard can be closed; it is not stuck"],
    IKB_0902: [7, "Canceling the photo picker while typing", "A field has focus, the keyboard is open", "1. Tap the photo button 2. Tap Cancel / ✕", "Back on the original screen with no new photo; the keyboard is closed, or the field still has focus and the keyboard can be closed; it is not stuck"],
    IKB_0903: [7, "Opening the camera while typing", "A field has focus, the keyboard is open", "1. Tap the camera button 2. Take a photo and confirm; another time, cancel", "Back on the original screen with the photo just taken (or without it, when canceled); the keyboard is closed or the field still has focus; the keyboard is not stuck"],
    IKB_0904: [7, "Opening the file picker while typing", "A field has focus, the keyboard is open", "1. Tap attach file 2. Choose a file or cancel", "Back on the original screen with the chosen file (or without it, when canceled); the keyboard is closed or the field still has focus; the keyboard is not stuck"],
    IKB_0905: [7, "Opening the share sheet or the in-app browser while typing", "A field has focus, the keyboard is open", "1. Open the share sheet / a link inside the app 2. Close it", "Closing the share sheet / browser returns to the original screen; the keyboard is closed or the field still has focus; the keyboard is not stuck"],
    IKB_0906: [7, "Opening the system Settings while typing", "A field has focus, the keyboard is open", "1. Tap a button that opens Settings (e.g. to grant a permission) 2. Come back to the app", "The app comes back to the original screen, the text is still there; the keyboard is closed or the field still has focus; the keyboard is not stuck"],
    IKB_0907: [7, "Adding a photo, going to the background, then leaving and discarding", "Content is being written, the keyboard is open", "1. Type a few words 2. Choose a photo to add 3. Send the app to the background 4. Open it again 5. Leave, choose \"Discard\"", "The app goes to the previous screen, the keyboard is gone"],
    IKB_0908: [7, "Permission dialog while typing", "A feature asks for a permission for the first time while a field has focus", "1. Start the feature 2. Allow / deny", "Back on the original screen, the keyboard is not stuck"],
    IKB_0909: [7, "Sending a message while typing", "A chat screen, a message is being typed", "1. Tap Send", "The message is sent, the field is empty; the field keeps focus and the keyboard stays open so that typing can continue at once"],
    IKB_0910: [7, "An error message / short message appears while typing", "Text is being typed", "1. Cause a validation error or a short message", "The field keeps focus, the keyboard does not close and open; the message is not covered by the keyboard"],
    IKB_0911: [7, "Receiving a push notification while typing", "Text is being typed", "1. Receive a notification and do not tap it", "The keyboard and the field stay as they are, typing can continue"],
    IKB_0912: [7, "Turning on item selection mode while typing", "A screen with a multi-select mode", "1. Turn on selection mode", "The keyboard closes, the field no longer has focus"],
    IKB_0913: [7, "Selecting text and using the Copy / Paste menu while typing", "A field with text in it, text is being typed", "1. Select text 2. Copy, paste", "The menu appears in the right place and is not covered by the keyboard; after pasting, the keyboard is still open"],
    IKB_1001: [7, "Typing Vietnamese with diacritics", "A Vietnamese input method (Telex, VNI, system keyboard)", "1. Type a sentence with diacritics 2. Edit the middle of the sentence", "The diacritics are correct, no characters are repeated, no text is lost when editing the middle of the sentence"],
    IKB_1002: [7, "Switching the input method in the middle of typing", "Text is being typed", "1. Switch to a keyboard for another language 2. Keep typing", "Typing works correctly in the new language; the text already typed is unchanged"],
    IKB_1003: [7, "Word suggestions, autocorrect", "A normal field, a keyboard with suggestions", "1. Type a word and choose a suggestion", "The word is replaced correctly, no strange characters are inserted"],
    IKB_1004: [7, "Input method that composes characters (CJK)", "A Japanese / Chinese / Korean keyboard", "1. Type, then choose the characters in the candidate list", "The characters go into the field only after they are chosen; the length limit does not truncate them while they are being composed"],
    IKB_1005: [7, "A physical keyboard does not open the on-screen keyboard", "A tablet / phone connected to a physical keyboard", "1. Tap the field 2. Type on the physical keyboard", "Typing works; the on-screen keyboard does not cover the screen (as is standard on the operating system)"],
    IKB_1006: [7, "Floating or split keyboard on iPad", "iPad, floating / split keyboard", "1. Switch to the floating / split keyboard 2. Type", "The content does not move to the wrong place, the field is not covered"],
    IKB_1007: [7, "Keyboard on the mobile web", "A browser on a phone", "1. Tap the field 2. Type 3. Close the keyboard", "The field is not covered; the page does not zoom in and move out of place when the field is tapped; closing the keyboard restores the layout"],
    IKB_1008: [7, "Enter does not send while the input method is composing characters", "A field where Enter sends, the input method is composing characters (Japanese, Chinese, Korean)", "1. Type part of a word 2. Press Enter to confirm the word", "The confirmed word goes into the field, the message is not sent yet; only pressing Enter again sends it"],
    IKB_1101: [7, "Opening another screen in the app, coming back, pressing Back", "A field has focus, the keyboard is open", "1. Tap a button that opens another screen in the app 2. Come back to the screen where you were typing 3. Press Back (on-screen button, gesture, system button)", "The keyboard is not stuck: it is never open with no field focused; Back goes to the correct previous screen, and that screen has no keyboard (Android: the first Back may only close the keyboard)"],
    IKB_1102: [7, "Opening another screen in the app, coming back, scrolling and tapping", "A field has focus, the keyboard is open", "1. Tap a button that opens another screen in the app 2. Come back to the screen where you were typing 3. Scroll the content 4. Tap an empty area, tap a button", "The keyboard is not stuck: it is never open with no field focused; the list scrolls, scrolling or tapping outside hides the keyboard, the button works"],
    IKB_1103: [7, "Opening a system screen, coming back, pressing Back", "A field has focus, the keyboard is open", "1. Open a system screen from the app (photo picker, camera, file picker, share sheet, Settings), one round for each type 2. Come back to the screen where you were typing 3. Press Back (on-screen button, gesture, system button)", "The keyboard is not stuck: it is never open with no field focused; Back goes to the correct previous screen, and that screen has no keyboard (Android: the first Back may only close the keyboard)"],
    IKB_1104: [7, "Opening a system screen, coming back, scrolling and tapping", "A field has focus, the keyboard is open", "1. Open a system screen from the app (photo picker, camera, file picker, share sheet, Settings), one round for each type 2. Come back to the screen where you were typing 3. Scroll the content 4. Tap an empty area, tap a button", "The keyboard is not stuck: it is never open with no field focused; the list scrolls, scrolling or tapping outside hides the keyboard, the button works"],
    IKB_1105: [7, "Opening another app, coming back, pressing Back", "A field has focus, the keyboard is open", "1. From the app, open another app (a link that opens the browser, maps, phone, email) 2. Come back to the screen where you were typing 3. Press Back (on-screen button, gesture, system button)", "The keyboard is not stuck: it is never open with no field focused; Back goes to the correct previous screen, and that screen has no keyboard (Android: the first Back may only close the keyboard)"],
    IKB_1106: [7, "Opening another app, coming back, scrolling and tapping", "A field has focus, the keyboard is open", "1. From the app, open another app (a link that opens the browser, maps, phone, email) 2. Come back to the screen where you were typing 3. Scroll the content 4. Tap an empty area, tap a button", "The keyboard is not stuck: it is never open with no field focused; the list scrolls, scrolling or tapping outside hides the keyboard, the button works"],
    IKB_1107: [7, "Sending the app to the background, coming back, pressing Back", "A field has focus, the keyboard is open", "1. Send the app to the background (go to the home screen, switch to another app); in another round, leave it in the background for 1 minute 2. Open the app again 3. Press Back (on-screen button, gesture, system button)", "The keyboard is not stuck: it is never open with no field focused; Back goes to the correct previous screen, and that screen has no keyboard (Android: the first Back may only close the keyboard)"],
    IKB_1108: [7, "Sending the app to the background, coming back, scrolling and tapping", "A field has focus, the keyboard is open", "1. Send the app to the background (go to the home screen, switch to another app); in another round, leave it in the background for 1 minute 2. Open the app again 3. Scroll the content 4. Tap an empty area, tap a button", "The keyboard is not stuck: it is never open with no field focused; the list scrolls, scrolling or tapping outside hides the keyboard, the button works"],
    IKB_1109: [7, "Coming back, then tapping the field again to keep typing", "A field has focus, the keyboard is open", "1. Leave the screen in each of the ways in IKB-1101, IKB-1103, IKB-1105, IKB-1107 2. Come back 3. Tap the field again and type 4. Close the keyboard", "The keyboard opens at once on the first tap, the text goes into the correct field, the earlier text is still there; the keyboard can be closed"],
    IKB_1110: [7, "Coming back, then going on to another screen or tab", "A field has focus, the keyboard is open", "1. Leave the screen in each of the ways in IKB-1101, IKB-1103, IKB-1105, IKB-1107 2. Come back 3. Open another screen or switch tabs", "The new screen does not have the keyboard of the old screen and works normally"],
    IKB_1201: [7, "Sending several messages in a row", "A chat screen, the message field has focus", "1. Type, tap Send 2. Keep typing at once, without tapping the field again 3. Repeat 5 times", "The keyboard stays open the whole time and does not flicker; each time, the typed text goes into the field at once; all 5 messages are sent, in the correct order"],
    IKB_1202: [7, "Sending with the Send key on the keyboard", "A chat screen, the Return key is \"Send\"", "1. Type 2. Press the Send key on the keyboard 3. Keep typing", "The message is sent, the keyboard stays open, typing can continue at once"],
    IKB_1203: [7, "Sending on a slow network or when sending fails", "A chat screen, a message is being typed, slow network / offline", "1. Tap Send 2. Keep typing while the previous message is not sent yet or shows an error", "The keyboard stays open while waiting and when the error is shown; the text being typed is not lost"],
    IKB_1204: [7, "Every form of the Send button keeps the keyboard open", "An app with several types of conversation, or a Send button that has a long-press menu or changes into another button when the field is empty", "1. In each type of conversation, type and then tap Send 2. Repeat with each form of the button", "Every type and every form keeps the keyboard open in the same way"],
    IKB_1205: [7, "Buttons that serve the field being typed in keep the keyboard open", "A field has focus, there are buttons for text formatting, mention suggestions, showing the password", "1. Tap each button 2. Keep typing", "The button works; the field keeps focus, the keyboard stays open, the cursor is in the right place"],
    IKB_1206: [7, "A list that scrolls by itself does not hide the keyboard", "A chat screen, a message is being typed", "1. Receive a new message 2. Send a message so that the list scrolls to the end by itself", "The list scrolls by itself; the keyboard and the field stay as they are because the user did not drag"],
    IKB_1207: [7, "Chat screen: tapping or dragging outside the message composer hides the keyboard", "A chat screen, in the middle of typing a message", "1. Drag the message list 2. Tap the field again 3. Tap an empty area or a message", "The keyboard hides, following the general rule; the text being typed is still there"],
    IKB_1208: [7, "Sending while the keyboard is hidden", "A chat screen, the field has text, the keyboard is hidden", "1. Tap Send", "The message is sent; the keyboard does not open by itself"],
    IKB_1209: [7, "The keyboard stays open after sending a comment", "The composer for comments and replies under a post, the field has focus", "1. Type, tap Send 2. Keep typing at once, without tapping the field again", "The comment is sent; the keyboard stays open, the field is empty and still has focus, typing can continue at once"],
    IFC_0101: [8, "Tapping a field focuses it", "A screen with a text field", "1. Tap the field", "The field shows a focus indicator (border, blinking cursor); only one field has focus"],
    IFC_0102: [8, "Focus is visible when using the keyboard", "Web / a device with a physical keyboard", "1. Press Tab through the elements", "The focused element has a clear indicator (border, background) with enough contrast"],
    IFC_0103: [8, "The focused element is not covered", "An element near the bottom bar, a pinned header or the keyboard", "1. Move focus to that element", "The screen scrolls by itself until the focused element can be seen; the bottom bar, pinned header and keyboard do not cover it completely"],
    IFC_0104: [8, "Focus is set when the screen opens", "A screen with one main task (search, writing a message)", "1. Open the screen", "The main field has focus as soon as the screen opens"],
    IFC_0105: [8, "The screen reader reads the focused element", "VoiceOver / TalkBack is on", "1. Move the screen reader focus through the elements", "It reads the correct name, role and state of the focused element"],
    IFC_0201: [8, "The Tab / Next order makes sense", "A form with several fields", "1. From the first field, keep pressing Tab (physical keyboard) or Next (on-screen keyboard)", "Focus follows the reading order (top to bottom, left to right) and does not jump around"],
    IFC_0202: [8, "Shift+Tab goes backward", "Web / physical keyboard", "1. Press Shift+Tab", "Focus goes back in the correct order"],
    IFC_0203: [8, "Focus is never trapped", "Web / physical keyboard", "1. Press Tab through the whole screen, including embedded components (map, video, editor)", "Focus can leave every component and never gets stuck in one place"],
    IFC_0204: [8, "Hidden and disabled elements are skipped", "There are hidden / disabled elements between the fields", "1. Press Tab / Next through that area", "Focus does not stop on a hidden or disabled element"],
    IFC_0205: [8, "Every clickable element can be reached with the keyboard", "Web / physical keyboard", "1. Press Tab through the whole screen", "Every button, link and text field gets focus and can be activated with Enter / Space"],
    IFC_0301: [8, "Opening a dialog moves focus into it", "A screen with a button that opens a dialog", "1. Open the dialog with the keyboard / a screen reader", "Focus is inside the dialog; Tab does not reach the elements behind it"],
    IFC_0302: [8, "Closing a dialog returns focus to where it was", "The dialog was opened from a button", "1. Close the dialog", "Focus returns to the button that opened the dialog (or to a sensible element)"],
    IFC_0303: [8, "Esc closes a dialog or menu", "Web / physical keyboard, a dialog or menu is open", "1. Press Esc", "The top layer closes, as designed"],
    IFC_0304: [8, "Closing a sheet that has a focused field", "A bottom sheet with a focused field", "1. Close the sheet", "The field loses focus; the keyboard is gone; no field on the screen below gets focus unexpectedly"],
    IFC_0305: [8, "Going back to a screen does not focus a field unexpectedly", "You left a screen where a field had focus", "1. Go back to that screen", "As designed; the keyboard does not open unexpectedly"],
    IFC_0401: [8, "The focused element is hidden", "The focused element is one that hides under some condition", "1. Make that condition true so the element hides", "Focus moves to a sensible element; no orphaned keyboard is left"],
    IFC_0402: [8, "The focused item is deleted from the list", "A list of 3 or more items; one item has focus", "1. Delete an item in the middle while it has focus 2. Delete the last item while it has focus", "Focus moves to the next item; if it was the last one, to the previous item"],
    IFC_0403: [8, "The focused element is disabled", "A field / button has focus", "1. Make true the condition that disables it (e.g. while sending)", "It can no longer be typed in / tapped; focus is in a sensible place"],
    IFC_0404: [8, "Data reloads while a field has focus", "A field in a list / form has focus", "1. Let the data refresh (pull to refresh, sync)", "The field keeps focus; the typed text and the cursor position are unchanged"],
    IFC_0501: [8, "Data is checked when leaving the field (if designed)", "A field that is checked when it loses focus", "1. Type a wrong value 2. Move to another field", "The error appears when leaving the field, not from the first character"],
    IFC_0502: [8, "Tapping outside clears focus", "A field has focus", "1. Tap an empty area", "The field loses focus and the keyboard hides, except for the exceptions in cluster 12 of IKB"],
    IFC_0503: [8, "Going to the background and coming back while typing", "A field has focus and some text has been typed", "1. Send the app to the background 2. Come back", "The keyboard is never open with no field focused; the typed text is still there"],
    IFC_0504: [8, "Web: the window loses focus and gets it back", "Web, a field has focus", "1. Switch to another tab / window 2. Come back", "The field still has focus, with the cursor in the same place"],
    INV_0101: [9, "The back button on the screen goes to the previous screen", "A child screen is open", "1. Tap the back button on the screen", "The app goes back to the correct previous screen, in the correct state"],
    INV_0102: [9, "System Back goes to the previous screen", "A child screen is open", "1. Use the Android Back button / gesture 2. Swipe from the left edge on iOS", "The app goes back to the correct previous screen, in the correct state; it does not exit before the root screen is reached"],
    INV_0103: [9, "Back on the root screen", "The app's main screen is open", "1. Press Back (Android)", "The app exits / the device's home screen opens / the app asks before exiting, as designed; it does not go back to the sign-in screen"],
    INV_0104: [9, "Back closes the top layer first", "A dialog / sheet / menu / keyboard is open", "1. Press Back", "Only the top layer closes (details in UDG-0203, IKB-0201)"],
    INV_0105: [9, "Back with unsaved changes", "An edit is in progress", "1. Press Back", "The app asks whether to discard / save a draft / keep editing, as designed"],
    INV_0106: [9, "Back after signing out / completing a flow", "You have just signed out / just placed an order", "1. Press Back", "The app does not return to a screen that needs sign-in / a screen that was already submitted"],
    INV_0107: [9, "The back button works on every screen", "The screens that have a back button", "1. Open each screen and tap the back button", "On every screen the back button is visible, not covered, and goes to the previous screen"],
    INV_0108: [9, "Predictive back previews the correct screen", "Android 14+, predictive back is on", "1. Swipe back slowly, without releasing", "The preview shows the correct screen that Back will go to; the gesture can be canceled"],
    INV_0201: [9, "Each tab opens the correct screen", "A tab bar at the bottom / top", "1. Tap each tab", "The correct screen opens and the correct tab is highlighted"],
    INV_0202: [9, "Each tab keeps its own state", "You are several screens deep in tab A", "1. Go to tab B 2. Go back to tab A", "Tab A shows the same screen at the same position as before (as designed)"],
    INV_0203: [9, "Tapping the selected tab again", "A child screen is open / the content is scrolled in the tab", "1. Tap that tab again", "The tab goes to its root screen / scrolls to the top, as designed"],
    INV_0204: [9, "Back after switching tabs", "You have switched from tab A to tab B", "1. Press Back (Android) 2. Press Back again", "The app goes back to tab A (the first tab); only pressing Back once more exits the app"],
    INV_0301: [9, "Opening a screen from every entry point", "A screen with several entry points (menu, button, list)", "1. Open it from each entry point", "The correct screen opens with the correct data; Back returns to the exact place it was opened from"],
    INV_0303: [9, "Closing the screen after saving", "An edit screen", "1. Save", "The app goes back to the previous screen, and the data on that screen is updated"],
    INV_0304: [9, "A deep stack of screens", "Many screens opened one after another (profile → post → profile → …)", "1. Go 10 screens deep 2. Press Back until the first screen", "Back follows the correct order, with no errors, without getting slower"],
    INV_0305: [9, "Opening a screen without permission", "A screen that needs a permission the user does not have", "1. Open it", "Access is blocked / the user is asked to sign in, as designed"],
    INV_0401: [9, "Deep link when the app is closed", "The app has been force-quit", "1. Open the link", "The app opens directly on the correct screen; Back goes to the app's main screen and does not leave the app"],
    INV_0402: [9, "Deep link when the app is in the background", "The app is in the background", "1. Open the link", "The correct screen opens"],
    INV_0403: [9, "Deep link when not signed in", "Not signed in", "1. Open a link to a screen that needs sign-in", "After signing in, the app goes to the correct screen for the link"],
    INV_0404: [9, "Link to content that was deleted or that the user has no permission to see", "A link to a record that was deleted / that the user has no permission for", "1. Open the link", "A clear message, no blank screen"],
    INV_0405: [9, "Link when the app is not installed", "The app is not installed on the device", "1. Open the link", "The web page / the store opens, as designed"],
    INV_0501: [9, "The URL matches the screen", "Web", "1. Go through the screens 2. Copy the URL and open it in a new tab", "The URL changes with the screen; opening that URL in a new tab leads to the correct screen"],
    INV_0502: [9, "The back / forward buttons of the browser", "Web, after visiting a few screens", "1. Click back 2. Click forward", "They move in the correct order, like the app's Back"],
    INV_0503: [9, "Reloading the page keeps the screen", "Web, a child screen is open", "1. Reload the page", "The app stays on the correct screen (according to the URL) and does not go to the main screen"],
    INV_0504: [9, "Opening a link in a new tab", "Web", "1. Middle-click / Ctrl+click a link", "A new tab opens on the correct screen (as designed)"],
    INV_0601: [9, "Back while selecting several items", "A list in multi-select mode", "1. Press Back", "Selection mode ends and the same screen stays open; only pressing Back once more goes to the previous screen"],
    INV_0602: [9, "Back while searching inside a screen", "The search field is open inside the list screen and has a search term", "1. Press Back (the keyboard is already hidden)", "The search closes, the full list is shown again, and the same screen stays open"],
    INV_0603: [9, "Back in the middle of a multi-step flow", "You are at step 3, with steps 1, 2, 3 filled in", "1. Press Back 2. Go forward again", "Back goes one step back and does not exit the whole flow; the data entered in the steps is still there"],
    INV_0604: [9, "Back while viewing a web page in the app", "A web page screen in the app, after visiting a few pages", "1. Press the system Back", "Back goes through the web pages first and closes the screen only when there are no more pages; the ✕ button closes the screen at once"],
    INV_0605: [9, "Every way of leaving the screen asks when there are unsaved changes", "An edit is in progress", "1. Leave in turn with the back button, system Back, an edge swipe, switching tabs, tapping a notification, closing the browser tab", "Every way asks before discarding, or a draft with all the data is there when the screen is reopened; no way loses data"],
    INV_0606: [9, "Back does not ask when nothing is left unsaved", "An edit screen", "1. Edit, then restore the exact old value, press Back 2. Edit, save, press Back", "Both times the app goes back to the previous screen at once, without asking"],
    INV_0607: [9, "Choosing Save when leaving the screen, but saving fails", "An edit is in progress, and the device is offline or the server has an error", "1. Press Back 2. Choose Save", "The screen stays open, an error is shown, the data is still there; the screen does not close as if the data had been saved"],
    IIP_0101: [10, "Typed text appears correctly in the field", "A text field has focus", "1. Type some text", "The correct characters appear in the correct order, with no noticeable delay"],
    IIP_0102: [10, "Editing in the middle of the text", "A field that already has text", "1. Place the cursor in the middle of the text 2. Type more, delete some", "Text is inserted / deleted exactly at the cursor; the cursor does not jump to the end"],
    IIP_0103: [10, "Clearing the field with its clear button", "A field with a ✕ clear button", "1. Tap ✕", "The field is empty; the field still has focus (as designed); a list filtered / searched by this field updates"],
    IIP_0104: [10, "Holding the delete key keeps deleting", "A field with long text", "1. Hold the delete key", "The text is deleted continuously, speeding up as is standard for the keyboard; no hang"],
    IIP_0105: [10, "Undo and redo", "Text has been typed / deleted", "1. Undo: shake the device (iOS) / press Ctrl+Z (web, physical keyboard) 2. Redo: shake the device again and choose redo (iOS) / press Ctrl+Shift+Z (web, physical keyboard)", "Undo and redo work as is standard on the operating system"],
    IIP_0106: [10, "A typed value is kept while it is not saved yet", "Text has been typed in a field", "1. Scroll the field off the screen 2. Scroll back", "The text is still there"],
    IIP_0201: [10, "Typing up to the length limit", "A field with a maximum length", "1. Type exactly up to the limit 2. Type more", "The field stops accepting characters exactly at the limit; a character count is shown"],
    IIP_0202: [10, "Pasting text longer than the limit", "A field with a maximum length", "1. Paste text longer than the limit", "The text is truncated exactly at the limit and a message says it was truncated; no error"],
    IIP_0203: [10, "The character counter updates", "A field with a character counter", "1. Type, delete, paste", "The counter is correct after each action, including with emoji and text with diacritics"],
    IIP_0204: [10, "The field blocks characters that are not allowed", "A field that accepts only numbers / text without diacritics; in the design, characters that are not allowed are blocked", "1. Type a character that is not allowed 2. Paste text that contains characters that are not allowed", "Characters that are not allowed do not get into the field; the remaining valid text is not lost"],
    IIP_0205: [10, "The field formats the value while typing", "A money, phone number or card number field that adds separators by itself", "1. Type 2. Edit in the middle of the text", "The separators are correct; the cursor does not jump to the wrong place when editing in the middle"],
    IIP_0301: [10, "New line in a multi-line field", "A multi-line field", "1. Type 2. Press Return", "A new line starts (nothing is sent), as designed"],
    IIP_0302: [10, "The field grows with its content", "A multi-line field whose height grows by itself", "1. Type many lines", "The field gets taller up to its limit, then the text scrolls inside it"],
    IIP_0303: [10, "Web: Enter sends, Shift+Enter starts a new line", "A message composer on the web", "1. Press Enter 2. Press Shift+Enter", "As designed"],
    IIP_0401: [10, "Choosing a date with the date picker", "A date field", "1. Open the picker 2. Choose a date 3. Confirm", "The field shows the chosen date in the correct format"],
    IIP_0402: [10, "Canceling the date picker keeps the old value", "A date field that already has a value", "1. Open the picker 2. Change the date 3. Cancel", "The old value is unchanged"],
    IIP_0403: [10, "Dates that cannot be chosen are locked", "A picker with an allowed range (e.g. past dates cannot be chosen)", "1. Open the picker 2. Try to choose a date outside the range", "Dates outside the range cannot be chosen and clearly look locked"],
    IIP_0404: [10, "Choosing a range from a start date to an end date", "A date range field", "1. Choose the start date 2. Try to choose an end date before the start date 3. Choose an end date after the start date", "An end date before the start date cannot be chosen; a valid range is accepted"],
    IIP_0405: [10, "Choosing a time", "A time field", "1. Choose the hour and the minute 2. Confirm", "The correct time is shown, in 12 / 24-hour format according to the settings"],
    IIP_0406: [10, "Typing a date by hand (if allowed)", "A date field that allows typing", "1. Type a date in the correct format 2. Type one in the wrong format", "The correct format is accepted; the wrong format is reported as invalid"],
    IIP_0501: [10, "Choosing one value from a drop-down list", "A select (dropdown)", "1. Open it 2. Choose a value", "The list closes and the field shows the chosen value"],
    IIP_0502: [10, "The drop-down list opens in the right place and does not overflow the screen", "A select near the bottom / edge of the screen", "1. Open the list", "The whole list is inside the screen and can be scrolled if it is long"],
    IIP_0503: [10, "Searching in a drop-down list", "A drop-down list with a search field", "1. Type a search term", "The list is filtered correctly; searching with / without diacritics works as designed"],
    IIP_0504: [10, "Selecting several values", "A select that allows several values", "1. Select a few values 2. Deselect one", "The field shows exactly the values that are selected; deselecting works correctly"],
    IIP_0505: [10, "Clearing the choice leaves the field empty (if allowed)", "An optional select that already has a value", "1. Clear the choice", "The field goes back to empty / \"All\", as designed"],
    IIP_0506: [10, "A long drop-down list can be scrolled", "A list with many values", "1. Open it 2. Scroll by swiping, with the scroll wheel, with the arrow keys", "Every value can be reached by scrolling"],
    IIP_0507: [10, "A multi-select list does not close after each choice", "A select that allows several values", "1. Open it 2. Select 3 values one after another", "The list stays open and keeps its scroll position; all 3 values are selected"],
    IIP_0601: [10, "Turning a switch or checkbox on / off", "A switch / checkbox", "1. Tap it 2. Tap it again", "The state changes at once on every tap; the label next to it can be tapped too (as designed)"],
    IIP_0602: [10, "Only one radio button in a group is selected", "A group of radio buttons", "1. Select A 2. Select B", "Only B is selected"],
    IIP_0603: [10, "Dragging a switch", "A switch that supports dragging", "1. Drag the thumb to the other side", "The state changes on release, as is standard on the operating system"],
    IIP_0604: [10, "Dragging a slider", "A slider", "1. Drag the thumb 2. Tap a point on the track", "The value changes to match the position; the thumb stops on the steps (if any); the value is shown (as designed)"],
    IIP_0605: [10, "Dragging a slider to both ends", "A slider", "1. Drag to the min 2. Drag to the max", "It reaches exactly the min and the max; it does not go past them"],
    IIP_0606: [10, "Changing a value with a screen reader or the keyboard", "VoiceOver / TalkBack is on, or web", "1. Change a switch and a slider with screen reader gestures / the arrow keys", "They can be changed; the screen reader reads the new value"],
    IIP_0701: [10, "Autofill of the account and password", "The password manager of the operating system / browser has a saved account", "1. Tap the account field 2. Choose the autofill suggestion", "Both fields are filled in correctly; signing in works"],
    IIP_0702: [10, "Saving the password after signing in", "The first sign-in with a new account", "1. Sign in", "The operating system / browser asks whether to save the password (as designed)"],
    IIP_0703: [10, "Autofill of an OTP code", "The OTP arrives by SMS / email", "1. Open the OTP field", "The code is suggested / filled in from the correct channel, at the right time; it is not filled into another field"],
    IIP_0704: [10, "Suggestions while typing (autocomplete)", "A field with suggestions (address, name, tag)", "1. Type a few letters 2. Choose a suggestion", "The suggestions match the typed text; the chosen one is filled in correctly; typing fast does not show old suggestions"],
    IIP_0801: [10, "A read-only field cannot be edited", "A read-only field", "1. Tap it, try to type, try to paste", "It cannot be edited; the text can be selected / copied if the design allows it"],
    IIP_0802: [10, "A disabled field does not respond", "A disabled field", "1. Tap it", "No focus, no keyboard; it clearly looks disabled"],
    IIP_0803: [10, "Hiding / showing the password", "A password field with an eye button", "1. Type 2. Tap show 3. Tap hide", "The characters are hidden by default; showing / hiding works correctly; the cursor does not disappear"],
    IIP_0804: [10, "Field with a default value, field with a placeholder", "One field with a default value, one empty field with a placeholder", "1. Open the screen and look at the field with the default value 2. Type in the empty field 3. Delete everything", "The default value is correct and can be edited; the placeholder disappears when typing and comes back when everything is deleted"],
    IIP_0805: [10, "Fields are locked while the form is being submitted", "A form being submitted", "1. Tap the submit button 2. Try to type during submission", "The fields are locked during submission; the submitted data is exactly what was there when the button was tapped"],
    ICP_0101: [11, "Selecting text in a text field", "A field with text", "1. Long-press / double-tap a word 2. Drag the handles", "The selection is correct, and the handles can be dragged; the text selection menu appears"],
    ICP_0102: [11, "Selecting all the text in a field", "A field with long text", "1. Choose \"Select all\" / press Ctrl+A", "All the text in the field is selected (not the whole page)"],
    ICP_0103: [11, "Selecting text in read-only content", "The content of a post or message that allows selection", "1. Long-press", "The text can be selected (as designed); content that does not allow selection is not highlighted"],
    ICP_0104: [11, "The text selection menu is not covered and is in the right place", "Text is being selected near the edge / near the keyboard", "1. Select text at the top of the screen, at the bottom, and close to the left and right edges", "The whole menu is visible; it is not covered and does not cover the selected text"],
    ICP_0105: [11, "Tapping outside clears the selection", "Text is selected and the copy menu is showing", "1. Tap somewhere else", "The selection and the menu disappear; the text does not change"],
    ICP_0201: [11, "Copying text, then pasting it", "Text to copy, another field to paste into", "1. Copy 2. Paste into another field / another app", "The pasted text is correct and complete, with the correct Vietnamese diacritics"],
    ICP_0202: [11, "Cutting text", "A field with text", "1. Select 2. Cut 3. Paste somewhere else", "The text is gone from the old field and appears in the new place"],
    ICP_0203: [11, "Pasting replaces the selection", "A field with text, part of it selected", "1. Paste", "The selection is replaced by the pasted text"],
    ICP_0204: [11, "The app's \"Copy\" button", "A copy button (code, link, account number)", "1. Tap it 2. Paste somewhere else", "The correct value is copied; a \"Copied\" message appears"],
    ICP_0205: [11, "iOS asks for permission to paste", "iOS 16+, an app that reads the clipboard", "1. Paste with the app's button", "The system dialog that asks to allow pasting appears; if it is denied, there is no error"],
    ICP_0301: [11, "Pasting formatted text", "An editor field that supports formatting; text with bold, italic, links and color copied from the web / Word", "1. Paste it into the field", "The formatting that the field supports is kept (bold, italic, links) and unsupported formatting is dropped; no strange characters appear"],
    ICP_0303: [11, "Pasting several lines into a single-line field", "Text with several lines has been copied", "1. Paste it into a single-line field", "The line breaks are dropped / replaced with spaces, as designed"],
    ICP_0304: [11, "Pasting an image or file", "The clipboard has an image", "1. Paste it into the message / post composer", "The image is accepted as an attachment (if supported), or nothing happens; no error"],
    ICP_0305: [11, "Pasting an OTP code", "An OTP code has been copied", "1. Paste it into an OTP input made of several fields", "The code fills all the fields"],
    ICP_0306: [11, "Pasting formatted text into a plain text field", "A plain text field with no formatting support; text with bold, italic, links and color copied from the web / Word", "1. Paste it into the field", "Only the plain text is accepted, without formatting; no strange characters appear"],
    ICP_0401: [11, "Text in a password field cannot be copied", "A password field with text", "1. Try to select and copy", "It cannot be copied"],
    ICP_0402: [11, "Copying sensitive content is blocked as designed", "A screen with a recovery key or secret code", "1. Try to copy", "As designed (blocked, or copying is allowed with a warning and the clipboard is cleared after a while); if the project has not recorded its choice, the result is \"not tested\""],
    IHW_0102: [12, "Back while playing in full screen", "A full-screen video", "1. Press Back", "It leaves full screen first; the screen itself does not close"],
    IHW_0103: [12, "Back while a task is running", "An upload / audio recording is in progress", "1. Press Back", "The app asks / continues in the background / cancels, as designed; no data is lost silently"],
    IHW_0201: [12, "The volume buttons adjust the correct stream", "Audio / a video is playing / a call is in progress", "1. Press volume up / down", "The volume of the stream that is playing changes (media / call)"],
    IHW_0202: [12, "The volume buttons take a photo (if designed)", "The app's camera screen", "1. Press a volume button", "A photo is taken, as designed"],
    IHW_0203: [12, "Pressing the power button in the middle of an action", "Entering data, playing media or in a call", "1. Press the power button to lock the device 2. Unlock it", "As in RLC (lifecycle); the call is not cut off"],
    IHW_0302: [12, "Enter / Space activates the focused element", "An element has focus", "1. Press Enter / Space", "It is activated as if it were tapped"],
    IHW_0304: [12, "Arrow keys in lists, selects and sliders", "The component has focus", "1. Press the arrow keys", "The position / value changes correctly"],
    IHW_0305: [12, "Keyboard shortcuts", "An app with keyboard shortcuts (Ctrl+Enter to send, / to search)", "1. Use the shortcuts", "They work correctly; they do not conflict with the shortcuts of the browser / operating system"],
    IHW_0306: [12, "Typing with a physical keyboard on a tablet", "An iPad / Android tablet connected to a keyboard", "1. Type, delete, press Enter", "The typed text is correct; Enter works as designed (send / new line)"],
    ISG_0101: [13, "Swiping from the left edge goes back (iOS)", "A child screen on iOS", "1. Swipe from the left edge", "It goes back to the previous screen, following the finger; if the swipe is canceled halfway, it stays on the current screen"],
    ISG_0103: [13, "A screen that deliberately blocks the swipe back", "A screen designed not to allow the swipe (recording audio, drawing)", "1. Swipe from the edge", "It does not go back; there is still a clear way out (a button)"],
    ISG_0104: [13, "An app swipe area close to the edge does not take over the gesture", "A screen with a row that swipes sideways / a map close to the edge", "1. Swipe from the edge", "The system gesture wins, except on screens that block it on purpose"],
    ISG_0201: [13, "Swiping up from the bottom goes to the home screen", "The app is open", "1. Swipe up from the bottom", "It goes to the device's home screen; the app's buttons / bottom bar are not activated"],
    ISG_0202: [13, "Swiping sideways at the bottom switches apps", "The app is open", "1. Swipe sideways on the bar at the bottom edge", "It switches to the previous app; when you come back, the app is in the correct state"],
    ISG_0203: [13, "The app's bottom bar does not overlap the home indicator", "A device with a home indicator", "1. Tap a button close to the bottom", "The button is inside the safe area; tapping it does not trigger a system gesture"],
    ISG_0301: [13, "Pulling down the notification center, then closing it", "The app is open", "1. Pull down from the top 2. Close it", "The app's state does not change strangely; anything that was playing keeps playing"],
    ISG_0302: [13, "Pulling down from the top does not activate a header button", "A button close to the top of the screen", "1. Pull down from the top", "Only the notification center opens; the button is not activated"],
    ISG_0303: [13, "In full screen (video, image), system gestures need two swipes", "Full-screen mode that hides the system bars", "1. Swipe from the bottom / top", "As designed: the bars appear first, and only another swipe performs the gesture"],
    INU_0101: [14, "Choosing one photo", "A button that opens the photo picker", "1. Open the picker 2. Choose a photo and confirm", "The correct photo is added to the app, in the correct orientation"],
    INU_0102: [14, "Canceling the photo picker", "A button that opens the photo picker", "1. Open the picker 2. Cancel", "Back in the app, nothing has changed, no error"],
    INU_0104: [14, "A photo on iCloud / Google Photos that is not downloaded yet", "A photo that is only in the cloud", "1. Choose that photo", "Download progress is shown; when done, the photo is added to the app; if it fails, a message says so"],
    INU_0105: [14, "Photo permission for selected photos only", "iOS 14+ / Android 14+, access to only some photos is granted", "1. Open the app's picker", "Only the granted photos are shown; there is a way to choose more photos"],
    INU_0106: [14, "Choosing a long video or an animated image", "The photo library has a long video, a Live Photo and a GIF", "1. Choose them", "They are handled correctly (trimmed, a message about the limit, a still image used), no hang"],
    INU_0201: [14, "Taking a photo and using it", "A camera button", "1. Open the camera 2. Take a photo 3. Use the photo", "The photo is added to the app in the correct orientation"],
    INU_0202: [14, "Retaking a photo, canceling", "A camera button", "1. Take a photo 2. Retake it 3. Cancel", "Back in the app with no photo, no error"],
    INU_0203: [14, "Recording a video and using it", "A camera that records video", "1. Record 2. Tap the button that uses the video (OK / Use Video)", "The video is added to the app; no crash"],
    INU_0204: [14, "The device has no camera / the permission is denied", "An emulator or simulator without a camera / the permission is denied", "1. Tap the camera button", "A clear message, with a button that opens Settings; no crash"],
    INU_0301: [14, "Choosing a file from the device / the cloud", "A button that attaches a file", "1. Open the file picker 2. Choose a file from the device storage, Drive, iCloud", "The file is added to the app with the correct name and the correct size"],
    INU_0302: [14, "Filtering by file type", "The app accepts only some file types", "1. Open the picker", "Only the allowed file types can be chosen in the picker"],
    INU_0303: [14, "The file picker on the web", "Web", "1. Click the attach button 2. Choose / cancel", "The file is added to the app with the correct name and size, and only allowed types can be chosen; canceling causes no error"],
    INU_0401: [14, "The system share sheet", "A share button", "1. Open the share sheet 2. Choose the app that receives the content 3. Another time, cancel", "The shared content is correct; canceling returns to the app normally"],
    INU_0402: [14, "Opening a link in the in-app browser", "An external link", "1. Open it 2. Close the browser", "The page is shown; closing returns to the correct screen"],
    INU_0403: [14, "Opening another app (maps, phone, email)", "A button for directions, calling or sending an email", "1. Tap it", "The correct app opens with the correct data; if the device does not have the app, a message says so / a web page opens"],
    INU_0404: [14, "Opening the app's page in Settings", "An \"Open Settings\" button (to grant a permission)", "1. Tap it 2. Change the permission 3. Come back", "The correct Settings page of the app opens; after coming back, the app gets the new permission"],
    INU_0501: [14, "The keyboard is not stuck after returning", "You are typing in a field when native UI opens", "1. Open any native UI 2. Return", "The keyboard is never open with no field focused (details in IKB-0901–IKB-0907)"],
    INU_0502: [14, "The data being entered is still there after returning", "You are in the middle of writing something", "1. Open native UI 2. Return", "All the text and photos already added are still there"],
    INU_0503: [14, "The operating system kills the app while native UI is open", "A device with little memory, the camera stays open for a long time", "1. Open the camera, leave it open for a long time / take a photo 2. Return", "The app restores the correct screen and gets the photo or shows a message; the data being written is not lost"],
    IRP_0101: [15, "Tapping Save / Send many times quickly", "A valid form", "1. Tap Save / Send 3–5 times in a row, very quickly", "Only one request and one record are created; there is one result message"],
    IRP_0102: [15, "Tapping twice on a button that opens a screen", "A button / item that opens another screen", "1. Quickly tap twice", "Only one screen opens; pressing Back once returns to the previous screen"],
    IRP_0103: [15, "Tapping twice on a button that opens a dialog", "A button that opens a dialog / sheet", "1. Quickly tap twice", "Only one dialog / sheet opens"],
    IRP_0104: [15, "Tapping a like / follow button repeatedly", "A button that changes a state and calls the server", "1. Quickly tap 5 times", "The final state on the screen matches the server after a reload; the count is correct"],
    IRP_0105: [15, "Tapping many times on a payment / an action that costs money", "A button to pay, send an SMS or buy", "1. Quickly tap many times", "Only one transaction is made"],
    IRP_0106: [15, "Buttons meant for repeated tapping register every tap", "A button to increase or decrease a quantity, a counter, a 10-second seek, a backspace", "1. Tap 10 times very quickly", "The value changes by exactly 10 steps; no tap is dropped by the protection against repeated taps"],
    IRP_0107: [15, "The button can be used again after an error", "A button that is locked while processing; the server fails or the connection is lost", "1. Tap, wait for the error 2. Once back online, tap again", "The button unlocks after the error; the next tap runs and succeeds"],
    IRP_0108: [15, "Tapping the back button many times quickly", "On a child screen directly above the root screen", "1. Tap the on-screen back button 3 times very quickly", "It stops at the root screen; no black or white screen appears"],
    IRP_0201: [15, "Tapping two different navigation buttons one right after the other", "A screen with two buttons that open two different screens", "1. Tap button A, then button B, very quickly", "Only one screen opens (usually the first one); two screens are not stacked"],
    IRP_0202: [15, "Tapping Save, then Back right away", "A form that is being edited", "1. Tap Save 2. Tap Back right away", "The data is saved once, and the new data is still there when the form is reopened; if saving fails, there is a message"],
    IRP_0203: [15, "Tapping Save and Delete at almost the same time", "A record with both Save and Delete", "1. Tap Save 2. Tap Delete right away", "Only one of the two actions is carried out; the result is consistent"],
    IRP_0204: [15, "The same task started in two ways at almost the same time", "A form that can be sent with both a button and the Enter key", "1. Press Enter, then tap the Send button right away", "It is sent only once"],
    IRP_0301: [15, "The button is blocked while processing", "An action that calls the server and takes a few seconds", "1. Tap 2. Watch the button while waiting", "The button changes to a processing / disabled state; more taps have no effect"],
    IRP_0302: [15, "Changing filters repeatedly while loading", "A list with filters", "1. Switch to filter A, then B, then C, very quickly", "The final results are those of filter C; mixed results are not shown"],
    IRP_0303: [15, "Typing quickly in search", "A search field that searches as each letter is typed", "1. Quickly type a long word", "The final results match the final word; they do not jump back to old results"],
    IRP_0304: [15, "Switching tabs repeatedly while they are loading", "Tabs that each load their own data", "1. Tap back and forth between the tabs very quickly", "Each tab shows its own correct data; no error"],
    IRP_0305: [15, "Closing the screen before a server call has finished", "An action has been started and is still waiting for the server", "1. Go back right away", "No error when the result arrives later; the result message (if any) does not appear on the wrong screen"],
    IRP_0401: [15, "Turning a switch on / off repeatedly", "A switch that saves to the server", "1. Tap it quickly 5 times", "The state saved on the server is the one shown after the last tap"],
    IRP_0402: [15, "Tapping play / pause repeatedly", "An audio / video player", "1. Quickly tap play / pause many times", "The final state is correct; two streams do not play on top of each other"],
    IRP_0403: [15, "Opening / closing a menu or sheet repeatedly", "A button that opens a menu / sheet", "1. Quickly open and close it many times", "The overlay does not get stuck; no faded sheet is left on the screen"],
    IPT_0101: [16, "The scroll wheel scrolls the area under the pointer", "A screen with several scrollable areas", "1. Put the pointer over each area 2. Turn the wheel", "Only the area under the pointer scrolls"],
    IPT_0102: [16, "Scrolling is correct when the screen is zoomed in", "Windows scaled to 125% / a Retina display / the browser zoomed in", "1. Turn the wheel over the areas", "Only the area under the pointer scrolls at every zoom level; the scrolling does not shift to the area next to it"],
    IPT_0103: [16, "Horizontal scrolling with Shift + scroll wheel and with two fingers on the trackpad", "A horizontal list", "1. Shift + scroll wheel 2. Swipe sideways with two fingers on the trackpad", "The horizontal list scrolls"],
    IPT_0104: [16, "The scroll wheel in a drop-down list or small panel", "A date select, an emoji panel", "1. Turn the wheel inside the list", "The list can be scrolled"],
    IPT_0105: [16, "Rolling the wheel when a child list cannot scroll any further", "The child list is already at its end", "1. Keep turning the wheel", "As designed (whether or not the parent page scrolls along); if the project has not recorded its choice, the result is \"not tested\""],
    IPT_0201: [16, "Dragging a list or row of images with the mouse", "A horizontal list, a row of images", "1. Hold the mouse button and drag", "It scrolls with the drag; if it cannot be dragged, there must be arrow buttons or a scrollbar"],
    IPT_0203: [16, "Dragging to select text with the mouse", "Text content", "1. Drag to select", "The correct text is selected (as designed); the page is not dragged"],
    IPT_0302: [16, "Hand pointer over clickable elements", "Web / a device with a mouse, a clickable element", "1. Move the pointer over it", "The pointer changes to a hand; over a text field it is a text cursor"],
    IPT_0303: [16, "Tooltip on hover", "An icon with a tooltip", "1. Hover 2. Move away", "The tooltip appears after a moment, hides when the pointer leaves, and does not cover the button you need to click"],
    IPT_0304: [16, "Content shown only on hover can be reached another way on touch screens", "A button that appears only on hover (an edit button on a row)", "1. Use it on a touch device", "That button can still be reached (tap, long press)"],
    IPT_0306: [16, "iPad / Android with a mouse or trackpad", "A tablet connected to a mouse", "1. Click, scroll, hover", "Works the same as on the web"],
    ULY_0101: [17, "The layout is the same as in the design", "The design is available", "1. Compare the position, order and alignment of the components", "As designed"],
    ULY_0102: [17, "Components in the same row are aligned", "A row with several components (icon, text, button)", "1. Look at the vertical and horizontal alignment", "Aligned as designed (centered / on the text baseline)"],
    ULY_0103: [17, "The layout is consistent across screens of the same kind", "Several list / detail screens", "1. Compare them", "The title and the primary button are in the same position, and the margins are the same"],
    ULY_0104: [17, "The layout does not jump when loading finishes", "A screen that loads data / images / fonts", "1. Open the screen on a slow network", "Components do not suddenly change position"],
    ULY_0201: [17, "Nothing is covered by the notch, Dynamic Island or punch-hole camera", "A device with a notch / Dynamic Island / punch-hole camera", "1. Look at the top of the screen in portrait and in landscape", "Content and buttons are inside the safe area"],
    ULY_0202: [17, "Nothing is covered by the home indicator or the navigation bar", "A device with a home indicator / navigation bar", "1. Look at the bottom of the screen, scroll to the end", "The last button and the bottom bar are not covered"],
    ULY_0203: [17, "Edge-to-edge display is correct (Android 15+)", "Android 15+", "1. Look at the screens", "The background extends edge to edge; no content is under the status / navigation bar"],
    ULY_0204: [17, "The status bar color fits the background", "A screen with a light / dark / image background", "1. Look at the status bar icons", "The icons are readable (light on a dark background, dark on a light background)"],
    ULY_0301: [17, "Components do not overlap", "Long data, enlarged text", "1. Use the longest data 2. Look at the screens", "No overlap"],
    ULY_0302: [17, "Floating buttons do not cover information", "A screen with a floating button / floating layer (Back, ⋯, create button)", "1. Scroll and look at the information under the button", "The button does not cover important information"],
    ULY_0303: [17, "Content does not overflow its container", "A block with a border / rounded corners", "1. Use large content (an image, long text)", "The content is clipped to the container and is not drawn outside it"],
    ULY_0304: [17, "No layout overflow warning", "A debug build / widget test", "1. Open the screens at a small size", "No yellow and black layout overflow stripes"],
    ULY_0305: [17, "Messages and labels show in the correct position", "A screen with short messages and status labels", "1. Trigger the message", "They show in the designed position, not shifted"],
    USZ_0101: [18, "Sizes are as designed", "The design is available", "1. Compare the height, width and corner radius of the components", "As designed (any difference is within the allowed tolerance)"],
    USZ_0102: [18, "Components of the same kind have the same size", "Several buttons / cards of the same kind on different screens", "1. Compare their sizes", "The same size and the same corner radius"],
    USZ_0104: [18, "Images and cards keep their aspect ratio", "A card with an image of a fixed aspect ratio", "1. View it with an image of a different aspect ratio", "The frame keeps the designed aspect ratio, and the image is not distorted"],
    USZ_0201: [18, "Spacing follows one consistent rhythm", "A screen with several blocks", "1. Measure the spacing between the blocks", "It follows the rhythm of the design (e.g. multiples of 4 / 8) and is consistent across screens"],
    USZ_0202: [18, "The margins on both sides are equal", "A screen with content", "1. Compare the left and right margins", "They are equal, as designed; the content is not too close to the edge"],
    USZ_0203: [18, "Spacing between tappable elements", "Two buttons / links close to each other", "1. Measure the spacing", "Enough to avoid tapping the wrong one (related: ITA-0202)"],
    USZ_0204: [18, "Spacing between text and icon, text and border", "A button with an icon and text", "1. Look at it", "Evenly spaced, as designed; the text is not too close to the border"],
    USZ_0301: [18, "Components grow to fit long text", "A button / label with long text", "1. Use long text / a language with long text", "No overflow, and the text is not cut off in a way that loses its meaning"],
    USZ_0302: [18, "Sizes follow the system font size", "A large system font size", "1. Look at the buttons, text fields and cards", "They get taller with the text, and the text is not cut off"],
    USZ_0303: [18, "The size does not jump when the state changes", "A button that changes to processing / selected", "1. Change the state", "The size stays the same and does not push the surrounding elements"],
    USZ_0304: [18, "Components on a wide screen do not stretch too far", "A tablet, web on a wide screen", "1. Look at the buttons, text fields and cards", "They have a sensible maximum width, as designed"],
    UCO_0101: [19, "Colors are the same as in the design", "The design / color palette is available", "1. Compare the colors of the background, text, buttons and borders", "The color codes are the ones in the design"],
    UCO_0102: [19, "Colors are right for their role", "Success, error and warning messages; primary, secondary and destructive buttons", "1. Make each kind appear", "Each has the color of its role, consistent across screens"],
    UCO_0201: [19, "No hard-coded colors are left in dark mode", "Dark mode is on", "1. Go through every screen, dialog, sheet and menu", "There is no hard-coded white background / black text left that looks out of place; text is readable"],
    UCO_0204: [19, "Native system components follow the mode", "Dark mode is on", "1. Open a date picker, the keyboard and a permission dialog", "They have the same tone as the app and are not glaring"],
    UCO_0205: [19, "The app's mode is different from the device's mode", "The app has the options Light / Dark / System default", "1. Choose each option", "Each option is applied correctly; \"System default\" changes with the device"],
    UCO_0206: [19, "QR codes and images are not recolored in dark mode", "Dark mode is on; a screen with a QR code and photos", "1. Look at the screen 2. Scan the QR code with another device", "Images have their original colors; the QR code has a light background and can be scanned"],
    UCO_0301: [19, "Switching the device's mode while the app is open", "The app is open in light mode", "1. Switch the device to dark mode (iOS: Control Center; Android: Quick Settings) 2. Come back to the app", "The app switches at once, with no need to reopen it; the data being entered is not lost"],
    UCO_0302: [19, "Switching automatically by the time of day", "Automatic dark mode is set on the device", "1. Wait until the switching time has passed", "The app switches too"],
    UCO_0303: [19, "Web follows the mode of the operating system", "Web", "1. Switch the mode of the operating system / browser", "The page switches too (as designed)"],
    UTY_0101: [20, "The type scale is as designed", "There is a type scale (title, body, caption)", "1. Compare the font, size, weight and line height", "As designed"],
    UTY_0102: [20, "The same type of text is consistent across screens", "Several screens", "1. Compare titles, labels and body text", "The same style for the same role"],
    UTY_0103: [20, "Text is readable at the smallest size", "Captions, small labels", "1. Look at them on a real device", "They can be read and are not too small (as designed, usually ≥ 11 pt / 12 sp)"],
    UTY_0104: [20, "Text follows the system font size", "The system font size was changed", "1. Look at the screens", "The text changes with it (except where the design has a reason to keep it fixed)"],
    UTY_0201: [20, "Vietnamese diacritics are not cut off", "Uppercase letters with diacritics (Ở, Ữ, Ỵ), the dot below", "1. Look at buttons, labels and titles with a small line height", "The marks above and below the letters are fully visible"],
    UTY_0202: [20, "The font has all Vietnamese characters", "The app's own font", "1. Look at a sentence with all the diacritics", "No character falls back to another font with strokes that do not match"],
    UTY_0203: [20, "Emoji and unusual characters have a fallback font", "Content with emoji, Chinese characters, symbols", "1. View it", "Shown correctly, not as square boxes"],
    UTY_0204: [20, "Text in other languages is shown correctly", "Content in Japanese, Korean, Thai, Khmer, Lao", "1. View it", "The correct font, and no marks are cut off (Thai and Khmer have marks high above the letters)"],
    UTY_0301: [20, "The layout does not jump when a web font finishes loading", "Web, slow network, first visit", "1. Open the page", "The text is shown in the fallback font and then changes to the web font; the layout does not jump much (as designed)"],
    UTY_0302: [20, "No text is missing while the font has not loaded", "Web, font loading is blocked", "1. Open the page", "The text is still shown (fallback font), with no square boxes"],
    UTY_0303: [20, "The web font is the same as in the app", "The web and the app", "1. Compare the same screen", "The same font, and an equivalent size"],
    UIC_0101: [21, "The correct image is shown", "A screen with images from data", "1. Compare the image shown with the source data", "It is the image of that record; it is not mixed up with the image of another record (even when scrolling a list fast)"],
    UIC_0102: [21, "Images are sharp on a high-density screen", "A device with a high-density screen (Retina, 3x)", "1. Look at images and logos", "The images are not blurry and not pixelated"],
    UIC_0103: [21, "Images keep their aspect ratio", "An image whose aspect ratio differs from its frame (portrait, landscape, square)", "1. Look at the image in its frame", "The image is not distorted"],
    UIC_0104: [21, "Images are cropped in a sensible way", "An avatar or cover photo that is cropped to fit its frame", "1. Look at it with several kinds of original image", "The main part (a face, the middle of the image) is inside the frame, as designed"],
    UIC_0105: [21, "Images have the correct orientation", "A phone photo that has rotation data (EXIF)", "1. Upload a photo taken in portrait / landscape 2. View it", "The photo is shown in the correct orientation"],
    UIC_0106: [21, "Viewing an image zoomed in", "An image that can be opened in full view", "1. Tap the image 2. Zoom in", "A version that is sharp enough opens; it can be zoomed and dragged; closing it goes back to the same place"],
    UIC_0201: [21, "A loading image has a placeholder", "Slow network", "1. Open a screen with images", "A background / a blurred image holds the space at the correct aspect ratio; the layout does not jump when the image arrives"],
    UIC_0202: [21, "A broken image has a fallback image", "The image URL is broken / the image was deleted", "1. Open a record with a broken image", "A fallback image / error icon is shown; no blank white frame, no crash"],
    UIC_0203: [21, "Default avatar", "The user has not set an avatar", "1. Look at the avatar", "A default image / the first letter of the name is shown, as designed"],
    UIC_0204: [21, "Losing the connection while an image is loading", "An image is loading", "1. Turn the network off 2. Turn it back on", "The image shows an error / a placeholder; when back online, it continues loading (as designed)"],
    UIC_0205: [21, "An image that has been loaded is not loaded again", "The image has been viewed", "1. Leave the screen 2. Go back to it", "The image appears at once from the cache"],
    UIC_0301: [21, "Very large image", "An image with a very high resolution (e.g. 8000 px)", "1. Open a screen with the image", "The image is shown, the app does not hang, and memory use does not rise too much"],
    UIC_0302: [21, "Very small image", "A very small image (e.g. 20 px) in a large frame", "1. View it", "Shown as designed (centered / enlarged), and the layout does not break"],
    UIC_0303: [21, "Images in special formats", "HEIC, WebP, animated GIF and transparent PNG images", "1. View each type", "Shown correctly; the GIF plays (as designed); a transparent background does not turn black"],
    UIC_0304: [21, "Fast scrolling in a list with many images", "A long list with images", "1. Scroll up and down fast", "Images do not jump into the wrong place; no visible stutter"],
    UIC_0401: [21, "Icons are as designed", "A screen with icons", "1. Compare them with the design", "Correct shape, size and color"],
    UIC_0402: [21, "Icons are consistent", "Several screens use icons", "1. Compare icons with the same meaning across the screens", "Same set, same weight; icons with the same meaning look the same"],
    UIC_0403: [21, "Icons are not covered and do not overlap", "An icon on an image or next to text", "1. View it with long data / light and dark images", "The icon can be seen clearly, is not covered, and does not cover information"],
    UIC_0404: [21, "Directional icons are mirrored correctly", "A right-to-left language (if supported)", "1. Change the language", "The back / forward arrows are mirrored correctly; icons without a direction stay the same"],
    UIC_0405: [21, "Badge on an icon", "An icon with a number / dot badge", "1. Have 1, 99 and more than 99 items 2. Read them all", "The correct number / \"99+\" / a dot is shown according to the settings; it goes away once they are read"],
    UIC_0501: [21, "Images and icons in dark mode", "Dark mode", "1. Look at logos, icons and illustrations", "They can be seen clearly, with enough contrast; a logo with a transparent background does not disappear"],
    UIC_0502: [21, "Icon-only buttons have a label", "VoiceOver / TalkBack is on", "1. Move to an icon-only button", "A clear label is read (e.g. \"Close\", \"Search\"), not the name of the image file"],
    UIC_0503: [21, "Images have alt text, and decorative images are skipped", "The screen reader is on", "1. Go through content images and decorative images", "Content images have a description; decorative images are skipped"],
    UIC_0504: [21, "Icons have enough contrast", "An icon that carries information", "1. Measure the contrast with the background", "At least 3:1"],
    UTX_0101: [22, "Text is the same as in the design and documents", "A design / a content document is available", "1. Compare the text on the screen with the design", "Correct word for word (titles, labels, buttons, hints)"],
    UTX_0102: [22, "Correct spelling and punctuation", "A screen with text", "1. Read all the text", "No mistakes in spelling, punctuation or capital letters; no extra spaces"],
    UTX_0103: [22, "Wording is consistent across screens", "The same concept appears on several screens", "1. Compare what it is called on each screen", "The same concept always uses the same word (e.g. always \"Delete\", never mixed with \"Remove\")"],
    UTX_0104: [22, "Button labels say clearly what the button does", "An action button", "1. Read the button label", "The label is a verb that says clearly what happens (Save, Send), not something vague (\"OK\" as the label of a cancel action)"],
    UTX_0105: [22, "Text is written for users, with no technical text exposed", "A screen with messages and labels", "1. Read the text, including error messages", "No raw error codes, no variable names, no \"null\" or \"undefined\", no translation keys"],
    UTX_0201: [22, "Long text wraps or is truncated with \"…\"", "Very long text data (name, title)", "1. View it in a list, on a detail screen and on a button", "It does not overflow its container and does not break the layout; the full content can be seen on the detail screen"],
    UTX_0202: [22, "One very long word with no spaces", "A long string with no spaces (URL, code)", "1. View the string", "It is truncated or wrapped in a sensible way and does not overflow"],
    UTX_0203: [22, "Long button label", "A long button label (another language, enlarged text)", "1. Look at the button", "The button grows / the text wraps as designed, and the text is not truncated in a way that loses its meaning"],
    UTX_0204: [22, "Viewing truncated text in full", "Text truncated with \"…\"", "1. Look for a way to see all of it (tap, \"See more\", tooltip)", "There is a way to see all of it when the text is important (as designed)"],
    UTX_0205: [22, "Blocks of text do not overlap", "Two blocks of text next to each other", "1. Use long data for both", "No overlap; Vietnamese text with diacritics is not cut off at the top / bottom"],
    UTX_0301: [22, "An empty field does not leave a strange gap", "Data with an optional field missing", "1. View a record with a missing field", "That row is hidden, or \"None yet\" is shown, as designed; no label is left on its own, no \"null\"; if the project has not recorded its choice, the result is \"not tested\""],
    UTX_0302: [22, "The placeholder is correct", "An empty text field", "1. Look at the field", "The hint is correct, has enough contrast and is not mistaken for a value"],
    UTX_0303: [22, "The number 0, a list with 0 items", "A counter at 0, then 1, then 2", "1. Look at the counter at each value", "At 0, \"0\" is shown or the counter is hidden, as designed; singular / plural is correct (1 comment, 2 comments); if the project has not recorded its choice, the result is \"not tested\""],
    UTX_0401: [22, "No untranslated text is left", "An app with several languages", "1. Switch to each language 2. Go through the screens", "All text is in the selected language; no other language is mixed in, no translation key is exposed"],
    UTX_0402: [22, "Text from the server is in the correct language", "Messages and content that come from the server", "1. Change the language 2. Trigger a message / an error from the server", "The text is in the user's language (as designed)"],
    UTX_0403: [22, "Long translated text does not break the layout", "A language with long text", "1. Change the language 2. Look at the main screens", "The text does not overflow, is not cut off in a way that loses its meaning, and does not break the layout"],
    UTX_0501: [22, "Numbers and money are in the correct format", "A screen with large numbers and money", "1. Look at the numbers", "The thousands separator and the currency unit are shown in the correct format for the language"],
    UTX_0502: [22, "Shortened numbers", "Very large numbers (views, likes)", "1. Look at the numbers", "Shortened correctly (1.2K, 3.4M) as designed, and rounded correctly"],
    UTX_0503: [22, "Dates and times are in the correct format and time zone", "A screen with dates and times", "1. Look at the dates and times", "The format is correct for the language and the time follows the time zone of the device; relative times (\"5 minutes ago\") are correct and updated"],
    UST_0101: [23, "The normal state is as designed", "A component in the normal state", "1. Open the screen and look at it", "The color, border, text and icon are as designed"],
    UST_0103: [23, "Hover state", "Web / a device with a mouse", "1. Move the pointer over the component", "The hover state is shown as designed; the pointer changes shape"],
    UST_0105: [23, "Error state", "A component that has an error state (a field with a wrong value)", "1. Put the component into the error state", "An error border / color together with text or an icon, not color alone"],
    UST_0106: [23, "Processing state", "A button that calls the server", "1. Tap it 2. Watch it while waiting", "The button shows that it is processing (a spinner in the button, changed text), and its size does not jump"],
    UST_0201: [23, "A disabled component clearly looks disabled", "A disabled component", "1. Look at it", "It is clearly different from the normal state (faded, gray), but the text can still be read"],
    UST_0203: [23, "A disabled component is enabled when the conditions are met", "In the design the button is disabled until the form is valid", "1. Fill in everything correctly 2. Clear a required field", "The button is enabled as soon as the form is complete; it is disabled again when something is missing"],
    UST_0204: [23, "The screen reader says that a component is disabled", "VoiceOver / TalkBack is on", "1. Move to a disabled component", "It also reads \"disabled\" / \"unavailable\""],
    UST_0301: [23, "The selected state is clearly different from the unselected state", "Tabs, filter chips, list items, radio buttons", "1. Select an item", "The selected item looks clearly different, not only by color"],
    UST_0302: [23, "Only one item is selected in a single-choice group", "A single-choice group", "1. Select A 2. Select B", "Only B is shown as selected"],
    UST_0303: [23, "The on / off state matches the data", "A switch, a checkbox, a like button", "1. Change the state 2. Reload the screen", "The state shown matches the saved data"],
    UST_0304: [23, "Partially selected state", "A parent checkbox whose children are partially selected", "1. Select some of the children", "The parent checkbox is in the partially selected state (as designed)"],
    UST_0401: [23, "The state changes as soon as the user acts", "A component that changes state when tapped", "1. Tap it", "The state changes at once (optimistically); if the server rejects the change, it goes back to the old state and an error is shown"],
    UST_0402: [23, "The state is kept after scrolling off the screen", "A selected item in a long list", "1. Scroll the item off the screen 2. Scroll back", "It is still selected"],
    UST_0403: [23, "The state is kept when going back to a screen", "The value of a component was changed (switch, checkbox, slider); the screen was scrolled, another tab selected, a filter set", "1. Open another screen 2. Go back with Back", "The changed value, the scroll position, the selected tab and the filters are unchanged"],
    UST_0404: [23, "The state stays in sync between screens", "The same data is shown on two screens (list, details)", "1. Change it on the detail screen 2. Go back to the list", "The list shows the new state"],
    UST_0405: [23, "The pressed state does not get stuck", "A tappable component", "1. Press it, then drag off it / switch screens while pressing", "It is not stuck in the pressed state when you go back"],
    UST_0501: [23, "Every state in dark mode", "Dark mode", "1. Look at the states of the component", "All states are clearly different from each other and have enough contrast"],
    UST_0502: [23, "States with increased contrast", "The system's increased contrast / bold text setting is on", "1. Look at the states", "They can still be told apart, as designed"],
    ULD_0101: [24, "An indicator shows when loading takes longer than about 1 second", "Slow network", "1. Open a screen / tap an action that calls the server", "A loading indicator shows (spinner, bar, skeleton)"],
    ULD_0102: [24, "The indicator does not flicker when loading is fast", "Fast network", "1. Open a screen", "No spinner shows for work that finishes in less than about 1 second"],
    ULD_0103: [24, "The indicator is in the right place", "Only part of the screen is loading", "1. Reload one part (e.g. the comments)", "The indicator is on the part that is loading, and the rest can be used"],
    ULD_0104: [24, "The screen reader announces loading", "VoiceOver / TalkBack is on", "1. Start an action that loads something", "The screen reader reads the loading / loaded state"],
    ULD_0201: [24, "The skeleton has the same layout as the real content", "A screen that uses a skeleton", "1. Open the screen on a slow network 2. Wait until loading finishes", "The layout does not jump when the real data replaces the skeleton"],
    ULD_0202: [24, "Images that load gradually have a placeholder", "Images loaded from the network", "1. Open a screen with many images on a slow network", "Each image has a background / a blurred image as a placeholder with the correct aspect ratio, and the layout does not jump"],
    ULD_0203: [24, "Saved data shows before the refresh", "The screen was opened before (there is saved data)", "1. Reopen the screen on a slow network", "The old data shows at once, with a refreshing indicator (as designed)"],
    ULD_0204: [24, "The load-more indicator shows at the end of the list", "A list with several pages", "1. Scroll to the end", "The loading indicator is at the end, does not cover the content and does not block scrolling"],
    ULD_0301: [24, "File upload progress", "Uploading a large file", "1. Choose the file, send it", "A percentage / progress bar shows and grows in line with the real progress; it does not stay at 99% for too long"],
    ULD_0302: [24, "Download progress", "Downloading a large file", "1. Tap download", "The progress shows; when it finishes, a message says so and the file can be opened"],
    ULD_0303: [24, "Several progress indicators at the same time", "Uploading several files, one of which will fail while uploading (e.g. larger than the server accepts)", "1. Choose several files 2. Wait until the uploads finish", "It is clear which tasks are still running and which ones failed"],
    ULD_0304: [24, "Progress of an action with several steps", "An action with several steps (compressing, uploading, processing)", "1. Send", "The current step shows (as designed); the user knows what they are still waiting for"],
    ULD_0401: [24, "Loading that takes too long shows a message and a retry", "Very slow network / the server does not respond", "1. Open a screen and wait", "After some time (set by the design), a message that it is taking too long and a retry button show; no endless spinner"],
    ULD_0402: [24, "The indicator goes away when loading fails", "The connection is lost during loading", "1. Turn the network off while loading", "The loading indicator goes away and an error with a way to retry shows (related: UER)"],
    ULD_0403: [24, "The user can leave while loading", "The whole screen is loading", "1. Tap Back / close", "The user can leave; the screen is not blocked"],
    ULD_0404: [24, "Canceling a long task", "A long task with a cancel button", "1. Tap cancel", "The task stops, the indicator goes away, and a message says it was canceled"],
    ULD_0501: [24, "No indicator is left after loading finishes", "An action that shows a loading indicator", "1. Run the action and wait until loading finishes", "Every loading indicator disappears, including the dimmed overlay"],
    ULD_0502: [24, "A message about finished work does not show again", "A \"posting / posted\" message has been shown", "1. Leave the screen 2. Go back to it", "The processing message is gone and does not show again"],
    ULD_0503: [24, "The empty / error state after loading is correct", "Loading finishes with no data / with an error", "1. Load", "The correct empty state (UEM) or error state (UER) shows; the screen is not left blank"],
    UEM_0101: [25, "An empty list has an explanation", "An account with no data yet", "1. Open the list", "An image / text explains why it is empty, as designed; no blank screen"],
    UEM_0102: [25, "The empty state suggests a next step", "An account with no data yet", "1. Look at the empty state", "There is a button / suggested action (Create new, Explore) if the design has it"],
    UEM_0103: [25, "The empty state is different from an error", "An empty list (the server returns 0 items)", "1. Open the list", "No \"Retry\" / error message shows when there is simply no data yet"],
    UEM_0104: [25, "The empty state does not show before loading finishes", "Slow network", "1. Open the list", "The loading state shows first; the empty state shows only after loading finishes and the list is really empty"],
    UEM_0105: [25, "A guest / signed-out user sees an empty state with the right meaning", "Not signed in", "1. Open a personal screen (blocked users, saved items)", "It invites the user to sign in and does not say \"You have no … yet\", which is misleading (as designed)"],
    UEM_0201: [25, "A search finds nothing", "A search term with no results", "1. Search", "It clearly says that nothing was found and shows the search term; it suggests changing the search term (as designed)"],
    UEM_0202: [25, "A filter leaves no items", "A filter with no results", "1. Apply the filter", "It says so clearly and has a button to clear the filter"],
    UEM_0301: [25, "Deleting the last remaining item", "The list has one item left", "1. Delete it", "The list changes to the empty state at once"],
    UEM_0302: [25, "The empty state goes away when there is new data", "The empty state is showing", "1. Create a new item (on this screen / elsewhere) 2. Go back / refresh", "The new item shows and the empty state is gone"],
    UEM_0303: [25, "An empty tab on a screen with several tabs", "One tab has no data", "1. Open that tab", "The tab has its own empty state, and the other tabs are still correct"],
    UER_0101: [26, "The error shows next to the field", "A field with a wrong value", "1. Submit the form / leave the field", "The error text is directly below the field, and the border changes color together with an icon / text (details in DVL-0302)"],
    UER_0102: [26, "The error is not covered by the keyboard or a button", "A field in the lower half of the screen", "1. Cause an error while the keyboard is open", "The error text is visible"],
    UER_0103: [26, "Long error text does not break the layout", "An error with a long sentence / in a language with long text", "1. Cause the error", "The text wraps and does not overlap the field below"],
    UER_0201: [26, "Opening a screen while offline", "The network is off", "1. Open a screen that has no saved data yet", "The error screen clearly says that there is no connection and has a retry button; retrying when back online loads the screen"],
    UER_0202: [26, "Server error", "The DEV server returns 500 / 503 / times out", "1. Open the screen", "A friendly message with a way to retry; no blank screen, no endless spinner"],
    UER_0203: [26, "A partial error does not break the whole screen", "One block of the screen fails to load", "1. Open the screen", "The failed block shows its own error / is hidden; the rest can be used"],
    UER_0204: [26, "A failed action shows a short message", "An action (Like, Save) fails", "1. Do the action while the server has an error", "A clear short message; the state goes back to what it was"],
    UER_0205: [26, "Errors do not pile up on top of each other", "Several requests fail at the same time", "1. While offline, open a screen that makes several requests", "One message, not a series of messages on top of each other"],
    UER_0301: [26, "The error says what happened and how to fix it", "Different kinds of errors", "1. Cause the error, read the message", "It is in words the user understands, gives the cause (when known) and says what to do"],
    UER_0302: [26, "No technical details are exposed", "A server error, an exception", "1. Cause the error", "No stack trace, no raw error code, no raw server message, no API path"],
    UER_0303: [26, "Errors are in the user's language", "An app with several languages", "1. Change the language 2. Cause an error", "The message is in the chosen language"],
    UER_0304: [26, "Errors do not blame the user", "The error messages", "1. Read them", "The wording is polite and does not blame the user"],
    UDG_0101: [27, "The correct layer opens with the correct content", "A button / action that opens a dialog", "1. Trigger it", "The layer shows the correct content, has a dimmed backdrop behind it (as designed) and opens with a smooth animation"],
    UDG_0102: [27, "Two identical layers do not open on top of each other", "A button that opens a dialog", "1. Tap it twice quickly", "Only one layer opens"],
    UDG_0103: [27, "A dialog that opens by itself opens at the right time", "A dialog that appears by itself (announcement, rating, update)", "1. Meet the condition for showing it", "It appears at the right time, does not overlap another dialog, and does not appear again after it was closed / \"don't ask again\" was chosen"],
    UDG_0104: [27, "Nothing behind an open layer can be tapped", "A modal dialog is open", "1. Tap an element behind it", "The element behind it is not activated"],
    UDG_0201: [27, "Closing with the close / cancel button", "A dialog is open", "1. Tap ✕ / Cancel", "The layer closes and no data changes"],
    UDG_0202: [27, "Closing by tapping the backdrop", "A dialog is open", "1. Tap the dimmed backdrop", "The dialog closes and no action runs; if it requires a choice, has unfinished input or is processing, cluster UDG-07 applies"],
    UDG_0203: [27, "Back closes the top layer", "A dialog / sheet is open", "1. Press Back / Esc", "Only the top layer closes and the screen behind it stays as it was; a dialog that requires a choice does not close (UDG-0701)"],
    UDG_0204: [27, "Closing after an action is chosen", "A confirmation dialog", "1. Choose the action", "The action runs once, the layer closes, and the result is shown (related: FNT)"],
    UDG_0205: [27, "No overlay is left after a layer closes", "The dialog has been closed", "1. Look at the screen", "No dimmed backdrop is left, and taps are not blocked"],
    UDG_0301: [27, "Long dialog content can be scrolled", "A dialog with long content", "1. Open it 2. Scroll", "It scrolls to the end; the action buttons can always be seen and tapped"],
    UDG_0302: [27, "The title, content and buttons of a dialog are clear", "A confirmation dialog", "1. Read it", "It says clearly what will happen; the buttons name the action (Delete / Keep), and a dangerous action has a warning color"],
    UDG_0303: [27, "The button order follows the platform standard", "A dialog with two buttons", "1. Look at the position of the buttons", "As designed / as is standard on the platform; consistent across dialogs"],
    UDG_0304: [27, "No dialog content is hidden", "A dialog with an image, long text, enlarged text", "1. Turn on large system text 2. Open the dialog", "Nothing is cut off, nothing overflows; the buttons are not pushed out of view"],
    UDG_0401: [27, "Swiping down closes a sheet", "A sheet is open", "1. Swipe down from the drag handle / the top of the sheet", "The sheet closes (as designed)"],
    UDG_0402: [27, "Dragging a sheet changes its height", "A sheet that can stop at several heights", "1. Drag it up 2. Drag it down", "It stops at the correct height; the content scrolls when the sheet is already at its tallest"],
    UDG_0403: [27, "Scrolling the content of a sheet does not close it by mistake", "A sheet with a list", "1. Scroll the list up and down", "The list scrolls; the sheet closes only when the list is already at the top and is dragged down"],
    UDG_0404: [27, "The system bars do not cover a sheet", "A device with a home indicator / navigation bar", "1. Open the sheet", "The last button of the sheet is not covered by the home indicator or the navigation bar"],
    UDG_0501: [27, "The keyboard does not cover a dialog with a text field", "A dialog / sheet with a text field", "1. Tap the field", "The layer moves up, and the field and the action button can be seen (details in IKB-0503)"],
    UDG_0502: [27, "Closing a layer closes the keyboard", "A field in the layer has focus", "1. Close the layer", "The keyboard closes with it (details in IKB-0504)"],
    UDG_0503: [27, "Closing a layer with typed text in it", "Text was typed in the dialog", "1. Close it", "The app asks before discarding the text; if you choose to stay, the text is unchanged"],
    UDG_0601: [27, "A dialog on a wide screen", "A tablet / the web on a wide screen", "1. Open a dialog / sheet", "A sensible width (not stretched across the whole screen), centered, as designed"],
    UDG_0602: [27, "A dialog on a small screen", "The smallest supported screen", "1. Open a dialog", "It is fully visible, can be scrolled, and its buttons can be tapped"],
    UDG_0603: [27, "Rotating the screen while a dialog is open", "A dialog is open", "1. Rotate the device", "The dialog is still open, the layout is correct, and the entered data is still there"],
    UDG_0604: [27, "Going to the background while a dialog is open", "A dialog is open", "1. Send the app to the background 2. Come back", "The dialog is still open and its content is still there; no overlay is left floating"],
    UDG_0605: [27, "Leaving the screen while a dialog is still open", "A dialog is open and a push notification leads to another screen", "1. Tap the notification to open the other screen", "The dialog of the old screen does not cover the new screen"],
    UDG_0701: [27, "A dialog that requires a choice closes only after a choice is made", "A dialog that requires a choice (forced update, accepting the terms)", "1. Tap the backdrop 2. Press Back / Esc 3. Swipe down (if it is a sheet)", "The dialog is still open after all three; choosing a button closes it"],
    UDG_0702: [27, "Closing without using a button counts as Cancel", "A confirmation dialog for an action (delete, send)", "1. Close it with a backdrop tap, Back, Esc or a swipe", "The action does not run and no data changes, the same as tapping Cancel"],
    UDG_0703: [27, "Every way of closing asks first when there is unfinished input", "A layer with a text field, where text was typed or a photo was added", "1. Close it with ✕, a backdrop tap, Back and a swipe down, one after the other", "Every way asks before discarding; if you choose to stay, all the content is still there"],
    UDG_0704: [27, "Closing a layer while it is processing", "The main button was tapped and the server has not answered yet", "1. Tap the backdrop / press Back while waiting", "The layer stays as it is until there is a result; the action does not run twice"],
    UDG_0705: [27, "A layer stays open when its action fails", "A layer with a text field; the server returns an error or the connection is lost", "1. Tap the main button", "The layer stays open, the error is shown inside it, the entered data is still there, and the button can be tapped again"],
    UDG_0706: [27, "Tapping an empty area inside a layer does not close it", "A layer is open and has empty space around its text and buttons", "1. Tap an empty area inside the layer", "The layer stays open"],
    UDG_0707: [27, "Selecting text and releasing the mouse outside does not close the layer", "A layer with a text field, using a mouse", "1. Press in the field and drag to select text 2. Release the mouse over the backdrop", "The layer stays open and the text is selected"],
    UDG_0708: [27, "With two stacked layers, tapping the backdrop closes only the top one", "A dialog is open on top of a sheet or another dialog", "1. Tap the backdrop once", "Only the top layer closes, and the layer below stays as it was"],
    UDG_0709: [27, "Two quick taps on the button that opens a layer do not close it again", "The button that opens the layer is in a place that the backdrop will cover", "1. Tap the button twice very quickly", "The layer opens and stays open; the second tap does not land on the backdrop and close it"],
    UMN_0101: [28, "The menu opens in the right place and fully on the screen", "Menu buttons in the middle, close to the edge and close to the bottom of the screen", "1. Open the menu", "The whole menu is on the screen, near the button that opened it"],
    UMN_0102: [28, "The menu items fit the context", "A menu with items that depend on permissions / data", "1. Open the menu on your own record and on another user's record", "Only the items that apply are shown (e.g. no \"Delete\" on another user's post)"],
    UMN_0103: [28, "Disabled items are easy to recognize", "A menu with a disabled item", "1. Open the menu", "The disabled item is dimmed and cannot be selected"],
    UMN_0104: [28, "Choosing an item runs the right action and closes the menu", "The menu is open", "1. Choose an item", "The right action runs and the menu closes"],
    UMN_0105: [28, "Closing the menu runs no action", "The menu is open", "1. Tap outside / press Back / press Esc", "The menu closes and no action runs (related: ITA-0603)"],
    UMN_0106: [28, "A long menu can be scrolled", "A menu with many items", "1. Open it on a small screen", "It can be scrolled to the last item"],
    UMN_0107: [28, "A menu inside a horizontal scroll area / a container that clips", "The menu opens from an element inside a horizontal scroll area or a container that clips its overflow", "1. Open the menu", "The menu is not cut off by the container"],
    UMN_0108: [28, "A menu with one item", "A menu that has only one item", "1. Look at it", "As designed (consider replacing it with a direct button)"],
    UMN_0109: [28, "Controlling the menu with the keyboard", "Web / physical keyboard", "1. Open it with Enter 2. Choose with the arrow keys 3. Press Enter / Esc", "It works correctly; when the menu closes, focus returns to the button that opened it"],
    UMN_0201: [28, "The tooltip shows on hover / long press", "An element with a tooltip", "1. Hover over it (web) / long-press it (phone)", "The tooltip shows the correct content, near the element"],
    UMN_0202: [28, "The tooltip hides at the right time", "The tooltip is showing", "1. Move the pointer away / lift the finger / scroll", "The tooltip hides"],
    UMN_0203: [28, "The tooltip does not cover a button the user needs and does not overflow the screen", "An element close to the edge of the screen, near another button", "1. Trigger the tooltip", "The whole tooltip is on the screen and does not cover the button the user needs"],
    UMN_0204: [28, "Important information is not only in a tooltip", "A touchscreen", "1. Look for the information that the tooltip holds", "There is a way to see it on a touch device (related: IPT-0304)"],
    URE_0101: [29, "Narrow screen (under 600 dp)", "A phone / a narrow window", "1. Go through the main screens", "One column, nothing cut off, no unexpected horizontal scrolling"],
    URE_0102: [29, "The narrowest supported screen (320–360 px)", "A window 320–360 px wide", "1. Go through the screens", "Buttons and text do not overflow; the filter bar / tabs can be scrolled"],
    URE_0103: [29, "Medium screen (600–840 dp)", "A tablet in portrait / a medium window", "1. Go through the screens", "The layout is as designed for the medium size (e.g. two columns, side navigation bar)"],
    URE_0104: [29, "Wide screen (over 840 dp)", "A tablet in landscape / a computer", "1. Go through the screens", "The content does not stretch too wide; it uses the space (several columns) as designed; nothing is missing on the right side"],
    URE_0105: [29, "The same features at every size", "Every size", "1. Compare the features available at the small and large sizes", "No feature is lost when the size changes (only the arrangement changes)"],
    URE_0201: [29, "Resizing the web window by dragging", "Web, on a computer", "1. Drag the window gradually narrower, then gradually wider", "The layout changes smoothly from one size class to the next and does not break at the breakpoints"],
    URE_0202: [29, "Resizing does not lose the data being entered", "Data is being entered / a dialog is open", "1. Resize the window / split the screen", "The data and the state are unchanged"],
    URE_0203: [29, "Resizing keeps the screen being viewed", "On a detail screen (two-column layout on a wide screen)", "1. Narrow the window to one column", "The same content is still showing, and Back behaves sensibly"],
    URE_0204: [29, "Split screen, Slide Over, Stage Manager", "A tablet", "1. Open the app in split screen at different sizes", "The layout follows the real size of the window, not the type of device"],
    UAC_0101: [30, "Every tappable element has a name the screen reader can read", "VoiceOver / TalkBack / a web screen reader is on", "1. Go through the whole screen", "Hearing the name is enough to know what the button, link or text field does; if a button shows \"Save\", the screen reader also says \"Save\""],
    UAC_0102: [30, "The screen reader reads the correct role", "VoiceOver / TalkBack / a web screen reader is on", "1. Go through buttons, links, switches, text fields and headings", "It also reads the role (button, switch, heading…)"],
    UAC_0103: [30, "The screen reader reads the state", "VoiceOver / TalkBack is on, components that have states (switch, checkbox, disabled button)", "1. Go through switches, checkboxes, tabs, selected items and disabled elements", "It reads the current state (on, selected, disabled), and the new state after a change"],
    UAC_0104: [30, "Text fields have a label, and errors are read out", "VoiceOver / TalkBack is on, a form with text fields", "1. Go to a text field 2. Cause an error", "The label of the field is read (not only the hint); the error is read when it appears"],
    UAC_0201: [30, "The reading order makes sense", "The screen reader is on", "1. Swipe forward through the elements one by one, from the start to the end of the screen", "The order follows the visible layout; it does not jump around and does not skip anything"],
    UAC_0202: [30, "The screen reader does not read covered / hidden elements", "A screen with a button that opens a dialog and with a hidden element", "1. Open the dialog and go through all the elements 2. Close the dialog and go through the whole screen", "While the dialog is open only its content is read, not the screen behind it; the hidden element is not read"],
    UAC_0203: [30, "Status messages are read out", "An action that shows a message (saved, error, loading)", "1. Trigger it", "The message is heard as soon as it appears; the user stays exactly where they were working"],
    UAC_0204: [30, "Every function can be activated with the screen reader", "The screen reader is on", "1. Do the main flow with double tap / custom actions", "The whole main flow can be done, including swipe, long-press and drag actions (through alternative actions)"],
    UAC_0205: [30, "The screen title is read when the screen opens", "The screen reader is on", "1. Open a new screen", "The screen title is read / focus is at the top of the screen"],
    UAC_0301: [30, "Largest system font size", "The system font size is set to the largest (including the accessibility sizes on iOS)", "1. Go through the main screens", "The text gets larger; nothing is cut off, nothing overlaps, no button is missing; the screen scrolls to the end"],
    UAC_0302: [30, "Zooming in to 200% on the web", "The browser is zoomed to 200%", "1. Go through the main screens", "All the text can be read and every button can be clicked, as at 100%"],
    UAC_0303: [30, "No horizontal scrolling at a width of 320 px", "Web, a window 320 px wide (or zoomed to 400%)", "1. Go through the screens", "The content reflows into one column, with no need to scroll horizontally (except for tables and maps)"],
    UAC_0304: [30, "Wider line and letter spacing does not break the layout", "Line spacing / letter spacing is increased (tool, settings)", "1. Look at the screens", "No text is lost, nothing overlaps"],
    UAC_0305: [30, "System screen zoom", "Screen zoom is on (Zoom, Magnification)", "1. Use the main flow", "The app can still be used; important content is not placed only at the edges"],
    UAC_0401: [30, "Text has enough contrast", "A screen with text on a colored background / an image", "1. Measure the contrast", "Normal text ≥ 4.5:1, large text ≥ 3:1, in both light and dark mode"],
    UAC_0402: [30, "Contrast of non-text components", "Field borders, icons, switches", "1. Measure the contrast", "≥ 3:1"],
    UAC_0403: [30, "Information is not shown by color alone", "Errors, states, charts", "1. View them in grayscale (color off)", "In grayscale it is still clear which items have an error and which are done, thanks to text, icons or shapes"],
    UAC_0404: [30, "System color inversion and color filters", "Color inversion / a color blindness filter is on", "1. Look at the screens", "The screens can still be read; images and videos are not wrongly inverted (as is standard on the operating system)"],
    UAC_0501: [30, "Touch targets are large enough", "A screen with tappable elements", "1. Check it with a scanning tool", "No tappable element is smaller than the minimum size"],
    UAC_0502: [30, "Complex gestures have an alternative", "Swipe, pinch, drag and long-press actions", "1. Look for a way to do them with a single tap", "There is an alternative button / action"],
    UAC_0503: [30, "The app can be used with the keyboard alone", "Web / physical keyboard", "1. Do the main flow with the keyboard only", "The whole flow can be done; focus is visible (details in IFC-0205)"],
    UAC_0504: [30, "Operating the app with Switch Control / by voice", "Switch Control / Voice Control / Voice Access is on", "1. Do one main action", "Elements can be selected, and their names can be spoken as commands"],
    UAC_0505: [30, "The user does not have to shake or tilt the device", "A feature that uses device motion", "1. Look for another way", "There is another way to do it; the response to motion can be turned off"],
    UAC_0601: [30, "Reduced motion is respected", "The system's reduced motion setting is on", "1. Go to another screen, open a dialog, watch the animations", "Large animations are off / replaced with a fade"],
    UAC_0602: [30, "No dangerous flashing", "A screen with a flashing effect", "1. Watch it", "It does not flash more than 3 times per second"],
    UAC_0603: [30, "Messages that hide by themselves stay long enough to be read", "A snackbar / toast with an action button", "1. Turn on the screen reader 2. Trigger the message", "There is enough time to read it and tap the button; or there is a way to open it again"],
    UAC_0604: [30, "Content that plays by itself can be stopped", "A carousel, a video that plays by itself", "1. Look for a way to stop it", "There is a stop / pause button"],
    UFB_0101: [31, "The message shows in the designed place", "An action that shows a message", "1. Trigger the message", "It is in the correct position (above the bottom bar, above the keyboard…), not shifted"],
    UFB_0102: [31, "The message is not covered by the keyboard or the bottom bar", "The keyboard is open / the screen has a bottom bar", "1. Trigger the message", "The whole message is visible"],
    UFB_0103: [31, "The message does not cover a button the user needs", "The message shows over an area with buttons", "1. Trigger the message 2. Tap the button below it", "The message shows above the floating button and the bottom bar; the button can still be tapped"],
    UFB_0104: [31, "The message stays long enough to read", "A message that hides by itself", "1. Trigger the message, measure the time", "Long enough to read (usually 4–10 seconds depending on the length); it can be swiped away"],
    UFB_0105: [31, "The message is relevant to the current screen", "A message caused by the previous screen", "1. Trigger the message, then leave the screen at once", "As designed: it still shows on the new screen if it is relevant, and does not show out of context"],
    UFB_0201: [31, "Undo works correctly", "A message with an \"Undo\" button (after deleting / unblocking)", "1. Tap Undo", "The previous state is restored correctly"],
    UFB_0202: [31, "The button in the message is large enough and stays long enough", "A message with an \"Undo\" button (after deleting / unblocking)", "1. Tap the button when the message is about to hide", "The button can be tapped; the touch target is large enough"],
    UFB_0203: [31, "Leaving the screen while the Undo button is still showing", "An item was just deleted and the Undo button is still there", "1. Leave the screen or close the app without tapping Undo 2. Reopen it", "The item is really deleted and does not come back"],
    UFB_0301: [31, "Several messages one after another", "An action repeated quickly many times", "1. Trigger 3 messages in a row", "They queue up / replace each other and do not overlap"],
    UFB_0302: [31, "The message does not show again when you go back to the screen", "A message has been shown", "1. Leave the screen 2. Go back to it", "The message does not show again"],
    UFB_0303: [31, "The message does not get stuck", "A processing message (\"posting…\")", "1. Wait until the work is done", "The message closes by itself when the work is done (related: ULD-0501)"],
    UAN_0101: [32, "Screen transitions have the correct direction and style", "A screen from which a child screen and a modal can be opened", "1. Open the child screen 2. Go back 3. Open the modal", "As is standard on the platform / as designed (slides sideways, slides up)"],
    UAN_0102: [32, "Animations are smooth", "A mid-range device; a screen from which a child screen and a modal can be opened", "1. Open the child screen 2. Go back 3. Open the modal", "No visible stutter, no hitch the first time"],
    UAN_0103: [32, "Animations do not slow actions down", "A screen from which a child screen and a modal can be opened", "1. Open the child screen, go back and open the modal again and again without pausing", "The animation is short (usually under 400 ms) and does not block the next action"],
    UAN_0201: [32, "No flicker, no dangerous flashing", "A screen with lighting effects or color-changing effects", "1. Watch it for a long time", "No unexpected flicker; no more than 3 flashes per second"],
    UAN_0202: [32, "Looping animations stop when you leave the screen", "A screen with a looping animation (loading, flying leaves, music waveform)", "1. Leave the screen / send the app to the background", "The animation stops (no CPU or battery use)"],
    UAN_0203: [32, "The feedback animation plays every time", "An animation that plays on an action (heart, flying leaves)", "1. Keep repeating the action without pausing", "The animation plays every time; none is missing, none overlaps in a broken way"],
    UAN_0204: [32, "An animation does not show before its state starts", "An animation tied to a state (e.g. the sound wave while recording)", "1. Open the screen 2. Start that state", "No animation when the screen opens; it appears only when the state starts"],
    UAN_0302: [32, "Turning animations off does not lose information", "Reduced motion is on / animations are off (Android)", "1. Use a feature whose animation carries meaning (countdown, progress)", "The information is still visible (in a static form)"],
    DVL_0101: [33, "Typical valid values are accepted", "An empty form", "1. Enter a typical valid value in every field 2. Submit", "No errors; saved correctly; the values match when read back"],
    DVL_0102: [33, "Only the required fields are filled in", "An empty form", "1. Fill in only the required fields 2. Submit", "The form can be submitted; the optional fields are correctly saved as empty"],
    DVL_0103: [33, "Valid but unusual values", "A field with rare valid values (a one-word name, an email address with a +)", "1. Enter such a value 2. Submit", "Accepted"],
    DVL_0104: [33, "Spaces at the start and end are trimmed", "A text field", "1. Enter \" abc \" 2. Submit 3. Read it back", "\"abc\" is saved (as designed)"],
    DVL_0201: [33, "The wrong type of data", "A number field, a date field", "1. Enter letters in the number / date field (type or paste)", "Blocked, or a clear error is shown"],
    DVL_0202: [33, "A value in the wrong format", "An email, phone number or URL field", "1. Enter a value in the wrong format 2. Submit", "A clear error that says what the correct format is"],
    DVL_0203: [33, "A value outside the allowed range", "A field with a range (age, quantity)", "1. Enter a value outside the range 2. Submit", "The error says what the allowed range is"],
    DVL_0204: [33, "Special characters", "One text field that does not allow special characters, one that does", "1. Enter special characters and emoji in each field", "The field that does not allow them: blocked or an error is shown, as designed; the field that allows them: saved correctly; if the project has not recorded its choice, the result is \"not tested\""],
    DVL_0205: [33, "A value that is not in the list", "A field where a value is selected from a list but can also be typed", "1. Type an unknown value", "A value outside the list is not accepted (as designed)"],
    DVL_0206: [33, "A duplicate of a value that must be unique", "A unique field (code, sign-up email)", "1. Enter a value that already exists 2. Submit", "A clear message says it is a duplicate; no confusing message"],
    DVL_0301: [33, "No error appears when the first character is typed", "A field whose format is checked", "1. Type a few characters in the wrong format 2. Leave the field, then tap the submit button", "The error does not appear while typing is unfinished; it appears when leaving the field or when tapping the submit button"],
    DVL_0302: [33, "The error is next to the field and says how to fix it", "A field with a wrong value", "1. Submit", "The error is directly below / next to the field, and its text says what to fix"],
    DVL_0303: [33, "The error goes away when the value is corrected", "An error is shown", "1. Correct the value", "The error goes away as soon as the value is correct, without tapping submit again"],
    DVL_0304: [33, "Several invalid fields at the same time", "A form with several invalid fields", "1. Submit", "All the errors are shown; focus moves / the screen scrolls to the first invalid field"],
    DVL_0305: [33, "The entered data is not lost when there is an error", "A form with an error", "1. Submit 2. Look at the form again", "Every value that was entered is unchanged"],
    DVL_0306: [33, "Cancel and Back still work while there are errors", "A form with an invalid field", "1. Tap Cancel or Back", "The screen can be left; there is no need to fix all the errors first"],
    DVL_0401: [33, "The password confirmation must match", "A form with a confirmation field", "1. Enter different values in the two fields 2. Submit", "A message says they do not match"],
    DVL_0402: [33, "The start date must not be after the end date", "A date range", "1. Select a start date that is after the end date", "The range is not accepted; the user knows which date to choose again"],
    DVL_0403: [33, "A field that is required only under a condition", "A field that is required only when an option is selected", "1. Select the option 2. Leave the field empty 3. Clear the option", "Required when the condition is met; no longer required when the option is cleared"],
    DVL_0404: [33, "Changing one field makes a dependent field invalid", "Two fields that depend on each other (province → commune)", "1. Choose a province and a commune 2. Change the province", "The old commune is cleared / a message asks to choose again"],
    DVL_0501: [33, "The server rejects wrong data when the checks in the app are bypassed", "The DEV server, a tool that sends requests", "1. Send wrong data straight to the API (bypassing the app)", "The server rejects it with a clear error; nothing is saved"],
    DVL_0502: [33, "An error from the server is shown at the correct field", "The server returns a validation error", "1. Submit data that the app lets through but the server rejects", "The error is shown at the correct field, or there is a clear message"],
    DVL_0503: [33, "The rules of the app and the server match", "Both sides have rules", "1. Try values at the boundary of a rule", "The app and the server both accept / both reject them"],
    DNL_0101: [34, "A required field is left empty", "A form with a required field", "1. Leave it empty 2. Submit", "A message says the field is required; the form is not submitted"],
    DNL_0102: [34, "A required field has only spaces", "A form with a required field", "1. Enter only spaces 2. Submit", "Treated as empty; a message says the field is required"],
    DNL_0103: [34, "Only new lines or invisible characters are entered", "A multi-line field / a text field", "1. Enter only new lines / invisible characters 2. Submit", "Treated as empty (as designed); no empty record is created"],
    DNL_0104: [34, "An optional field is left empty", "An optional field", "1. Leave it empty 2. Submit 3. Read it back", "It can be saved; it shows as empty / \"None yet\", not as \"null\""],
    DNL_0105: [34, "Clearing an existing value", "A record that already has a value in an optional field", "1. Edit the record and clear the whole field 2. Save", "The value is really deleted (the old value is not kept)"],
    DNL_0106: [34, "The submit button when the form is empty", "An empty form; in the design the submit button can always be tapped", "1. Look at / tap the submit button", "The button can be tapped; tapping it shows what is missing at the correct field and does not submit"],
    DNL_0201: [34, "An optional field is null", "A record on the server has a missing field (image, description)", "1. Open the list and the details", "No error in the app; a default is shown / the field is hidden, as designed"],
    DNL_0202: [34, "An old record does not have a new field", "Data created before the new field existed", "1. Open the old record", "It can be shown; the new field uses the default value"],
    DNL_0203: [34, "A null number is different from 0", "A number field that may have no value yet", "1. View a record that has no number yet", "It shows \"None yet\" / \"—\", not a misleading \"0\" (as designed)"],
    DNL_0204: [34, "The related user has been deleted", "A record that refers to a deleted user / object", "1. Open the record", "It shows \"Deleted account\" / a default, with no error"],
    DNL_0301: [34, "An empty list", "An account that has no data yet", "1. Open the list", "The empty state is shown (UEM), with no error"],
    DNL_0302: [34, "An empty child list in the details", "A record with no child items (no comments, no photos)", "1. Open the details", "The child section is hidden or shown as empty, as designed; if the project has not recorded its choice, the result is \"not tested\""],
    DNL_0303: [34, "A search or filter finds nothing", "A search term / filter with no results", "1. Search / filter", "A message says there are no results (UEM), with no error"],
    DNL_0304: [34, "An empty file", "Uploading / importing a 0-byte file", "1. Choose the empty file", "A clear error is shown; no broken record is created"],
    DBV_0101: [35, "Text of exactly the maximum length", "A field with a maximum length of N", "1. Enter exactly N characters 2. Submit 3. Read it back", "Accepted; all N characters are saved, nothing is truncated"],
    DBV_0103: [35, "Text at and below the minimum length", "A field with a minimum length of M (password)", "1. Enter M − 1 characters 2. Enter M characters", "M − 1 is rejected; M is accepted"],
    DBV_0104: [35, "Length is counted in characters as people see them", "A string with combined emoji and decomposed diacritics", "1. Enter emoji / text with diacritics up to the limit", "Counting and truncating do not break a character (no emoji is cut in half); the app and the server count the same way"],
    DBV_0105: [35, "The server has the same limit as the app", "Both sides have a limit", "1. Enter exactly up to the limit the app allows 2. Submit", "The server accepts it (no error caused by a lower limit on the server)"],
    DBV_0201: [35, "A number exactly at the minimum or maximum", "A number field with the range [min, max]", "1. Enter min 2. Enter max", "Both are accepted"],
    DBV_0202: [35, "A number just outside the range", "A number field with the range [min, max]", "1. Enter min − 1 2. Enter max + 1", "Both are rejected with a clear error"],
    DBV_0203: [35, "The number 0 and negative numbers", "A number field", "1. Enter 0 2. Enter a negative number", "As designed (allowed / not allowed)"],
    DBV_0204: [35, "Decimal numbers", "An integer field / a decimal field", "1. Enter 1,5 / 1.5 2. Enter many digits after the decimal separator", "Integer: rejected / rounded as designed; decimal: the correct number of digits, the correct separator for the language"],
    DBV_0205: [35, "Very large numbers", "A number field or a money field", "1. Enter a very large number (e.g. 15 digits)", "Rejected or saved correctly, with no loss of precision and not shown as 1e+15"],
    DBV_0301: [35, "Exactly the maximum number of items", "A limit on the number of items (attached photos, tagged people)", "1. Add exactly the maximum", "All of them can be added; the add button is locked or a message says the maximum is reached"],
    DBV_0302: [35, "More than the maximum number of items", "A limit on the number of items (attached photos, tagged people)", "1. Select more than the maximum in one go (e.g. select 12 photos when the maximum is 10)", "No more than the maximum can be selected; a message gives the maximum; no error"],
    DBV_0303: [35, "No items, one item", "A list / a selection", "1. Try with 0 items 2. Try with 1 item", "Shown correctly (singular / plural, empty state)"],
    DBV_0304: [35, "A limit per period of time", "A limit on the number of times per day (sending an OTP, posting)", "1. Do it exactly the allowed number of times 2. Do it one more time", "The extra attempt is blocked, with a message saying when it can be done again"],
    DBV_0401: [35, "A file of exactly the maximum size", "A limit on file size", "1. Choose a file of exactly the maximum size", "It is accepted and can be uploaded"],
    DBV_0402: [35, "A file over the maximum size", "A limit on file size", "1. Choose a file larger than the limit", "A clear message gives the limit before the upload starts"],
    DBV_0403: [35, "Video / audio at and over the maximum duration", "A limit on duration", "1. Choose a video of exactly the maximum duration 2. Choose a longer video", "At the limit: accepted; over it: a message is shown / the video is trimmed, as designed"],
    DBV_0404: [35, "Recording audio / video up to the limit", "Audio / video recording with a maximum duration", "1. Record up to the limit", "Recording stops by itself, the recorded part is kept, a message says the limit is reached"],
    DFM_0101: [36, "An ordinary valid email address", "An email field", "1. Enter ten@mien.vn", "Accepted"],
    DFM_0102: [36, "A valid but unusual email address", "An email field", "1. Enter an email address with a +, a dot, a long / new domain name (a.b+c@x.studio)", "Accepted"],
    DFM_0103: [36, "An email address in the wrong format", "An email field", "1. Enter an address with no @, one with two @, one with a space, one with no domain name", "Reported as the wrong format"],
    DFM_0104: [36, "An email address with uppercase letters or extra spaces", "An email field", "1. Enter an address with uppercase letters and with spaces at the start and end", "The spaces are trimmed; checking for duplicates / signing in is not case-sensitive (as designed)"],
    DFM_0201: [36, "Vietnamese phone numbers in different forms", "A phone number field", "1. Enter 0912345678, +84912345678, 84912345678", "Accepted and normalized to one form (as designed)"],
    DFM_0202: [36, "A phone number with spaces, dashes, dots", "A phone number field", "1. Enter 091 234 5678, 091-234-5678, 091.234.5678", "Accepted, and the separators are removed (as designed)"],
    DFM_0203: [36, "A phone number with a wrong length or a wrong prefix", "A phone number field", "1. Enter a number that is too short / too long / has a prefix that does not exist", "Reported as invalid"],
    DFM_0204: [36, "Foreign phone numbers (if supported)", "A field where the country code can be selected", "1. Select a country code 2. Enter a number", "Accepted according to the rules of that country"],
    DFM_0301: [36, "A password that meets the requirements", "A strong password rule", "1. Enter a password that meets every requirement", "Accepted"],
    DFM_0302: [36, "A password that fails one requirement at a time", "A strong password rule", "1. Try passwords that each fail one requirement: length, uppercase letter, number, special character", "The message names the correct requirement that is not met"],
    DFM_0303: [36, "A password with spaces or Unicode characters", "A strong password rule", "1. Enter a password with a space, letters with diacritics, an emoji", "As designed (accepted / clearly rejected); if it was accepted, signing in again with it works"],
    DFM_0304: [36, "Password strength indicator", "A field with a strength indicator", "1. Type little by little", "The indicator changes correctly with the strength"],
    DFM_0401: [36, "Money is shown in the correct format", "A screen with amounts of money", "1. View a large amount, a small amount and 0", "The thousands separator, the unit and the decimals are as designed and correct for the language"],
    DFM_0402: [36, "Entering money with separators", "A money field that accepts whole amounts only (e.g. VND)", "1. Type / paste 1.000.000, 1,000,000, 1000000", "All three are read as one million; the field shows the amount with the separator of the current language"],
    DFM_0403: [36, "Rounding money", "A calculation that gives decimals (division, percentage)", "1. Create the calculation", "Rounded as the business rule says; the total matches"],
    DFM_0404: [36, "Percentages and decimal numbers", "A percentage / decimal field", "1. Enter a value", "The correct decimal separator for the language, the correct number of digits"],
    DFM_0501: [36, "A URL with / without a protocol", "A URL field / content with a link", "1. Enter vd.vn, https://vd.vn/a?b=1", "Recognized correctly; the link can be opened"],
    DFM_0502: [36, "A URL with Vietnamese or unusual characters", "A URL field / content with a link", "1. Enter a URL with diacritics and spaces", "Encoded correctly; the correct page opens"],
    DFM_0503: [36, "OTP and PIN codes", "An OTP / PIN field", "1. Enter the correct number of digits 2. Enter too few digits / include letters", "Complete: accepted (submitted by itself if designed); incomplete / wrong: blocked"],
    DFM_0504: [36, "Identifiers (national ID, tax ID, license plate)", "A code field that has a rule", "1. Enter the correct format 2. Enter a wrong length / wrong characters", "Correct: accepted; wrong: reported as invalid; leading zeros are not lost"],
    DTZ_0101: [37, "A date that does not exist", "A date field where the date is typed by hand", "1. Enter 30/02, 31/04", "Reported as invalid"],
    DTZ_0102: [37, "Leap years", "A date field where the date is typed by hand", "1. Enter 29/02 in a leap year and in a year that is not a leap year", "Leap year: accepted; ordinary year: reported as invalid"],
    DTZ_0103: [37, "Past / future dates follow the rule", "A date of birth, an appointment date", "1. Enter a future date as the date of birth 2. Enter a past date for the appointment", "Blocked according to the business rule"],
    DTZ_0104: [37, "A date is saved and read back correctly", "A record with a date", "1. Save it 2. Read it back on another device / on the web", "The same date, not shifted by one day"],
    DTZ_0201: [37, "Midnight and the end of the day", "Data created at 23:59 and at 00:00", "1. Create / view it", "It belongs to the correct day; statistics by day are correct"],
    DTZ_0202: [37, "The end of the month and of the year", "Data dated 31/12, a monthly repeat on day 31", "1. Create / view / repeat it", "The month and year change correctly; in a month with 30 days, the repeat on day 31 follows the rule"],
    DTZ_0203: [37, "The first day of the week depends on the region", "A week calendar", "1. View the calendar", "The first day of the week is as designed / correct for the region"],
    DTZ_0204: [37, "Lunar calendar (if there is one)", "A lunar calendar feature", "1. Convert some solar dates to lunar dates, including a leap month", "The results match the standard lunar calendar"],
    DTZ_0301: [37, "Times are shown in the device's time zone", "Data from the server", "1. View the time on a device in time zone +7 and on one in another time zone", "The correct local time of the device is shown"],
    DTZ_0302: [37, "Changing the time zone while the app is open", "The app is open", "1. Change the device's time zone 2. Come back", "The times update correctly"],
    DTZ_0303: [37, "Daylight saving time", "A time zone with daylight saving time", "1. View / schedule a time around the day the clocks change", "Times are not shifted / repeated"],
    DTZ_0304: [37, "The device clock is wrong", "Automatic time is turned off and the clock is wrong by a few hours / days", "1. Create a record, view the list, sign in", "The creation time is taken from the server; sorting is correct; sign-in / OTP gives no confusing error"],
    DTZ_0305: [37, "12 / 24-hour time format", "The device is set to 12-hour / 24-hour time", "1. View the time in the app", "It follows the device setting (as designed)"],
    DTZ_0401: [37, "A scheduled action runs on time", "A scheduling feature (posting, reminders)", "1. Schedule something for a few minutes from now", "It runs on time (within an acceptable margin)"],
    DTZ_0402: [37, "Scheduling too soon or too far ahead", "A scheduling feature (posting, reminders)", "1. Schedule it too soon 2. Schedule it too far ahead, past the limit", "The message gives the correct limit"],
    DTZ_0403: [37, "Data expires at the right moment", "Data with an expiry time (code, session, offer)", "1. Use it before, at and after the expiry time", "Before the expiry time: it can be used; at that time and after it: a message says it has expired"],
    DTZ_0404: [37, "Relative time updates", "The screen shows \"just now\", \"5 minutes ago\"", "1. Leave the screen open for a few minutes", "It updates correctly; past a certain point it changes to a specific date and time (as designed)"],
    DTZ_0405: [37, "A countdown is correct after going to the background", "A countdown is running (resend code, timer)", "1. Send the app to the background or lock the device for 30 seconds 2. Come back", "The remaining time agrees with real time; the 30 seconds have been subtracted from it"],
    DCV_0101: [38, "Units are converted correctly", "A feature that converts units (kg / g, km / m)", "1. Convert back and forth", "The values are correct; converting back and forth does not change them"],
    DCV_0102: [38, "Currency and rate conversion", "A conversion feature", "1. Convert at the current rate", "The correct rate, the correct rounding"],
    DCV_0103: [38, "Rounding is consistent", "Totals, averages, percentages", "1. Compare the sum of the rounded parts with the overall total", "As the business rule says, with no confusing difference"],
    DCV_0104: [38, "Rounding down with a hidden limit", "A calculation that rounds down (interest, reward points)", "1. Use a small value", "The result is as the business documents say; the hidden limit (upper, lower) is written in those documents"],
    DCV_0201: [38, "A code does not lose its leading zeros", "A code made of digits (postal code, national ID)", "1. Enter, save and export it", "The leading zeros are kept"],
    DCV_0202: [38, "Large numbers do not lose precision", "A number with 16 digits or more (a long identifier)", "1. Save it and read it back on the web", "It is not rounded"],
    DCV_0203: [38, "True / false and yes / no are converted correctly", "A true / false field", "1. Save each value", "Each value reads back correctly; null is not confused with false"],
    DCV_0301: [38, "Compressing and resizing do not damage an image", "Image upload with compression", "1. Upload a large image, an image with a transparent background and a HEIC image", "After compression the image has the correct orientation and is sharp enough, and a transparent background does not turn black (as designed)"],
    DCV_0302: [38, "Converting audio and video formats", "Audio / video is recorded and then sent", "1. Send it 2. Open it on another platform", "It plays on every platform"],
    DCV_0303: [38, "Data from an old API version", "The new app version reads data created by the old version", "1. Open an old record", "All of it can be read"],
    DCV_0304: [38, "An old app version reads new data", "An old app version that is still supported; the data has a new field", "1. Open it with the old app", "No crash; unknown fields are ignored"],
    DST_0101: [39, "Every field is read back", "A record was saved with every field filled in", "1. Reopen the details and the edit screen", "Every field has the value that was saved"],
    DST_0102: [39, "Saving special characters and long text", "Data with diacritics, emoji, new lines, a long string", "1. Save it 2. Read it back", "Unchanged, no characters are lost, no strange characters are added"],
    DST_0103: [39, "User settings are saved", "A setting is changed", "1. Change it 2. Close the app, reopen it", "The setting is still there"],
    DST_0104: [39, "The entered data is not lost when saving fails", "The server has an error during saving", "1. Save", "An error is shown; the entered data is still there to try again"],
    DST_0201: [39, "Leaving a screen without saving", "Data has been partly entered", "1. Leave the screen (Back, switching tabs, a notification)", "The app asks / saves a draft by itself, as designed; nothing is lost silently"],
    DST_0202: [39, "A reopened draft has all its data", "There is a draft with text, photos, an audio recording", "1. Open the draft", "All the text and attachments are there, with the correct size / duration"],
    DST_0203: [39, "Drafts are not mixed up between posts", "Several drafts / several fields for writing", "1. Write a draft in two places", "Each place keeps its own draft"],
    DST_0204: [39, "The draft is deleted after sending", "Sending from a draft", "1. Send it successfully", "The draft is deleted"],
    DST_0205: [39, "A discarded draft does not come back", "Something is partly written, and the app asks when leaving the screen", "1. Leave the screen 2. Choose Discard 3. Reopen the compose screen", "The compose screen is empty"],
    DST_0301: [39, "Data stored on the device is kept after force-quitting the app", "Data stored on the device (offline data, settings)", "1. Force-quit the app 2. Reopen it", "The data is still there"],
    DST_0302: [39, "Data is kept after an app update", "The old version has data on the device", "1. Install the new version over the old version 2. Open it", "The data is still there and can be read"],
    DST_0303: [39, "Signing out deletes the account's data", "Signed in, with data on the device", "1. Sign out 2. Sign in with another account", "No data of the previous account is shown"],
    DST_0304: [39, "Clearing the app data / uninstalling", "There is data on the device", "1. Clear the app data (Android) / uninstall and reinstall the app", "The app works as if it were new, with no errors; the data on the server can be loaded again"],
    DST_0305: [39, "Web: the browser data is cleared", "Web, the site data is cleared / private mode", "1. Reopen the page", "It goes back to the signed-out state, with no errors"],
    DSY_0101: [40, "Offline actions are kept", "The app supports offline use; the network is off", "1. Do an action", "The action is put in a queue and the UI shows \"waiting to send\" (as designed)"],
    DSY_0102: [40, "Offline actions are kept after closing the app", "There are actions waiting to be sent", "1. Force-quit the app 2. Reopen it", "The queue is still there"],
    DSY_0103: [40, "An app without offline support says so clearly", "The app does not support offline use; the network is off", "1. Try to send", "A message says there is no connection; the entered data is not lost"],
    DSY_0104: [40, "The queue is full", "The queue has a limit", "1. Do more offline actions than the limit", "A message says the queue is full; the earlier actions are not lost"],
    DSY_0201: [40, "Waiting actions are sent automatically when back online", "There are actions waiting to be sent", "1. Turn the network on", "Sent automatically; the UI no longer shows \"waiting to send\""],
    DSY_0202: [40, "Resending does not create duplicates", "The network is unstable while sending", "1. Send while the network is unstable", "The server has only one record for each action"],
    DSY_0203: [40, "Actions are sent in the correct order", "Several waiting actions (create, then edit)", "1. Turn the network on", "They are done in the correct order; the final result is correct"],
    DSY_0204: [40, "The server rejects a waiting action", "An action that is no longer valid when it is sent (the record has been deleted)", "1. Turn the network on", "The user is told which action could not be sent, and why"],
    DSY_0205: [40, "Sending is not repeated forever when it fails", "The server fails for a long time", "1. Leave the app running", "Retries back off with longer and longer gaps; the server is not flooded; no battery drain"],
    DSY_0301: [40, "An edit on one device shows on the other", "Signed in with the same account on two devices / on the web", "1. Edit / delete on device A 2. Look at device B", "B shows the change (at once if it is real-time, or after a refresh)"],
    DSY_0302: [40, "Personal status is synced", "Items were read, liked, saved on device A", "1. Look at them on device B", "The same status"],
    DSY_0303: [40, "Syncing to the device's calendar and contacts", "A feature that adds to the calendar / contacts", "1. Add, edit, delete", "The device's calendar / contacts update correctly, with no duplicate entries"],
    DSY_0304: [40, "A real-time connection is lost and restored", "A real-time screen (chat, comments)", "1. Turn the network off 2. Have another user send something 3. Turn the network on", "All the missed content is shown, with no duplicates"],
    DDU_0101: [41, "A duplicate of a unique key is rejected", "A unique field; the value already exists", "1. Create a record with the same value", "A clear message says it is a duplicate (as in DVL-0206); no second record is created"],
    DDU_0103: [41, "Two users create a duplicate at the same time", "Two accounts, the same unique value", "1. Submit from both at almost the same time", "Only one succeeds; the other user gets a message that it is a duplicate"],
    DDU_0201: [41, "Loading more does not repeat items", "A list with several pages; new items are added at the top while it is being viewed", "1. Scroll to load more", "No item appears twice"],
    DDU_0202: [41, "Refreshing does not duplicate items", "A list", "1. Pull to refresh many times", "No item is duplicated"],
    DDU_0203: [41, "Real-time messages are not shown twice", "Real-time chat / comments", "1. Send a message 2. Lose the connection, then get it back", "Your own message is not shown twice"],
    DDU_0204: [41, "No object is shown twice on the screen", "A screen with game characters or participants", "1. Go in / leave / go in again", "Each object is shown once"],
    DDU_0301: [41, "Duplicate text with precomposed and decomposed diacritics", "The same name entered with two input methods (precomposed / decomposed diacritics)", "1. Create the second record", "It is treated as a duplicate (as designed)"],
    DDU_0302: [41, "Duplicate text that differs only in uppercase / lowercase or spaces", "Values that differ only in uppercase / lowercase or in extra spaces", "1. Create the record", "As designed (for email addresses and usernames it is usually treated as a duplicate)"],
    DIT_0101: [42, "A change in one place updates the other places", "Data shown in a list, the details, another tab, the search field", "1. Edit it in the details 2. Look at the other places", "Every place shows the new value"],
    DIT_0102: [42, "A counter matches the list", "A counter (number of comments, unread count, badge)", "1. Add / delete an item 2. Compare the counter with the list", "They match, and the counter updates at once"],
    DIT_0103: [42, "The total matches the details", "A screen with a total (money, points)", "1. Add up the detail rows", "The sum equals the total shown"],
    DIT_0104: [42, "The preview matches the content", "A list with previews (last message, summary)", "1. Edit / delete / withdraw the original content", "The preview updates correctly"],
    DIT_0105: [42, "Changing a display name changes it everywhere", "A user changes their name / photo", "1. Change it 2. View old posts, comments and lists", "As designed (every place is updated)"],
    DIT_0106: [42, "Data frozen at a point in time does not follow later changes", "An order, an invoice or a history entry that recorded the price and name at that time", "1. Edit the price or the name in the original record 2. View the old order again", "The old order keeps the values that were recorded at that time"],
    DIT_0201: [42, "Deleting a parent record", "A record with children (comments, files)", "1. Delete the parent", "The children are deleted / hidden / kept as designed; no orphaned items are left that cause errors"],
    DIT_0203: [42, "Changing a relationship updates both sides", "Follow / unfollow, add a friend", "1. Change it on side A 2. Look at side B", "Both sides match"],
    DIT_0301: [42, "An error in the middle of an action with several steps", "An action with several steps (create a post + upload photos)", "1. Cut off the network partway", "No post without its photos / no orphaned photos are left behind silently; a clear message, and it is possible to retry"],
    DIT_0302: [42, "Closing the app while it is saving", "Saving is in progress", "1. Force-quit the app at once", "Next time it opens: either everything was saved or nothing was, and nothing is corrupted"],
    DCF_0101: [43, "Two devices edit the same record", "The edit screen of the same record is open on devices A and B, and both edit the same field", "1. Save on A 2. Then save on B", "B is told that the data has changed and chooses which version to keep; A's data is not lost without a message"],
    DCF_0102: [43, "The conflict message is easy to understand", "Devices A and B are editing the same record, and A has already saved", "1. Save on B", "It says clearly who made the change / when it was made, and there is a way to reload without losing what B entered"],
    DCF_0103: [43, "Two users edit different fields", "Two users edit two different fields of the same record", "1. Have both users save", "As designed (merged, or a conflict is reported); the other user's field is not lost silently; if the project has not recorded its choice, the result is \"not tested\""],
    DCF_0104: [43, "Editing offline when the server data has changed", "Edited while offline; in the meantime the version on the server was edited", "1. Go back online", "As designed (a conflict is reported / an overwrite rule applies); the user knows the result; if the project has not recorded its choice, the result is \"not tested\""],
    DCF_0201: [43, "Editing a record that has been deleted", "The edit screen is open; another user deletes the record", "1. Save", "A message says the record no longer exists; it is not created again unexpectedly"],
    DCF_0202: [43, "Acting on a record whose status has changed", "The record was changed to approved / closed somewhere else", "1. Do an action that fits the old status", "Rejected with a clear reason; the screen updates to the new status"],
    DCF_0203: [43, "Permission is revoked while editing", "Editing is in progress; the permission is removed", "1. Save", "Rejected, with a message that the user no longer has permission"],
    DCF_0204: [43, "An old version of the configuration", "An action based on an old configuration (a price or rule that has just changed)", "1. Submit", "As designed (the rule in force at the time of the action applies / a message says a reload is needed)"],
    DLG_0101: [44, "Scrolling a list of thousands of items", "A list of thousands of items", "1. Scroll and load more many times", "Smooth, memory does not keep growing, no crash"],
    DLG_0102: [44, "Searching and filtering a large list", "A list of thousands of items", "1. Search, filter", "Correct results, in an acceptable time"],
    DLG_0103: [44, "A drop-down list with very many values", "A select with hundreds of values", "1. Open it, scroll, search", "It opens quickly and has a search field (as designed)"],
    DLG_0201: [44, "A very long post / message", "Content up to the maximum limit", "1. Open it, scroll", "All of it is shown (with \"See more\" if designed); the app does not hang"],
    DLG_0202: [44, "A very long conversation", "A conversation with thousands of messages", "1. Open it, scroll to the top, search for an old message", "It loads gradually and smoothly; jumping to the old message works"],
    DLG_0203: [44, "Many photos in one item", "An item with the maximum number of photos", "1. Open it, swipe through the photos", "Shown correctly; memory does not grow too much"],
    DLG_0301: [44, "Opening the app with an account that has a lot of data", "An account used for a long time", "1. Open the app", "It starts within the project's threshold"],
    DLG_0302: [44, "Data stored on the device grows over time", "Long use, a lot of cache", "1. Check how much storage the app uses", "There is a limit / it can be cleared"],
    DLG_0303: [44, "Uploading and downloading large files", "A file close to the size limit", "1. Upload it 2. Download it", "Progress is shown; the transfer can finish and can be canceled"],
    DIE_0101: [45, "Downloading the template file", "An import feature with a template file", "1. Download the template file 2. Open it", "It opens, has the correct columns and includes instructions"],
    DIE_0102: [45, "Importing a file that follows the template", "A file that follows the template, with valid data", "1. Import it", "All the rows are imported; a message gives the number of rows that succeeded"],
    DIE_0103: [45, "Importing a file with faulty rows", "A file with a few rows of wrong data", "1. Import it", "Errors are reported by row, with the reason; whether the correct rows are imported is as designed (all or nothing, or row by row); if the project has not recorded its choice, the result is \"not tested\""],
    DIE_0104: [45, "Importing a file with a wrong template, a wrong format or no data", "A file with a missing column / of the wrong type / with 0 rows", "1. Import it", "A clear message; nothing is imported"],
    DIE_0105: [45, "Importing a large file", "One file at the limit and one file over the limit on the number of rows or the size", "1. Import each file", "At the limit: it can be imported and progress is shown; over the limit: a message is shown"],
    DIE_0106: [45, "Importing Vietnamese text, dates and numbers", "A file with diacritics, dates in several formats, numbers with separators", "1. Import it", "Text, dates and numbers are read correctly"],
    DIE_0107: [45, "Importing duplicates", "A file with rows that duplicate each other / duplicate existing data", "1. Import it", "Duplicates are handled as designed, with a clear message"],
    DIE_0201: [45, "The exported file can be opened", "A list with data", "1. Export it 2. Open the file with Excel / a viewer app", "It opens, with the correct file name and the correct format"],
    DIE_0202: [45, "The export has all the data that the filter shows", "A filter is on", "1. Look at the export button 2. Export, open the file", "The export button states its scope; the file has exactly the filtered rows (or all rows, as designed), with all the columns; if the project has not recorded its choice, the result is \"not tested\""],
    DIE_0203: [45, "Vietnamese text, numbers and dates in the exported file", "Data with diacritics, amounts of money, dates", "1. Export 2. Open the file with Excel", "No garbled characters, numbers are real numbers (they can be added up), dates are in the correct format"],
    DIE_0204: [45, "Exporting an empty list", "There is no data", "1. Export", "The file has the column header row and no data rows"],
    DIE_0205: [45, "Exporting a lot of data", "Tens of thousands of rows", "1. Export", "It finishes, shows progress and does not hang"],
    DIE_0206: [45, "Saving / sharing the exported file on a phone", "A phone app", "1. Export 2. Save to Files / share", "It can be saved, and it can be opened from another app"],
    DCH_0101: [46, "Cached data is shown first, then updated", "The screen was opened before", "1. Reopen it", "The old data appears at once, then it is updated with the new data (as designed)"],
    DCH_0102: [46, "Old data is not shown forever", "The data has changed on the server", "1. Open the screen / pull to refresh", "The new data is shown; the cache does not hide the new data"],
    DCH_0103: [46, "The cache is not mixed between accounts", "Signed out, then signed in with another account", "1. Open the screens", "No cached data of the previous account is shown"],
    DCH_0104: [46, "The cache while offline", "There is cached data; the network is off", "1. Open the screen", "The cached data is shown with a message that the app is offline (as designed)"],
    DCH_0105: [46, "An image changes but its URL stays the same", "A user has changed their avatar", "1. Look at it on the different screens", "The new image is shown (not stuck on the old one)"],
    DCH_0201: [46, "The new version loads after it is deployed", "The browser has opened the old version before", "1. Deploy the new version 2. Reload the page", "The new version runs (the old version is no longer in the cache)"],
    DCH_0202: [46, "A page is already open when a new version comes out", "A tab has had the old version open for a long time", "1. Deploy the new version 2. Keep using the old tab", "A message says there is a new version / the page reloads by itself, with no errors from mixing the two versions (as in CAV)"],
    DCH_0301: [46, "Clearing the cache in the app", "The settings have \"Clear cache\"", "1. Clear it 2. Use the app again", "The size goes down; the app works correctly and loads the data again"],
    DCH_0302: [46, "The cache is cleared from the device settings", "The app has data in its cache", "1. Clear the app's cache in the device settings 2. Open the app", "No errors, no loss of important data (data that is not cache)"],
    DCH_0303: [46, "The cache clears old data when it is full", "The cache has a size limit and is nearly full after viewing many images and videos", "1. View more images and videos 2. Look at the size of the cache", "Old data is cleared and the size does not go over the limit (as designed)"],
    DCH_0304: [46, "The storage page fits the platform", "The storage management screen", "1. View it on the web and in the app", "Only the options that apply to that platform are shown"],
    DUC_0101: [47, "Text with diacritics is saved and shown correctly", "A text field", "1. Enter a sentence with all the diacritics 2. Save 3. View it on every platform", "Unchanged and shown correctly"],
    DUC_0102: [47, "Precomposed and decomposed diacritics", "The same word entered in the two encodings", "1. Save 2. Search 3. Check for duplicates", "Searching for one finds the other; the duplicate check is correct (NFC normalization)"],
    DUC_0103: [47, "Searching with / without diacritics, in uppercase / lowercase", "Data with diacritics", "1. Search using text without diacritics, using uppercase text", "As designed (usually the data is found)"],
    DUC_0104: [47, "Sorting by the Vietnamese alphabet", "A list of Vietnamese names", "1. Sort A–Z", "The correct Vietnamese order (Đ after D…)"],
    DUC_0201: [47, "Single and combined emoji", "A text field that allows emoji", "1. Enter a single emoji, a combined emoji (family, skin tone), a flag 2. Save, view", "Each one is shown correctly as one visible character and is not split"],
    DUC_0202: [47, "Truncating text that has emoji", "Long text with an emoji at the place where it is truncated", "1. Look at the place where the text is truncated with \"…\"", "No emoji is cut in half (no broken character appears)"],
    DUC_0203: [47, "Deleting an emoji", "A field with a combined emoji", "1. Press Backspace once", "The whole emoji is deleted"],
    DUC_0204: [47, "Formatting text that has emoji", "An editor with bold / italic", "1. Select a passage with emoji 2. Apply the formatting 3. Select it again, apply it again", "No extra characters appear"],
    DUC_0301: [47, "Invisible characters", "A string with non-breaking spaces and zero-width characters", "1. Enter / paste it 2. Save, check for duplicates", "The UI does not break; the duplicate check / required check cannot be bypassed (as in DNL-0103)"],
    DUC_0302: [47, "Right-to-left text", "An Arabic / Hebrew string mixed with Vietnamese", "1. Enter it 2. View it", "Shown in the correct direction; the Vietnamese part is not scrambled"],
    DUC_0303: [47, "Stacked combining characters (Zalgo)", "A string with many stacked marks", "1. Enter it 2. View it in a list", "It does not overflow onto other lines (as designed: truncated / limited)"],
    DUC_0304: [47, "Special characters used for formatting (Markdown, @, #)", "An editor that supports mentions, tags, Markdown", "1. Enter special characters that are not meant as formatting", "Shown exactly as typed; a mention / tag is made only when the syntax is correct"],
    DMD_0101: [48, "Allowed file types are accepted", "A list of allowed file types", "1. Upload each type", "All of them are accepted"],
    DMD_0102: [48, "File types that are not allowed are rejected", "A list of allowed file types", "1. Upload a type that is not allowed", "A clear message says which types are allowed"],
    DMD_0201: [48, "A corrupted file", "A file with corrupted content but the correct extension", "1. Upload / open it", "A message says it cannot be read; no crash"],
    DMD_0203: [48, "A file extension that does not match the content", "The file's extension was changed (e.g. .exe to .jpg)", "1. Upload it", "Rejected (the real content is checked)"],
    DMD_0204: [48, "Unusual file names", "File names: very long, with diacritics, with special characters, without an extension", "1. Upload the file 2. View it, download it", "The name is shown correctly (truncated with \"…\" if it is long); the downloaded file has the correct name"],
    DMD_0205: [48, "A very long video, a very large image", "As in DBV-04, UIC-0301", "1. Choose it", "Handled correctly; the app does not hang"],
    DMD_0301: [48, "File size and duration are shown correctly", "A file that was sent / a draft with a file", "1. View the file information, reopen the draft", "The size and duration are correct and do not become 0"],
    DMD_0302: [48, "A sent file opens on every platform", "A file sent from iOS and opened on Android / the web, and the other way around", "1. Open it", "It can be opened / played / downloaded"],
    DMD_0303: [48, "Downloading a file to the device", "A download button", "1. Download the file 2. Open it with another app", "It is saved in the right place and can be opened"],
    DMD_0304: [48, "Previewing a file", "A PDF file, an Office file, an image", "1. Tap the file", "The content of the file can be viewed, with no error"],
    RIN_0101: [49, "First launch after installing", "A new install", "1. Open the app", "The welcome screen, permission requests and sign-in come in the designed order; no crash"],
    RIN_0102: [49, "First launch after an update", "The new version is installed over an old version that has data", "1. Open the app", "No crash; the data is still there and the user is still signed in"],
    RIN_0103: [49, "The first-launch tutorial does not show again", "The user has already gone through the welcome screen / tutorial", "1. Close the app and reopen it", "It does not show again (unless the design says so)"],
    RIN_0104: [49, "Denying permissions on the first launch", "First launch, the permission dialogs show", "1. Deny every permission", "The user can still get into the app, and features that need a permission show a clear message"],
    RIN_0201: [49, "Opening the app while offline", "The network is off; the user signed in earlier", "1. Open the app", "Saved data or an error screen with a way to retry shows; the app is not stuck on the startup screen"],
    RIN_0202: [49, "Opening the app when the server has an error / is under maintenance", "The DEV server returns an error / is in maintenance mode", "1. Open the app", "A clear message (maintenance, try again later); the app is not stuck"],
    RIN_0203: [49, "Opening the app on a very slow network", "The network has limited bandwidth", "1. Open the app", "There is a loading indicator, the waiting time has a limit, the app is not stuck forever"],
    RIN_0204: [49, "Web: loading the page for the first time", "Web, a clean browser", "1. Open the page", "The startup screen is not stuck at the logo; when loading finishes, the correct screen opens"],
    RIN_0301: [49, "The session has expired when the app opens", "The token has expired", "1. Open the app", "The session is refreshed automatically, or the app clearly goes to the sign-in screen (no repeated errors)"],
    RIN_0302: [49, "The account is locked / deleted", "The account was locked or deleted while the app was closed", "1. Open the app", "A clear message, and the app goes to the sign-in screen"],
    RIN_0303: [49, "Opening from a notification when the app is closed", "The app has been force-quit; there is a notification", "1. Tap the notification", "The correct screen for the notification opens, no crash"],
    RIN_0305: [49, "Reopening the app quickly again and again", "The app", "1. Open the app, force-quit it and reopen it 5 times quickly", "No crash, no hang"],
    RLC_0101: [50, "Coming back right away keeps everything the same", "Any screen, with entered data", "1. Send the app to the background 2. Come back right away", "The same screen, the same entered data, the same scroll position"],
    RLC_0102: [50, "Coming back after a few hours", "The app has been in the background for a long time", "1. Come back", "The app returns to the screen that was being viewed; an app that locks itself after some time returns to its lock screen; the data is refreshed"],
    RLC_0103: [50, "Switching apps quickly many times", "The app is open", "1. Switch back and forth quickly 5 times", "No crash, no stuck keyboard / overlay"],
    RLC_0104: [50, "Data is refreshed when coming back", "The data changed while the app was in the background", "1. Come back", "The data is updated (automatically / by pull to refresh, as designed)"],
    RLC_0105: [50, "Web: switching tabs, minimizing the window", "Web", "1. Switch to another tab for a long time, then come back 2. Minimize the window for a long time, then restore it", "The real-time connection is restored, the data is updated, no error"],
    RLC_0201: [50, "Locking and unlocking the device", "The app is open", "1. Lock the device 2. Unlock it", "Unlocking returns to the correct screen; the data being entered and the scroll position are kept; the user is not signed out"],
    RLC_0202: [50, "Locking the device during playback / a countdown", "Audio is playing / a countdown is running", "1. Lock the device", "As designed (continues / stops); after unlocking, the state shown is correct"],
    RLC_0203: [50, "The display does not turn off by itself when it must stay on", "A screen that needs the display to stay on (watching a video, a call, meditation)", "1. Leave the device alone for longer than its screen timeout", "The display stays on (as designed); after you leave the screen, the display behaves normally again"],
    RLC_0301: [50, "Going to the background while sending", "Send was tapped, and the app was sent to the background immediately", "1. Come back after a few seconds", "Sending has finished / continues / shows a clear error; nothing is lost, nothing is duplicated"],
    RLC_0302: [50, "Going to the background while uploading a large file", "An upload is in progress", "1. Send the app to the background 2. Come back", "As designed (continues in the background / pauses / shows a message)"],
    RLC_0303: [50, "Going to the background while recording audio / video", "Recording is in progress", "1. Send the app to the background", "As designed (stops and keeps the recording / continues); no data is lost"],
    RLC_0304: [50, "Going to the background with a dialog / keyboard / sheet open", "A layer is open", "1. Send the app to the background 2. Come back", "The dialog or sheet is still open, and what was entered is still there; the keyboard and the overlay are not stuck"],
    RLC_0402: [50, "An incoming call when the app is closed and the device is locked", "The app has been closed, the device is locked", "1. Have another user call this account in the app", "The incoming call screen shows / it rings, as is standard on the operating system"],
    RLC_0403: [50, "Periodic background tasks", "An app that syncs in the background", "1. Leave the app in the background for a long time, with Doze / battery saving on", "The tasks run within the limits of the operating system; no abnormal battery drain"],
    RIR_0101: [51, "A phone call while the app is in use", "Something is being entered / viewed / played", "1. Receive a call and answer it 2. End it and come back", "The data is still there; playback pauses, then continues as designed"],
    RIR_0102: [51, "Declining a call", "Something is being entered / viewed / played, and a call comes in", "1. Decline the call", "The app does not get into a strange state"],
    RIR_0103: [51, "A call from another app during a call in the app", "A voice / video call is in progress in the app", "1. Receive another call", "It is handled in the standard way (hold / end / switch), and the sound is not lost when you come back"],
    RIR_0104: [51, "A call while recording audio / video", "Recording is in progress", "1. Receive a call", "Recording stops, and the part already recorded is kept (as designed)"],
    RIR_0201: [51, "A notification from another app shows on top", "The app is open", "1. Receive a notification from another app 2. Ignore it", "The app's state does not change"],
    RIR_0202: [51, "Tapping another app's notification, then coming back", "You are in the middle of entering something", "1. Tap a notification from another app 2. Come back", "The app comes back on the correct screen; the text being entered and the scroll position are kept"],
    RIR_0203: [51, "System dialog (low battery, update)", "The app is open", "1. Let a system dialog appear 2. Close it", "The app continues normally"],
    RIR_0204: [51, "The device's alarm or timer rings", "Audio is playing", "1. Let the alarm ring 2. Turn it off", "The app's audio pauses, then continues as designed"],
    RIR_0205: [51, "Siri / voice assistant", "The app is open", "1. Start the assistant 2. Exit the assistant", "Leaving the assistant returns to the correct screen; the data being entered is still there"],
    RIR_0301: [51, "Plugging in / unplugging the charger", "The app is open", "1. Plug in / unplug the charger", "No effect (except for battery saving mode)"],
    RIR_0302: [51, "Unplugging the headphones during playback", "Audio is playing through headphones", "1. Unplug the headphones", "Playback stops (as is standard on the operating system)"],
    RIR_0303: [51, "Connecting / disconnecting Bluetooth", "Something is playing / a call is in progress", "1. Connect / disconnect Bluetooth headphones", "The sound moves to the correct device"],
    RIR_0304: [51, "Turning airplane mode on / off, changing networks", "The app is in use", "1. Turn airplane mode on 2. Turn it off 3. Switch from Wi-Fi to mobile data", "The app clearly says there is no connection; once back online it reloads by itself or retrying works; the entered data is still there"],
    RNW_0101: [52, "Losing the connection while a list is loading", "Loading is in progress", "1. Turn the network off", "Loading stops, an error with a way to retry shows; the data already there is kept"],
    RNW_0102: [52, "Losing the connection while sending", "Send was tapped", "1. Turn the network off at once", "A message says that it could not be sent / it is put in a queue (as designed); the data is not lost"],
    RNW_0103: [52, "There is an offline indicator", "Offline", "1. Look at the app", "An offline indicator shows (as designed); actions that need the network show a clear message"],
    RNW_0201: [52, "Reloading works once back online", "A network error screen is showing", "1. Turn the network on", "It reloads automatically, or the retry button works"],
    RNW_0202: [52, "The real-time connection is restored", "A chat / live screen", "1. Turn the network off 2. Turn it back on", "It reconnects and receives all the missed data (as in DSY-0304)"],
    RNW_0203: [52, "The session is still there when back online", "Offline for a long time", "1. Turn the network on", "The user is not signed out without a good reason"],
    RNW_0301: [52, "Turning the network on and off repeatedly", "The app is in use", "1. Turn the network on / off many times within 30 seconds", "No crash, no duplicate data, no flood of error messages"],
    RNW_0302: [52, "Very slow network", "Low bandwidth, high latency", "1. Go through the main flow", "A loading indicator shows, a message shows when the wait times out, no hang"],
    RNW_0303: [52, "Switching from Wi-Fi to mobile data partway", "Loading / sending is in progress", "1. Move out of Wi-Fi range", "Loading / sending does not have to start over from the beginning; no data is lost"],
    RNW_0402: [52, "The server does not respond (timeout)", "The server hangs", "1. Do an action", "A message shows when the wait times out, no endless spinner"],
    RER_0101: [53, "An error on one screen does not crash the app", "A screen that hits an unexpected error", "1. Open the screen", "The screen shows a friendly error, and the other screens can still be used"],
    RER_0102: [53, "Strange data from the server", "A missing field, a wrong type, an unexpected value (on DEV)", "1. Open the screen that shows that data", "No crash; a default is shown / the field is hidden (as in DNL-0201)"],
    RER_0103: [53, "An error while using a native feature", "The camera, the microphone or a sensor is taken by another app / fails", "1. Use the feature", "A clear message, no crash"],
    RER_0104: [53, "A supporting service fails", "A third-party service (maps, payment, social sign-in) fails", "1. Use the app", "The rest of the app still works"],
    RER_0201: [53, "A processing state always ends", "An action that fails partway", "1. Cause the error", "It ends with success / an error / a cancellation; no endless spinner"],
    RER_0202: [53, "An overlay that blocks taps is removed when there is an error", "An action with a full-screen overlay", "1. Cause an error", "The overlay disappears, and the app can still be used"],
    RER_0203: [53, "The UI does not hang during heavy processing", "A heavy action (compressing images, encryption)", "1. Do the action", "The UI still responds (no ANR / no hang longer than 5 seconds)"],
    RER_0301: [53, "Errors are sent to the monitoring system", "A build with an error monitoring tool", "1. Cause an error / crash on purpose (test build)", "The error appears in the monitoring system with all the information (version, device)"],
    RER_0302: [53, "The log has no sensitive data", "A build with an error monitoring tool", "1. Look at the errors that were sent", "No passwords, tokens or personal data"],
    RCR_0101: [54, "Reopening after a crash does not crash again", "The app has just crashed (a test build with a button that causes a crash, or a known bug that was reproduced)", "1. Reopen the app", "It opens normally and does not crash right away"],
    RCR_0102: [54, "Saved data is still there after a crash", "There is saved data and an automatically saved draft", "1. Cause a crash 2. Reopen the app", "The saved data is still there; the draft is still there (as designed)"],
    RCR_0103: [54, "Force-stopping the app, then reopening it", "The app is in use", "1. Force stop the app / swipe it away 2. Reopen it", "It reopens normally, no crash; saved data and automatically saved drafts are still there"],
    RCR_0104: [54, "Restarting the device", "The app has notifications and background tasks", "1. Restart the device", "The app receives notifications again, and scheduled tasks are still there (as designed)"],
    RCR_0105: [54, "Web: the browser discards the tab / the tab crashes", "Web, the tab has been in the background for a long time", "1. Go back to the tab, which then reloads", "The page reloads on the correct screen according to the URL; the sign-in session is still there"],
    RCR_0201: [54, "Repeating the steps of a crash that was fixed", "A list of fixed crashes (known issues, issue tracker)", "1. Repeat exactly the same steps", "It no longer crashes"],
    RCR_0202: [54, "Crashes reported by the monitoring system", "The error monitoring system has new crashes", "1. Look at the most frequent crashes of the previous version", "They are fixed in the new version or have their own test cases"],
    RRS_0101: [55, "The app is killed while a screen several levels deep is open", "A child screen several levels deep is open", "1. Send the app to the background and make the system kill it 2. Come back", "The app returns to the correct screen, and Back follows the correct order"],
    RRS_0102: [55, "The app is killed while data is being entered", "A form is being filled in", "1. Send the app to the background and make the system kill it 2. Come back", "The data being entered is still there (as designed)"],
    RRS_0103: [55, "The app is killed while a task is unfinished", "An upload / sending is in progress", "1. Send the app to the background and make the system kill it 2. Come back", "The task continues / its result is reported, with nothing lost and nothing duplicated"],
    RRS_0104: [55, "iOS ends the app in the background", "The app has been in the background for a long time, on a device with many apps", "1. Come back", "The app reopens on the screen that was being viewed; the saved data is still there"],
    RRS_0201: [55, "Rotating the screen while entering data / with a dialog open", "Data is being entered, a dialog is open", "1. Rotate the device", "The data, the dialog and the scroll position stay the same"],
    RRS_0202: [55, "Changing the device language while the app is running", "The app is in the background", "1. Change the device language 2. Come back", "No crash; the data is still there; the text changes as designed"],
    RRS_0203: [55, "Changing dark mode or the font size while the app is running", "The app is in the background", "1. Change the mode / font size 2. Come back", "The UI follows the new mode / font size, without reopening the app; the data being entered is still there"],
    RRS_0204: [55, "Resizing the window / folding the device", "A tablet, a foldable", "1. Resize the window / fold and unfold the device", "The layout follows the new size; the data and the state of the work in progress stay the same"],
    RRS_0301: [55, "Reopening the app after closing it", "The app was force-quit while on a child screen", "1. Reopen it", "It opens on the app's start screen and does not restore the old screen"],
    RRS_0302: [55, "Web: reloading the page with unsaved data", "Web, data is being entered", "1. Reload the page", "If there is unsaved data, the browser asks before reloading"],
    RRS_0303: [55, "The playback state is restored", "You are in the middle of listening to something", "1. Close the app 2. Reopen it", "The listening position is remembered (as designed)"],
    RRP_0101: [56, "Opening / closing a screen 20 times", "Any screen (especially a heavy one: video, map, 3D)", "1. Open it, then go back, 20 times", "It does not get slower and slower, it does not crash, memory does not keep growing"],
    RRP_0102: [56, "Opening / closing a dialog or sheet 20 times", "A button that opens a layer", "1. Open and close it 20 times", "The overlay does not get stuck, no slowdown"],
    RRP_0103: [56, "Playing / pausing media many times", "A player", "1. Open different media 20 times", "No overlapping sound, no memory leak"],
    RRP_0201: [56, "Creating / deleting many times", "A feature to create and delete", "1. Create an item, then delete it, 10 times", "The data is correct, the counter is correct, there are no ghost items"],
    RRP_0202: [56, "Sending many messages / comments in a row", "Chat, comments", "1. Send 20 messages one after another (at normal speed, not fast on purpose)", "All 20 are there, in the correct order, with no duplicates"],
    RRP_0203: [56, "Refreshing a list many times", "A list", "1. Pull to refresh 20 times", "Nothing is duplicated, it does not get slower and slower"],
    RRP_0301: [56, "Signing in / out many times", "Two test accounts", "1. Sign in as A, sign out, sign in as B, repeat 5 times", "The data of the two accounts is not mixed, no session error, push notifications go to the correct account"],
    RRP_0302: [56, "Rotating the screen many times", "A screen with data", "1. Rotate it 10 times", "The data is still there, no slowdown"],
    RRP_0303: [56, "Changing the language and dark mode many times", "The app", "1. Switch back and forth many times", "No display error is left behind"],
    RCN_0101: [57, "Canceling an upload", "A large file is being uploaded", "1. Tap cancel", "The upload stops completely; no partial file is left on the server; a message says it was canceled"],
    RCN_0102: [57, "Canceling a download", "A download is in progress", "1. Tap cancel", "The download stops; no broken file is left on the device"],
    RCN_0103: [57, "Canceling processing (compressing, exporting)", "Processing is in progress", "1. Tap cancel", "Processing stops, the UI goes back to its previous state"],
    RCN_0104: [57, "Canceling a task, then doing it again", "A task has been canceled", "1. Do the same task again", "It runs normally, with nothing mixed in from the canceled task"],
    RCN_0201: [57, "Losing the connection during an upload", "An upload is in progress", "1. Turn the network off 2. Turn it back on", "The upload continues / can be retried (as designed), without having to choose the file again"],
    RCN_0202: [57, "Going to the background during an upload / download", "An upload / download is in progress", "1. Send the app to the background for a few minutes 2. Come back", "As designed (continues in the background / pauses), with a clear result"],
    RCN_0203: [57, "Closing the app during an upload / download", "An upload / download is in progress", "1. Force-quit the app 2. Reopen it", "The task continues / is reported as failed; it does not hang at \"loading\" forever"],
    RCN_0301: [57, "A task keeps running after you leave the screen", "A task designed to run in the background (posting before the photos have finished uploading)", "1. Leave the screen", "The task continues; there is an app-wide progress indicator; a message shows when it is done"],
    RCN_0302: [57, "The app asks first when leaving the screen would cancel a task", "A task that does not run in the background", "1. Leave the screen", "The app asks before canceling (as designed)"],
    RCN_0303: [57, "The result arrives when you are already on another screen", "The task finishes while the user is on another screen", "1. Wait", "The message shows correctly and does not break the current screen"],
    RRL_0101: [58, "Saving data when the disk is nearly full", "The device storage is nearly full", "1. Save a draft, download a file", "A clear message that there is not enough space; existing data is not corrupted"],
    RRL_0102: [58, "Taking photos and recording audio when the disk is nearly full", "The device storage is nearly full", "1. Take a photo / record audio", "A clear message, no crash"],
    RRL_0103: [58, "Updating the app when the disk is nearly full", "The device storage is nearly full", "1. Update from the store, open the app", "If the update fails, the old version still works"],
    RRL_0201: [58, "The main flow on a device with little RAM", "A low-end device (2–3 GB RAM)", "1. Go through the main flow, view many photos and videos", "No crash; the operating system does not kill the app while it is in use"],
    RRL_0202: [58, "Many other apps are running", "On a child screen with unfinished input; many heavy apps are open at the same time", "1. Come back to the app", "No crash; the app returns to the correct screen, and the data being entered is still there"],
    RRL_0301: [58, "Battery saving mode", "Battery Saver / Low Power Mode is on", "1. Use the app, leave it in the background", "It works correctly; animations and background tasks are reduced in line with the operating system; notifications still arrive (as designed)"],
    RRL_0302: [58, "Data saving mode", "Data Saver / Low Data Mode is on", "1. Use the app", "Videos do not play by themselves, images use less data (as designed)"],
    RRL_0303: [58, "Low battery during a long task", "The battery is below 5%, an upload / call is in progress", "1. Wait until the system warns about the low battery", "The task continues, or stops with a message and can be continued after the device is charged; no data is lost"],
    RAU_0101: [59, "Going to the background during playback", "A video, an audio preview or other audio is playing", "1. Send the app to the background", "Videos and audio previews stop; audio that is allowed to play in the background follows RAU-0402"],
    RAU_0102: [59, "Controls on the lock screen and in the control center", "Background playback", "1. Lock the device 2. Use the play / pause / seek buttons on the lock screen", "They work correctly; the title and image of the track are shown correctly"],
    RAU_0103: [59, "Playing for a long time in the background", "A long playlist is playing in the background", "1. Let it play for at least 1 hour", "It does not stop abnormally, no abnormal battery drain"],
    RAU_0201: [59, "Another app plays music", "The app is playing something", "1. Open another music app and play something", "The app pauses (as is standard); after you come back, it continues as designed"],
    RAU_0202: [59, "Opening the app while another app is playing", "Another music app is playing", "1. Open the app and go to a screen with audio", "As designed (the other music stops / is mixed in / gets quieter)"],
    RAU_0204: [59, "Silent mode (iOS)", "The silent switch is on", "1. Play a video / audio / an alert sound", "As designed (media still plays, alert sounds are off)"],
    RAU_0301: [59, "Turning sound off in the app makes it completely silent", "A setting that turns off background sound / sound effects", "1. Turn everything off 2. Use the screens", "There is no sound at all"],
    RAU_0302: [59, "Leaving a screen that is playing", "Something is playing on a screen", "1. Leave the screen", "Playback stops; long audio and calls follow RAU-0401, RAU-0403; two streams never play on top of each other"],
    RAU_0303: [59, "The playback state is in sync between screens", "An item is playing in a list and its details are opened", "1. Look at the play button and the progress", "The same state and the same position on every screen"],
    RAU_0304: [59, "The ringtone and alert sounds are correct", "An incoming call, an incoming message", "1. Receive it", "The ringtone / alert sound plays according to the settings; it is not silenced by mistake"],
    RAU_0305: [59, "Web: the browser blocks autoplay", "Web, no interaction with the page yet", "1. Open a screen that plays audio by itself", "No error; there is a button that the user can click to start playback"],
    RAU_0401: [59, "Long audio keeps playing when you leave the screen", "The app allows background playback; music or a talk is playing", "1. Go to another screen in the app", "It keeps playing without a break; there is a mini player to pause it and go back to it"],
    RAU_0402: [59, "Long audio keeps playing in the background and when the device is locked", "The app allows background playback; music or a talk is playing", "1. Send the app to the background 2. Lock the device", "It keeps playing; it can be controlled from the lock screen"],
    RAU_0403: [59, "A call is not cut off when you leave the call screen", "A voice call or a video call is in progress", "1. Go to another screen in the app 2. Send the app to the background 3. Come back", "The call continues; there is always a way back to the call screen"],
    RAU_0404: [59, "Playing another item stops the one that is playing", "Several voice messages or audio previews in one list", "1. Play item A 2. Play item B", "A stops, and its button goes back to the not-playing state; only B is heard"],
    RAU_0405: [59, "Leaving the screen while the content is still loading", "Slow network, play was just tapped", "1. Leave the screen before any sound starts 2. Wait until loading finishes", "No sound starts by itself after you have left the screen"],
    RAU_0406: [59, "Playback that the user paused does not start again by itself", "Pause was tapped", "1. Send the app to the background, then come back 2. Answer a call, then end it", "Still paused, at the same position as before"],
    RAU_0407: [59, "Opening a menu or sheet on a screen that is playing does not stop playback", "Something is playing on a screen", "1. Open a menu or sheet of that same screen 2. Close it", "It keeps playing without a break"],
    RAU_0408: [59, "A video in a list stops when it is scrolled off the screen", "A list of posts with a video playing", "1. Scroll until the video is completely out of sight", "The video and its sound stop"],
    FIN_0102: [60, "The screen name and labels are correct", "The feature is open", "1. Look at the title and labels", "As documented / designed"],
    FIN_0103: [60, "Opening a feature when not signed in / as a guest", "Not signed in", "1. Open a feature that needs an account", "Access is blocked / the user is asked to sign in, as designed; after signing in, the app goes back to the feature"],
    FIN_0104: [60, "Opening a feature without enough permission", "An account without the required permission / role", "1. Open the feature", "The entry point is hidden; opening it directly (link) shows a message that there is no permission"],
    FIN_0105: [60, "A feature turned off by configuration", "The feature is turned off (remote configuration, by region, by version)", "1. Look for the entry point", "It is hidden / a message shows, as designed; no error"],
    FIN_0201: [60, "The default values are correct", "A create / filter / settings screen", "1. Open it", "The default values are as documented"],
    FIN_0202: [60, "The defaults are safe for privacy", "An option to make something public / share it", "1. Open it", "The default is the safe choice (as in SPV)"],
    FIN_0203: [60, "First-time guide", "A feature with a guide", "1. Open it for the first time 2. Open it for the second time", "The guide shows the first time, can be skipped, and does not show again"],
    FIN_0204: [60, "Opening a feature when the required data is not there yet", "Data the feature needs first is missing (no profile yet, no organization chosen yet)", "1. Open the feature", "The app guides the user to add the missing data; no error"],
    FCR_0101: [61, "Creating with the minimum required fields", "The create screen", "1. Fill in the required fields 2. Save", "The record is created, with a success message"],
    FCR_0102: [61, "Creating with every field filled in", "The create screen", "1. Fill in every field, add attachments 2. Save", "The record is created; everything can be read back (as in DST-0101)"],
    FCR_0103: [61, "The new record shows in the right place", "A record was just created", "1. Go back to the list", "The record shows in the correct position (at the top / by the sort order), with the correct data; the counter goes up"],
    FCR_0104: [61, "The people involved see the new record", "A record that is shared with / sent to another user", "1. Create it 2. View it with the recipient's account", "The recipient sees it (and gets a notification, if designed)"],
    FCR_0105: [61, "Creating a record that is pending approval", "A record that needs approval", "1. Create it", "A message says it is pending approval; only the creator / the approver sees it (as designed)"],
    FCR_0106: [61, "Save and add another", "The create screen has a \"Save and add another\" button", "1. Enter the data, tap \"Save and add another\"", "The record is saved; the create screen stays open with empty fields, ready for the next record"],
    FCR_0107: [61, "Creating a second record shows no data from the previous one", "A record with photos and selected options was just created", "1. Open the create screen again", "All fields, photos and selections are back to their defaults"],
    FCR_0108: [61, "A new item created directly from a select is already selected", "A select with an \"Add new\" entry", "1. Add a new item from the select 2. Save", "The app goes back to the same form, the new item is already selected, and the other data is still there"],
    FCR_0201: [61, "Creating with missing / wrong data", "The create screen", "1. Leave a field empty / enter a wrong value 2. Save", "An error is shown (as in DVL, DNL); nothing is created"],
    FCR_0202: [61, "Server error while creating a record", "The DEV server has an error", "1. Save", "An error is shown; the entered data is not lost"],
    FCR_0302: [61, "Leaving the create screen when nothing has been entered", "An empty create screen", "1. Leave the screen", "The screen closes at once, without asking"],
    FCR_0303: [61, "Continuing from a draft", "There is a draft", "1. Open the create feature again", "The draft is suggested / loaded as designed (as in DST-0202)"],
    FLS_0101: [62, "A list with 0, 1 and many items", "An account with 0 / 1 / many items", "1. Open the list", "0: the empty state; 1 and many: shown correctly"],
    FLS_0102: [62, "Summary information matches the data", "A list with data", "1. Compare each column / row with the details", "They match"],
    FLS_0103: [62, "Default order of a list", "A list", "1. Open it", "The order is as documented (newest first…)"],
    FLS_0104: [62, "Users see only the items they are allowed to see", "Two accounts with different permissions", "1. Open the same list with each account", "Each account sees only its own items / items shared with it; blocked and private items do not show"],
    FLS_0105: [62, "Column labels and titles are correct", "A list shown as a table (admin web)", "1. Look at it", "As documented"],
    FLS_0203: [62, "Real-time updates of a list (if any)", "A real-time list", "1. Have another user make a change", "The list updates without a refresh, and the viewing position does not jump (as in ISC-0404)"],
    FLS_0301: [62, "Scrolling, loading more and refreshing keep the selected items", "A few items are selected", "1. Scroll and load more 2. Pull to refresh", "The selected items are still selected, and the count does not change"],
    FLS_0302: [62, "Filtering or searching while several items are selected", "A few items are selected", "1. Filter so that some of the selected items are out of sight 2. Run the bulk action", "The number of items given at the confirmation step is exactly the number of items processed; items out of sight are never processed silently"],
    FLS_0303: [62, "\"Select all\" makes its scope clear", "The list is longer than the number of loaded items", "1. Tap \"Select all\"", "It is clear whether this means every item or only the loaded items; the action applies to exactly that scope"],
    FLS_0304: [62, "Selection mode ends when the action has finished", "A few items are selected", "1. Run an action (delete, move)", "Selection mode is over; the next selection starts from 0 items"],
    FLS_0305: [62, "A bulk action partly fails", "Some of the selected items cannot be processed", "1. Run the action", "A message says how many items are done and how many failed; the failed items are still selected so that they can be tried again"],
    FLS_0306: [62, "A selected item is deleted somewhere else", "3 items are selected; another device deletes 1 of them", "1. Refresh 2. Run the action", "The count is now 2; the action runs for the 2 remaining items, with no error"],
    FDT_0101: [63, "The details match the data", "A record with every field filled in", "1. Open the details", "Every field is correct and matches the list and the data that was entered"],
    FDT_0102: [63, "The available actions depend on permissions", "Your own record / another user's record", "1. Open the details", "Only the allowed actions show (edit and delete only for the owner…)"],
    FDT_0103: [63, "Actions that do not apply to yourself are hidden", "The details screen of your own account is open", "1. Look at the screen", "There is no \"Follow\" or \"Message\" for yourself (as designed)"],
    FDT_0104: [63, "The data changes while it is being viewed", "Another user edits the record you are viewing", "1. Pull to refresh, or leave the screen and open it again", "The new data shows"],
    FDT_0201: [63, "Opening a record that has been deleted", "Opened from an old link / notification", "1. Open it", "A message says it no longer exists; no blank screen"],
    FDT_0202: [63, "No permission to view a record", "A private / blocked record", "1. Open it directly", "A message says there is no permission; no data is exposed"],
    FDT_0203: [63, "A record is deleted while it is being viewed", "The record is being viewed; another user deletes it", "1. Do an action on the record", "A message says it no longer exists, and the app goes back to the list"],
    FUP_0101: [64, "The edit screen opens with the current data", "A record with data", "1. Open it for editing", "Every field has its correct current value, including the attachments"],
    FUP_0102: [64, "Editing each field and saving", "The edit screen", "1. Edit one field 2. Save 3. Read it back", "The edited field has changed; the other fields are unchanged"],
    FUP_0104: [64, "Adding / removing attachments while editing", "A record with files", "1. Remove one file, add one file 2. Save", "The files are correct after saving"],
    FUP_0105: [64, "\"Edited\" mark (if designed)", "Public content", "1. Edit it", "\"Edited\" shows, with the correct edit time"],
    FUP_0201: [64, "Saving without changing anything", "The edit screen, with no changes", "1. Save", "As designed (the save button is disabled / a message says there are no changes / it saves with no error)"],
    FUP_0202: [64, "Canceling an edit", "A few fields have been edited", "1. Tap Cancel / press Back 2. Choose to discard", "The old data is unchanged"],
    FUP_0203: [64, "Editing with wrong data", "The edit screen", "1. Enter a wrong value 2. Save", "An error is shown (as in DVL), and the old data is not overwritten"],
    FUP_0204: [64, "No permission to edit", "Another user's record", "1. Look for the edit button 2. Open the edit link directly", "There is no button; the direct link is rejected"],
    FUP_0205: [64, "Editing when editing is no longer allowed", "A rule that allows editing only within a certain time / in a certain status", "1. Edit after the time is over, or after the record has moved to a status that does not allow editing", "Blocked, with the reason"],
    FDL_0101: [65, "Deleting with a confirmation", "Your own record", "1. Tap delete 2. Confirm", "The record is deleted; a message says it was deleted"],
    FDL_0102: [65, "Canceling a deletion at the confirmation step", "Your own record", "1. Tap delete 2. Cancel", "The record is not deleted"],
    FDL_0103: [65, "A deleted record disappears everywhere", "The record shows in a list, another tab, search results, a counter, a preview", "1. Delete it 2. Look at those places", "It no longer shows anywhere; the counter goes down"],
    FDL_0105: [65, "The message after deleting is correct", "Your own record", "1. Delete a record 2. Read the message", "The message says correctly what was deleted and appears where the design puts it (as in UFB-0101)"],
    FDL_0201: [65, "Deleting several items", "Multi-select mode", "1. Select a few items 2. Delete them", "Exactly the selected items are deleted; a message gives the number"],
    FDL_0202: [65, "Undoing a deletion", "There is an undo button", "1. Delete 2. Undo", "The record is restored in the correct position, with the correct data (as in UFB-0201)"],
    FDL_0203: [65, "Soft delete, trash", "The design uses soft delete", "1. Delete 2. Open the trash 3. Restore / delete permanently", "As designed; after the time limit, the record is deleted permanently by itself"],
    FDL_0204: [65, "No permission to delete", "Another user's record", "1. Look for the delete button 2. Call delete directly (DEV)", "There is no button; the direct call is rejected"],
    FDL_0205: [65, "Deleting while offline", "The network is off", "1. Delete", "An error is shown / the deletion is put in a queue (as designed); the record is not shown as deleted if it could not be deleted yet"],
    FSE_0101: [66, "Searching with a term that has results", "The data has matching records", "1. Search", "All the matching records show, and no record that does not match"],
    FSE_0103: [66, "Searching with part of a word", "The data has \"Nguyễn Văn An\"", "1. Search for \"Văn\", \"an\"", "As designed (usually it is found)"],
    FSE_0104: [66, "Searching by several fields / criteria", "A search screen with several fields", "1. Combine the criteria", "The results match every criterion"],
    FSE_0105: [66, "Search results depend on permissions", "Private / blocked data that matches the search term", "1. Search", "Items the user is not allowed to see do not show"],
    FSE_0106: [66, "The actions in the search results are correct", "Results with buttons (follow, add)", "1. Search for your own account", "There are no actions for yourself (as in FDT-0103)"],
    FSE_0202: [66, "Extra spaces in the search term", "A search term with spaces at the start, at the end, in the middle", "1. Search", "The results are the same as without the extra spaces"],
    FSE_0203: [66, "Special characters in the search term", "A search term with %, _, ', \", <, emoji", "1. Search", "No error; the characters are searched for literally (not treated as wildcards)"],
    FSE_0204: [66, "A very long search term / only spaces", "A search field", "1. Search for a very long string 2. Search with only spaces", "No error; with only spaces, the app does not search / asks for a search term"],
    FSE_0301: [66, "Recent search terms are saved", "A feature with a search history", "1. Search for a few terms (with every type of search)", "The search terms are saved, with the newest at the top and no duplicates"],
    FSE_0302: [66, "Deleting the search history", "There is a search history", "1. Delete the items one by one / delete them all", "They are deleted correctly"],
    FSE_0303: [66, "Clearing the search term brings back the original list", "Results are showing", "1. Clear the search term (✕)", "The original list / the search history shows; the old results do not show"],
    FSE_0305: [66, "The keyboard of the search field", "A search field", "1. Press the Search key 2. Scroll the results", "The Return key says \"Search\"; the keyboard closes when the results are scrolled (as designed)"],
    FSE_0306: [66, "Opening a search result, then going back", "A search has found many results", "1. Open a result 2. Go back", "The search term, the results and the viewing position are unchanged"],
    FFL_0101: [67, "Each filter gives the correct results", "Data of every type", "1. Choose each filter value in turn", "Only matching items show; no matching item is missing"],
    FFL_0102: [67, "Combining several filters", "Several filters", "1. Choose several filters", "The results match all the different filters; with several values in the same filter, they match any one of those values"],
    FFL_0103: [67, "The \"All\" filter shows everything", "A filter with \"All\"", "1. Choose \"All\"", "Every item shows"],
    FFL_0104: [67, "Filter + search + sort", "All three are available", "1. Combine them", "The results match all three; the sort order is correct"],
    FFL_0105: [67, "Filtering by a range (date, price)", "A from – to filter", "1. Filter at the ends of the range", "Items at the ends are counted correctly (included / not included, as designed)"],
    FFL_0201: [67, "Clearing the filters brings back the full list", "A filter is on", "1. Remove the filters one by one / clear them all", "The full list shows again"],
    FFL_0202: [67, "The filter is remembered when you go back", "A filter is on", "1. Open the details of an item 2. Go back", "The filter is still on (as designed)"],
    FFL_0203: [67, "It is clear what is being filtered", "A filter is on", "1. Look at the screen", "The selected filters are clearly shown, with the number of active filters (as designed)"],
    FFL_0204: [67, "The filter bar can be used on a small screen", "A small screen / a narrow web window", "1. Choose the last filter in the bar", "The bar scrolls / wraps, and every filter can be chosen"],
    FFL_0206: [67, "Creating or editing an item that does not match the active filter", "A filter is on", "1. Create or edit an item so that it does not match the filter", "A message says it was saved; the item is not mixed into the filtered list, and it shows once the filter is cleared"],
    FSO_0101: [68, "Sorting ascending / descending by each criterion", "A list with several sort criteria", "1. Choose each criterion, ascending and then descending", "The order is correct"],
    FSO_0102: [68, "Items with equal values keep a stable order", "Several items with the same value", "1. Sort 2. Refresh", "The order among the items with equal values does not jump around"],
    FSO_0104: [68, "Numbers and dates are sorted by value", "A number column, a date column", "1. Sort", "By number / time value, not as text (10 comes after 9)"],
    FSO_0105: [68, "Sorting items with an empty value", "Items without a value to sort by", "1. Sort", "The empty items are consistently at the start / end (as designed)"],
    FSO_0106: [68, "The sort order is kept when loading more", "A list with several pages", "1. Sort 2. Load more", "The next page continues in the correct order (sorted on the server side, not only the first page)"],
    FSO_0107: [68, "The sort order is kept when filtering or searching", "The list is sorted", "1. Filter / search", "The results still follow the chosen order"],
    FSO_0108: [68, "The sort choice is remembered", "A sort order has been chosen", "1. Leave the screen, go back to it", "The choice is kept / reset, as designed"],
    FPG_0101: [69, "Less than one page of records", "N − 1 records", "1. Open the list", "One page, with no next-page control / no loading more"],
    FPG_0102: [69, "Exactly one page of records", "N records", "1. Open the list, scroll to the end", "One page; no empty second page; load more is not called again and again"],
    FPG_0103: [69, "One record more than one page", "N + 1 records", "1. Go to page 2 / load more", "Page 2 has exactly 1 record"],
    FPG_0104: [69, "Several pages of records", "2N + 1 records", "1. Go through all the pages", "All the records are there, with no duplicates and none missing"],
    FPG_0105: [69, "Loading stops at the end of the data", "Everything has been loaded", "1. Keep scrolling at the end", "Load more is not called; there is a sign that the end has been reached (as designed)"],
    FPG_0201: [69, "First, previous, next and last page buttons", "Numbered pagination (admin web)", "1. Tap each button on the first page, a middle page and the last page", "The correct page opens; buttons that do not apply are disabled"],
    FPG_0202: [69, "Changing the page size", "The number of rows per page can be chosen", "1. Change the page size", "The correct number of rows shows, and the list goes to a sensible page"],
    FPG_0203: [69, "Page button tooltip, current page number", "Web", "1. Hover over a page button", "The tooltip is correct (as in UMN-0201); the current page is clearly marked"],
    FPG_0302: [69, "Error while loading more", "The connection is lost while the next page is loading", "1. Load more", "There is a way to retry; the part already loaded is still there"],
    FPG_0303: [69, "Filtering / searching goes back to the first page", "Page 3 is open", "1. Change the filter / search term", "The list goes back to the first page of the new results"],
    FRU_0101: [70, "Each rule has a case that meets it and a case that does not", "The list of rules from the documents", "1. For each rule, do the action once with the rule met and once with the rule not met", "Met: the action is allowed; not met: the action is blocked, with the reason"],
    FRU_0102: [70, "Combinations of several conditions (decision table)", "A rule that depends on several conditions", "1. Make a decision table 2. Run each column", "The result of each column is as documented"],
    FRU_0103: [70, "An action that does not apply is hidden / disabled", "A rule makes an action not applicable", "1. Look at the screen", "The action is hidden / disabled, with an explanation (as designed)"],
    FRU_0104: [70, "Rules are applied both in the app and on the server", "An important rule", "1. Get around the rule by calling the API directly (DEV)", "The server blocks it"],
    FRU_0105: [70, "Hidden limits are written in the documents", "A calculation with an upper limit / a lower limit / rounding", "1. Compare the code / the result with the documents", "Every limit is written in the business documents"],
    FRU_0201: [70, "Every valid status change", "A record with a lifecycle (draft → pending approval → published → closed)", "1. Go through each status change", "The status changes correctly, and the right users are allowed to change it"],
    FRU_0202: [70, "An invalid status change is blocked", "A record with a lifecycle (draft → pending approval → published → closed)", "1. Try to skip a step / go back when that is not allowed", "Blocked"],
    FRU_0203: [70, "The available actions depend on the status", "Each status", "1. Look at the actions that can be done", "As documented (e.g. a closed record cannot be edited)"],
    FRU_0301: [70, "Rules by role", "Several roles", "1. Do the same action with each role", "Each role has exactly the permissions given in the documents"],
    FRU_0302: [70, "Rules by time", "A rule tied to a point in time (deadline, opening time)", "1. Do the action before, exactly at and after that time", "As documented"],
    FRU_0304: [70, "Changing the configuration of a rule", "A rule that can be configured (admin)", "1. Change the configuration 2. Do the action", "The new rule applies, from the point in time set by the design"],
    FNT_0101: [71, "A success is reported as a success", "An action that succeeds", "1. Do it", "The success message matches the action (saved / deleted / sent)"],
    FNT_0102: [71, "A failure is not reported as a success", "An action that fails (the server rejects it)", "1. Do it", "An error is shown; the app does not show \"success\" first and then the error"],
    FNT_0103: [71, "An intermediate result is stated clearly", "An action that is pending approval / being processed in the background", "1. Do it", "The message gives the correct status (pending approval, posting…) and does not say \"posted\""],
    FNT_0104: [71, "The message names the specific object", "An action on one object", "1. Do it", "The message clearly names the object (e.g. \"Unblocked \\<name>\") if the design has it"],
    FNT_0105: [71, "There are no unnecessary messages", "A frequent action whose result is obvious", "1. Do it many times", "No message pops up for every small action (as designed)"],
    FNT_0106: [71, "Messages are in the right language, with no technical wording", "The messages", "1. Change the language, do the actions", "The right language; no raw error codes (as in UER-0302)"],
    FCA_0101: [72, "Canceling before sending", "An action with several steps, now at a middle step", "1. Tap Cancel", "The app leaves the flow and saves nothing; if data has been entered, it asks before discarding it"],
    FCA_0102: [72, "Canceling in the confirmation dialog", "The confirmation dialog of an action", "1. Choose Cancel", "The action is not carried out; the app goes back to the correct screen, and the entered data is still there"],
    FCA_0103: [72, "Canceling while sending (if allowed)", "An action that takes a long time to send and has a cancel button", "1. Cancel while it is being sent", "No partial record is created; a clear message says that it was canceled / that it had already been sent"],
    FCA_0104: [72, "No partial data is left after canceling", "An action whose files are partly uploaded", "1. Cancel", "No orphaned files / records are left (as designed)"],
    FCA_0105: [72, "Doing the action again after canceling", "The action was just canceled", "1. Open the action again", "If you chose to discard, it starts clean; if you chose to keep a draft, the whole draft is still there; no old data is mixed in"],
    FCA_0106: [72, "Canceling with Back / close", "An action is in progress", "1. Press Back / tap ✕", "Exactly the same as the Cancel button: the app leaves the flow and saves nothing; if data has been entered, it asks before discarding it"],
    FCA_0107: [72, "Canceling does not affect other actions", "Another action is running in the background", "1. Cancel the current action", "The other background action keeps running"],
    FPU_0101: [73, "Receiving a notification while the app is open (in the foreground)", "The app is on any screen", "1. Trigger an event that creates a notification", "As designed: a notification inside the app / a system banner; no duplicates"],
    FPU_0102: [73, "Receiving a notification while the app is in the background", "The app is in the background", "1. Trigger an event", "A system notification shows"],
    FPU_0103: [73, "Receiving a notification when the app has been force-quit", "The app was swiped away in the app switcher / the device was just restarted", "1. Trigger an event", "The notification appears; only an app stopped with Force stop in Android Settings gets none until it is opened again"],
    FPU_0104: [73, "Notifications on devices whose manufacturer customizes battery saving", "Xiaomi, Oppo… in the default mode", "1. Leave the app in the background for a long time 2. Trigger an event", "The notification arrives (or the app shows how to turn on the permission to run in the background)"],
    FPU_0105: [73, "Web: receiving a notification with the tab closed and the browser open", "Web, with the notification permission granted", "1. Close the tab 2. Trigger an event", "The notification shows (as designed)"],
    FPU_0201: [73, "The notification content is correct", "A notification with a person's name and content", "1. Read it", "The content is correct; the name shown is the one the recipient has for that person (nickname)"],
    FPU_0202: [73, "The notification content is in the recipient's language", "The recipient uses a different language from the sender", "1. Read it", "In the recipient's language"],
    FPU_0203: [73, "Sensitive content is not exposed in notifications", "An encrypted message / private content", "1. Look at the notification on the lock screen", "No sensitive content shows (as designed)"],
    FPU_0204: [73, "Tapping a notification opens the correct screen", "A notification", "1. Tap it with the app in the foreground / background / closed", "The correct screen opens with the correct data; Back goes to a sensible place"],
    FPU_0205: [73, "Actions on a notification", "A notification with buttons (reply, mark as read)", "1. Tap a button on the notification", "The action works correctly, with no need to open the app (as designed)"],
    FPU_0206: [73, "Grouping notifications", "Many notifications from the same source", "1. Trigger many notifications", "They are grouped correctly; no spam"],
    FPU_0301: [73, "Badge on the app icon", "There are unread notifications", "1. Look at the app icon 2. Read them all", "A number / dot shows according to the settings; it goes away once they are read"],
    FPU_0302: [73, "Turning off notifications in the app", "The notification settings of the app", "1. Turn off one type 2. Trigger an event of that type", "No notification of that type arrives; other types still arrive"],
    FPU_0303: [73, "Turning off the system notification permission", "Notifications are turned off in the device settings", "1. Trigger an event 2. Turn the permission back on", "No notification arrives; once the permission is back on, notifications arrive"],
    FPU_0304: [73, "No notifications after signing out", "Signed out", "1. Trigger an event for the previous account", "The device does not receive a notification"],
    FPU_0305: [73, "Notifications on several devices, after switching accounts", "An account is signed in on two devices; a device has switched accounts", "1. Trigger an event", "The notification goes to exactly the devices that are signed in to the correct account"],
    FPU_0306: [73, "No notification for your own actions", "You do the action yourself", "1. Do it", "You get no notification about yourself (as designed)"],
    FPU_0401: [73, "No notification for the conversation that is being viewed", "Conversation A is open", "1. Receive a new message in A", "The message shows on the screen; no extra notification shows, and the unread count does not go up"],
    FPU_0402: [73, "A notification still shows while another conversation is being viewed", "Conversation A is open", "1. Receive a new message in B", "There is a notification for B; tapping it opens B"],
    FPU_0403: [73, "A notification still shows when the app is in the background with the conversation open", "Conversation A is open", "1. Send the app to the background or lock the device 2. Receive a new message in A", "There is a system notification"],
    FPU_0404: [73, "One event that matches several reasons gives only one notification", "The recipient both follows the author and is tagged", "1. Have the author publish a post that tags the recipient", "One single notification, which gives the most relevant reason"],
    FPU_0405: [73, "Being mentioned in a group whose notifications are turned off", "Group notifications are turned off; the project has recorded whether a mention gives a notification or not", "1. Have another user mention you in the group", "As in the choice the project recorded; if the project has not recorded one, the result is \"not tested\""],
    FPU_0406: [73, "Editing content notifies only the people who were newly added", "A post that already tags A", "1. Edit the post, also tag B", "B gets a notification; A does not get one again"],
    FPU_0407: [73, "When content is withdrawn, its old notification goes away too", "A notification about a tag or a message has been received", "1. Have the sender remove the tag or delete the content 2. Open the list of notifications", "That notification is gone; if the old notification is tapped anyway, a message says the content is no longer available, with no error"],
    FPU_0408: [73, "A notification already read on another device", "Two devices with the same account both receive the notification", "1. Read it on device A 2. Look at device B", "The unread count on device B goes down too"],
    FST_0101: [74, "A setting applies immediately in every place", "A settings screen with no Save button (switches, badge style, language, the app's font size)", "1. Change a setting 2. Look at the related screens", "It applies at once on every related screen, with no need to tap Save"],
    FST_0102: [74, "Settings that apply to notifications and the server", "A setting that affects the server side (receiving notifications, privacy)", "1. Change it 2. Check from another account / with a notification", "It is applied correctly on the server side"],
    FST_0103: [74, "Settings that depend on each other", "A child setting that has an effect only when its parent setting is on", "1. Turn the parent off", "The child setting is disabled / hidden, as designed"],
    FST_0104: [74, "Error while saving a setting", "The server has an error", "1. Change the setting", "An error is shown, and the state goes back to what it was (as in UST-0401)"],
    FST_0105: [74, "A setting applies when Save is tapped", "A settings screen with a Save button", "1. Change a setting, leave the screen and choose to discard the change, look at the related screens 2. Change it again, tap Save, look at the related screens", "Nothing is applied before Save is tapped; after Save is tapped, the setting applies at once on every related screen"],
    FST_0201: [74, "Settings are kept after closing the app", "A setting has been changed", "1. Force-quit the app, reopen it", "The setting is kept"],
    FST_0202: [74, "Settings are kept after signing in again / changing devices", "A setting that is stored on the server", "1. Sign out and sign in again 2. Sign in on another device", "The setting is kept both times"],
    FST_0203: [74, "Restoring the default settings", "There is a restore button", "1. Tap it", "The settings go back to exactly the documented default values"],
    FST_0204: [74, "Only the settings that apply to the platform are shown", "A setting that only makes sense in the app (saving to the device, vibration)", "1. Open the settings on the web", "Options that do not apply are not shown / are disabled"],
    FST_0205: [74, "The settings items can be found", "A settings item you need to use", "1. Look for it on the settings screen", "It is in a sensible place; no item that the documents mention is missing"],
    FST_0206: [74, "The settings of one account do not apply to another account", "Two accounts share one device", "1. With account A, change a personal setting 2. Sign in with account B", "B keeps B's own settings"],
    FST_0207: [74, "Settings that belong to the device are kept after signing out", "A language and a light / dark mode have been chosen", "1. Sign out", "The sign-in screen still uses the chosen language and mode"],
    FSH_0101: [75, "The shared content and link are correct", "A share button", "1. Share through an app (messaging, social network)", "The content and link are correct; the link preview (title, image) is correct"],
    FSH_0102: [75, "The share options fit the type of content", "Sharing a photo, a video, a text post", "1. Open the share menu of each type", "Only the options that apply are there (no \"Save photo\" for a video)"],
    FSH_0104: [75, "Sharing private content", "Private content / a private group that the app allows sharing; an account that has no permission to view it", "1. Share the content 2. Open what was shared with the account that has no permission", "People without permission cannot view the content"],
    FSH_0106: [75, "Receiving content shared from another app", "The app accepts shared content (photos, links)", "1. Share to the app from another app", "The correct compose screen opens with the received content"],
    FSH_0203: [75, "Opening a shared link on a computer", "A browser on a computer", "1. Open the link", "The web page shows the correct content"],
    CPL_0101: [76, "The main flow works on every platform", "The Android, iOS and web versions", "1. Run the P0 cases of the main flow on each platform", "They pass on every platform"],
    CPL_0102: [76, "Data created on one platform shows correctly on another", "Posts, messages and files created on iOS", "1. View them on Android and the web", "Everything is shown, and shown correctly (text, images, files, audio)"],
    CPL_0103: [76, "Intended differences are recorded in the design", "A feature that differs between platforms", "1. Compare it with the documentation", "Every difference is in the documentation, there are no unexpected differences"],
    CPL_0104: [76, "The UI follows the platform standard (if designed)", "A component with a platform-specific style (switch, date picker, dialog)", "1. Compare it on Android and iOS", "As designed (follows the platform or is the same everywhere); if the project has not recorded its choice, the result is \"not tested\""],
    CPL_0201: [76, "A feature that is missing on one platform", "A feature that only the app has (phone calls, sensors)", "1. Open it on the web", "It is hidden / there is a clear message, and there is no button that does nothing"],
    CPL_0203: [76, "Blocking / detecting screenshots", "A sensitive screen", "1. Take a screenshot on Android and iOS", "Android blocks it; iOS detects it / hides the content (as designed)"],
    CPL_0204: [76, "Desktop app (if available)", "The macOS / Windows version", "1. Run the main flow 2. Resize the window, use the mouse and the keyboard", "It works correctly, like the web / app"],
    CPL_0205: [76, "The web app runs like an installed app (PWA, if available)", "The web app was added to the home screen", "1. Open it from its icon", "It opens correctly, and the address bar does not show (as designed)"],
    COV_0101: [77, "The minimum OS version the app supports", "A device / emulator / simulator with the lowest version", "1. Install the app, open it, run the main flow", "It works correctly"],
    COV_0102: [77, "The latest OS version", "A device with the newest OS version (including the beta when the final OS version is about to come out)", "1. Run the P0 cases", "They pass"],
    COV_0103: [77, "A device below the minimum OS version", "A device with a version lower than the minimum", "1. Search in the store / install", "The store does not allow the installation, or the app says that an upgrade is needed"],
    COV_0104: [77, "A bug that happens on only one OS version", "A known bug that depends on the OS version", "1. Repeat the steps on that version and on other versions", "The version with the bug is recorded clearly; the fix works on every version"],
    COV_0201: [77, "Notification permission (Android 13+)", "Android 13+, a new install", "1. Open the app", "The app asks for the notification permission at the right time; if it is denied, the app handles that correctly (as in SOP)"],
    COV_0204: [77, "The keyboard returns to the old field by itself (iOS 26+)", "iOS 26+", "1. Run IKB-0901–IKB-0907", "They pass"],
    COV_0206: [77, "Reviewing the release notes of a new OS version", "There is a new OS version", "1. Read the list of behavior changes 2. Add cases for the changes that affect the app", "The library has cases for the changes that affect the app"],
    CDV_0101: [78, "Low-end devices", "An Android device with 2–3 GB RAM / the oldest supported iPhone", "1. Run the main flow", "Usable, no crash (animations may be reduced)"],
    CDV_0102: [78, "Devices customized by their manufacturer close background apps", "Xiaomi, Oppo, Vivo, Samsung", "1. Leave the app in the background for a long time 2. Check notifications and sync", "Notifications arrive and the data is in sync when the app is reopened; or there are instructions for turning on the permission to run in the background"],
    CDV_0104: [78, "Tablets", "An iPad, an Android tablet", "1. Run the main flow", "The layout for large screens is as designed (several columns, maximum width); no content is missing at the edges"],
    CDV_0201: [78, "A device without a camera / microphone", "An emulator / simulator, a computer without a camera", "1. Use a feature that needs the camera / microphone", "A clear message, no crash"],
    CDV_0202: [78, "A device without biometrics", "A device without fingerprint / face recognition", "1. Open the settings for biometric sign-in", "The setting is hidden / a message says it is not supported"],
    CDV_0203: [78, "A device without GPS / sensors", "A device that lacks the sensor", "1. Use a feature that needs the location / a sensor", "A message shows / another way is used"],
    CDV_0204: [78, "A device without Google services", "An Android device without Google Play (Huawei)", "1. Install the app, sign in, receive a notification", "As designed (supported / a message says it is not supported)"],
    CSZ_0101: [79, "The smallest supported phone", "iPhone SE / a 360 dp Android phone", "1. Go through all the main screens", "No content is cut off, every button can be tapped (as in URE-0102)"],
    CSZ_0102: [79, "The largest phone", "iPhone Pro Max / an Android phone with a large screen", "1. Go through the screens", "The layout does not look strangely empty, and the buttons are within reach"],
    CSZ_0103: [79, "Tablets in portrait and landscape", "iPad mini, iPad Pro 13, an Android tablet", "1. Go through the screens in portrait and in landscape", "The layout follows the size (as in URE-0103, URE-0104), no content is missing"],
    CSZ_0104: [79, "The web at emulated device sizes", "A browser in device emulation mode", "1. Choose each common size", "At each device size: no content is cut off, every button can be clicked, the layout fits the size"],
    CSZ_0201: [79, "Split screen", "iPad Split View / Android split screen", "1. Open the app in split screen, change the ratio", "The layout follows the real size of the window, no data is lost (as in URE-0204)"],
    CSZ_0202: [79, "Slide Over, floating window", "iPad / Android floating window", "1. Open the app in a small window", "It can be used as on a narrow screen"],
    CSZ_0203: [79, "Stage Manager, free resizing", "iPad / Android tablet", "1. Drag to resize the window", "The layout changes with the real size of the window while dragging and does not break at the breakpoints; the data being entered is still there"],
    CSZ_0204: [79, "Folding / unfolding a foldable while in use", "A foldable", "1. While entering data, fold / unfold the device", "The layout changes with the screen, the data is still there"],
    CDP_0101: [80, "Low-density screen", "A low-density Android device (mdpi / hdpi), a 1x computer display", "1. Go through the screens with images, icons and thin lines", "1 px lines do not disappear / blur; images are not shrunk too much"],
    CDP_0102: [80, "Very high-density screen", "A 3x / 4x device", "1. Go through the screens", "Images use a version with a suitable resolution and are not blurry; no image loads a version larger than necessary"],
    CDP_0103: [80, "External display with a different density", "A computer connected to two displays with different densities / an iPad connected to an external display", "1. Drag the web / app window to the other display", "It is shown sharply and at the correct size on the new display"],
    CDP_0201: [80, "Display scale of 125%, 150% on Windows", "A Windows computer with its display scale set to 125% / 150%", "1. Open the web app 2. Tap / click, scroll with the scroll wheel, drag", "The click position and the scrolled area match where the pointer is; text and images are not blurry"],
    CDP_0202: [80, "Display zoom on a phone", "iOS Display Zoom / a large Display size on Android", "1. Set the highest zoom level 2. Go through the main screens", "The layout is like that of a device with a narrower screen; no content is cut off, buttons can be tapped"],
    CDP_0203: [80, "Several browser zoom levels", "The browser is zoomed to 50%, 90%, 110%, 175%", "1. Go through the screens; click, drag a slider", "The layout, click position and dragging are correct at every level"],
    CDP_0204: [80, "Changing the zoom level while the page is open", "The web app is open", "1. Press Ctrl + / Ctrl −", "The page is laid out again at once, and the click position is not shifted"],
    COR_0101: [81, "Landscape layout on a phone", "A phone in landscape", "1. Go through the main screens", "Nothing overlaps; the notch at the side does not cover content; every button can be tapped"],
    COR_0102: [81, "A screen with a locked orientation keeps its orientation", "A screen designed for portrait only / landscape only", "1. Rotate the device", "The screen does not rotate; after going to another screen that is not locked, it rotates normally"],
    COR_0103: [81, "The orientation is locked only where the design says so", "A tablet", "1. Rotate the device on every screen", "Every screen rotates (except screens with a reason not to), and the layout is correct"],
    COR_0104: [81, "Opening the app while the device is in landscape", "The device is in landscape, rotation lock is off", "1. Open the app", "The startup screen and the first screen show in the correct orientation, not distorted"],
    COR_0105: [81, "The system's rotation lock is respected", "Rotation lock is turned on in the control center", "1. Rotate the device", "The app stays in portrait (except for full-screen video, as designed)"],
    COR_0201: [81, "Full-screen video follows the orientation", "A video is being watched", "1. Tap full screen 2. Rotate to landscape / portrait", "Landscape: the video fills the screen in landscape; portrait: it returns to portrait with the correct aspect ratio; in both, the controls are in the right place, not in the middle of the screen"],
    COR_0202: [81, "Rotating quickly again and again", "A screen with data", "1. Rotate back and forth quickly 5 times", "No stutter, no crash, the final layout is correct"],
    COR_0203: [81, "Rotating while an animation is running / while loading", "A screen transition is running / loading is in progress", "1. Rotate the device before it finishes", "No error, it finishes correctly"],
    COR_0204: [81, "3D scenes, maps and the camera when rotating", "A screen with a 3D scene, a map or the camera", "1. Rotate", "The picture has the correct aspect ratio; the controls turn with the screen"],
    COR_0205: [81, "Leaving full screen restores the previous orientation", "The device is held in portrait, a video is playing in full screen in landscape", "1. Leave full screen", "Back in portrait; the system bars show again, the layout is correct"],
    CBR_0101: [82, "New versions of Chrome and Edge", "Computer", "1. Load the page and run the main flow", "It loads, with no console error that blocks a function"],
    CBR_0102: [82, "Safari on macOS", "Mac", "1. Load the page and run the main flow", "It loads; fonts, scrolling, uploading and downloading files, and sound work"],
    CBR_0103: [82, "Safari on iPad and iPhone", "iPad / iPhone", "1. Load the page", "It gets past the startup screen and is not stuck at the logo; the main flow runs"],
    CBR_0104: [82, "Firefox", "Computer", "1. Run the main flow", "It loads and works correctly (at the chosen level of support)"],
    CBR_0105: [82, "Old / unsupported browser", "A browser version below the supported level", "1. Open the page", "A message says that the browser is not supported and suggests an update; no blank page"],
    CBR_0201: [82, "Private / incognito mode", "A private window", "1. Sign in and use the app", "It works; closing the window ends the session (as designed)"],
    CBR_0202: [82, "Blocking third-party cookies, blocking tracking", "Blocking is on", "1. Sign in (including through a social network) and use the app", "It works, or a message says that cookies must be allowed"],
    CBR_0203: [82, "Ad blocker", "The ad blocker is on", "1. Use the app", "The main functions are not blocked by mistake"],
    CBR_0204: [82, "Browser permissions (notifications, camera, microphone, location)", "The permission is requested for the first time", "1. Allow / block it", "Works like the operating system permission; if blocked, a message says how to turn it back on in the browser settings"],
    CBR_0205: [82, "The app is open in several tabs", "Two tabs with the same account", "1. Do something in tab A 2. Look at tab B", "No session error; the data updates as designed"],
    CBR_0301: [82, "Opening a link in the Zalo or Facebook browser", "A link sent through Zalo / Facebook", "1. Open the link in that app", "The page works; signing in and downloading files work, or there is a button to open the page in an external browser"],
    CBR_0302: [82, "Chrome on Android", "An Android phone", "1. Run the main flow by touch", "It works correctly; the address bar hiding / showing does not shift the layout"],
    CBR_0303: [82, "Tapping a text field does not zoom the page", "Web on a phone", "1. Tap a text field", "The page does not zoom in and shift by itself (the font size of the field is large enough)"],
    CAV_0101: [83, "Installing over the previous version", "Version N − 1 has been used, has data and is signed in", "1. Install version N over it 2. Open the app", "No crash; the user is still signed in, and the data and settings are still there"],
    CAV_0102: [83, "Installing over a much older version", "The oldest version that still has users", "1. Install the new version over it 2. Open the app", "The data is migrated correctly across many versions; no crash"],
    CAV_0103: [83, "Installing the test build over the store build and the other way around", "The release build and the test build have the same app ID", "1. Install each one over the other", "As designed (it installs / a message says that the signature is different)"],
    CAV_0104: [83, "Downgrading (if allowed)", "An older version has been installed over the new version", "1. Open the app", "The new version's data does not cause a crash; or a message says that the data needs to be cleared"],
    CAV_0105: [83, "Uninstalling and reinstalling", "The app is installed and has data", "1. Uninstall it 2. Reinstall it", "Like a new install; the data on the server can be loaded again"],
    CAV_0201: [83, "A version below the minimum is forced to update", "The server sets a minimum version that is higher than the running version", "1. Open the app", "A forced update screen with a button to the store; the app cannot be used any further"],
    CAV_0202: [83, "A new version that is optional", "There is a newer version, and it is optional", "1. Open the app", "A message shows once and can be skipped; it does not keep coming back"],
    CAV_0203: [83, "The button that checks for updates", "A settings screen with a version item", "1. Tap the button", "It correctly says that this is the latest version / that there is a new version"],
    CAV_0204: [83, "An old version that is still supported calls the new server", "The server has been updated; the old app version is still supported", "1. Run the main flow with the old version", "It works correctly and ignores the new fields"],
    CAV_0205: [83, "The version number is shown correctly", "The About / settings screen", "1. Look at it", "The version and the build number are those of the installed package"],
    CNW_0101: [84, "4G / 5G mobile network", "Wi-Fi is off", "1. Run the main flow, load images and videos", "It works correctly; images and videos have the quality designed for mobile networks"],
    CNW_0102: [84, "Slow 3G-like network", "The bandwidth is limited to 3G-like speed", "1. Run the main flow", "It can be used; there is a loading indicator; a message shows when the wait times out"],
    CNW_0103: [84, "Switching Wi-Fi ↔ mobile network during an upload, a download or a call", "A file is being uploaded or downloaded / a video call is in progress", "1. Move out of Wi-Fi range", "The transfer / call does not have to start over from the beginning; no data is lost"],
    CNW_0104: [84, "Mobile data is restricted for the app", "Mobile data is turned off for this app only", "1. Open the app when only a mobile network is available", "A clear message says there is no connection; the app does not hang"],
    CNW_0201: [84, "Wi-Fi that needs sign-in (captive portal)", "Coffee shop / hotel Wi-Fi, not signed in yet", "1. Open the app", "A clear message says there is no connection / a clear error shows; the Wi-Fi sign-in page is not mistaken for data"],
    CNW_0202: [84, "VPN, proxy", "A company VPN / proxy is on", "1. Run the main flow", "It works correctly; if it is blocked, a clear error shows"],
    CNW_0203: [84, "The network blocks third-party domains", "A network that blocks secondary services (fonts, maps, analytics)", "1. Open the app", "The main functions still work"],
    CNW_0204: [84, "IPv6-only network", "An IPv6-only network (an App Store requirement)", "1. Run the main flow", "The app can connect to the server"],
    CLC_0101: [85, "Changing the language in the app", "An app with several languages", "1. Change the language in the app's settings 2. Look at the screens 3. Force-quit the app and reopen it", "All text changes at once, without reopening the app; after the app is reopened, it is still in the chosen language"],
    CLC_0102: [85, "The default language follows the device", "A new install; the device is set to a language the app supports", "1. Open the app", "The app uses the language of the device (as designed)"],
    CLC_0103: [85, "The device is set to a language the app does not support yet", "The device is set to French, which the app does not have", "1. Open the app", "The fallback language is used (as designed), with no mix of two languages"],
    CLC_0104: [85, "Every language is fully translated", "The app has a list of languages", "1. Check that the translation file has all the keys for each language", "No missing keys; no extra keys"],
    CLC_0105: [85, "Right-to-left writing (if supported)", "Arabic / Hebrew", "1. Change the language 2. Browse the app", "The layout is mirrored correctly; icons that have a direction are mirrored; digits and Latin text inside a sentence are not reversed"],
    CLC_0106: [85, "Content entered by users does not change with the language", "An app with several languages that already has names and posts", "1. Change the app language", "The app's labels change; proper names and content entered by users stay the same"],
    CLC_0201: [85, "Numbers and money by region", "The device region is changed (Vietnam, US, Germany); the app shows numbers by the device region", "1. View a large number, a decimal number, an amount of money", "The separators are correct for the region of the device"],
    CLC_0202: [85, "Dates by region", "The device region is changed (Vietnam, US, Germany); the app shows dates by the device region", "1. View a date", "The order of day / month / year is correct for the region of the device"],
    CLC_0203: [85, "Plurals by language", "A language with plural rules (English, Russian)", "1. View a counter at 0, 1, 2, 5", "The correct singular / plural form"],
    CLC_0204: [85, "The region affects the content", "A feature that depends on the region (price, content, legal)", "1. Change the region of the account / device", "The content for the region is as designed"],
    CLC_0205: [85, "Numbers and money when the app uses one format", "The device region is changed (Vietnam, US, Germany); the app uses a single format for numbers and money", "1. View a large number, a decimal number, an amount of money", "The separators follow the app's format and do not change with the device region"],
    CLC_0206: [85, "Dates when the app uses one format", "The device region is changed (Vietnam, US, Germany); the app uses a single date format", "1. View a date", "The order of day / month / year follows the app's format and does not change with the device region"],
    CSY_0101: [86, "Bold text, increased contrast", "Bold Text / Increase Contrast / High contrast text is on", "1. Go through the main screens", "Text and borders are clearer; the layout does not break, bold text is not cut off"],
    CSY_0102: [86, "Reduced transparency", "Reduce Transparency is on (iOS)", "1. Look at the top / bottom bar and blurred sheets", "A solid background replaces the blur effect, text can still be read"],
    CSY_0103: [86, "Button shapes / underlined links", "Button Shapes is on (iOS)", "1. Look at the buttons and links", "As designed; the layout does not break"],
    CSY_0104: [86, "Animations turned off (Android: animation scale = 0)", "Animations are turned off in Developer options", "1. Go through the main flow", "Nothing is stuck halfway through an animation; everything still shows correctly"],
    CSY_0201: [86, "Automatic time turned off, time zone changed manually", "The device clock is set by hand", "1. Use features that involve time, scheduling, OTP", "No confusing error; the server's time is used when needed"],
    CSY_0202: [86, "Background data restricted, background app refresh turned off", "Background App Refresh is off (iOS) / background data is restricted (Android)", "1. Leave the app in the background 2. Come back", "The data is refreshed when the app is reopened; push notifications still arrive"],
    CSY_0203: [86, "Focus / Do Not Disturb", "Do Not Disturb / Focus is on", "1. Trigger a notification and a call", "They follow the system settings; urgent calls are as designed"],
    CSY_0204: [86, "Screen time / app limits", "An app limit is on (Screen Time / Digital Wellbeing)", "1. Reach the limit while using the app", "The system blocks the app; when it is opened again, it continues in the correct state"],
    CSY_0205: [86, "A third-party keyboard as the default", "Gboard / Laban Key / SwiftKey is set as the default", "1. Type in the fields", "Typing works correctly; password fields use the system's secure keyboard (iOS)"],
    CPH_0101: [87, "Stylus (Apple Pencil, S Pen)", "A tablet with a stylus", "1. Tap, scroll, draw (if available) with the stylus 2. Write by hand in a text field (Scribble)", "Tapping and scrolling work as with a finger; handwriting in the field is turned into text (as is standard on the operating system)"],
    CPH_0102: [87, "External camera, code reader", "A USB camera / code scanner is connected", "1. Use the feature that takes photos / scans codes", "The device is recognized or a message says it is not supported (as designed); if the project has not recorded its choice, the result is \"not tested\""],
    CPH_0103: [87, "Disconnecting a device while it is in use", "A physical keyboard / mouse / stylus is in use", "1. Disconnect the device", "The app goes back to touch, and the on-screen keyboard shows again when a field is tapped"],
    CPH_0201: [87, "Headphones with a microphone (calls, audio recording)", "Wired / Bluetooth headphones with a microphone", "1. Make a call, record audio", "The microphone of the headphones is used; the sound comes out of the headphones"],
    CPH_0202: [87, "Control buttons on headphones", "Headphones with a play / pause button", "1. Press the button during playback", "Play / pause / changing tracks works correctly"],
    CPH_0203: [87, "AirPlay, Chromecast", "Video / audio that supports casting", "1. Cast it to a TV / speaker", "It plays on the external device; it can be controlled from the phone or tablet (as designed)"],
    CPH_0204: [87, "Screen sharing, screen recording", "The screen is being shared in a call / recorded", "1. Open a sensitive screen", "The sensitive content is hidden (as designed)"],
    CPH_0205: [87, "Printing (if available)", "A print feature", "1. Print through AirPrint / a network printer", "The printout has the correct content and the correct paper size"],
    SAU_0101: [88, "Signing in with the correct details", "A test account", "1. Enter the correct details 2. Sign in", "The app opens, signed in to the correct account"],
    SAU_0102: [88, "Wrong password, account that does not exist", "A test account", "1. Enter a wrong password 2. Enter an account that does not exist", "A generic message (it does not reveal whether the account exists, as designed)"],
    SAU_0103: [88, "Entering a wrong password many times", "A test account", "1. Keep entering a wrong password", "A temporary lock / a captcha / a delay after the threshold"],
    SAU_0104: [88, "An account that is locked / not activated yet", "A locked / unverified account", "1. Sign in", "A clear message gives the account status and what to do about it"],
    SAU_0105: [88, "The password is not exposed when it is sent", "A tool that shows requests (DEV)", "1. Sign in", "The password is sent only over HTTPS in the request body, not in the URL, not in a log"],
    SAU_0201: [88, "A forgotten password can be changed only after verification", "The forgotten password feature", "1. Request a password reset with the email address / phone number of another user", "The current password does not change until the account owner completes verification (OTP / link)"],
    SAU_0202: [88, "A reset link / code expires and can be used only once", "A reset link / code has been received", "1. Use it a second time 2. Use it after it has expired", "Rejected"],
    SAU_0203: [88, "Changing the password requires the old password", "Signed in", "1. Change the password, entering a wrong old password", "Rejected"],
    SAU_0204: [88, "Changing the password ends the other sessions", "Signed in on two devices", "1. Change the password on device A", "Device B is signed out (as designed)"],
    SAU_0205: [88, "A new password must follow the rules", "The screen for setting a password", "1. Set a weak password / the same password as the old one", "Rejected according to the rules (as designed)"],
    SAU_0206: [88, "Setting the first password for an external account", "An account created with Google or Apple that has no password yet", "1. Open the change password screen", "The old password is not asked for; the account owner is verified in another way before a password can be set"],
    SAU_0207: [88, "The device where the password is changed can still be used", "Signed in on two devices", "1. Change the password on device A", "Device A can still be used and is not signed out in the middle of use"],
    SAU_0301: [88, "An OTP is tied to its recipient", "Two accounts both request an OTP", "1. Use A's OTP for B", "Rejected"],
    SAU_0302: [88, "An OTP can be used only once", "The OTP has been used", "1. Use it again", "Rejected"],
    SAU_0303: [88, "An expired OTP", "The expiry time has passed", "1. Enter the OTP", "Rejected, with a resend button"],
    SAU_0304: [88, "The number of wrong OTP attempts is limited", "The OTP screen is open", "1. Keep entering a wrong code until the limit is reached", "That OTP is locked, and a new code must be requested"],
    SAU_0305: [88, "Resending an OTP is limited", "The OTP screen", "1. Keep tapping the resend button", "There is a waiting time between two sends, and the number of sends is limited"],
    SAU_0401: [88, "Turning biometric sign-in on / off", "A device with fingerprint / face recognition", "1. Turn it on 2. Sign in with biometrics 3. Turn it off", "Works; once it is off, it can no longer be used"],
    SAU_0402: [88, "Adding a new fingerprint / face on the device", "Biometrics is turned on in the app", "1. Add a new fingerprint in the device settings 2. Open the app", "The app asks for the password again (as designed)"],
    SAU_0403: [88, "Signing in with an external account", "Google / Apple / Zalo", "1. Sign in 2. Cancel halfway", "The correct account; canceling goes back to the sign-in screen with no error"],
    SAU_0404: [88, "Signing in with a QR code scanned by another device", "A signed-in device scans the code on the new device", "1. Scan the code 2. Confirm / reject", "The new device is signed in only after confirmation; the code expires quickly; after a rejection, the new device cannot get in"],
    SAU_0405: [88, "Signing out of an external account", "Signed in with Google", "1. Sign out of the app 2. Sign in again", "The user can choose an account again (as designed)"],
    SAZ_0101: [89, "Every feature checks permissions on the server", "A list of the features that need a permission", "1. Call the API of the feature with an account that does not have enough permission (DEV)", "Rejected (403); hiding the button in the app is not the only protection"],
    SAZ_0102: [89, "The role × feature matrix", "Several roles", "1. Sign in with each role 2. Try each feature", "As in the permission matrix in the documents"],
    SAZ_0103: [89, "Only public features work without signing in", "A list of every API that does not require sign-in", "1. Go through the list 2. Call each API without a token (DEV)", "Only an API designed to be public returns data; no personal data is exposed, and there are no write actions / costly actions"],
    SAZ_0104: [89, "Access is denied by default", "A new endpoint that has no permission assigned yet", "1. Call it without a token", "Rejected (the server has a default policy that requires sign-in)"],
    SAZ_0201: [89, "Changing the record ID to view another user's record (IDOR)", "You know the ID of a record that belongs to account B", "1. Sign in as A 2. Open a URL / open a deep link / call the API with the ID of B's record", "Rejected"],
    SAZ_0202: [89, "Changing the user ID in a write request", "An edit request that contains a user ID", "1. Send the edit request with the ID of another user (DEV)", "The server uses the signed-in user, not the ID that was sent"],
    SAZ_0203: [89, "Looking up personal data by an identifier", "A feature that looks up data by national ID / phone number / email", "1. Look up data with the identifier of another user", "Authentication is required, and only your own data is returned"],
    SAZ_0204: [89, "Private attachments", "A link to a file of a private record", "1. Open the file link while not signed in / with another account", "Rejected, or the link expires and cannot be guessed"],
    SAZ_0205: [89, "A blocked user cannot view or contact the user who blocked them", "A has blocked B", "1. As B, search for A, view A's profile, send A a message, comment on A's content", "As designed for blocking"],
    SAZ_0301: [89, "A permission is removed while the feature is open", "An admin removes the permission of a user who is using the feature", "1. As that user, keep using the feature", "Rejected at the next request; the UI updates"],
    SAZ_0302: [89, "A new permission is granted", "An admin grants an additional permission", "1. As that user, refresh / reopen the app", "The new feature is visible (as designed; no need to sign in again if the design says so)"],
    SAZ_0303: [89, "Leaving a group / being removed from a group", "A member of a private group", "1. Have the member removed from the group 2. As that member, open the group's content", "New content cannot be viewed; old links are rejected"],
    SSS_0101: [90, "Signing out ends the session on the server", "Signed in; a copy of the token has been saved (DEV)", "1. Sign out 2. Call the API with the old token", "The old token is rejected"],
    SSS_0102: [90, "Signing out deletes the data on the device", "There is cached data and there are drafts", "1. Sign out 2. Open the app", "The sign-in screen is shown; no data of the previous account is left"],
    SSS_0103: [90, "Signing out while offline", "The network is off", "1. Sign out", "The app is still signed out on the device; the server ends the session when the device is back online / when the session expires (as designed)"],
    SSS_0104: [90, "Web: signing out in one tab", "Two tabs with the same session", "1. Sign out in tab A 2. Do something in tab B", "Tab B is signed out / says that the session has ended"],
    SSS_0105: [90, "Signing out while something is still waiting to be sent", "There is still a draft or an action waiting to be sent", "1. Tap Sign out", "The user is warned that it will be lost and can go back; nothing is deleted silently"],
    SSS_0106: [90, "Signing out stops everything that is running", "Music is playing, a file is uploading, a real-time connection is open", "1. Sign out", "Everything stops; no more sound, no more uploading, no messages of the previous account are received"],
    SSS_0201: [90, "The access token expires during use", "The token is about to expire (a short lifetime is set on DEV)", "1. Use the app until the token expires", "The token is refreshed automatically, and the user notices no interruption; the data being entered is still there"],
    SSS_0202: [90, "Several requests at the same time when the token has expired", "A screen that makes several API calls", "1. Let the token expire 2. Open the screen", "The token is refreshed only once; the requests run again correctly"],
    SSS_0203: [90, "The refresh token has expired", "The app has been left unused for longer than the refresh period", "1. Open the app", "The app clearly goes back to the sign-in screen"],
    SSS_0204: [90, "The session lifetime is reasonable", "The session configuration", "1. Look up / measure the token lifetime", "It fits how sensitive the app is (in a sensitive app, it does not last for many days)"],
    SSS_0301: [90, "Signing in on several devices", "One account on two devices", "1. Use both at the same time", "As designed (allowed / the earlier device is signed out)"],
    SSS_0302: [90, "Viewing the other devices and signing them out", "There is a screen for managing sessions", "1. Sign out device B from device A", "Device B is signed out at its next request"],
    SSS_0303: [90, "The account is locked / deleted while signed in", "An admin locks the account", "1. Have the user keep using the app", "The user is signed out, with a clear message"],
    SSS_0304: [90, "A result arrives after switching accounts", "A slow network; account A has just requested data", "1. Sign out and sign in to account B at once", "A's data is not shown and is not saved to account B"],
    SAP_0101: [91, "A request with no token / an invalid token", "An API that requires sign-in", "1. Call it without a token 2. Call it with a token in the wrong format / with a wrong signature", "401, no data is returned"],
    SAP_0102: [91, "A forged token signed with a guessable key", "An API that uses JWT", "1. Sign a token with a default key / a key found in open-source code 2. Call the API with that token", "Rejected (the signing key is secret and is not in the repo)"],
    SAP_0103: [91, "A token from another environment", "A DEV token used on a different server", "1. Make the call", "Rejected"],
    SAP_0201: [91, "No extra fields are returned", "An API that returns a list of users / a user profile", "1. Look at the response", "No password hash, no token, no email address / phone number of another user beyond what the design allows"],
    SAP_0202: [91, "Errors do not expose internal details", "A server error is caused on purpose (DEV)", "1. Look at the error response", "No stack trace, SQL statement, file path or raw ex.Message"],
    SAP_0203: [91, "Pagination has a page size limit", "A list API", "1. Call it with a very large page size", "The server limits the page size"],
    SAP_0301: [91, "CORS allows only permitted origins", "Web", "1. Call the API from a page on an unknown origin", "The browser blocks it (the server does not allow all origins)"],
    SAP_0302: [91, "API documentation and debug pages are not public", "The Production version", "1. Try the path of the API documentation / the technical admin page", "It cannot be accessed from outside (as designed)"],
    SAP_0303: [91, "Unused HTTP methods are turned off", "An API", "1. Send an HTTP method that is not supported", "405, no 500 error"],
    SSD_0101: [92, "Sensitive data is partly masked", "A screen with a card number, phone number or national ID", "1. Look at it", "Masked as designed (e.g. only the last 4 digits are shown); there is a button to show it in full if the design allows it"],
    SSD_0102: [92, "Passwords and codes are hidden by default", "A field for a password, recovery code or key", "1. Open the screen", "Hidden by default; shown only when the user chooses to"],
    SSD_0103: [92, "Another user's data is shown only when allowed", "Another user's profile that has an email address and a phone number", "1. View the profile", "As set in that user's privacy settings"],
    SSD_0201: [92, "App switcher snapshot of a sensitive screen", "A sensitive screen is open", "1. Open the app switcher", "The content of the snapshot is hidden (as designed)"],
    SSD_0202: [92, "Taking a screenshot of a sensitive screen", "A screen with a recovery key, a password or a sign-in QR code", "1. Take a screenshot", "Android: blocked; iOS: detected / hidden, as designed"],
    SSD_0203: [92, "Screen recording, screen sharing", "The screen is being recorded / shared", "1. Open a sensitive screen", "The content is hidden (as designed)"],
    SSD_0301: [92, "Sensitive data is not written to the log", "A release build, with the device log open (adb logcat, Console)", "1. Sign in and do sensitive actions 2. Look at the log", "No password, token, OTP or personal data"],
    SSD_0302: [92, "Sensitive data is not put in the URL", "Web / deep link", "1. Do sensitive actions 2. Look at the URL and the browser history", "No token, password or code in the URL"],
    SSD_0303: [92, "The clipboard is cleared after sensitive data is copied", "Copying a recovery code / account number (if copying is allowed)", "1. Copy it 2. Wait for the time set by the design", "The clipboard is cleared (as designed)"],
    SSD_0304: [92, "The error tracking system does not receive sensitive data", "A build that sends errors / analytics", "1. Cause an error on a sensitive screen 2. Look at the report", "It contains no sensitive data"],
    SEN_0101: [93, "Every connection uses HTTPS", "A tool that shows traffic (a proxy on DEV)", "1. Go through the main flow", "No plain HTTP requests (including images, fonts, analytics)"],
    SEN_0102: [93, "An invalid certificate is rejected", "A proxy with a self-signed certificate that is not trusted", "1. Open the app through the proxy", "The app does not connect and shows an error; the certificate check is not skipped"],
    SEN_0103: [93, "Certificate pinning (if designed)", "An app that uses certificate pinning", "1. Use a proxy with a certificate that the device trusts", "Rejected"],
    SEN_0104: [93, "The real-time connection is secure", "Chat / a live stream that uses WebSocket", "1. Look at the connection", "It uses wss / TLS"],
    SEN_0201: [93, "Signing in on a new device with encrypted messages", "An account with encrypted messages, a new device", "1. Sign in on the new device", "There is a clear step to recover the key; the app does not hang at \"preparing encryption\""],
    SEN_0202: [93, "Recovering with a recovery code / PIN", "There is a recovery code", "1. Enter the correct code 2. Enter a wrong code", "Correct: the old messages can be read; wrong: an error is shown, and the number of attempts is limited"],
    SEN_0203: [93, "The server cannot read the content", "Encrypted messages", "1. Look at the data stored on the server (DEV)", "There is only ciphertext"],
    SEN_0204: [93, "Verifying the security code", "Two people in an encrypted conversation", "1. Compare the security codes 2. One of them changes devices", "The codes match; after the device change, a message says that the key has changed"],
    SEN_0205: [93, "Sending when the recipient's device has no key yet", "The recipient has not set up encryption yet", "1. Send a message", "As designed (the app waits / shows a message); plaintext is not sent unexpectedly"],
    SIV_0101: [94, "A script / HTML string is shown as text", "A field whose content is shown to other users (name, post, comment)", "1. Enter <script>alert(1)<\/script>, <img src=x onerror=…> 2. View it in the app, on the web, in an email", "It is shown unchanged as text and does not run"],
    SIV_0102: [94, "An SQL string does not cause a server error", "A search field, a text field", "1. Enter ' OR 1=1 --, \"; DROP …", "It is searched for / saved as ordinary text; no 500 error, no data is exposed"],
    SIV_0103: [94, "Formatting / Markdown cannot be used to insert a malicious link", "An editor that supports links and Markdown", "1. Insert a javascript: link", "The link is removed / does not run"],
    SIV_0104: [94, "Strings injected into an exported file", "Data that starts with =, +, -, @", "1. Export to Excel / CSV 2. Open the file", "The cell shows text and does not run a formula"],
    SIV_0201: [94, "A file path with ../ is rejected", "An API that takes a path to download / read a file", "1. Send a path with ../ (DEV)", "Rejected; files outside the allowed folder cannot be read"],
    SIV_0202: [94, "The real content of an uploaded file is checked", "A file whose extension was changed (a script renamed to .jpg)", "1. Upload it 2. Open the file link", "Rejected; or returned with a safe content type and does not run"],
    SIV_0203: [94, "A file name with special characters", "A file name that contains ../, control characters", "1. Upload the file", "The name is cleaned, and nothing is written outside the folder"],
    SIV_0204: [94, "An image that contains location metadata", "An image with GPS data", "1. Upload it as a public image 2. Download it", "The location metadata has been removed (as designed)"],
    SIV_0301: [94, "A deep link with unexpected parameters", "An app that accepts deep links", "1. Open deep links with wrong parameters, with parameters that are too long, with parameters that contain a script", "No crash; screens that are not allowed do not open"],
    SIV_0302: [94, "A WebView opens only trusted sources", "A WebView screen", "1. In the WebView, tap a link that leads to an unknown site", "It opens in the external browser / is blocked (as designed); an unknown site cannot call the app's JavaScript bridge"],
    SIV_0303: [94, "A malicious QR code", "A feature that scans QR codes", "1. Scan a QR code that contains an unknown link / a script", "The content is shown, and the app asks before opening it; it does not run by itself"],
    STM_0101: [95, "Changing the price, quantity or points that are sent", "A request that contains a price / quantity / points (DEV)", "1. Change the value in the request", "The server recalculates / rejects it and does not trust the value sent by the app"],
    STM_0102: [95, "Sending an old request again (replay)", "A request that has already been carried out (a payment, claiming a reward)", "1. Send exactly the same request again", "It is not carried out a second time"],
    STM_0103: [95, "Changing data stored on the device", "Settings / status data stored on the device (rooted device, DEV)", "1. Change the app's files / saved preferences 2. Open the app", "The rules cannot be bypassed (e.g. unlocking a paid feature); the app does not crash"],
    STM_0104: [95, "Changing the device clock to get around a time limit", "A rule based on time (expiry, once a day)", "1. Change the device clock", "The limit cannot be bypassed (the server uses its own clock)"],
    STM_0201: [95, "Running on a rooted / jailbroken device", "A rooted / jailbroken device", "1. Open the app and use it", "As designed (a warning / sensitive features are blocked / the app is allowed to run)"],
    STM_0202: [95, "Running on an emulator / simulator", "An Android emulator / the iOS Simulator", "1. Open the app", "As designed"],
    STM_0203: [95, "An app that was modified and signed again", "An app package that was signed again with a different key", "1. Install and open it", "As designed (detected / the server's services reject it)"],
    STM_0204: [95, "The release build does not allow debugging", "The store build", "1. Check the debuggable flag / attach a debugger", "It cannot be debugged"],
    STK_0101: [96, "Tokens are kept in secure storage", "The app is signed in (rooted device / test build)", "1. Look at where the token is stored", "Keychain / Keystore / encrypted storage; not in a plain file, not in plain preferences"],
    STK_0102: [96, "Signing out deletes the token on the device", "Signed in", "1. Sign out 2. Look at the storage", "The token is gone"],
    STK_0103: [96, "Uninstalling the app and installing it again", "Signed in, then the app was uninstalled", "1. Install the app again and open it", "It does not sign in by itself with the old token (the iOS Keychain may still have the token: as designed, and the app handles it)"],
    STK_0104: [96, "Web: the token cannot be read by other scripts", "Web", "1. Check where the token is stored (HttpOnly cookie / memory)", "As designed; the token is not kept where a third-party script can read it"],
    STK_0105: [96, "The token is not sent to other servers", "Requests to a third-party service (images, CDN)", "1. Look at the request headers", "The token is attached only to requests to the app's own server (same origin)"],
    STK_0201: [96, "Server keys are not embedded in the app", "The app package (APK / IPA / web build)", "1. Search for key strings in the package", "No secret key of the server is found; there are only public keys that are allowed"],
    STK_0202: [96, "No secrets in the repo / in committed configuration files", "The backend repo, the app repo", "1. Go through the configuration files (print only the key names)", "Signing keys and service passwords are in a secret store / in environment variables"],
    STK_0203: [96, "A leaked key can be rotated", "A scenario in which a key has leaked", "1. Rotate the key by following the procedure", "Old tokens are no longer valid, and the app can sign in again"],
    SPV_0101: [97, "Options that make something public are off by default / the app asks first", "A feature that makes the user's name, location or activity public", "1. Use it for the first time", "Private by default, or the app asks and the user agrees before anything is sent"],
    SPV_0102: [97, "Consent comes before data collection and tracking", "The app has analytics, ads, tracking", "1. Open the app for the first time", "The app asks for consent (iOS: App Tracking Transparency if it tracks); if the user refuses, nothing is collected"],
    SPV_0103: [97, "Withdrawing consent", "Consent has been given", "1. Withdraw it in the settings", "Collection stops; this applies at once"],
    SPV_0104: [97, "The privacy policy and terms can be opened", "The sign-up / settings screen", "1. Open the links", "The correct page opens, in the correct language, in the latest version"],
    SPV_0105: [97, "The data declared on the store matches reality", "The App Privacy / Data safety declaration", "1. Compare it with the data the app really sends", "They match"],
    SPV_0201: [97, "Deleting the account in the app", "A test account on DEV", "1. Find the account deletion option and delete the account", "The option is in the app (Apple requires it); there is a confirmation; after that, it is not possible to sign in"],
    SPV_0202: [97, "Data after the account is deleted", "A test account on DEV", "1. Look at the posts, comments and messages that the account had", "They are deleted / anonymized as the policy says and within its time limit"],
    SPV_0203: [97, "Downloading your own data (if available)", "A feature that exports personal data", "1. Request the export", "You receive all of your own data, with no data of other users"],
    SPV_0301: [97, "The settings for who can see what are respected", "A profile / post is set to friends only / only me", "1. View it from different kinds of other accounts", "Only the chosen audience can see it (including through search, sharing, notifications)"],
    SPV_0302: [97, "Online status and seen status", "An option that hides the status", "1. Turn on the option 2. Look from another account", "The status is not exposed"],
    SPV_0303: [97, "The location is shared only when the user chooses to", "A feature that involves location", "1. Use the feature", "The location is sent only when the user chooses to send it; public photos do not carry a location"],
    SSG_0101: [98, "Sensitive data is encrypted on the device", "Messages, encryption keys, personal data stored for offline use", "1. Look at the app's files and database (rooted device / test build)", "Sensitive data cannot be read as plaintext"],
    SSG_0102: [98, "Sensitive files are not kept in shared storage", "Downloaded files, temporary photos", "1. Look at the shared storage / the photo library", "Sensitive files are not in a place that other apps can read (unless the user chose to save them there)"],
    SSG_0103: [98, "Device backup", "iCloud / Google backup", "1. Check the app's backup configuration", "Sensitive data is excluded from the backup (as designed)"],
    SSG_0104: [98, "Data is deleted when the account is deleted", "A test account", "1. Delete the account 2. Look at the data on the device", "No data of the account is left"],
    SSG_0201: [98, "App lock with a PIN / biometrics (if available)", "App lock is on", "1. Leave the app in the background longer than the set time 2. Come back", "The app must be unlocked before the content is visible"],
    SSG_0202: [98, "Entering a wrong app lock code many times", "App lock is on", "1. Enter wrong codes until the threshold is reached", "A delay / a lock / sign-out, as designed"],
    SSG_0203: [98, "Content is not exposed before unlocking", "App lock is on", "1. Open the app from a notification, from the app switcher", "The content is not visible before the app is unlocked"],
    SSG_0204: [98, "App lock does not lose work in progress", "App lock is on; you are in the middle of writing and open the photo picker or camera", "1. Choose a photo and return to the app 2. Unlock the app if asked", "Back on the screen where you were writing; the text is still there and the photo is received"],
    SCF_0101: [99, "No test menu or option to switch servers is left", "The store build", "1. Look for a test menu, a button that switches servers, a secret gesture", "There are none (unless they are kept on purpose for testers and are protected)"],
    SCF_0102: [99, "The app points to the correct Production server", "The store build", "1. Look at the host in the log / in the requests", "It is the correct Production server; the test build points to DEV"],
    SCF_0103: [99, "Verbose logging is off", "The store build", "1. Look at the device log", "No verbose log is printed, no sensitive data is printed"],
    SCF_0104: [99, "There is no default account / password", "A newly installed system / a release build", "1. Try a default account (admin / admin)", "It cannot be used to sign in"],
    SCF_0105: [99, "Only the permissions that are needed are declared", "The files that declare permissions (AndroidManifest, Info.plist)", "1. Compare the declared permissions with the features that use them", "No unnecessary permission is declared; every iOS permission has an explanation string"],
    SCF_0106: [99, "The network configuration does not allow plain HTTP", "The app's network security configuration", "1. Look at the configuration", "The option that allows plain HTTP is not turned on (apart from exceptions that have a reason)"],
    SCF_0107: [99, "The server defaults are secure", "The server configuration", "1. Go through the default authentication policy, CORS, the security headers", "Blocked by default; only what is needed is open (as designed)"],
    SOP_0101: [100, "A permission is requested only when it is needed", "A new install", "1. Use the app until a permission is needed", "Nothing is asked right after the app opens; the camera permission is asked for only after tapping the button for taking a photo, the location permission only after tapping the location button"],
    SOP_0102: [100, "An explanation comes before the permission request", "A feature that needs a permission", "1. Start the feature", "A screen / sentence explains why the permission is needed (as designed); the iOS permission description string is clear and in the correct language"],
    SOP_0103: [100, "Permissions that are not needed are not requested", "A list of the features", "1. Use all the main features", "No unrelated permission dialog appears"],
    SOP_0201: [100, "Allowing a permission", "The permission dialog is open", "1. Allow it", "The feature works at once, with no need to do the action again"],
    SOP_0202: [100, "Denying a permission", "The permission dialog is open", "1. Deny it", "The feature clearly says that it needs the permission, with a button that opens Settings; the rest of the app can still be used"],
    SOP_0203: [100, "A permission is denied and not asked for again (Android)", "The permission has been denied twice", "1. Use the feature again", "The app does not keep repeating a useless permission dialog; it tells the user to open Settings"],
    SOP_0204: [100, "One-time permission, permission only while using the app", "\"Only this time\" / \"While using the app\" was chosen", "1. Use the feature 2. Exit the app, reopen it", "\"Only this time\": the permission is asked for again the next time the app is opened; \"While using the app\": it is not asked for again, but the location is not available while the app is in the background"],
    SOP_0205: [100, "Approximate location", "Approximate location is granted", "1. Use a location feature", "The feature works with the approximate location; the precise location is asked for only when the feature really needs it"],
    SOP_0301: [100, "Revoking a permission while the app is in the background", "The permission has been granted", "1. Go to Settings and revoke it 2. Come back to the app", "No crash (Android may restart the app); the feature says that it needs the permission"],
    SOP_0302: [100, "Granting a permission in Settings and coming back", "The permission has been denied", "1. Open Settings and grant it 2. Come back", "The app gets the new permission, and the feature works"],
    SOP_0303: [100, "The system revokes the permissions of an app that has not been used for a long time", "Android automatically revokes the permissions of unused apps", "1. Reopen the app after a long time", "The permission is requested again when it is needed, with no error"],
    SAB_0101: [101, "Sending SMS / email requires authentication", "An API that sends SMS or email (DEV)", "1. Call it without signing in 2. Call it with a number / content of your choice", "Rejected; it is not possible to send content of your choice to a number of your choice"],
    SAB_0102: [101, "Rate limit per user / device / IP", "The features for sending a code and signing up", "1. Call them repeatedly, past the threshold", "Blocked temporarily, with a message saying when to try again; the limit is not lost when the server restarts"],
    SAB_0103: [101, "The limit cannot be bypassed with a forged header", "A limit per IP", "1. Change the X-Forwarded-For header (DEV)", "The limit still applies correctly"],
    SAB_0104: [101, "Captcha when there are signs of automation", "Sign-up, sign-in, sending a code", "1. Do the action quickly many times", "A captcha / verification step appears (as designed)"],
    SAB_0105: [101, "The feature can be used again when the temporary block is over", "The user has just been blocked temporarily because of too many actions", "1. Wait exactly as long as the message said 2. Do the action again", "It works, and the counter starts again from the beginning"],
    SAB_0201: [101, "Posting and messaging in bulk", "A test account", "1. Keep posting / sending messages", "The account is limited after the threshold"],
    SAB_0202: [101, "Creating many accounts", "Repeated sign-ups on the same device", "1. Sign up many times", "Limited / verification is required (as designed)"],
    SAB_0203: [101, "Reporting content", "The report feature", "1. Report a piece of content 2. Report it again", "The report is recorded once, and the user gets feedback; the same content cannot be reported repeatedly"],
    SAB_0204: [101, "Blocking a user takes effect at once", "The block feature", "1. Block a user 2. Have the blocked user try to make contact", "Contact is not possible (as in SAZ-0205); unblocking restores it correctly"],
    SAB_0205: [101, "Content that is filtered / pending approval", "Banned words, sensitive content (if there is a filter)", "1. Post content that contains a banned word", "Blocked / pending approval / a warning, as designed"],
    PST_0101: [102, "Cold start", "The app has been force-quit (or the device was restarted)", "1. Open the app, measure until the first screen can be used", "Below the threshold (reference: under 5 seconds according to Android vitals)"],
    PST_0102: [102, "Warm start", "The app was closed recently, and its process still exists", "1. Reopen it", "Below the threshold (reference: under 2 seconds)"],
    PST_0103: [102, "Hot start", "The app is in the background", "1. Come back to it", "Almost instant (reference: under 1.5 seconds)"],
    PST_0104: [102, "Content shows early during startup", "Slow network", "1. Open the app", "Useful content (saved data, skeleton) shows before the new data arrives; the startup screen does not stay for long"],
    PST_0105: [102, "Startup on a low-end device", "A low-end device", "1. Do a cold start", "Not over the threshold for low-end devices (set by the project)"],
    PST_0201: [102, "First page load on a slow network", "A clean browser, with the network limited to slow 4G speed", "1. Open the page, measure until it can be used", "Below the threshold; there is a loading screen that shows progress"],
    PST_0202: [102, "Page reload with a cache", "The page was opened before", "1. Reload it", "Clearly faster than the first time"],
    PST_0203: [102, "Page load after a new version is deployed", "A new version has just been deployed", "1. Open the page", "The new parts load, the time is close to that of the first load, and there is no error"],
    PSC_0101: [103, "Normal screens open quickly", "A list / details screen", "1. Open it, measure until the content shows", "Below the project's threshold (reference: the screen layout shows at once, the content in under 1–2 seconds on a good network)"],
    PSC_0102: [103, "Heavy screens have a loading indicator", "A map, 3D, video or editor screen", "1. Open it", "The app switches to the screen at once, with a loading indicator; the time until it can be used is below the project's threshold"],
    PSC_0103: [103, "Reopening a screen is faster than the first time", "The screen was opened before", "1. Reopen it", "Faster (the cache is used)"],
    PSC_0104: [103, "Switching tabs without waiting", "A tab bar", "1. Switch back and forth between the tabs", "The app responds at once, with no hitch"],
    PSC_0105: [103, "A screen with animations does not stutter the first time it opens", "The first run after installing", "1. Open a screen with animations", "No clear hitch the first time (stutter caused by shader compilation)"],
    PSC_0106: [103, "Web: opening a screen in a lazy-loaded bundle", "Web, the screen is in a lazy-loaded bundle", "1. Open the screen for the first time", "There is a loading indicator; below the project's threshold"],
    PRS_0101: [104, "Measuring the tap delay on a low-end device", "A low-end device", "1. Tap the main buttons and record slow-motion video to measure", "Visual feedback is within the threshold"],
    PRS_0102: [104, "Typing is not delayed in a field with long text, formatting or suggestions", "A field with long content / formatting / instant suggestions", "1. Type fast", "The text keeps up with the typing and does not appear in chunks"],
    PRS_0103: [104, "Play / pause, on / off respond at once", "A player, a switch", "1. Tap it", "The state changes at once"],
    PRS_0104: [104, "Web: the INP metric", "Web", "1. Measure INP on the main flow", "Under 200 ms"],
    PRS_0201: [104, "Heavy processing runs in the background", "Compressing images, decrypting messages or files, reading a large file", "1. Start it 2. Try to scroll and tap while waiting", "The UI is still smooth and can be tapped"],
    PRS_0202: [104, "No ANR / hang warnings", "Android vitals / Xcode Organizer", "1. Look at the hang report of the previous version", "No new hangs on the screens of the main flow"],
    PRS_0203: [104, "The press effect is not delayed when the list is heavy", "A list with many images", "1. Tap an item", "The press effect appears at once"],
    PLD_0101: [105, "First page of a list on a good network", "Good Wi-Fi", "1. Open the list, measure the time until the data shows", "Below the project's threshold"],
    PLD_0102: [105, "First page of a list on a slow network", "The network is limited to 3G-like speed", "1. Open the list", "Below the threshold for slow networks; there is a loading indicator"],
    PLD_0103: [105, "Response time of the main API calls", "A measuring tool (DEV)", "1. Measure the response time of each API in the main flow", "Below the project's threshold (e.g. p95)"],
    PLD_0104: [105, "No unnecessary API calls", "A tool that shows requests", "1. Open a screen", "The same API is not called several times, and no unused API is called"],
    PLD_0201: [105, "Images are loaded in a suitable size", "A list with images", "1. Look at the size of the downloaded images", "Thumbnails for the list, large images only when viewing the details"],
    PLD_0202: [105, "Loading more does not cause a hitch", "A list with several pages", "1. Keep scrolling to the end", "The next page loads before the user reaches the end (as designed), and scrolling does not hitch"],
    PLD_0203: [105, "Parallel loads do not block each other", "A screen with several blocks that load separately", "1. Open the screen", "Each block shows as soon as it is ready, without waiting for the slowest block"],
    PPR_0101: [106, "Compressing / resizing many images before sending", "The maximum number of images is selected, in high resolution", "1. Send them, measure the processing time", "Below the project's threshold; progress is shown"],
    PPR_0102: [106, "Processing a video before sending", "A video whose length is close to the limit", "1. Send it", "Below the threshold; progress is shown; it can be canceled"],
    PPR_0103: [106, "Encrypting / decrypting messages and files", "End-to-end encrypted messages / files", "1. Open a long conversation, a large file", "Decrypting does not make the UI hitch, and the time is acceptable"],
    PPR_0104: [106, "Web: processing in the browser", "Web, a low-end computer", "1. Run a heavy processing task", "The tab does not hang"],
    PPR_0201: [106, "Exporting a large report / file", "A lot of data (DEV)", "1. Export it, measure the time", "Below the threshold; if it takes too long, it runs in the background and a message shows when it is done"],
    PPR_0202: [106, "Importing a large file", "A file with many rows", "1. Import it, measure the time", "Below the threshold; progress is shown"],
    PPR_0203: [106, "A long-running server task has the correct timeout", "A task that takes a long time to process (generating music, converting formats)", "1. Send the request", "A processing state and an estimated time are shown; the app does not time out too early"],
    PSM_0101: [107, "Scrolling a list with images and video", "A feed / library list", "1. Scroll fast and measure the frames", "The share of slow frames is low, no visible stutter"],
    PSM_0102: [107, "Scrolling on a low-end device", "A low-end device", "1. Scroll the main list", "Usable, little stutter"],
    PSM_0103: [107, "120 Hz screen", "A ProMotion / 120 Hz device", "1. Scroll", "It runs at the high refresh rate and is not locked at 60 Hz unexpectedly"],
    PSM_0104: [107, "Scrolling on the web", "Web, a mid-range computer", "1. Scroll a long page", "Smooth, no hitch when images load"],
    PSM_0201: [107, "Smooth screen transitions and dialog opening", "A profile build", "1. Measure the frames during screen transitions and when a dialog opens", "No frozen frames (over 700 ms)"],
    PSM_0202: [107, "3D scenes, maps, video", "A screen with heavy graphics", "1. Use it for 2 minutes and measure the frames", "Reaches the target frame rate of the design (e.g. 30 / 60)"],
    PSM_0203: [107, "Animations do not stutter the first time", "The first run after installing", "1. Run the animations", "No hitch (stutter caused by shader compilation)"],
    PME_0101: [108, "Baseline memory after startup", "The app has just been opened and is on the main screen", "1. Measure the memory", "Below the project's threshold"],
    PME_0102: [108, "Peak memory when viewing many large images", "A gallery / row of high-resolution images", "1. Browse through 50 images and measure", "The threshold is not exceeded; images are decoded at the size they are shown"],
    PME_0103: [108, "Peak memory during video playback and video calls", "A video / call screen", "1. Play a video for 5 minutes and measure 2. Make a video call for 5 minutes and measure", "Stable, does not increase gradually"],
    PME_0104: [108, "Memory is released when leaving a heavy screen", "A heavy screen has been opened", "1. Leave the screen 2. Measure again", "Memory goes down to near the previous level"],
    PME_0201: [108, "Memory does not keep growing when a screen is opened / closed 20 times", "Any screen", "1. Measure before 2. Open / close it 20 times 3. Measure after (after garbage collection)", "No significant accumulated growth"],
    PME_0202: [108, "Animations, timers and connections stop when you leave the screen", "A screen with a looping animation, a timer, a real-time connection", "1. Leave the screen 2. Check whether they are still running", "They have stopped, and no objects are kept in memory"],
    PME_0203: [108, "Web: a tab that stays open for a long time", "The web app has been open for 1 hour, with normal use", "1. Measure the memory of the tab", "It does not keep growing"],
    PCP_0101: [109, "A static screen uses almost no CPU", "The app is left alone on a screen with no animation", "1. Measure CPU usage for 1 minute", "Close to 0; there is no loop that keeps rebuilding the UI"],
    PCP_0102: [109, "The app uses no CPU in the background", "The app is in the background and is not playing anything", "1. Measure CPU usage", "Close to 0 (except for background tasks that are part of the design)"],
    PCP_0103: [109, "Web: a hidden tab does no heavy work", "The web tab is in the background", "1. Measure CPU usage", "Animations and polling connections are reduced / stopped"],
    PCP_0201: [109, "A heavy feature for 15 minutes", "A 3D scene, a video call, recording / processing video", "1. Use it nonstop for 15 minutes", "The device does not get too hot; the operating system does not noticeably reduce its performance"],
    PCP_0202: [109, "Scrolling a list nonstop", "A long list", "1. Scroll nonstop for 2 minutes and measure", "CPU usage is at a reasonable level and does not keep increasing"],
    PCP_0203: [109, "The app reduces its load when the device is hot (if designed)", "The device is hot", "1. Use a heavy feature", "The quality / frame rate goes down as designed instead of the app hanging"],
    PBT_0101: [110, "The app in the background for 1 hour", "Signed in, the app is in the background", "1. Leave it for 1 hour 2. Look at the app's battery usage in the settings", "Very little drain; the app is not at the top of the battery usage list"],
    PBT_0102: [110, "Using the main features for 30 minutes", "A full battery", "1. Use the main flow for 30 minutes", "The drain is acceptable, about the same as in similar apps"],
    PBT_0103: [110, "Heavy features (video call, 3D)", "A full battery", "1. Use the feature for 15 minutes", "The drain is acceptable; the device does not get too hot (related: PCP-0201)"],
    PBT_0201: [110, "The screen is not kept on when it is not needed", "You have left a screen that needs the display to stay on", "1. Leave the device alone", "The display turns off by itself according to the device settings"],
    PBT_0202: [110, "GPS, camera and microphone turn off when you leave", "The location / camera / microphone has been used", "1. Leave the feature 2. Look at the system icons", "The light / icon that shows they are in use is off"],
    PBT_0203: [110, "The device is not woken up all the time", "An app with background sync", "1. Look at the number of wakeups / background tasks", "Within the limits of the operating system"],
    PNW_0101: [111, "Data used in a normal session", "The data statistics of the app have been reset", "1. Use the main flow for 15 minutes 2. Look at the data used", "Within the level set by the project"],
    PNW_0102: [111, "What the app already has is not downloaded again", "A screen and images have been viewed", "1. Go back to the screen 2. Look at the network requests", "The cache is used; not everything is downloaded again"],
    PNW_0103: [111, "Videos do not autoplay on a mobile network (if designed)", "A mobile network, an autoplay setting", "1. Scroll past a video", "As set in the settings (no autoplay / low-quality playback)"],
    PNW_0104: [111, "No repeated network calls in the background", "The app is in the background", "1. Watch the network requests for 10 minutes", "No continuous polling other than what is designed"],
    PNW_0105: [111, "Retries after an error back off", "The server fails for a long time", "1. Watch how often it retries", "The gaps get longer and longer, up to a maximum; the server is not flooded"],
    PNW_0106: [111, "Downloaded and uploaded data is compressed", "A tool that shows requests", "1. Look at the compression headers and the size of uploaded images", "Text data is compressed; uploaded images are compressed as designed"],
    PLT_0101: [112, "Normal load with the expected number of users", "A script of the main flow, the expected number of concurrent users", "1. Run it for 15 minutes", "The p95 response time is below the threshold, no errors"],
    PLT_0102: [112, "A sudden spike in load", "The load grows many times over within a few seconds (an event, a mass notification)", "1. Run it", "The server does not crash; it goes back to normal after the spike"],
    PLT_0103: [112, "Finding the limit (overload)", "The load increases gradually", "1. Run until there are errors", "The threshold is known; when overloaded, the server rejects requests in a controlled way (429 / 503), and no data is damaged"],
    PLT_0104: [112, "Many users write to the same data at the same time", "Many users like / comment on / sign up for the same item", "1. Run them at the same time", "The counters and the data are correct, with no duplicates and nothing lost"],
    PLT_0201: [112, "The server returns 429 / 503", "The DEV server simulates overload", "1. Use the app", "A message says that the server is busy and to try again later (Retry-After is respected if it is present); the app does not retry in rapid succession"],
    PLT_0202: [112, "Real-time connection with many users", "A crowded chat room / live stream (DEV)", "1. Join and send messages", "All messages arrive, and the delay is acceptable"],
    PSK_0101: [113, "Using the app nonstop for 1 hour", "A real device", "1. Use the main flows nonstop for 1 hour", "It does not get slower over time, no crash; memory is stable"],
    PSK_0102: [113, "Leaving the app open all day", "A tablet / web page that is left open (a display screen, a device at a counter)", "1. Leave it open for 8 hours and use it now and then", "The real-time connection is still alive / reconnects by itself; the session is refreshed correctly; the UI does not freeze"],
    PSK_0103: [113, "Background playback for many hours", "A long playlist is playing", "1. Play for 3 hours", "It does not stop abnormally, no memory leak"],
    PSK_0201: [113, "Normal load for many hours", "A DEV / staging server, a normal level of load", "1. Run for 4–8 hours", "The response time does not keep increasing; memory and database connections are stable"],
    PSK_0202: [113, "Periodic tasks running for many days", "Scheduled tasks (paying out money, reminders, data cleanup)", "1. Watch many cycles", "Each cycle runs exactly once; none is skipped, none is repeated"],
    PSZ_0101: [114, "Download size on the store", "A release build", "1. Look at the download size (App Store Connect, Play Console)", "Within the project's target"],
    PSZ_0102: [114, "No unusual growth between two versions", "The new version and the previous version", "1. Compare the sizes", "Any increase has a reason (a new feature); an unusually large increase is reviewed (unnecessary resources, unnecessary libraries)"],
    PSZ_0103: [114, "Size of the web build", "The web version", "1. Look at the total size of the first load (compressed)", "Within the target; parts that are rarely used are lazy-loaded"],
    PSZ_0104: [114, "Resources have the right size", "The app package", "1. Go through the images, fonts and sounds in the package", "No resource is too large / unused"],
    PSZ_0201: [114, "The size of the app is shown correctly", "The storage management screen in the app", "1. Compare it with the size that the operating system reports", "Approximately the same"],
    PSZ_0202: [114, "Cache size after many days of use", "The app has been used for many days, and many photos / videos have been viewed", "1. Watch the size over time", "It does not keep growing; it can be cleared"],
    PSZ_0203: [114, "Temporary files are cleaned up", "Photos, videos, audio recordings have been sent", "1. Look at the temporary folder (test build)", "Temporary files are deleted after sending"],
};
/** The checklist of each component: [file of docs/testcase/components, ...codes] */
const CHECKLISTS = {
    button: ["button.md", "ITA-0101", "ITA-0102", "ITA-0103", "ITA-0104", "ITA-0301", "ITA-0302", "UST-0405", "ITA-0201", "ITA-0202", "ITA-0204", "ITA-0401", "ITA-0403", "ISC-0701", "IKB-0403", "ISG-0203", "UFB-0103", "IDB-0301", "IRP-0101", "IRP-0102", "IRP-0103", "IRP-0301", "IRP-0107", "UST-0106", "ITA-0502", "UST-0201", "ITA-0501", "UST-0203", "DNL-0106", "IFC-0403", "UTX-0104", "UTX-0203", "UIC-0502", "UAC-0301", "UST-0101", "UCO-0102", "UAC-0401", "UAC-0402", "UST-0501", "UST-0502", "UAC-0101", "UAC-0102", "UST-0204", "IFC-0102", "IFC-0205", "IHW-0302", "UST-0103", "IPT-0302", "IPT-0303"],
    checkbox: ["checkbox.md", "IIP-0601", "ITA-0102", "ITA-0201", "ITA-0202", "ITA-0303", "IRP-0401", "UST-0405", "FIN-0201", "FIN-0202", "UST-0303", "UST-0403", "DCV-0203", "DNL-0101", "UST-0101", "UST-0301", "UST-0201", "ITA-0501", "UST-0105", "UTX-0201", "UAC-0402", "UST-0501", "UAC-0301", "UAC-0101", "UAC-0102", "UAC-0103", "UST-0204", "IFC-0102", "IFC-0205", "IHW-0302", "UST-0103"],
    dialog: ["dialog.md", "UDG-0101", "UDG-0102", "UDG-0104", "IFC-0301", "IKB-0501", "PSM-0201", "UDG-0201", "UDG-0202", "UDG-0203", "UDG-0205", "UDG-0702", "UDG-0706", "UDG-0708", "UDG-0709", "IFC-0302", "IFC-0303", "RRP-0102", "UDG-0302", "UDG-0303", "UDG-0301", "UDG-0304", "UDG-0204", "IRP-0101", "RER-0202", "UDG-0602", "UDG-0601", "UDG-0603", "UDG-0604", "UDG-0605", "UCO-0201", "UAC-0401", "UAC-0202", "UAC-0205", "IFC-0203", "UAC-0601"],
    icon: ["icon.md", "UIC-0401", "UIC-0402", "UIC-0403", "ULY-0102", "USZ-0204", "UCO-0102", "UIC-0501", "UIC-0504", "UAC-0403", "UIC-0503", "UMN-0204", "USZ-0302", "CDP-0101"],
    image: ["image.md", "UIC-0101", "UIC-0102", "UIC-0103", "UIC-0104", "UIC-0105", "USZ-0104", "UIC-0201", "ULD-0202", "UIC-0205", "UIC-0202", "UIC-0204", "DCH-0104", "DCH-0105", "UIC-0301", "UIC-0302", "UIC-0303", "UIC-0501", "USZ-0304", "UIC-0503", "PLD-0201", "PME-0102"],
    input: ["input.md", "IFC-0101", "IIP-0101", "IIP-0102", "IIP-0103", "IKB-1001", "DUC-0201", "PRS-0102", "IIP-0201", "IIP-0202", "IIP-0203", "IIP-0204", "DBV-0101", "DBV-0103", "DBV-0104", "DBV-0105", "DNL-0101", "DNL-0102", "DNL-0104", "DVL-0101", "DVL-0104", "DVL-0202", "DVL-0204", "DVL-0301", "DVL-0302", "DVL-0303", "DVL-0305", "UER-0102", "UER-0103", "ICP-0101", "ICP-0104", "ICP-0201", "ICP-0203", "ICP-0303", "ICP-0306", "IIP-0106", "IFC-0503", "RRS-0201", "UST-0101", "UST-0105", "IIP-0802", "IIP-0804", "UTX-0302", "IIP-0805", "UAC-0402", "UST-0501", "UAC-0301", "UAC-0104", "IFC-0102", "IFC-0201", "IFC-0202", "IFC-0203"],
    keyboard: ["keyboard.md", "IKB-0101", "IKB-0102", "IKB-0103", "IKB-0104", "IKB-0107", "IKB-0109", "IKB-0110", "IKB-0201", "IKB-0202", "IKB-0203", "IKB-0204", "IKB-0205", "IKB-0206", "IKB-0208", "IKB-0807", "IKB-0808", "IKB-0909", "IKB-1201", "IKB-1202", "IKB-1203", "IKB-1204", "IKB-1205", "IKB-1206", "IKB-1207", "IKB-1208", "IKB-1209", "IKB-0401", "IKB-0402", "IKB-0403", "IKB-0406", "IKB-0407", "IKB-0408", "UER-0102", "UFB-0102", "IKB-0601", "IKB-0602", "IKB-0610", "IKB-0603", "IKB-0604", "IKB-0605", "IKB-0606", "IKB-0608", "IKB-0609", "IKB-0301", "IKB-0302", "IKB-0303", "IKB-0305", "IKB-0307", "IKB-0501", "IKB-0508", "IKB-0505", "IKB-0910", "IKB-0701", "IKB-0702", "IKB-0703", "IKB-0704", "IKB-0705", "IKB-0706", "IKB-0911", "IKB-1101", "IKB-1102", "IKB-1103", "IKB-1104", "IKB-1105", "IKB-1106", "IKB-1107", "IKB-1108", "IKB-1109", "IKB-1110", "IKB-0801", "IKB-0802", "IKB-0803", "IKB-0804", "IKB-0805", "IKB-0806", "IKB-0809", "IKB-1001", "IKB-1002", "IKB-1003", "CSY-0205", "IKB-1005", "IKB-1006", "IKB-0913", "IKB-1007", "CBR-0303"],
    list: ["list.md", "FLS-0101", "UEM-0101", "UEM-0103", "UEM-0301", "FPG-0101", "FPG-0102", "FPG-0103", "FPG-0104", "DLG-0101", "FLS-0102", "FLS-0103", "DDU-0204", "DNL-0201", "UTX-0201", "ULY-0102", "ULD-0101", "UEM-0104", "UER-0201", "RNW-0101", "ULD-0501", "ISC-0503", "ISC-0504", "ULD-0204", "DDU-0201", "FPG-0105", "FPG-0302", "ISC-0501", "ISC-0502", "DDU-0202", "ISC-0404", "UST-0404", "ITA-0101", "ITA-0102", "ITA-0303", "ITA-0403", "ITA-0503", "IRP-0102", "ISC-0401", "UST-0402", "PSM-0101", "PLD-0101", "PLD-0202", "PRS-0203", "UIC-0304", "ISC-0101", "URE-0104", "UAC-0301", "UST-0501", "UAC-0101", "UAC-0201"],
    progress: ["progress.md", "ULD-0101", "ULD-0102", "ULD-0103", "ULY-0104", "ULD-0501", "ULD-0402", "ULD-0503", "RER-0201", "RER-0202", "ULD-0401", "ULD-0403", "ITA-0502", "RNW-0302", "RNW-0402", "UCO-0101", "UAC-0402", "UCO-0201", "UAN-0202", "UAC-0601", "ULD-0104"],
    radio: ["radio.md", "IIP-0602", "UST-0302", "ITA-0102", "ITA-0201", "ITA-0202", "ITA-0303", "UST-0405", "FIN-0201", "UST-0303", "UST-0403", "DNL-0101", "DVL-0404", "UST-0101", "UST-0301", "UST-0201", "ITA-0501", "UST-0105", "UTX-0201", "UAC-0402", "UST-0501", "UAC-0301", "UAC-0101", "UAC-0102", "UAC-0103", "UAC-0201", "UST-0204", "IFC-0102", "IFC-0205", "IHW-0302", "IHW-0304", "UST-0103"],
    scrollView: ["scroll_view.md", "ISC-0101", "ISC-0102", "ISC-0701", "ISC-0702", "ISC-0703", "ULY-0202", "ULY-0302", "ISC-0201", "ISC-0202", "ISC-0203", "ISC-0204", "ITA-0303", "PSM-0102", "ISC-0301", "ISC-0302", "ISC-0304", "ISC-0603", "ISC-0401", "ISC-0405", "ULY-0104", "IKB-0401", "IKB-0402", "IKB-0403", "IPT-0101", "IPT-0102", "IPT-0105", "ISC-0601", "ISC-0602", "UAC-0201"],
    select: ["select.md", "ITA-0101", "IIP-0502", "IRP-0403", "UMN-0105", "IKB-0205", "IFC-0303", "IIP-0501", "IIP-0506", "IPT-0104", "IIP-0503", "DLG-0103", "IIP-0505", "UST-0302", "FIN-0201", "DNL-0101", "DNL-0301", "UST-0303", "UST-0101", "UTX-0201", "UST-0301", "IIP-0802", "UST-0105", "UMN-0103", "UAC-0402", "UST-0501", "UAC-0301", "UAC-0101", "UAC-0102", "UAC-0103", "UAC-0202", "IFC-0102", "IFC-0205", "IHW-0302", "IHW-0304", "UST-0103"],
    slider: ["slider.md", "IIP-0604", "IIP-0605", "ITA-0201", "ISC-0304", "ISW-0303", "PRS-0103", "FIN-0201", "DBV-0201", "DCV-0103", "UST-0403", "UST-0101", "UST-0201", "ITA-0501", "UAC-0402", "UST-0501", "UAC-0301", "UAC-0502", "UAC-0101", "IIP-0606", "IFC-0102", "IHW-0304", "UST-0103"],
    toggle: ["switch.md", "IIP-0601", "IIP-0603", "ITA-0201", "ITA-0303", "IDB-0302", "IRP-0401", "PRS-0103", "FIN-0201", "FIN-0202", "UST-0401", "UST-0303", "UST-0404", "FST-0101", "FST-0105", "FST-0104", "FST-0201", "UST-0101", "UST-0301", "UST-0201", "ITA-0501", "UTX-0201", "UAC-0402", "UST-0501", "UAC-0301", "UAC-0101", "UAC-0102", "UAC-0103", "IIP-0606", "UST-0204", "IFC-0102", "IFC-0205", "IHW-0302", "UST-0103"],
    text: ["text.md", "UTX-0101", "UTX-0102", "UTX-0103", "UTX-0105", "UTX-0201", "UTX-0202", "UTX-0204", "UTX-0205", "USZ-0301", "UTX-0301", "UTY-0101", "UTY-0102", "UTY-0103", "UTY-0201", "UTY-0202", "UTY-0203", "DUC-0101", "DUC-0201", "DUC-0202", "SIV-0101", "UTX-0401", "UTX-0403", "UTX-0501", "UTX-0503", "UCO-0101", "UCO-0201", "UAC-0401", "UTY-0104", "UAC-0301", "UAC-0302", "UAC-0304", "UAC-0102", "UAC-0201", "UTY-0301", "UTY-0302", "UTY-0303"],
};
/** Where this package lives: the link of BIST Editor and of the help texts */
export const REPO_URL = 'https://github.com/tatthangnt2/flutter_bist';
/**
 * Version of the BIST JSON format, at the root of a script file: `"bist": "1.0"`.
 * Not the version of flutter_bist, nor the one of BIST Editor. A new minor only adds things, a new major changes what is
 * there: every 1.x is read (a newer minor with a warning), another major is refused.
 *
 * What is written: 1.0, so that apps not updated yet read the file, and 1.1 when a unit has `needs`, an `expect` checks
 * how a widget looks, or the script has languages, sizes, texts of the app ([formatFor]).
 */
export const FORMAT = '1.0';
/** The newest format this version reads and writes – same as `kBistFormat` in the Dart model */
export const NEWEST_FORMAT = '1.1';
/** The version to write in [json]: the lowest one that has everything it uses */
export function formatFor(json) {
    const uses = (u) => !!u && typeof u === 'object' && (u.needs != null || u.sizes != null || u.locales != null || u.texts != null || ['pre', 'units', 'after'].some((k) => Array.isArray(u[k]) && u[k].some(uses)));
    return uses(json) || usesNewStep(json) ? NEWEST_FORMAT : FORMAT;
}
/** Conditions of expect / notExpect on how a widget looks – same as `kLookKeys` in the Dart model */
export const LOOK_KEYS = ['color', 'background', 'contrast', 'font', 'fontSize', 'fontWeight', 'width', 'height', 'minWidth', 'minHeight', 'minGap', 'gapTo', 'clipped', 'ellipsis', 'keyboard', 'aboveKeyboard'];
/** Commands only format 1.1 has */
const NEW_COMMANDS = ['toBackground', 'touchDown', 'touchMove', 'touchUp', 'if', 'compare', 'and', 'or', 'not'];
/** A step only format 1.1 has: a look condition, one of `NEW_COMMANDS`, a `mockApi` turned off */
function usesNewStep(v) {
    if (Array.isArray(v))
        return v.some(usesNewStep);
    if (!v || typeof v !== 'object')
        return false;
    const o = v;
    if (typeof o.cmd === 'string' && o.cmd.endsWith('xpect') && LOOK_KEYS.some((k) => o[k] != null))
        return true;
    if (NEW_COMMANDS.includes(o.cmd) || (o.cmd === 'mockApi' && o.enable === false))
        return true;
    return ['steps', 'else', 'pre', 'after', 'onError', 'condition', 'conditions', 'units'].some((k) => usesNewStep(o[k]));
}
/** `schema` of files written before `"bist"` (the same format as 1.0) – still read, never written */
export const SCHEMA = 5;
/** Schema of the old format (root BistSuite / BistSequence) – still read, converted by `migrate` */
export const OLD_SCHEMA = 4;
/** Platforms of the `appIds` keys (`<platform>:<package>`) */
export const PLATFORMS = ['android', 'ios', 'web', 'macos', 'windows', 'linux'];
// ==== Types ====
/** Kind of widget for `type:` (`checkbox` also covers switches) */
export const WidgetType = { button: 'button', input: 'input', text: 'text', image: 'image', checkbox: 'checkbox', radio: 'radio', dropdown: 'dropdown' };
export const LogLevel = { debug: 'debug', info: 'info', warn: 'warn', error: 'error', damage: 'damage', success: 'success' };
export const SwipeDirection = { up: 'up', down: 'down', left: 'left', right: 'right' };
/** How `label` / `value` is compared: exact (default), contains, regular expression */
export const TextMatch = { exact: 'exact', contains: 'contains', regex: 'regex' };
const HTTP_METHODS = ['GET', 'POST', 'PUT', 'PATCH', 'DELETE'];
// ==== Command table (same as `_fields` in the Dart model) ====
const OPT = ['timeout', 'note', 'shot', 'onError'];
const FIND_KEYS = ['label', 'id', 'type', 'icon', 'route', 'inside', 'match'];
const FIELD_STATE = ['enabled', 'value', 'focused', 'obscured', 'maxLength', 'count', 'checked', 'selected', ...LOOK_KEYS];
const RESERVED_VARS = ['now', 'date', 'tc', 'i', 'data', 'env', 'arb'];
const STRING_KEYS = [
    'label', 'id', 'icon', 'route', 'inside', 'note', 'value', 'script', 'path', 'name', 'tag', 'start', 'end',
    'chars', 'format', 'url', 'key', 'message', 'yes', 'no', 'initial', 'hint', 'api',
];
/** Secret-looking keys / paths – getEnv, getLog refuse them */
export const SECRET_PATTERN = /token|password|passwd|secret|crypto|apikey|api_key|private|cookie|authorization|header|credential|mat_?khau/i;
/** Placeholders replaced at run time: `{{tc:group.field}}`, `{{env:key}}`, `{{data.key}}`, `{{arb.key}}`, `{{date:+1}}` (`dd/MM/yyyy`; other format: `{{date:+1|d}}`, `{{date|dd-MM-yyyy}}`), `{{now}}`, `{{i}}`, `{{variable}}` */
export const VALUE_PATTERN = /\{\{(tc:[^{}]+|env:[^{}]+|arb\.[^{}]+|data\.[A-Za-z0-9_.\-]+|date(?::[+-](?:\d+|[A-Za-z_][A-Za-z0-9_]*))?(?:\|[dMy/.\- ]+)?|[A-Za-z_][A-Za-z0-9_]*)\}\}/g;
const FIELDS = {
    // tap, input
    tap: { main: [], extra: [], find: true },
    tapLong: { main: [], extra: [], find: true },
    tapDouble: { main: [], extra: [], find: true },
    hover: { main: [], extra: [], find: true },
    touchDown: { main: [], extra: [], find: true },
    touchMove: { main: [], extra: ['dx', 'dy'], find: true },
    touchUp: { main: [], extra: [], find: false },
    input: { main: ['value'], extra: [], find: true },
    inputDate: { main: ['value'], extra: [], find: true },
    inputDateRange: { main: ['start', 'end'], extra: [], find: true },
    pickFile: { main: ['url'], extra: ['name'], find: false },
    // check
    expect: { main: [], extra: FIELD_STATE, find: true },
    notExpect: { main: [], extra: FIELD_STATE, find: true },
    compare: { main: ['left', 'op', 'right'], extra: [], find: false },
    and: { main: ['conditions'], extra: [], find: false },
    or: { main: ['conditions'], extra: [], find: false },
    not: { main: ['condition'], extra: [], find: false },
    // navigate, scroll, wait
    back: { main: [], extra: [], find: false },
    swipe: { main: ['direction'], extra: [], find: true },
    wait: { main: ['ms'], extra: [], find: false },
    toBackground: { main: ['ms'], extra: [], find: false },
    runTest: { main: ['script'], extra: [], find: false },
    // loops, generated data
    loop: { main: ['from', 'to', 'steps'], extra: [], find: false },
    loopWhile: { main: ['condition', 'steps'], extra: ['max'], find: false },
    if: { main: ['condition', 'steps'], extra: ['else'], find: false },
    randInt: { main: ['name', 'min', 'max'], extra: ['format'], find: false },
    randText: { main: ['name', 'minLength', 'maxLength'], extra: ['chars', 'format'], find: false },
    // read values
    getText: { main: ['name'], extra: [], find: true },
    getLog: { main: ['name', 'tag'], extra: ['path', 'level'], find: false },
    getEnv: { main: ['name', 'key'], extra: ['value'], find: false },
    // print, notify, ask the tester
    log: { main: ['message'], extra: [], find: false },
    toast: { main: ['message'], extra: [], find: false },
    confirm: { main: ['message'], extra: ['yes', 'no'], find: false },
    ask: { main: ['name', 'message'], extra: ['initial', 'hint'], find: false },
    // for developers
    nav: { main: ['path'], extra: [], find: false },
    server: { main: ['name'], extra: [], find: false },
    locale: { main: ['value'], extra: [], find: false },
    toggle: { main: ['id', 'on'], extra: [], find: false },
    // save what is on screen (snapshot lines) next to the screenshots, for bug reports
    snapshot: { main: [], extra: [], find: false },
    expectLog: { main: ['tag'], extra: ['level', 'since'], find: false },
    // mock server (removed automatically when the run ends)
    mockApi: { main: ['api'], extra: ['status', 'body', 'delay', 'times', 'method', 'keep', 'enable'], find: false },
    offline: { main: [], extra: ['on', 'keep'], find: false },
    resetApi: { main: [], extra: [], find: false },
    // frame timing
    perf: { main: ['mode'], extra: ['budgetMs', 'maxSlowPercent', 'maxP90Ms'], find: false },
};
export const COMMANDS = Object.keys(FIELDS);
const isInt = (v) => typeof v === 'number' && Number.isInteger(v);
const isRatioOk = (v) => typeof v === 'string';
function validateLook(st, p, e) {
    const num = (v) => typeof v === 'number' && Number.isFinite(v);
    for (const k of ['color', 'background']) {
        const v = st[k];
        if (v != null && !(typeof v === 'string' && (v.includes('{{') || /^#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$/.test(v))))
            e.push(`${p}: ${k} must be a colour like "#1A73E8"`);
    }
    for (const k of ['font', 'gapTo'])
        if (st[k] != null && (typeof st[k] !== 'string' || st[k] === ''))
            e.push(`${p}: ${k} must be a string that is not empty`);
    for (const k of ['fontSize', 'width', 'height', 'minWidth', 'minHeight', 'minGap']) {
        const v = st[k];
        if (v != null && !(num(v) && v >= 0))
            e.push(`${p}: ${k} must be a number ≥ 0`);
    }
    for (const k of ['clipped', 'ellipsis', 'keyboard', 'aboveKeyboard'])
        if (st[k] != null && typeof st[k] !== 'boolean')
            e.push(`${p}: ${k} must be true / false`);
    if (st.aboveKeyboard === true && st.keyboard === false)
        e.push(`${p}: aboveKeyboard needs the keyboard open`);
    if (st.contrast != null && !(num(st.contrast) && st.contrast >= 1 && st.contrast <= 21))
        e.push(`${p}: contrast must be 1..21, e.g. 4.5`);
    if (st.fontWeight != null && !(isInt(st.fontWeight) && st.fontWeight >= 100 && st.fontWeight <= 900))
        e.push(`${p}: fontWeight must be 100..900`);
    if ((st.minGap == null) !== (st.gapTo == null))
        e.push(`${p}: minGap and gapTo go together (gapTo: the id of the other widget)`);
}
/** Operators of the command `compare` – same as `kCompareOps` in the Dart model */
export const COMPARE_OPS = ['==', '!=', '>', '>=', '<', '<='];
const CONDITIONS = ['expect', 'notExpect', 'compare', 'and', 'or', 'not'];
const isCondition = (c) => !!c && typeof c === 'object' && CONDITIONS.includes(c.cmd);
function validateCompare(st, p, e) {
    const op = st.op, known = COMPARE_OPS.includes(op);
    if (st.op != null && !known)
        e.push(`${p}: op must be ${COMPARE_OPS.join(' | ')}`);
    for (const k of ['left', 'right']) {
        const v = st[k];
        if (v === undefined || v === null)
            continue;
        if (!['string', 'number', 'boolean'].includes(typeof v))
            e.push(`${p}: ${k} must be a text, a number or true | false`);
        else if (known && (op === '==' || op === '!=') && typeof st[k === 'left' ? 'right' : 'left'] === 'boolean' && typeof v !== 'boolean' && !(typeof v === 'string' && (v.includes('{{') || /^\s*(true|false)?\s*$/i.test(v))))
            e.push(`${p}: "${v}" is not true or false`);
        else if (known && op !== '==' && op !== '!=' && typeof v !== 'number' && !(typeof v === 'string' && (v.includes('{{') || /^[+-]?\d+(\.\d+)?$/.test(v.trim()))))
            e.push(`${p}: ${op} compares numbers, ${k} "${v}" is not one`);
    }
}
function validateStep(raw, p, nested, e) {
    if (raw === null || typeof raw !== 'object' || Array.isArray(raw) || !(raw.cmd in FIELDS)) {
        e.push(`${p}: unknown command – available: ${COMMANDS.join(', ')}`);
        return;
    }
    const st = raw;
    const cmd = st.cmd;
    const f = FIELDS[cmd];
    const allowed = [...f.main, ...f.extra, ...(f.find ? FIND_KEYS : []), ...OPT];
    for (const k of Object.keys(st)) {
        if (k !== 'cmd' && !allowed.includes(k))
            e.push(`${p}: ${cmd} has no parameter "${k}" (allowed: ${allowed.join(', ')})`);
    }
    for (const k of f.main)
        if (st[k] === undefined || st[k] === null)
            e.push(`${p}: ${cmd} is missing "${k}"`);
    for (const k of STRING_KEYS) {
        const v = st[k];
        if (v !== undefined && v !== null && typeof v !== 'string')
            e.push(`${p}: ${k} must be a string`);
        if (v === '' && k !== 'value')
            e.push(`${p}: ${k} must not be empty`);
    }
    const hasTarget = ['label', 'id', 'icon', 'type'].some((k) => st[k] != null);
    if (['tap', 'tapLong', 'tapDouble', 'hover', 'touchDown'].includes(cmd) && !hasTarget)
        e.push(`${p}: ${cmd} needs at least one of label, id, icon, type`);
    if (cmd === 'touchMove') {
        for (const k of ['dx', 'dy'])
            if (st[k] != null && typeof st[k] !== 'number')
                e.push(`${p}: ${k} must be a number of logical pixels`);
        if (hasTarget === (st.dx != null || st.dy != null))
            e.push(`${p}: touchMove needs either a widget to leave (label, id, icon, type) or a distance (dx, dy)`);
    }
    if ((cmd === 'expect' || cmd === 'notExpect') && !hasTarget && st.route == null)
        e.push(`${p}: ${cmd} needs at least one of ${FIND_KEYS.join(', ')}`);
    for (const k of FIELD_STATE) {
        if (cmd.endsWith('xpect') && st[k] != null && !hasTarget)
            e.push(`${p}: ${k} needs a widget to check (label, id, icon, type)`);
    }
    for (const k of ['focused', 'obscured', 'enabled', 'shot', 'checked', 'selected', 'on', 'keep', 'enable'])
        if (st[k] != null && typeof st[k] !== 'boolean')
            e.push(`${p}: ${k} must be true | false`);
    if (cmd.endsWith('xpect'))
        validateLook(st, p, e);
    if (st.match != null) {
        if (!Object.values(TextMatch).includes(st.match))
            e.push(`${p}: match must be ${Object.values(TextMatch).join(' | ')}`);
        if (st.label == null && st.value == null && st.route == null && st.id == null)
            e.push(`${p}: match needs label, id, value or route`);
        if (st.match === 'regex') {
            for (const k of ['label', 'value', 'route', ...(st.label == null ? ['id'] : [])]) {
                const v = st[k];
                if (typeof v === 'string' && !v.includes('{{')) {
                    try {
                        new RegExp(v);
                    }
                    catch {
                        e.push(`${p}: ${k} is not a valid regex`);
                    }
                }
            }
        }
    }
    if (st.count != null && !(isInt(st.count) && st.count >= 0))
        e.push(`${p}: count must be an integer ≥ 0`);
    if (cmd === 'mockApi') {
        if (st.status != null && !(isInt(st.status) && st.status >= 100 && st.status <= 599))
            e.push(`${p}: status must be 100..599`);
        if (st.delay != null && !(isInt(st.delay) && st.delay >= 0))
            e.push(`${p}: delay must be a number of ms ≥ 0`);
        if (st.times != null && !(isInt(st.times) && st.times >= 1))
            e.push(`${p}: times must be ≥ 1`);
        if (st.method != null && !HTTP_METHODS.includes(st.method))
            e.push(`${p}: method must be ${HTTP_METHODS.join(' | ')}`);
        if (st.body != null && typeof st.body !== 'string' && typeof st.body !== 'object')
            e.push(`${p}: body must be JSON text, a JSON object or a list`);
    }
    if (st.since != null && !(st.since === 'case' || st.since === 'run' || (isInt(st.since) && st.since >= 1)))
        e.push(`${p}: since must be "case", "run" or a step number ≥ 1`);
    for (const k of ['from', 'to', 'min', 'max', 'minLength', 'maxLength'])
        if (st[k] != null && !isInt(st[k]))
            e.push(`${p}: ${k} must be an integer`);
    const mx = st.maxLength, mn = st.minLength;
    if ((isInt(mx) && mx < 0) || (isInt(mn) && (mn < 0 || (isInt(mx) && mn > mx))))
        e.push(`${p}: minLength ≤ maxLength, ≥ 0`);
    if (cmd === 'randInt' && isInt(st.min) && isInt(st.max) && st.min > st.max)
        e.push(`${p}: min ≤ max`);
    if (cmd === 'loopWhile' && isInt(st.max) && st.max < 1)
        e.push(`${p}: max ≥ 1`);
    if (cmd === 'loop' && isInt(st.from) && isInt(st.to) && Math.abs(st.to - st.from) > 200)
        e.push(`${p}: loop allows at most 200 iterations`);
    for (const k of ['key', 'path']) {
        if ((cmd === 'getEnv' || cmd === 'getLog') && typeof st[k] === 'string' && SECRET_PATTERN.test(st[k]))
            e.push(`${p}: secret values are not allowed (${k} "${st[k]}")`);
    }
    if (['randInt', 'randText', 'getText', 'getLog', 'getEnv', 'ask'].includes(cmd)) {
        const n = st.name;
        if (typeof n === 'string' && (!/^[A-Za-z_][A-Za-z0-9_]*$/.test(n) || RESERVED_VARS.includes(n))) {
            e.push(`${p}: variable name "${n}" may only contain letters, digits, _ and must not be ${RESERVED_VARS.join(', ')}`);
        }
    }
    if (cmd === 'locale' && typeof st.value === 'string' && !LOCALE.test(st.value) && !st.value.includes('{{'))
        e.push(`${p}: locale value must be a language code like vi, en or en-US`);
    if (cmd === 'pickFile' && typeof st.url === 'string' && !/^(https:\/\/|\{\{)/.test(st.url))
        e.push(`${p}: url must start with https://`);
    if (st.type != null && !Object.values(WidgetType).includes(st.type))
        e.push(`${p}: type must be ${Object.values(WidgetType).join(' | ')}`);
    if (st.direction != null && !Object.values(SwipeDirection).includes(st.direction))
        e.push(`${p}: swipe direction must be ${Object.values(SwipeDirection).join(' | ')}`);
    if (st.level != null && !Object.values(LogLevel).includes(st.level))
        e.push(`${p}: level must be ${Object.values(LogLevel).join(' | ')}`);
    if (st.timeout != null && !(isInt(st.timeout) && st.timeout > 0))
        e.push(`${p}: timeout must be a number of ms > 0`);
    if ((cmd === 'wait' || cmd === 'toBackground') && !(isInt(st.ms) && st.ms >= 0))
        e.push(`${p}: ${cmd} needs a number of ms ≥ 0`);
    if (cmd === 'compare')
        validateCompare(st, p, e);
    if (cmd === 'and' || cmd === 'or') {
        const list = st.conditions;
        if (!Array.isArray(list) || list.length < 2 || !list.every(isCondition))
            e.push(`${p}: ${cmd} needs at least 2 conditions: expect(...), notExpect(...), compare(...), and([...]), or([...]) or not(...)`);
        else
            list.forEach((c, j) => validateStep(c, `${p} conditions[${j + 1}]`, true, e));
    }
    if (cmd === 'if' && st.else != null) {
        if (!Array.isArray(st.else) || !st.else.length)
            e.push(`${p}: else must be a list with at least 1 action`);
        else
            st.else.forEach((s, j) => validateStep(s, `${p} else[${j + 1}]`, false, e));
    }
    if (cmd === 'loop' || cmd === 'loopWhile' || cmd === 'if') {
        const steps = st.steps;
        if (!Array.isArray(steps) || !steps.length)
            e.push(`${p}: ${cmd} needs steps (at least 1 action)`);
        else
            steps.forEach((s, j) => validateStep(s, `${p} steps[${j + 1}]`, false, e));
    }
    if (cmd === 'loopWhile' || cmd === 'if' || cmd === 'not') {
        const c = st.condition;
        if (!isCondition(c))
            e.push(`${p}: ${cmd} needs a condition: expect(...), notExpect(...), compare(...), and([...]), or([...]) or not(...)`);
        else
            validateStep(c, `${p} condition`, true, e);
    }
    const list = st.onError;
    // `onError: []` = no onError
    if (list != null && !(Array.isArray(list) && !list.length)) {
        if (nested)
            e.push(`${p}: commands inside onError cannot have their own onError (one level only)`);
        else if (!Array.isArray(list))
            e.push(`${p}: onError must be a list of commands, e.g. [nav('login')]`);
        else
            list.forEach((s, j) => validateStep(s, `${p} onError[${j + 1}]`, true, e));
    }
    void isRatioOk;
}
/** Keys of `data` / ids of `settings` */
export const DATA_KEY = /^[A-Za-z_][A-Za-z0-9_]*$/;
/** Language code of `locale`: `vi`, `en`, `en-US`, `zh-Hant-TW` (`_` is accepted for `-`) */
export const LOCALE = /^[A-Za-z]{2,3}([-_][A-Za-z0-9]{2,8})*$/;
const nameRule = (name) => `name "${name}" may only contain letters without accents, digits and _, and must not start with a digit`;
function validateData(data, where, e) {
    if (data == null)
        return;
    if (typeof data !== 'object' || Array.isArray(data))
        return void e.push(`${where}: data must be an object, e.g. {"customer": "BIST shop"}`);
    const look = (v) => {
        if (Array.isArray(v))
            return v.forEach(look);
        if (!v || typeof v !== 'object')
            return;
        for (const [k, x] of Object.entries(v)) {
            if (!DATA_KEY.test(k))
                e.push(`${where}: data ${nameRule(k)}`);
            look(x);
        }
    };
    look(data);
}
/** Screen sizes every script can use – same as `kBistSizes` in the Dart model */
export const BIST_SIZES = { phone: [390, 844], tablet: [820, 1180], desktop: [1280, 800] };
/** `fold=344x882` → its name and size; `phone` → the size it has here; null: not a size */
export function bistSize(v) {
    const m = typeof v === 'string' ? /^([A-Za-z_][A-Za-z0-9_]*)(?:=(\d{2,4})x(\d{2,4}))?$/.exec(v) : null;
    const own = m && (m[2] ? [+m[2], +m[3]] : BIST_SIZES[m[1]]);
    return own ? { name: m[1], width: own[0], height: own[1] } : null;
}
const sameLocale = (a, b) => a.replace(/_/g, '-').toLowerCase() === b.replace(/_/g, '-').toLowerCase();
/** `sizes` of a unit: names of those of the script ([known]) */
function validateSizes(c, where, e, known) {
    const v = c.sizes;
    if (v == null)
        return;
    if (c.type !== 'script' && !known) {
        if (!Array.isArray(v) || !v.length || v.some((x) => typeof x !== 'string' || !DATA_KEY.test(x)))
            e.push(`${where}: sizes must be a list like ['phone', 'desktop']`);
        return;
    }
    if (!Array.isArray(v) || !v.length)
        return void e.push(`${where}: sizes must be a list like ['phone', 'desktop']`);
    const seen = new Set();
    for (const x of v) {
        const name = typeof x === 'string' ? x.split('=')[0] : '';
        if (known ? !known.includes(x) : !bistSize(x))
            e.push(`${where}: size "${x}" ${known ? `is not one of the script: ${known.join(', ')}` : `must be ${Object.keys(BIST_SIZES).join(', ')}, or its own like fold=344x882`}`);
        if (seen.has(name))
            e.push(`${where}: size "${name}" is given twice`);
        seen.add(name);
    }
}
/** Fields every node has (the root script too) */
function validateCommon(c, where, e) {
    if (c.export != null && typeof c.export !== 'boolean')
        e.push(`${where}: export must be true | false`);
    if (c.manual != null && typeof c.manual !== 'string')
        e.push(`${where}: manual must be a string (the reason)`);
    if (c.writes != null && typeof c.writes !== 'boolean')
        e.push(`${where}: writes must be true | false`);
    if (c.locale != null && (typeof c.locale !== 'string' || !LOCALE.test(c.locale)))
        e.push(`${where}: locale must be a language code like vi, en or en-US`);
    if (c.tags != null && (!Array.isArray(c.tags) || c.tags.some((t) => typeof t !== 'string' || !/^[^\s,]+$/.test(t)))) {
        e.push(`${where}: tags must be a list of words without spaces or commas`);
    }
    if (c.needs != null && c.type !== 'script' && (!Array.isArray(c.needs) || c.needs.some((n) => typeof n !== 'string' || !n)))
        e.push(`${where}: needs must be a list of ids`);
    validateData(c.data, where, e);
}
/** `needs` of the units of a script: each id is a unit that ends before this one starts (so there is no loop) */
function validateNeeds(script, ids, e) {
    const ended = new Set(), offs = new Set();
    const visit = (raw, p, above, setup, off) => {
        if (!raw || typeof raw !== 'object')
            return;
        const u = raw, where = typeof u.name === 'string' ? `${p} "${u.name}"` : p;
        off ||= isOff(u);
        if (off && typeof u.id === 'string')
            offs.add(u.id);
        if (setup && u.needs != null && !off)
            e.push(`${where}: needs only works in units, not in the pre / after of the script`);
        if (!setup && !off && Array.isArray(u.needs))
            for (const n of u.needs) {
                if (typeof n !== 'string' || ended.has(n))
                    continue;
                e.push(`${where}: needs "${n}": ${n === u.id ? 'a unit can not need itself' : above.includes(n) ? 'the group it is in'
                    : offs.has(n) ? 'is left out of the app\'s JSON (export: false)' : ids.has(n) ? 'must be a unit placed before this one in units' : 'no unit with this id in the script'}`);
            }
        if (Array.isArray(u.units))
            u.units.forEach((x, i) => visit(x, `${p}.${i + 1}`, [...above, u.id], setup, off));
        if (!setup && !off && typeof u.id === 'string')
            ended.add(u.id);
    };
    for (const k of ['units', 'pre', 'after'])
        if (Array.isArray(script[k]))
            script[k].forEach((u, i) => visit(u, k === 'units' ? `${i + 1}` : `${k}${i + 1}`, [], k !== 'units', false));
}
/** Left out of the app's .json, with everything in it (`export: false`) */
export const isOff = (u) => !!u && typeof u === 'object' && u.export === false;
/**
 * The script as it goes into the app's .json: without the items that have `export: false`, the suites that hold nothing else,
 * and the field itself. null: nothing is left to export.
 */
export function bistForApp(json) {
    const unit = (u) => {
        if (!u || typeof u !== 'object' || Array.isArray(u))
            return u;
        if (isOff(u))
            return null;
        const { export: _on, ...o } = u;
        const lists = o.type === 'script' ? ['pre', 'units', 'after'] : ['units'];
        for (const k of lists) {
            const l = o[k];
            if (!Array.isArray(l) || !l.length)
                continue;
            const kept = l.map(unit).filter((x) => x !== null);
            if (k === 'units' && !kept.length)
                return null;
            if (kept.length)
                o[k] = kept;
            else
                delete o[k];
        }
        return o;
    };
    return unit(json);
}
/** [old]: the old format (schema 4) – minVersion / maxVersion allowed there (ignored, a warning) */
function validateCase(raw, p, ids, e, root = false, old = false) {
    if (raw === null || typeof raw !== 'object' || Array.isArray(raw)) {
        e.push(`${p}: must be a BistCase / BistSuite / BistSequence`);
        return;
    }
    const c = raw;
    const where = typeof c.name === 'string' ? `${p} "${c.name}"` : p;
    if (!['case', 'suite', 'sequence'].includes(c.type))
        e.push(`${where}: type must be case | suite | sequence`);
    if (typeof c.name !== 'string' || !c.name.trim())
        e.push(`${where}: name is required`);
    if (c.id != null) {
        if (typeof c.id !== 'string' || !/^[A-Za-z0-9._-]+$/.test(c.id))
            e.push(`${where}: id may only contain letters, digits, . _ -`);
        if (ids.has(String(c.id)))
            e.push(`${where}: id "${c.id}" is duplicated`);
        ids.add(String(c.id));
    }
    else if (root)
        e.push(`${where}: the root needs an id (same as the file name)`);
    validateCommon(c, where, e);
    if (!old)
        for (const k of ['minVersion', 'maxVersion'])
            if (c[k] != null)
                e.push(`${where}: ${k} was removed – put the app version in the script appIds, a condition in a pre unit`);
    const allowed = ['type', 'id', 'name', 'export', 'manual', 'writes', 'locale', 'sizes', 'tags', ...(root ? [] : ['needs']), 'data', 'pre', 'after', ...(root ? ['schema'] : []), c.type === 'case' ? 'steps' : 'units'];
    for (const k of Object.keys(c))
        if (!allowed.includes(k) && k !== 'minVersion' && k !== 'maxVersion')
            e.push(`${where}: unknown field "${k}"`);
    const actions = (k, required = false) => {
        const list = c[k];
        if (list == null) {
            if (required && c.manual == null)
                e.push(`${where}: ${k} needs at least 1 action`);
            return;
        }
        if (!Array.isArray(list))
            return void e.push(`${where}: ${k} must be a list of actions`);
        if (required && !list.length && c.manual == null)
            e.push(`${where}: ${k} needs at least 1 action`);
        list.forEach((s, i) => validateStep(s, `${where} ${k}[${i + 1}]`, false, e));
    };
    actions('pre');
    actions('after');
    if (c.type === 'case')
        actions('steps', true);
    else if (c.type === 'suite' || c.type === 'sequence') {
        const units = c.units;
        if (!Array.isArray(units) || !units.length)
            e.push(`${where}: units needs at least 1 item`);
        else
            units.forEach((x, i) => isOff(x) || validateCase(x, `${p}.${i + 1}`.replace('Root.', ''), ids, e, false, old));
    }
}
const SCRIPT_KEYS = ['bist', 'schema', 'type', 'id', 'name', 'export', 'appIds', 'publish', 'publishDate', 'createDate', 'lastModify', 'writes', 'locale', 'locales', 'sizes', 'texts', 'tags', 'data', 'settings', 'pre', 'after', 'units'];
const isDate = (v) => typeof v === 'string' && /^\d{4}-\d{2}-\d{2}([T ]\d{2}:\d{2}(:\d{2}(\.\d+)?)?(Z|[+-]\d{2}:?\d{2})?)?$/.test(v);
function validateSetting(raw, p, seen, e) {
    if (raw === null || typeof raw !== 'object' || Array.isArray(raw))
        return void e.push(`${p}: must be an object {"id", "label", "type", "default"}`);
    const s = raw;
    for (const k of Object.keys(s))
        if (!['id', 'label', 'type', 'default', 'options', 'hint'].includes(k))
            e.push(`${p}: unknown field "${k}"`);
    if (typeof s.id !== 'string' || !DATA_KEY.test(s.id))
        e.push(typeof s.id === 'string' ? `${p}: ${nameRule(s.id)}` : `${p}: id is missing`);
    else if (seen.has(s.id))
        e.push(`${p}: id "${s.id}" is duplicated`);
    else
        seen.add(s.id);
    if (typeof s.label !== 'string' || !s.label.trim())
        e.push(`${p}: label is required`);
    if (s.hint != null && typeof s.hint !== 'string')
        e.push(`${p}: hint must be text`);
    if (s.type === 'text') {
        if (typeof s.default !== 'string')
            e.push(`${p}: default must be text`);
    }
    else if (s.type === 'bool') {
        if (typeof s.default !== 'boolean')
            e.push(`${p}: default must be true | false`);
    }
    else if (s.type === 'choice') {
        const o = s.options;
        if (!Array.isArray(o) || !o.length || o.some((x) => typeof x !== 'string'))
            e.push(`${p}: options must be a list of texts`);
        else if (!o.includes(s.default))
            e.push(`${p}: default must be one of the options`);
    }
    else
        e.push(`${p}: type must be text | bool | choice`);
    if (s.type !== 'choice' && s.options != null)
        e.push(`${p}: options are only for type choice`);
}
function validateScript(c, ids, e) {
    const where = typeof c.name === 'string' ? `Script "${c.name}"` : 'Script';
    if (typeof c.name !== 'string' || !c.name.trim())
        e.push(`${where}: name is required`);
    if (c.id == null)
        e.push(`${where}: the script needs an id (same as the file name)`);
    else if (typeof c.id !== 'string' || !/^[A-Za-z0-9._-]+$/.test(c.id))
        e.push(`${where}: id may only contain letters, digits, . _ -`);
    else
        ids.add(c.id);
    for (const k of Object.keys(c)) {
        if (k === 'minVersion' || k === 'maxVersion')
            e.push(`${where}: ${k} was removed – put the app version in appIds, a condition in a pre unit`);
        else if (!SCRIPT_KEYS.includes(k))
            e.push(`${where}: unknown field "${k}"`);
    }
    validateCommon(c, where, e);
    if (c.appIds != null) {
        if (typeof c.appIds !== 'object' || Array.isArray(c.appIds))
            e.push(`${where}: appIds must be an object {"android:com.example.app": "1.2.0"}`);
        else
            for (const [k, v] of Object.entries(c.appIds)) {
                if (!new RegExp(`^(${PLATFORMS.join('|')}):[^\\s:]+$`).test(k))
                    e.push(`${where}: appIds key "${k}" must be <platform>:<package> – platform ${PLATFORMS.join(' | ')}`);
                if (typeof v !== 'string')
                    e.push(`${where}: appIds "${k}" must be the version name the script is for (text, "" = any)`);
            }
    }
    if (c.publish != null && typeof c.publish !== 'string')
        e.push(`${where}: publish must be text (who published it)`);
    for (const k of ['publishDate', 'createDate', 'lastModify'])
        if (c[k] != null && !isDate(c[k]))
            e.push(`${where}: ${k} must be a date like 2026-12-14 or 2026-12-14T09:30:00`);
    if (c.settings != null) {
        if (!Array.isArray(c.settings))
            e.push(`${where}: settings must be a list`);
        else {
            const seen = new Set();
            c.settings.forEach((s, i) => validateSetting(s, `${where} settings[${i + 1}]`, seen, e));
        }
    }
    const units = (key, num, required = false) => {
        const list = c[key];
        if (list == null)
            return void (required && e.push(`${where}: units needs at least 1 item`));
        if (!Array.isArray(list) || (required && !list.length))
            return void e.push(required ? `${where}: units needs at least 1 item` : `${where}: ${key} must be a list of units (BistCase / BistSuite / BistSequence)`);
        list.forEach((u, i) => {
            if (isOff(u))
                return;
            if (u && typeof u === 'object' && u.cmd != null)
                return void e.push(`${where}: ${key}[${i + 1}] is an action – the pre / after of a script are units, e.g. a BistCase with steps`);
            validateCase(u, num(i), ids, e);
        });
    };
    units('pre', (i) => `pre${i + 1}`);
    units('units', (i) => `${i + 1}`, true);
    units('after', (i) => `after${i + 1}`);
    validateNeeds(c, ids, e);
    validateSizes(c, where, e);
    const known = Array.isArray(c.sizes) ? c.sizes.map((x) => String(x).split('=')[0]) : undefined;
    const look = (u, p) => {
        if (!u || typeof u !== 'object' || isOff(u))
            return;
        validateSizes(u, typeof u.name === 'string' ? `${p} "${u.name}"` : p, e, known);
        if (Array.isArray(u.units))
            u.units.forEach((x, i) => look(x, `${p}.${i + 1}`));
    };
    for (const k of ['units', 'pre', 'after'])
        if (Array.isArray(c[k]))
            c[k].forEach((u, i) => look(u, k === 'units' ? `${i + 1}` : `${k}${i + 1}`));
    if (c.locales != null) {
        const l = c.locales;
        if (!Array.isArray(l) || !l.length || l.some((x) => typeof x !== 'string' || !LOCALE.test(x)))
            e.push(`${where}: locales must be a list of language codes like ['vi', 'en']`);
        else {
            l.forEach((x, i) => { if (l.findIndex((y) => sameLocale(x, y)) !== i)
                e.push(`${where}: locales has "${x}" twice`); });
            if (typeof c.locale !== 'string')
                e.push(`${where}: locales needs locale, the language it runs in first`);
            else if (!l.some((x) => sameLocale(x, c.locale)))
                e.push(`${where}: locale "${c.locale}" is not in locales`);
        }
    }
    if (c.texts != null) {
        const t = c.texts;
        if (typeof t !== 'object' || Array.isArray(t) || Object.values(t).some((x) => !x || typeof x !== 'object' || Array.isArray(x) || Object.entries(x).some(([k, v]) => !LOCALE.test(k) || typeof v !== 'string')))
            e.push(`${where}: texts must be an object {"close": {"en": "Close"}}`);
        else
            for (const [k, v] of Object.entries(t))
                if (!Object.keys(v).length)
                    e.push(`${where}: arb.${k} has no text`);
    }
}
/** [major, minor] of a format version like `1.0`; null when it is not one */
function formatOf(v) {
    const m = typeof v === 'string' ? /^(\d+)\.(\d+)$/.exec(v) : null;
    return m && [+m[1], +m[2]];
}
const OWN_FORMAT = formatOf(NEWEST_FORMAT);
/** The version of a script file made for a newer flutter_bist / BIST Editor (`format 2.0`, `schema 6`), else null */
export function newerFormat(json) {
    if (json.bist != null) {
        const v = formatOf(json.bist);
        return v && v[0] > OWN_FORMAT[0] ? `format ${json.bist}` : null;
    }
    return typeof json.schema === 'number' && json.schema > SCHEMA ? `schema ${json.schema}` : null;
}
/** What is wrong with the format version of a script file (root BistScript), null when it can be read */
export function formatError(json) {
    const newer = newerFormat(json);
    if (newer)
        return `needs a newer flutter_bist: BIST ${newer}, this one reads ${OWN_FORMAT[0]}.x`;
    if (json.bist == null)
        return json.schema === SCHEMA ? null : `"bist": "${FORMAT}" (the format version) is missing`;
    return formatOf(json.bist)?.[0] === OWN_FORMAT[0] ? null : `"bist" must be the format version, e.g. "${FORMAT}"`;
}
/** Validates a script file's JSON (new or old format), returns the list of errors. [fileName]: check the root id matches the file name. [forApp]: it is the app's .json, which has no `export` field. Items with `export: false` are not checked. Not errors: formatWarnings, localeWarnings. */
export function validate(json, fileName, forApp = false) {
    const e = [];
    if (forApp) {
        const look = (u, p) => {
            if (!u || typeof u !== 'object')
                return;
            const c = u;
            if (c.export !== undefined)
                e.push(`${p || 'Script'}${typeof c.name === 'string' ? ` "${c.name}"` : ''}: unknown field "export"`);
            for (const k of c.type === 'script' ? ['pre', 'units', 'after'] : ['units'])
                if (Array.isArray(c[k]))
                    c[k].forEach((x, i) => look(x, k === 'units' ? (p ? `${p}.${i + 1}` : `${i + 1}`) : `${k}${i + 1}`));
        };
        look(json, '');
    }
    const old = json.type === 'suite' || json.type === 'sequence';
    if (old) {
        if (json.schema !== OLD_SCHEMA && json.schema !== SCHEMA)
            e.push(`schema must be ${OLD_SCHEMA} (the old format)`);
    }
    else if (json.type === 'script') {
        const error = formatError(json);
        if (error)
            e.push(error);
    }
    else
        e.push('the root must be a BistScript ("type": "script")');
    if (fileName) {
        const base = fileName.replace(/^.*[\\/]/, '').replace(/\.(dart|m?[jt]s|json|bist)$/, '');
        // A project is always project.bist: its .json has the name of the id
        if (base !== json.id && !isProjectFile(fileName))
            e.push(`root id "${json.id}" differs from the file name "${base}"`);
    }
    if (old)
        validateCase(json, 'Root', new Set(), e, true, true);
    else if (json.type === 'script')
        validateScript(json, new Set(), e);
    else if (json.type === 'case')
        validateCase(json, 'Root', new Set(), e, false, true);
    return e;
}
const PASSWORD_FIELD = /pass|mat[-_ ]?khau|secret|(^|[^a-z])pin([^a-z]|$)/i;
/** A step that types a password written in the script (not one read with env / tc / data) */
function typesPassword(st) {
    if (st.cmd !== 'input' || typeof st.value !== 'string' || !st.value.trim() || st.value.includes('{{'))
        return false;
    const field = [st.id, st.label].filter((x) => typeof x === 'string').join(' ');
    return st.obscured === true || PASSWORD_FIELD.test(field.normalize('NFD').replace(/[\u0300-\u036f]/g, ''));
}
/** Warnings that do not stop a script (besides localeWarnings): old format, minVersion / maxVersion ignored, data keys that look secret, passwords typed */
export function formatWarnings(json) {
    const w = [];
    if (json.type !== 'script')
        w.push(`old format (root ${json.type === 'sequence' ? 'BistSequence' : 'BistSuite'}, schema ${json.schema}): convert it with \`dart run flutter_bist:migrate <file>\` or open it in BIST Editor and save`);
    const format = formatOf(json.bist);
    if (format && format[0] === OWN_FORMAT[0] && format[1] > OWN_FORMAT[1])
        w.push(`BIST format ${json.bist} is newer than ${NEWEST_FORMAT}, the one this version knows: what it does not know is reported as an error`);
    const visit = (u, p) => {
        if (!u || typeof u !== 'object' || (p && isOff(u)))
            return;
        const c = u;
        const where = [p, typeof c.name === 'string' ? `"${c.name}"` : ''].filter(Boolean).join(' ');
        for (const k of ['minVersion', 'maxVersion'])
            if (c[k] != null)
                w.push(`${where}: ${k} ignored (removed) – put the app version in appIds, a condition in a pre unit`);
        if (c.data && typeof c.data === 'object')
            for (const k of Object.keys(c.data))
                if (SECRET_PATTERN.test(k))
                    w.push(`${where}: data "${k}" looks secret – data is plain text, give passwords / codes with tc()`);
        const steps = (x) => (Array.isArray(x) ? x.reduce((a, y) => a + steps(y), 0) : x && typeof x === 'object' && !x.units ? (typesPassword(x) ? 1 : 0) + Object.values(x).reduce((a, y) => a + (y && typeof y === 'object' ? steps(y) : 0), 0) : 0);
        const typed = c.type === 'script' || Array.isArray(c.units) ? 0 : steps([c.pre, c.steps, c.after]);
        if (typed)
            w.push(`${where}: ${typed} step${typed > 1 ? 's type' : ' types'} a password written in the script – read it with env.<name>`);
        if (c.type === 'script') {
            if (Array.isArray(c.pre))
                c.pre.forEach((x, i) => visit(x, `pre${i + 1}`));
            if (Array.isArray(c.after))
                c.after.forEach((x, i) => visit(x, `after${i + 1}`));
        }
        if (Array.isArray(c.units))
            c.units.forEach((x, i) => visit(x, p ? `${p}.${i + 1}` : `${i + 1}`));
    };
    visit(json, '');
    return w;
}
/**
 * A script file's JSON in the new format, with `"bist": "1.0"` instead of `schema` at the root; the old format (root BistSuite / BistSequence, schema 4)
 * as a `"type": "script"` root with the same id and name, minVersion / maxVersion removed. A root with pre / after actions
 * (run around EACH child), manual, or a sequence becomes the one unit of the script (its tests are numbered 1.x – ids stay).
 * Same as `migrateScriptJson` of the Dart model.
 */
export function migrate(json) {
    if (json.type === 'script') {
        if (formatError(json))
            return { ...json };
        const { bist: _bist, schema: _schema, ...rest } = json;
        return { bist: formatFor(rest), ...rest };
    }
    const strip = (v) => {
        if (Array.isArray(v))
            return v.map(strip);
        if (!v || typeof v !== 'object')
            return v;
        const o = v, isUnit = o.cmd == null, out = {};
        for (const [k, x] of Object.entries(o)) {
            if (isUnit && (k === 'minVersion' || k === 'maxVersion'))
                continue;
            out[k] = ['units', 'pre', 'after', 'steps'].includes(k) ? strip(x) : x;
        }
        return out;
    };
    const root = strip(json);
    const wrap = root.type === 'sequence' || (Array.isArray(root.pre) && root.pre.length > 0) || (Array.isArray(root.after) && root.after.length > 0) || root.manual != null;
    const inner = {};
    for (const [k, v] of Object.entries(root))
        if (k !== 'schema' && k !== 'id')
            inner[k] = v;
    const out = { bist: formatFor(root), type: 'script' };
    if (root.id != null)
        out.id = root.id;
    out.name = root.name;
    if (!wrap) {
        if (root.writes === true)
            out.writes = true;
        if (root.locale != null)
            out.locale = root.locale;
        if (Array.isArray(root.tags) && root.tags.length)
            out.tags = root.tags;
        if (root.data && typeof root.data === 'object' && Object.keys(root.data).length)
            out.data = root.data;
    }
    out.units = wrap ? [inner] : root.units;
    return out;
}
/** A step that finds a widget by its text only (no `id`); a text of placeholders / digits only (`{{orderNo}}`) is data */
function findsByText(s) {
    const t = s.label;
    return FIELDS[s.cmd]?.find === true && s.id == null && typeof t === 'string' && /[^\d\s\p{P}\p{S}]/u.test(t.replace(VALUE_PATTERN, ''));
}
/**
 * Warnings (not errors – the script still runs): steps that find a widget by text only in a suite / case without
 * `locale` – they fail on a device in another language. One line each: `1 "Wrong code" step 2: finds by text but no
 * locale is set – add id or locale`.
 */
export function localeWarnings(json) {
    const w = [];
    const actions = (list, where, label) => {
        if (!Array.isArray(list))
            return;
        list.forEach((s, i) => {
            if (s === null || typeof s !== 'object')
                return;
            const st = s, n = `${label}${i + 1}`;
            if (findsByText(st))
                w.push(`${where} step ${n}: finds by text but no locale is set – add id or locale`);
            actions(st.onError, where, `${n}.e`);
            actions(st.steps, where, `${n}.`);
            actions(st.else, where, `${n}.else`);
            if (st.condition && typeof st.condition === 'object')
                actions([st.condition], where, `${n}.c`);
            actions(st.conditions, where, `${n}.c`);
        });
    };
    const visit = (u, p, hasLocale) => {
        if (p && isOff(u))
            return;
        const has = hasLocale || typeof u.locale === 'string';
        const where = [p, typeof u.name === 'string' ? `"${u.name}"` : ''].filter(Boolean).join(' ');
        const script = u.type === 'script';
        if (!has && !script) {
            actions(u.pre, where, 'pre');
            actions(u.after, where, 'after');
            actions(u.steps, where, '');
        }
        if (script) {
            if (Array.isArray(u.pre))
                u.pre.forEach((x, i) => x && typeof x === 'object' && visit(x, `pre${i + 1}`, has));
            if (Array.isArray(u.after))
                u.after.forEach((x, i) => x && typeof x === 'object' && visit(x, `after${i + 1}`, has));
        }
        if (Array.isArray(u.units))
            u.units.forEach((x, i) => x && typeof x === 'object' && visit(x, p ? `${p}.${i + 1}` : `${i + 1}`, has));
    };
    visit(json, '', false);
    const more = (json.locales ?? []).filter((l) => typeof json.locale !== 'string' || !sameLocale(l, json.locale));
    if (more.length) {
        const fixed = [];
        const look = (u) => {
            if (isOff(u) || typeof u.locale === 'string')
                return;
            for (const steps of stepLists({ units: [{ ...u, units: undefined }] }))
                for (const s of steps)
                    if (findsByText(s))
                        fixed.push(s.label);
            if (Array.isArray(u.units))
                u.units.forEach(look);
        };
        for (const u of json.units ?? [])
            if (u.id === `${json.id}.screens`)
                look(u);
        if (fixed.length)
            w.push(`${fixed.length} steps of screens find by a text written in ${json.locale}, not found in ${more.join(', ')} – use arb.<key> or id: ${[...new Set(fixed)].slice(0, 3).map((x) => `"${x}"`).join(', ')}${new Set(fixed).size > 3 ? '…' : ''}`);
    }
    return w;
}
/**
 * Ids a `runTest` id can become: `login.{{data.account}}` → `login.test`, `login.review` (each value of the
 * `{{data.<key>}}`: options of a choice setting, true / false of a toggle, the default of a text setting, the values of
 * `data.<key>` anywhere in the script). An id without `{{…}}` → itself. `null`: a placeholder whose values are not known
 * (another kind of `{{…}}`, a key with no value anywhere) – not checked.
 */
export function runTestIds(id, root) {
    const keys = [...id.matchAll(/\{\{([^{}]+)\}\}/g)].map((m) => m[1]);
    if (!keys.length)
        return [id];
    let ids = [id];
    for (const key of new Set(keys)) {
        if (!key.startsWith('data.'))
            return null;
        const values = dataValues(root, key.slice(5));
        if (!values.length)
            return null;
        ids = ids.flatMap((x) => values.map((v) => x.split(`{{${key}}}`).join(v)));
    }
    return [...new Set(ids)];
}
/** Values `{{data.<path>}}` can take in [root]: from its settings and every `data` in the tree (plain values only) */
function dataValues(root, path) {
    const out = new Set();
    const plain = (v) => {
        if (typeof v === 'string' || typeof v === 'number' || typeof v === 'boolean')
            out.add(String(v));
    };
    if (root.type === 'script') {
        for (const s of root.settings ?? []) {
            if (s.id !== path)
                continue;
            if (s.type === 'choice')
                (s.options ?? []).forEach(plain);
            else if (s.type === 'bool')
                ['true', 'false'].forEach(plain);
            else
                plain(s.default);
        }
    }
    const read = (data) => {
        if (!data || typeof data !== 'object')
            return;
        const d = data;
        if (path in d)
            return plain(d[path]);
        let cur = d;
        for (const part of path.split('.'))
            cur = cur && typeof cur === 'object' ? cur[part] : undefined;
        plain(cur);
    };
    const visit = (n) => {
        read(n.data);
        if (n.type === 'script')
            [...(n.pre ?? []), ...(n.after ?? [])].forEach(visit);
        if (n.type !== 'case')
            n.units.forEach(visit);
    };
    visit(root);
    return [...out];
}
/** Every id and every `runTest` in the tree */
export function collectIds(root) {
    const ids = [], runTests = [];
    const actions = (list) => {
        for (const a of (list ?? [])) {
            if (a.cmd === 'runTest')
                runTests.push(a.script);
            actions(a.onError);
            actions(a.steps);
            actions(a.else);
        }
    };
    const visit = (c) => {
        if (c.id)
            ids.push(c.id);
        if (c.type === 'script') {
            (c.pre ?? []).forEach(visit);
            (c.after ?? []).forEach(visit);
        }
        else {
            actions(c.pre);
            actions(c.after);
        }
        if (c.type === 'case')
            actions(c.steps);
        else
            c.units.forEach(visit);
    };
    visit(root);
    return { ids, runTests };
}
// ==== Building actions ====
function build(cmd, args) {
    const json = { cmd };
    for (const [k, v] of Object.entries(args)) {
        if (v === undefined || v === null || (v === false && (k === 'shot' || k === 'keep')) || (v === true && k === 'enable') || (k === 'onError' && Array.isArray(v) && !v.length))
            continue;
        json[k] = v;
    }
    const e = [];
    validateStep(json, cmd, false, e);
    if (e.length)
        throw new Error(e.join('\n'));
    return Object.freeze(json);
}
const find = (f = {}) => ({ label: f.label, id: f.id, type: f.type, icon: f.icon, route: f.route, inside: f.inside, match: f.match === 'exact' ? undefined : f.match });
const opt = (o = {}) => ({ timeout: o.timeout, note: o.note, shot: o.shot, onError: o.onError });
const state = (s = {}) => ({ enabled: s.enabled, value: s.value, focused: s.focused, obscured: s.obscured, maxLength: s.maxLength, count: s.count, checked: s.checked, selected: s.selected, ...Object.fromEntries(LOOK_KEYS.map((k) => [k, s[k]])) });
/** Test data provided by the app (`BistProvider.testData`, e.g. test accounts) – keeps passwords out of scripts */
export const tc = (group, field) => `{{tc:${group}.${field}}}`;
/** Environment info used directly in text (see getEnv) */
export const env = (key) => `{{env:${key}}}`;
/** A value of `data` (script → suite → case, the nearest wins; the chosen settings win over all) used in text: `{{data.<key>}}`. No passwords / codes in data: use tc(). */
export const dataValue = (key) => `{{data.${key}}}`;
// Tap, input
/** Taps the widget matching all given properties */
export const tap = (f) => build('tap', { ...find(f), ...opt(f) });
/** Long press (700 ms) */
export const tapLong = (f) => build('tapLong', { ...find(f), ...opt(f) });
/** Double tap */
export const tapDouble = (f) => build('tapDouble', { ...find(f), ...opt(f) });
/** Moves the mouse over the widget (web, desktop: tooltips, hover menus) */
export const hover = (f) => build('hover', { ...find(f), ...opt(f) });
/** Puts a finger on the widget and keeps it there, until touchUp */
export const touchDown = (f) => build('touchDown', { ...find(f), ...opt(f) });
/** Moves the finger of touchDown: off the widget found, or by dx / dy logical pixels (negative: left / up) */
export const touchMove = (f) => build('touchMove', { dx: f.dx, dy: f.dy, ...find(f), ...opt(f) });
/** Lifts the finger of touchDown */
export const touchUp = (o = {}) => build('touchUp', opt(o));
/** Enters text (replaces existing text, '' clears it); no finder = the focused field. Dropdown: the text of the item to pick. */
export const input = (value, f = {}) => build('input', { value, ...find(f), ...opt(f) });
/** Picks a date `dd/MM/yyyy` (or `{{date:+1}}`) */
export const inputDate = (value, f = {}) => build('inputDate', { value, ...find(f), ...opt(f) });
/** Picks a date range */
export const inputDateRange = (start, end, f = {}) => build('inputDateRange', { start, end, ...find(f), ...opt(f) });
/** Sample file for the next file / image picker: downloads `url` (https, cached) when reached */
export const pickFile = (url, o = {}) => build('pickFile', { url, name: o.name, note: o.note });
// Check
/** Waits until a widget matching all properties is visible (scrolls to find it); only `route` = waits for that screen */
export const expect = (f) => build('expect', { ...find(f), ...state(f), ...opt(f) });
/** Waits until the widget is gone; with field conditions: the field must exist but not match them */
export const notExpect = (f) => build('notExpect', { ...find(f), ...state(f), ...opt(f) });
// Navigate, scroll, wait
/** Goes back / closes the dialog */
export const back = (o = {}) => build('back', opt(o));
/** Swipe: up = see content below, down = pull to refresh; with a finder, swipes inside the scrollable containing that widget */
export const swipe = (direction, f = {}) => build('swipe', { direction, ...find(f), ...opt(f) });
/** Waits exactly ms milliseconds */
export const wait = (ms, o = {}) => build('wait', { ms, ...opt(o) });
/** Sends the app to the background for ms milliseconds, then brings it back (lifecycle states only: the system does not suspend it) */
export const toBackground = (ms, o = {}) => build('toBackground', { ms, ...opt(o) });
/** Runs the item with this id (a sub-script), then continues */
export const runTest = (script, o = {}) => build('runTest', { script, ...opt(o) });
// Loops, generated data
/** Repeats steps with {{i}} = from..to (at most 200 iterations) */
export const loop = (from, to, steps, o = {}) => build('loop', { from, to, steps, ...opt(o) });
/** While the condition (expect / notExpect / compare / and / or) holds, runs steps; stops when it doesn't; fails after max iterations (default 20) */
export const loopWhile = (condition, steps, o = {}) => build('loopWhile', { condition, steps, max: o.max, ...opt(o) });
/** Compares two values, each a text (with placeholders), a number or true / false; the condition of ifThen / loopWhile, or a step that fails when it is not true */
export const compare = (left, op, right, o = {}) => build('compare', { left, op, right, ...opt(o) });
/** Holds when every condition does (.bist: `a && b`); the ones after the first that does not are not checked */
export const and = (conditions, o = {}) => build('and', { conditions, ...opt(o) });
/** Holds when one of the conditions does (.bist: `a || b`); the ones after it are not checked */
export const or = (conditions, o = {}) => build('or', { conditions, ...opt(o) });
/** Holds when the condition does not (.bist: `!a`) */
export const not = (condition, o = {}) => build('not', { condition, ...opt(o) });
/** Runs steps when the condition (compare / expect / notExpect / and / or / not) holds, the steps of `else` when it does not; .bist: `if (env('user.name') == '') { … } else { … }` */
export const ifThen = (condition, steps, o = {}) => build('if', { condition, steps, else: o.else, ...opt(o) });
/** Random integer min..max saved to {{name}}; format may contain `{value}` */
export const randInt = (name, min, max, o = {}) => build('randInt', { name, min, max, format: o.format, note: o.note });
/** Random text of length minLength..maxLength saved to {{name}} */
export const randText = (name, minLength, maxLength, o = {}) => build('randText', { name, minLength, maxLength, chars: o.chars, format: o.format, note: o.note });
// Read values
/** Text of a widget / input → {{name}} */
export const getText = (name, f) => build('getText', { name, ...find(f), ...opt(f) });
/** Value from the newest app log whose tag contains `tag`, at `path` (e.g. responseBody.data.userId) → {{name}} */
export const getLog = (name, tag, o = {}) => build('getLog', { name, tag, path: o.path, level: o.level, ...opt(o) });
/** user.id, user.name, user.role, user.logged, app.id, app.name, app.version, env, server.name, server.url, route, locale, size, setting:<name>, values provided by the app (`Bist.instance.values`, `BistProvider.env`) → {{name}} */
/**
 * Reads environment info [key] into variable [name]. With `value`: fails (→ `onError`) when the value differs (case-insensitive),
 * e.g. log in only when not already logged in as that user:
 * `getEnv('u', 'user.userName', { value: tc('Admin', 'userName'), onError: [runTest('logout'), ...loginSteps] })`
 */
export const getEnv = (name, key, o = {}) => build('getEnv', { name, key, value: o.value, ...opt(o) });
// Print, notify, ask the tester
/** Writes to the step log and the BIST| log */
export const log = (message, o = {}) => build('log', { message, note: o.note });
/** Short message on screen (3 seconds) */
export const toast = (message, o = {}) => build('toast', { message, note: o.note });
/** Confirmation dialog for the tester: Yes passes, No fails (waits up to 5 minutes) */
export const confirm = (message, o = {}) => build('confirm', { message, yes: o.yes, no: o.no, ...opt(o) });
/** Dialog asking the tester for input (OTP…) → {{name}} */
export const ask = (name, message, o = {}) => build('ask', { name, message, initial: o.initial, hint: o.hint, ...opt(o) });
// For developers
/** Goes straight to a route */
export const nav = (path, o = {}) => build('nav', { path, ...opt(o) });
/** Switches the server, like picking one in the app's server settings */
export const server = (name, o = {}) => build('server', { name, ...opt(o) });
/** Switches the app's language (`vi`, `en-US`) and waits for the rebuilt screen (`BistProvider.switchLocale`). Not switched back by itself – a suite / case `locale` is. */
export const locale = (code, o = {}) => build('locale', { value: code, ...opt(o) });
/** Turns the app's test toggle `id` on / off (`BistProvider.toggles`, declared by the app's developers). Not turned back by itself. */
export const toggle = (id, on, o = {}) => build('toggle', { id, on, ...opt(o) });
/** Saves every element on screen (type, label, Key, state – like MCP snapshot) as `snapshot_<phase>_<step>.txt` in the test's result folder, next to its screenshots */
export const snapshot = (o = {}) => build('snapshot', { note: o.note });
/** Waits for a new app log whose tag contains `tag` – new since the previous step started, or `since`: `'case'` (the test
 *  started), `'run'` (the run started) or a step number of the test (when optional steps sit between the action and the check) */
export const expectLog = (tag, o = {}) => build('expectLog', { tag, level: o.level, since: o.since, ...opt(o) });
// Mock server – removed automatically when the run ends, unless `keep: true` (then until resetApi, across runs)
/** Requests whose URL contains `api` (and match `method`, if given) get a fake response: `status` (default 200), `body` (JSON text or object),
 *  after `delay` ms, for `times` requests, then it removes itself. Use it to test error screens, empty data, slow networks. */
export const mockApi = (api, o = {}) => build('mockApi', { api, status: o.status, body: o.body == null || typeof o.body === 'string' ? o.body : JSON.stringify(o.body), delay: o.delay, times: o.times, method: o.method, keep: o.keep, enable: o.enable, note: o.note });
/** Simulates going offline (`on` defaults to true) or back online (`on: false`): every request fails with "Disconnected".
 *  `keep: true`: stays after the run until `offline({ on: false })` or `resetApi` */
export const offline = (o = {}) => build('offline', { on: o.on ?? true, keep: o.keep, note: o.note });
/** Removes every active mockApi / offline */
export const resetApi = (o = {}) => build('resetApi', { note: o.note });
/** Frame timing of the steps in between: `perf('start')`, the steps, then `perf('stop', { maxSlowPercent: 5, maxP90Ms: 16 })`.
 * Works in release builds (Flutter `FrameTiming`); the summary goes to the step log, the `BIST|` line and `{{perf}}` (JSON).
 * Numbers from a debug build or a simulator only compare before / after. */
export const perf = (mode, o = {}) => build('perf', { mode, budgetMs: o.budgetMs, maxSlowPercent: o.maxSlowPercent, maxP90Ms: o.maxP90Ms, note: o.note });
// ==== Script tree ====
function node(type, p, body) {
    return {
        type,
        ...(p.id != null && { id: p.id }),
        name: p.name,
        ...(p.export === false && { export: false }),
        ...(p.manual != null && { manual: p.manual }),
        ...(p.writes && { writes: true }),
        ...(p.locale != null && { locale: p.locale }),
        ...(p.sizes?.length && { sizes: p.sizes }),
        ...(p.tags?.length && { tags: p.tags }),
        ...(p.needs?.length && { needs: p.needs }),
        ...(p.data && Object.keys(p.data).length && { data: p.data }),
        ...(p.pre?.length && { pre: p.pre }),
        ...(p.after?.length && { after: p.after }),
        ...body,
    };
}
/** One test: the actions in steps */
export const BistCase = (p) => node('case', p, { steps: p.steps ?? [] });
/** Suite: independent children; pre / after run around each child. */
export const BistSuite = (p) => node('suite', p, { units: p.units });
/** Suite run in order: if a child fails, the remaining children are skipped; pre / after run once */
export const BistSequence = (p) => node('sequence', p, { units: p.units });
/**
 * Root of a script file: the apps it is for (`appIds`), who published it and when, `data`, run `settings`, `pre` / `after`
 * units run once before / after the whole script, and its `units`. One script file = one BistScript.
 */
export const BistScript = (p) => ({
    type: 'script',
    ...(p.id != null && { id: p.id }),
    name: p.name,
    ...(p.export === false && { export: false }),
    ...(p.appIds && Object.keys(p.appIds).length && { appIds: p.appIds }),
    ...(p.publish != null && { publish: p.publish }),
    ...(p.publishDate != null && { publishDate: p.publishDate }),
    ...(p.createDate != null && { createDate: p.createDate }),
    ...(p.lastModify != null && { lastModify: p.lastModify }),
    ...(p.writes && { writes: true }),
    ...(p.locale != null && { locale: p.locale }),
    ...(p.sizes?.length && { sizes: p.sizes }),
    ...(p.tags?.length && { tags: p.tags }),
    ...(p.data && Object.keys(p.data).length && { data: p.data }),
    ...(p.settings?.length && { settings: p.settings }),
    ...(p.pre?.length && { pre: p.pre }),
    ...(p.after?.length && { after: p.after }),
    units: p.units,
});
/** Run settings of a script (`settings: [...]`): free text, on / off, one of a list */
export const BistSetting = {
    text: (id, label, value, o = {}) => ({ id, label, type: 'text', default: value, ...(o.hint != null && { hint: o.hint }) }),
    toggle: (id, label, value, o = {}) => ({ id, label, type: 'bool', default: value, ...(o.hint != null && { hint: o.hint }) }),
    choice: (id, label, options, value, o = {}) => ({ id, label, type: 'choice', default: value, options, ...(o.hint != null && { hint: o.hint }) }),
};
/** Script file JSON (root with bist); an old root BistSuite is converted (`migrate`) */
export const toRootJson = (root) => migrate({ ...(root.type === 'script' ? { bist: FORMAT } : { schema: OLD_SCHEMA }), ...root });
/** Prints the script file JSON – at the end of each `<id>.ts` file: `printJson(script)`. Throws on errors instead of printing. */
export function printJson(root) {
    const json = toRootJson(root);
    const e = validate(json);
    if (e.length)
        throw new Error(`${root.name}:\n${e.join('\n')}`);
    console.log(JSON.stringify(json, null, 2));
}
/** Path [target] written in the file [from] (`../chung.bist` in `a/b.bist` → `chung.bist`) */
export function bistResolve(from, target) {
    const out = [];
    for (const p of [...from.replace(/\\/g, '/').split('/').slice(0, -1), ...target.replace(/\\/g, '/').split('/')]) {
        if (p === '' || p === '.')
            continue;
        if (p === '..' && out.length && out[out.length - 1] !== '..')
            out.pop();
        else
            out.push(p);
    }
    return out.join('/');
}
/** What to write in an import of the file [from] to reach [target] */
export function bistRelative(from, target) {
    const a = from.split('/').slice(0, -1), b = target.split('/');
    while (a.length && b.length > 1 && a[0] === b[0]) {
        a.shift();
        b.shift();
    }
    return [...a.map(() => '..'), ...b].join('/');
}
class BistSyntaxError extends Error {
    pos;
    end;
    constructor(message, pos, end) {
        super(message);
        this.pos = pos;
        this.end = end;
    }
}
/** Constants written as `WidgetType.button` (a plain string `'button'` works too) */
export const BIST_ENUMS = {
    WidgetType,
    TextMatch,
    SwipeDirection,
    LogLevel,
    HttpMethod: { get: 'GET', post: 'POST', put: 'PUT', patch: 'PATCH', delete: 'DELETE' },
    PerfMode: { start: 'start', stop: 'stop' },
};
/** The constant group of each parameter that takes one */
const ENUM_OF = { type: 'WidgetType', match: 'TextMatch', direction: 'SwipeDirection', level: 'LogLevel', method: 'HttpMethod', mode: 'PerfMode' };
/** Type of each step parameter (the keys of FIELDS, FIND_KEYS, FIELD_STATE, OPT) */
const KEY_TYPES = {
    label: 'str', id: 'str', type: 'enum', icon: 'str', route: 'str', inside: 'str', match: 'enum',
    timeout: 'int', note: 'str', shot: 'bool', onError: 'steps',
    enabled: 'bool', value: 'str', focused: 'bool', obscured: 'bool', maxLength: 'int', count: 'int', checked: 'bool', selected: 'bool',
    color: 'str', background: 'str', contrast: 'num', font: 'str', fontSize: 'num', fontWeight: 'int', width: 'num', height: 'num',
    minWidth: 'num', minHeight: 'num', minGap: 'num', gapTo: 'str', dx: 'num', dy: 'num',
    clipped: 'bool', ellipsis: 'bool', keyboard: 'bool', aboveKeyboard: 'bool',
    start: 'str', end: 'str', url: 'str', name: 'str', direction: 'enum', ms: 'int', script: 'str',
    from: 'int', to: 'int', steps: 'steps', else: 'steps', condition: 'step', conditions: 'steps', left: 'scalar', op: 'str', right: 'scalar', max: 'int', min: 'int', minLength: 'int', format: 'str', chars: 'str',
    tag: 'str', path: 'str', level: 'enum', key: 'str', message: 'str', yes: 'str', no: 'str', initial: 'str', hint: 'str',
    on: 'bool', since: 'since', api: 'str', status: 'int', body: 'body', delay: 'int', times: 'int', method: 'enum', keep: 'bool', enable: 'bool',
    mode: 'enum', budgetMs: 'num', maxSlowPercent: 'num', maxP90Ms: 'num',
};
const UNIT_ARGS = { id: 'str', export: 'bool', manual: 'str', writes: 'bool', locale: 'str', sizes: 'strList', tags: 'strList', needs: 'strList', data: 'map', pre: 'steps', after: 'steps', group: 'str' };
const SCRIPT_ARGS = {
    id: 'str', export: 'bool', appIds: 'strMap', publish: 'str', publishDate: 'str', createDate: 'str', lastModify: 'str', writes: 'bool', locale: 'str', locales: 'strList', sizes: 'strList', texts: 'str',
    tags: 'strList', order: 'strList', data: 'map', setting: 'settings', pre: 'units', after: 'units', units: 'units',
};
/** The calls that say what a file holds: one of them by itself, at the top level */
const FILE_CALLS = ['script', 'suite', 'sequence', 'test', 'data', 'setting'];
/** What a name with a dot reads: `data.user.name`, `setting.account`, `env.user.name` */
const VALUE_ROOTS = ['data', 'setting', 'env', 'arb'];
const VALUE_HELP = { data: 'a value of data.bist, or of the data of the test', setting: 'the value chosen before the run', env: 'about the app, the user, the server', arb: 'a text of the app, in the language it runs in' };
/** No function, parameter or `import … as` can be called this */
const RESERVED_NAMES = VALUE_ROOTS;
/** `data.user.name` as it is in the JSON; a setting is read there like data */
const valueText = (root, path) => (root === 'env' ? env(path) : dataValue(path));
function commandSig(cmd) {
    const f = FIELDS[cmd];
    const named = {};
    for (const k of [...f.main, ...(f.find ? FIND_KEYS : []), ...f.extra, ...OPT])
        named[k] = KEY_TYPES[k] ?? 'any';
    return {
        pos: f.main.map((k) => [k, KEY_TYPES[k] ?? 'any']),
        text: f.find && !f.main.length,
        named,
        kind: 'step',
        order: [...f.main, ...(f.find ? FIND_KEYS : []), ...f.extra, ...OPT],
    };
}
/** Every function of a .bist file: the BIST commands (same names as `cmd`), test / suite / sequence / script, settings, placeholders */
export const BIST_SIGNATURES = (() => {
    const s = {};
    for (const c of COMMANDS)
        s[c] = commandSig(c);
    const unitOrder = ['type', 'id', 'name', 'export', 'manual', 'writes', 'locale', 'sizes', 'tags', 'needs', 'data', 'pre', 'after'];
    s.test = { pos: [['name', 'str']], named: { ...UNIT_ARGS, steps: 'steps' }, kind: 'unit', order: [...unitOrder, 'steps'] };
    s.suite = { pos: [['name', 'str']], named: { ...UNIT_ARGS, units: 'units' }, kind: 'unit', order: [...unitOrder, 'units'] };
    s.sequence = { ...s.suite };
    s.script = { pos: [['name', 'str']], named: SCRIPT_ARGS, kind: 'script', order: SCRIPT_KEYS };
    const setting = (pos) => ({ pos: [['label', 'str'], ...pos], named: { hint: 'str' }, kind: 'setting', order: ['id', 'label', 'type', 'default', 'options', 'hint'] });
    s.text = setting([['default', 'str']]);
    s.bool = setting([['default', 'bool']]);
    s.choice = setting([['options', 'strList'], ['default', 'str']]);
    s.data = { pos: [], named: {}, open: 'any', kind: 'data', order: [] };
    s.setting = { pos: [], named: {}, open: 'setting', kind: 'settings', order: [] };
    s.tc = { pos: [['group', 'str'], ['field', 'str']], named: {}, kind: 'value', order: [] };
    return s;
})();
const libFind = (a) => ({ label: a.label, id: a.id, type: a.type, icon: a.icon, route: a.route, inside: a.inside, match: a.match });
/** The widget of an `expect` step: how to find it, and its timeout */
function libOf(step) {
    if (step.cmd !== 'expect' || Object.keys(step).some((k) => k !== 'cmd' && k !== 'timeout' && !FIND_KEYS.includes(k))) {
        throw new Error('give an expect(…) that only finds the widget (label, id, type, icon, route, inside, match) and timeout');
    }
    return { ...libFind(step), ...(step.timeout === undefined ? {} : { timeout: step.timeout }) };
}
const libShown = (step, more = {}) => expect({ ...libOf(step), ...more });
/** Its timeout is for the wait until it shows, not for this */
const libGone = (step, more = {}) => notExpect({ ...libFind(libOf(step)), ...more });
const libUndo = (a) => a.undo ?? [back()];
/** [spec]: 'name:type' with `!` when it must be given; the parameters that find the widget come first */
function libCase(spec, run, noText = false) {
    const args = {}, need = [];
    for (const k of FIND_KEYS)
        if (!noText || (k !== 'label' && k !== 'match'))
            args[k] = KEY_TYPES[k];
    for (const x of spec.split(' ').filter(Boolean)) {
        const [k, t] = x.split(':');
        args[k] = t.replace('!', '');
        if (t.endsWith('!'))
            need.push(k);
    }
    return { args, need, run, noText };
}
/** The cases BIST does and checks by itself */
const AUTO_CASES = {
    // Touch
    ITA_0101: libCase('shows:step undo:steps', (a, f) => [tap(f), ...(a.shows ? [libShown(a.shows, { note: 'The action ran' }), ...libUndo(a)] : [])]),
    ITA_0201: libCase('min:num', (a, f) => [expect({ ...f, minWidth: a.min ?? 44, minHeight: a.min ?? 44 })]),
    ITA_0301: libCase('shows:step! undo:steps', (a, f) => [touchDown(f), touchMove(f), touchUp(), wait(500), libGone(a.shows, { note: 'The action did not run' }), ...autoCase('ITA_0101', a, f)]),
    ITA_0302: libCase('shows:step! undo:steps', (a, f) => [
        touchDown(f), wait(200), libGone(a.shows, { note: 'The action waits for the finger to lift' }), touchUp(), libShown(a.shows, { note: 'The action ran' }), ...libUndo(a),
    ]),
    ITA_0303: libCase('unchanged:steps! dy:num', (a, f) => [touchDown(f), touchMove({ dy: a.dy ?? -120 }), touchUp(), wait(500), ...a.unchanged]),
    ITA_0501: libCase('unchanged:steps!', (a, f) => [expect({ ...f, enabled: false }), tap(f), wait(500), ...a.unchanged]),
    IDB_0301: libCase('shows:step! undo:steps', (a, f) => [tapDouble(f), libShown(a.shows, { count: 1 }), ...libUndo(a), libGone(a.shows, { note: 'It did not open twice' })]),
    IDB_0302: libCase('checked:bool!', (a, f) => [expect({ ...f, checked: a.checked }), tapDouble(f), expect({ ...f, checked: a.checked })]),
    // Text, colours, icons
    UTX_0101: libCase('label:str!', (_, f) => [expect(f)]),
    UTX_0105: libCase('', (_, f) => [expect(f), notExpect({ ...f, label: '\\b(null|undefined|NaN|\\w*Exception)\\b', match: 'regex' })], true),
    UTX_0201: libCase('', (_, f) => [expect({ ...f, clipped: false })]),
    UTX_0203: libCase('', (_, f) => [expect({ ...f, clipped: false, ellipsis: false })]),
    UTX_0302: libCase('placeholder:str!', (a, f) => [input('', f), expect({ ...f, label: a.placeholder, match: undefined, value: '' })]),
    UTY_0101: libCase('font:str fontSize:num fontWeight:int', (a, f) => [expect({ ...f, font: a.font, fontSize: a.fontSize, fontWeight: a.fontWeight })]),
    UCO_0101: libCase('color:str background:str', (a, f) => [expect({ ...f, color: a.color, background: a.background })]),
    UAC_0401: libCase('min:num', (a, f) => [expect({ ...f, contrast: a.min ?? 4.5 })]),
    UIC_0401: libCase('size:num color:str', (a, f) => [expect({ ...f, width: a.size, height: a.size, color: a.color })]),
    UIC_0504: libCase('min:num', (a, f) => [expect({ ...f, contrast: a.min ?? 3 })]),
    // Inputs, values
    IFC_0101: libCase('', (_, f) => [tap(f), expect({ ...f, focused: true })]),
    IIP_0101: libCase('value:str!', (a, f) => [input(a.value, f), expect({ ...f, value: a.value })]),
    IIP_0103: libCase('clear:step! value:str!', (a, f) => [input(a.value, f), a.clear, expect({ ...f, value: '' })]),
    IIP_0201: libCase('maxLength:int! char:str', (a, f) => {
        const full = (a.char ?? 'a').repeat(a.maxLength), more = (a.char ?? 'a').repeat(a.maxLength + 1);
        return [input(full, f), expect({ ...f, value: full }), input(more, f), expect({ ...f, value: full })];
    }),
    IIP_0501: libCase('value:str!', (a, f) => [input(a.value, f), expect({ label: a.value, inside: f.id ?? f.inside })]),
    IIP_0601: libCase('checked:bool!', (a, f) => [expect({ ...f, checked: a.checked }), tap(f), expect({ ...f, checked: !a.checked }), tap(f), expect({ ...f, checked: a.checked })]),
    IIP_0602: libCase('other:step!', (a, f) => {
        const b = libOf(a.other), { timeout: _, ...find } = b;
        return [tap(f), expect({ ...f, checked: true }), expect({ ...b, checked: false }), tap(find), expect({ ...b, checked: true }), expect({ ...f, checked: false })];
    }),
    IIP_0802: libCase('', (_, f) => [expect({ ...f, enabled: false }), tap(f), expect({ ...f, focused: false })]),
    DNL_0101: libCase('submit:step! error:step!', (a, f) => [input('', f), a.submit, libShown(a.error)]),
    DNL_0102: libCase('submit:step! error:step!', (a, f) => [input('   ', f), a.submit, libShown(a.error)]),
    DVL_0202: libCase('invalid:str! submit:step! error:step!', (a, f) => [input(a.invalid, f), a.submit, libShown(a.error)]),
    DVL_0303: libCase('invalid:str! valid:str! submit:step! error:step!', (a, f) => [...autoCase('DVL_0202', a, f), input(a.valid, f), libGone(a.error)]),
    DVL_0305: libCase('invalid:str! submit:step! error:step!', (a, f) => [...autoCase('DVL_0202', a, f), expect({ ...f, value: a.invalid })]),
    // Sliders, images
    IIP_0605: libCase('atMin:step! atMax:step! dx:num', (a, f) => [
        touchDown(f), touchMove({ dx: -(a.dx ?? 1000) }), touchUp(), libShown(a.atMin), touchDown(f), touchMove({ dx: a.dx ?? 1000 }), touchUp(), libShown(a.atMax),
    ]),
    UIC_0202: libCase('open:steps!', (a, f) => [...a.open, expect(f)]),
    // Lists, scrolling
    ISC_0102: libCase('', (_, f) => [swipe('up', f), expect({ ...f, count: 1 }), swipe('down', f), expect({ ...f, count: 1 })]),
    ISC_0401: libCase('shows:step! undo:steps', (a, f) => [...autoCase('ITA_0101', a, f), expect({ ...f, count: 1 })]),
    ISC_0501: libCase('refreshing:step! refreshed:step! timeout:int', (a, f) => [
        swipe('down', f), libShown(a.refreshing), libGone(a.refreshing, { timeout: a.timeout ?? 15000 }), libShown(a.refreshed),
    ]),
    DDU_0202: libCase('refreshing:step! timeout:int', (a, f) => [loop(1, 3, [swipe('down', f), libGone(a.refreshing, { timeout: a.timeout ?? 15000 })]), wait(500), expect({ ...f, count: 1 })]),
    // On-screen keyboard
    IKB_0101: libCase('', (_, f) => [expect({ ...f, keyboard: false }), tap(f), expect({ ...f, focused: true, keyboard: true })]),
    IKB_0102: libCase('', (_, f) => [expect({ ...f, focused: true, keyboard: true })]),
    IKB_0110: libCase('', (_, f) => [expect({ ...f, focused: false, keyboard: false })]),
    IKB_0303: libCase('value:str! leave:steps! undo:steps', (a, f) => [input(a.value, f), ...a.leave, ...libUndo(a), expect({ ...f, value: a.value, keyboard: false })]),
    IKB_0401: libCase('', (_, f) => [tap(f), expect({ ...f, focused: true, aboveKeyboard: true })]),
    // Dialogs, loading
    UDG_0101: libCase('open:steps!', (a, f) => [...a.open, expect(f)]),
    UDG_0201: libCase('open:steps! close:step!', (a, f) => [...a.open, expect(f), a.close, notExpect(f)]),
    UDG_0203: libCase('open:steps!', (a, f) => [...a.open, expect(f), back(), notExpect(f)]),
    UDG_0205: libCase('open:steps!', (a, f) => [...autoCase('UDG_0203', a, f), ...autoCase('UDG_0203', a, f)]),
    ULD_0101: libCase('start:steps!', (a, f) => [...a.start, expect(f)]),
    ULD_0501: libCase('start:steps! timeout:int', (a, f) => [...a.start, expect(f), notExpect({ ...f, timeout: a.timeout ?? 15000 })]),
};
function autoCase(fn, a, f) {
    return AUTO_CASES[fn].run(a, f);
}
/** A case done by a tester: what to do, time to do it, then the question */
function testerCase(fn, a, widget) {
    if (a.steps)
        return a.steps;
    const [, name, given, todo, expected] = CASES[fn], title = `${fn.replace('_', '-')} · ${name}`, seconds = a.seconds ?? 30;
    return [
        confirm([title, ...(widget ? [`Widget: ${widget}`] : []), ...(given ? [`Before: ${given}`] : []), `Do: ${todo}`, `Expected: ${expected}`, `You have ${seconds} seconds after Start.`].join('\n\n'), { yes: 'Start', no: 'Cannot do it' }),
        wait(seconds * 1000),
        confirm(`${title}\n\nExpected: ${expected}\n\nIs that what happened?`),
    ];
}
function libComponent(doc, spec, cases, after, writes = true) {
    const c = libCase(spec, () => []);
    return { doc, args: { ...c.args, name: 'str', skip: 'strMap', steps: 'stepsMap', tester: 'bool', ...(writes ? { writes: 'bool' } : {}), pre: 'steps' }, need: c.need, cases, after, writes };
}
/** Goes back to the page when a failed test left [step] open */
const libClose = (step, undo) => [loopWhile(expect({ ...libFind(libOf(step)), timeout: 300 }), undo ?? [back()], { max: 3 })];
const closeShows = (a) => (a.shows ? libClose(a.shows, a.undo) : undefined);
const COMPONENTS = {
    text: libComponent('The cases of a text. label: what it must say; the other values come from the design.', 'color:str font:str fontSize:num fontWeight:int minContrast:num', (a, f, run) => ({
        ...(a.label != null ? { 'UTX-0101': run('UTX_0101', {}, { ...f, label: a.label }) } : {}),
        ...(f.label == null ? { 'UTX-0105': run('UTX_0105') } : {}),
        'UTX-0201': run('UTX_0201'),
        ...(a.font != null || a.fontSize != null || a.fontWeight != null ? { 'UTY-0101': run('UTY_0101', a) } : {}),
        ...(a.color != null ? { 'UCO-0101': run('UCO_0101', { color: a.color }) } : {}),
        'UAC-0401': run('UAC_0401', { min: a.minContrast ?? 4.5 }),
    }), undefined, false),
    button: libComponent('The cases of a button. shows: an expect of what the user sees once its action ran; undo: the steps back to the page (default: back()).', 'shows:step! undo:steps disabled:bool scrolls:bool minSize:num color:str background:str', (a, f, run) => ({
        ...(a.disabled ? { 'ITA-0501': run('ITA_0501', { unchanged: [libGone(a.shows)] }) } : {
            'ITA-0101': run('ITA_0101', a), 'ITA-0301': run('ITA_0301', a), 'ITA-0302': run('ITA_0302', a),
            ...(a.scrolls ? { 'ITA-0303': run('ITA_0303', { unchanged: [libGone(a.shows)] }) } : {}),
            'IDB-0301': run('IDB_0301', a),
        }),
        'ITA-0201': run('ITA_0201', { min: a.minSize }),
        'UTX-0203': run('UTX_0203'),
        ...(a.color != null || a.background != null ? { 'UCO-0101': run('UCO_0101', a) } : {}),
    }), closeShows),
    input: libComponent('The cases of an input. value: a text it accepts; submit, error: the button that checks the form and the message then shown.', 'value:str maxLength:int maxLengthChar:str placeholder:str clear:step required:bool invalid:str submit:step error:step disabled:bool', (a, f, run) => {
        if ((a.required || a.invalid != null) && (!a.submit || !a.error))
            throw new Error('required and invalid need submit and error');
        const value = a.value ?? 'Test 123', off = { 'IIP-0802': run('IIP_0802') };
        if (a.disabled)
            return off;
        return {
            'IFC-0101': run('IFC_0101'),
            'IIP-0101': run('IIP_0101', { value }),
            ...(a.clear ? { 'IIP-0103': run('IIP_0103', { clear: a.clear, value }) } : {}),
            ...(a.maxLength != null ? { 'IIP-0201': run('IIP_0201', { maxLength: a.maxLength, char: a.maxLengthChar }) } : {}),
            ...(a.placeholder != null ? { 'UTX-0302': run('UTX_0302', a) } : {}),
            ...(a.required ? { 'DNL-0101': run('DNL_0101', a), 'DNL-0102': run('DNL_0102', a) } : {}),
            ...(a.invalid != null ? { 'DVL-0202': run('DVL_0202', a), 'DVL-0303': run('DVL_0303', { ...a, valid: value }), 'DVL-0305': run('DVL_0305', a) } : {}),
        };
    }),
    checkbox: libComponent('The cases of a checkbox. checked: its state now.', 'checked:bool! disabled:bool scrolls:bool', (a, f, run) => checkCases(a, f, run)),
    radio: libComponent('The cases of a radio button. other: another one of the group, expect(id: …).', 'other:step!', (a, _, run) => ({ 'IIP-0602': run('IIP_0602', a) })),
    toggle: libComponent('The cases of a switch. checked: its state now.', 'checked:bool! disabled:bool scrolls:bool minSize:num', (a, f, run) => ({ ...checkCases(a, f, run), 'ITA-0201': run('ITA_0201', { min: a.minSize }) })),
    slider: libComponent("The cases of a slider. atMin, atMax: an expect of what shows the value at each end, such as expect('0 %').", 'atMin:step atMax:step minSize:num', (a, _, run) => ({
        ...(a.atMin && a.atMax ? { 'IIP-0605': run('IIP_0605', { atMin: a.atMin, atMax: a.atMax }) } : {}),
        'ITA-0201': run('ITA_0201', { min: a.minSize }),
    })),
    image: libComponent('The cases of an image. broken: the steps that open the page with a broken address; fallback: an expect of what is shown then.', 'broken:steps fallback:step', (a, _, run) => {
        if (!a.broken !== !a.fallback)
            throw new Error('broken and fallback go together');
        const own = {};
        if (a.broken)
            own['UIC-0202'] = [...a.broken, libShown(a.fallback)];
        return own;
    }),
    scrollView: libComponent('The cases of a page or area that scrolls; the widget is an element in it. short: the content is shorter than the screen.', 'short:bool shows:step undo:steps', (a, _, run) => ({
        ...(a.short ? { 'ISC-0102': run('ISC_0102') } : {}),
        ...(a.shows && !a.short ? { 'ITA-0303': run('ITA_0303', { unchanged: [libGone(a.shows)] }), 'ISC-0401': run('ISC_0401', a) } : {}),
    }), closeShows),
    list: libComponent('The cases of a list; the widget is one of its items, at the top. refreshing, refreshed: the sign shown while the list refreshes, and the new data.', 'shows:step undo:steps refreshing:step refreshed:step timeout:int', (a, _, run) => ({
        ...(a.shows ? { 'ITA-0101': run('ITA_0101', a), 'ITA-0303': run('ITA_0303', { unchanged: [libGone(a.shows)] }), 'ISC-0401': run('ISC_0401', a) } : {}),
        ...(a.refreshing && a.refreshed ? { 'ISC-0501': run('ISC_0501', a) } : {}),
        ...(a.refreshing ? { 'DDU-0202': run('DDU_0202', a) } : {}),
    }), closeShows),
    keyboard: libComponent('The cases of the on-screen keyboard; the widget is the input. autofocus: the page opens with the keyboard on this input. leave: the steps that open another page.', 'autofocus:bool value:str leave:steps undo:steps', (a, _, run) => ({
        ...(a.autofocus ? { 'IKB-0102': run('IKB_0102') } : { 'IKB-0110': run('IKB_0110'), 'IKB-0101': run('IKB_0101') }),
        'IKB-0401': run('IKB_0401'),
        ...(a.leave ? { 'IKB-0303': run('IKB_0303', { ...a, value: a.value ?? 'Test 123' }) } : {}),
    })),
    select: libComponent('The cases of a dropdown. value: the text of one of its items.', 'value:str!', (a, _, run) => ({ 'IIP-0501': run('IIP_0501', a) })),
    icon: libComponent('The cases of an icon. size and color come from the design.', 'size:num color:str minContrast:num', (a, _, run) => ({
        ...(a.size != null || a.color != null ? { 'UIC-0401': run('UIC_0401', a) } : {}),
        'UIC-0504': run('UIC_0504', { min: a.minContrast ?? 3 }),
    }), undefined, false),
    dialog: libComponent('The cases of a dialog that Back may close. open: the steps that open it; close: its close / cancel button.', 'open:steps! close:step', (a, _, run) => ({
        'UDG-0101': run('UDG_0101', a),
        ...(a.close ? { 'UDG-0201': run('UDG_0201', a) } : {}),
        'UDG-0203': run('UDG_0203', a), 'UDG-0205': run('UDG_0205', a),
    }), (_, f) => libClose(expect(f))),
    progress: libComponent('The cases of a loading sign. start: the steps that make the app load; timeout: how long that may take, in ms.', 'start:steps! timeout:int', (a, _, run) => ({
        'ULD-0101': run('ULD_0101', a), 'ULD-0501': run('ULD_0501', a),
    })),
};
function checkCases(a, f, run) {
    const unchanged = [expect({ ...f, checked: a.checked })];
    if (a.disabled)
        return { 'ITA-0501': run('ITA_0501', { unchanged }) };
    return { 'IIP-0601': run('IIP_0601', a), 'IDB-0302': run('IDB_0302', a), ...(a.scrolls ? { 'ITA-0303': run('ITA_0303', { unchanged }) } : {}) };
}
/** The suite of `components.<kind>(…)`: a test for each case of its checklist that BIST does with the values given */
function componentSuite(kind, a) {
    const c = COMPONENTS[kind], f = libFind(a);
    if (kind === 'text' && f.id != null)
        f.label = undefined;
    const typeName = Object.keys(WidgetType).find((k) => WidgetType[k] === f.type);
    const shown = a.name ?? `${kind[0].toUpperCase()}${kind.slice(1)} ${f.id ?? f.label ?? f.icon ?? typeName ?? ''}`.trim();
    const own = c.cases(a, f, (fn, x = {}, g = f) => autoCase(fn, x, g)), all = CHECKLISTS[kind].slice(1);
    const skip = (a.skip ?? {}), steps = (a.steps ?? {});
    for (const code of [...Object.keys(skip), ...Object.keys(steps)])
        if (!all.includes(code) && !(code in own))
            throw new Error(`${code} is not a case of ${kind}`);
    for (const [code, why] of Object.entries(skip))
        if (!why.trim())
            throw new Error(`skip: ${code} needs a reason`);
    const units = [];
    const add = (code, list, manual) => units.push({ type: 'case', name: `${code} · ${shown}`, ...(manual ? { manual } : {}), tags: [code], steps: list });
    for (const [code, list] of Object.entries(own))
        if (!(code in skip))
            add(code, steps[code] ?? list);
    for (const code of all) {
        if (code in skip || code in own)
            continue;
        const fn = code.replace('-', '_');
        if (steps[code])
            add(code, steps[code]);
        else if (!a.tester || a.disabled)
            continue;
        else if (fn in AUTO_CASES)
            add(code, [], `BIST can do this case: give the value it needs, or its steps (Bist.testcase.${fn})`);
        else
            add(code, testerCase(fn, {}, shown));
    }
    if (!units.length)
        throw new Error('no case to run; give more values, steps, or tester: true');
    const after = c.after?.(a, f);
    return { type: 'suite', name: shown, ...(a.writes ? { writes: true } : {}), ...(a.pre?.length ? { pre: a.pre } : {}), ...(after?.length ? { after } : {}), units };
}
/** Signatures of `testcase.<code>` and `components.<kind>`, made when asked for (there are more than 1,500) */
const libSigs = new Map();
function libSig(name) {
    const old = libSigs.get(name);
    if (old)
        return old;
    const [, group, fn] = /^(testcase|components)\.(\w+)$/.exec(name) ?? [];
    let sig;
    if (group === 'testcase' && Object.hasOwn(CASES, fn)) {
        const c = Object.hasOwn(AUTO_CASES, fn) ? AUTO_CASES[fn] : null;
        sig = c ? { pos: [], text: !c.noText, named: c.args, kind: 'step', order: Object.keys(c.args), need: c.need } : { pos: [], named: { steps: 'steps', seconds: 'int' }, kind: 'step', order: ['steps', 'seconds'], need: [] };
    }
    else if (group === 'components' && Object.hasOwn(COMPONENTS, fn)) {
        const c = COMPONENTS[fn];
        sig = { pos: [], text: true, named: c.args, kind: 'unit', order: Object.keys(c.args), need: c.need };
    }
    if (sig)
        libSigs.set(name, sig);
    return sig;
}
/** The signature of anything a .bist file can call */
const sigOf = (name) => (Object.hasOwn(BIST_SIGNATURES, name) ? BIST_SIGNATURES[name] : libSig(name));
/** Names of the ready-made test cases: `testcase.ITA_0301`, `components.button` */
export const bistLibNames = () => ({ testcase: Object.keys(CASES), components: Object.keys(COMPONENTS) });
/** What a ready-made test case does ('' for other names) */
export function bistLibDoc(name) {
    if (!libSig(name))
        return '';
    const fn = name.split('.')[1];
    if (name.startsWith('components.'))
        return COMPONENTS[fn].doc;
    const [, title, given, todo, expected] = CASES[fn];
    return `${fn.replace('_', '-')}: ${title}.\n${given ? `Before: ${given}. ` : ''}Do: ${todo}. Expected: ${expected}.${fn in AUTO_CASES ? '' : '\nA tester does it, unless you give the steps.'}`;
}
const DART_WORDS = new Set(('abstract as assert async await base break case catch class const continue covariant default deferred do dynamic else enum export extends ' +
    'extension external factory false final finally for Function get hide if implements import in interface is late library mixin new null of on operator part ' +
    'required rethrow return sealed set show static super switch sync this throw true try type typedef var void when while with yield main').split(' '));
// ---- Lexer ----
function lexBist(src) {
    const toks = [];
    // Inside the ( ) of a for: how many brackets deep
    let forDepth = 0;
    let i = 0, line = 1, col = 1;
    const here = () => ({ line, col, off: i });
    const adv = (n) => {
        for (let k = 0; k < n && i < src.length; k++) {
            if (src[i] === '\n') {
                line++;
                col = 1;
            }
            else
                col++;
            i++;
        }
    };
    const fail = (msg, pos, end) => { throw new BistSyntaxError(msg, pos, end); };
    while (i < src.length) {
        const c = src[i], pos = here();
        if (c === ' ' || c === '\t' || c === '\n' || c === '\r' || c === '﻿') {
            adv(1);
            continue;
        }
        if (src.startsWith('//', i)) {
            while (i < src.length && src[i] !== '\n')
                adv(1);
            continue;
        }
        if (src.startsWith('/*', i)) {
            const j = src.indexOf('*/', i + 2);
            if (j < 0)
                fail('Comment /* is not closed', pos, src.length);
            adv(j + 2 - i);
            continue;
        }
        const raw = (c === 'r' || c === 'R') && (src[i + 1] === "'" || src[i + 1] === '"');
        if (c === "'" || c === '"' || raw) {
            const q0 = raw ? i + 1 : i, q = src[q0];
            const triple = src.startsWith(q.repeat(3), q0);
            const close = triple ? q.repeat(3) : q;
            let j = q0 + close.length, out = '';
            for (;;) {
                if (j >= src.length || (!triple && src[j] === '\n'))
                    fail('String is not closed', pos, j);
                if (src.startsWith(close, j)) {
                    j += close.length;
                    break;
                }
                const ch = src[j];
                if (!raw && ch === '\\') {
                    const e = src[j + 1];
                    const simple = { n: '\n', r: '\r', t: '\t', b: '\b', f: '\f', v: '\v' };
                    if (e in simple) {
                        out += simple[e];
                        j += 2;
                        continue;
                    }
                    if (e === 'x' && /^[0-9a-fA-F]{2}$/.test(src.substr(j + 2, 2))) {
                        out += String.fromCharCode(parseInt(src.substr(j + 2, 2), 16));
                        j += 4;
                        continue;
                    }
                    if (e === 'u') {
                        const m = /^\{([0-9a-fA-F]{1,6})\}|^([0-9a-fA-F]{4})/.exec(src.slice(j + 2));
                        if (!m)
                            fail('Bad \\u escape', pos, j + 2);
                        out += String.fromCodePoint(parseInt(m[1] ?? m[2], 16));
                        j += 2 + m[0].length;
                        continue;
                    }
                    if (e === '\n' || e === undefined)
                        fail('String is not closed', pos, j);
                    out += e;
                    j += 2;
                    continue;
                }
                if (!raw && ch === '$') {
                    const at = { line, col: col + (j - i), off: j };
                    fail('`$` in a string is not supported (no variables) – write \\$ for the character, or use r\'…\'', at, j + 1);
                }
                out += ch;
                j++;
            }
            // Triple-quoted strings drop a newline right after the opening quotes (as Dart does)
            if (triple && out.startsWith('\n'))
                out = out.slice(1);
            else if (triple && out.startsWith('\r\n'))
                out = out.slice(2);
            toks.push({ t: 'str', v: out, pos, end: j });
            adv(j - i);
            continue;
        }
        let m;
        if ((m = /^(0[xX][0-9a-fA-F]+|\d+(\.\d+)?([eE][+-]?\d+)?)/.exec(src.slice(i, i + 40)))) {
            toks.push({ t: 'num', v: Number(m[0]), pos, end: i + m[0].length });
            adv(m[0].length);
            continue;
        }
        if ((m = /^[A-Za-z_][A-Za-z0-9_]*/.exec(src.slice(i, i + 200)))) {
            toks.push({ t: 'id', v: m[0], pos, end: i + m[0].length });
            adv(m[0].length);
            continue;
        }
        const two = src.slice(i, i + 2);
        if (two === '=>' || two === '&&' || two === '||' || (two.length === 2 && COMPARE_OPS.includes(two)) || (forDepth && (two === '++' || two === '--'))) {
            toks.push({ t: two, pos, end: i + 2 });
            adv(2);
            continue;
        }
        if (c === '(')
            forDepth = forDepth || toks[toks.length - 1]?.v === 'for' ? forDepth + 1 : 0;
        if (c === ')' && forDepth)
            forDepth--;
        if ('()[]{},:;.-<>?!'.includes(c) || (c === '=' && forDepth)) {
            toks.push({ t: c, pos, end: i + 1 });
            adv(1);
            continue;
        }
        if (c === '$')
            fail('`$` is not supported (no variables)', pos, i + 1);
        if (c === '=' || c === '+' || c === '*' || c === '&' || c === '|')
            fail(c === '&' || c === '|' ? `"${c}" is not supported – write ${c}${c} between two conditions` : `"${c}" is not supported – a .bist file has no variables or arithmetic; to compare: if (a == b) { … }, with ${COMPARE_OPS.join(' ')}`, pos, i + 1);
        fail(`Unexpected character "${c}"`, pos, i + 1);
    }
    toks.push({ t: 'eof', pos: here(), end: i });
    return toks;
}
/** Blocks among steps, with how they are written */
export const BIST_BLOCKS = {
    if: 'if (left == right) { steps } else { steps }',
    switch: "switch (value) { case 'a': steps; default: steps; }",
    while: 'while (left == right, {max}) { steps }',
    for: 'for (var i = 1; i <= 3; i++) { steps }',
};
/** Commands a .bist file only writes as a block */
const SETTINGS = ['text', 'bool', 'choice'];
const OLD_LOOPS = { loop: BIST_BLOCKS.for, loopWhile: BIST_BLOCKS.while };
class BistParser {
    toks;
    p = 0;
    constructor(toks) {
        this.toks = toks;
    }
    peek(n = 0) { return this.toks[Math.min(this.p + n, this.toks.length - 1)]; }
    next() { return this.toks[Math.min(this.p++, this.toks.length - 1)]; }
    fail(msg, t = this.peek()) { throw new BistSyntaxError(msg, t.pos, Math.max(t.end, t.pos.off + 1)); }
    want(t, what = `"${t}"`) {
        const k = this.peek();
        if (k.t !== t)
            this.fail(`Expected ${what}${k.t === 'eof' ? ' before the end of the file' : `, found ${k.v ?? `"${k.t}"`}`}`, k);
        return this.next();
    }
    /** Skips a type annotation: `List<Object>`, `String?` */
    skipType() {
        this.next();
        if (this.peek().t === '<') {
            let d = 0;
            do {
                const t = this.next();
                if (t.t === '<')
                    d++;
                else if (t.t === '>')
                    d--;
                else if (t.t === 'eof')
                    this.fail('Type is not closed with ">"', t);
            } while (d > 0);
        }
        if (this.peek().t === '?')
            this.next();
    }
    /** What separates the items of a list / block; after the `}` of a block nothing is needed */
    sep(items, close) {
        const last = items[items.length - 1], t = this.peek();
        if (t.t === close)
            return;
        if (t.v === 'else' && t.t === 'id')
            this.fail('else goes right after the } of an if');
        if (close === '}' && t.t === ';') {
            this.next();
            return;
        }
        if (t.t !== ',' && last.block)
            return;
        this.want(',', `"," or "${close}"`);
    }
    /** Steps up to the `}` (left there) or, in a switch, the next case */
    blockItems(open, inSwitch = false) {
        const items = [];
        const over = () => this.peek().t === '}' || (inSwitch && this.peek().t === 'id' && (this.peek().v === 'case' || this.peek().v === 'default'));
        while (!over()) {
            if (this.peek().t === '.' && this.peek(1).t === '.')
                this.fail('Spread (...) is not needed: a list inside a list of steps is flattened');
            if (inSwitch && this.peek().v === 'break') {
                this.next();
                if (!over())
                    this.want(';');
                continue;
            }
            items.push(this.expr());
            if (!(inSwitch && over()))
                this.sep(items, '}');
        }
        return { k: 'list', items, pos: open.pos, end: this.peek().end };
    }
    /** `{ steps }` */
    block(what) {
        const list = this.blockItems(this.want('{', `"{" with the steps to run: ${what} { tap(…), }`));
        this.next();
        return list;
    }
    /** Conditions joined by && and || (&& binds tighter), with ( ) → and([…]), or([…]) */
    condition(word, op = '||') {
        const part = () => {
            if (op === '||')
                return this.condition(word, '&&');
            if (this.peek().t === '!') {
                const not = this.next(), c = this.peek().t === '(' || this.peek().t === '!' ? part() : this.check(word, true);
                return { k: 'call', name: 'not', args: [c], named: [], pos: not.pos, end: c.end };
            }
            if (this.peek().t !== '(')
                return this.check(word);
            this.next();
            const inner = this.condition(word);
            if (this.peek().t === ',' && this.peek(1).t === ')')
                this.next();
            this.want(')', '")"');
            if (COMPARE_OPS.includes(this.peek().t))
                this.fail('( ) goes around whole conditions, not around a value');
            return inner;
        };
        const items = [part()];
        while (this.peek().t === op) {
            this.next();
            items.push(part());
        }
        if (items.length === 1)
            return items[0];
        const pos = items[0].pos, end = items[items.length - 1].end;
        return { k: 'call', name: op === '||' ? 'or' : 'and', args: [{ k: 'list', items, pos, end }], named: [], pos, end };
    }
    /** `a == b`, `expect(…)`, `notExpect(…)`, or a function of the file that returns one */
    check(word, negated = false) {
        const left = this.expr(), op = this.peek();
        if (!COMPARE_OPS.includes(op.t)) {
            if (left.k === 'call' && left.name !== 'tc')
                return left;
            // `env.isLogged`: a value that is true or false
            if (left.k === 'call' || left.k === 'ref' || (left.k === 'member' && VALUE_ROOTS.includes(left.name.split('.')[0])) || (left.k === 'lit' && (typeof left.v === 'boolean' || (typeof left.v === 'string' && left.v.includes('{{'))))) {
                const at = { pos: left.pos, end: left.end };
                return { k: 'call', name: 'compare', args: [left, { k: 'lit', v: '==', ...at }, { k: 'lit', v: true, ...at }], named: [], ...at };
            }
            this.fail(`${word} compares two values: ${word} (a == b) { … } with one of ${COMPARE_OPS.join(' ')}, or takes a value that is true or false, expect(…) or notExpect(…)`, op);
        }
        if (negated)
            this.fail('Put the comparison in ( ): !(a == b)', op);
        this.next();
        const right = this.expr();
        if (COMPARE_OPS.includes(this.peek().t))
            this.fail(`A comparison has two sides – join comparisons with && or ||`);
        return { k: 'call', name: 'compare', args: [left, { k: 'lit', v: op.t, pos: op.pos, end: op.end }, right], named: [], pos: left.pos, end: right.end };
    }
    /** The named parameters after a condition, up to its `)`: `if (a == b, note: '…')` */
    condArgs() {
        const named = [];
        while (this.peek().t !== ')') {
            this.want(',', '")" after the condition');
            if (this.peek().t === ')')
                break;
            const n = this.want('id', 'a parameter like note: …');
            this.want(':', '":"');
            if (named.some((x) => x.name === n.v))
                this.fail(`Parameter "${n.v}" is given twice`, n);
            named.push({ name: n.v, pos: n.pos, end: n.end, value: this.expr() });
        }
        this.next();
        return named;
    }
    /** `if (…) { … } else { … }` → if(condition, [steps], else: […]); `while (…) { … }` → loopWhile(condition, [steps]) */
    condExpr(k) {
        const word = k.v;
        this.want('(', `"(" after ${word}`);
        const cond = this.condition(word), named = this.condArgs(), steps = this.block(`${word} (…)`);
        let end = steps.end;
        if (word === 'if' && this.peek().t === 'id' && this.peek().v === 'else') {
            const e = this.next();
            let value;
            if (this.peek().v === 'if') {
                const inner = this.condExpr(this.next());
                value = { k: 'list', items: [inner], pos: inner.pos, end: inner.end };
            }
            else
                value = this.block('else');
            if (!value.items.length)
                this.fail('else needs at least one step', e);
            named.push({ name: 'else', pos: e.pos, end: e.end, value });
            end = value.end;
        }
        return { k: 'call', name: word === 'if' ? 'if' : 'loopWhile', block: true, args: [cond, steps], named, pos: k.pos, end };
    }
    /** `switch (v) { case 'a': …; default: …; }` → if (v == 'a') { … } else … */
    switchExpr(k) {
        this.want('(', '"(" after switch');
        const value = this.expr();
        this.want(')', '")" after the value of the switch');
        this.want('{', '"{" with the cases: switch (…) { case \'a\': …; default: … }');
        const cases = [];
        while (this.peek().t !== '}') {
            const at = this.want('id', 'case … : or default:');
            if (at.v !== 'case' && at.v !== 'default')
                this.fail('Expected case … : or default:', at);
            if (cases.some((c) => !c.value))
                this.fail('default is the last one of a switch', at);
            const v = at.v === 'case' ? this.expr() : undefined;
            if (v?.k === 'lit' && cases.some((c) => c.value?.k === 'lit' && c.value.v === v.v))
                this.fail(`case ${JSON.stringify(v.v)} is there twice`, at);
            const steps = this.blockItems(this.want(':', `":" after ${at.v}`), true);
            if (!steps.items.length)
                this.fail(`${at.v} needs at least one step`, at);
            cases.push({ at, value: v, steps });
        }
        const end = this.next().end;
        if (!cases[0]?.value)
            this.fail('A switch needs at least one case', k);
        let made, other;
        for (const c of cases.reverse()) {
            if (!c.value) {
                other = c.steps;
                continue;
            }
            const cond = { k: 'call', name: 'compare', args: [value, { k: 'lit', v: '==', pos: c.at.pos, end: c.at.end }, c.value], named: [], pos: c.at.pos, end: c.value.end };
            made = { k: 'call', name: 'if', block: true, args: [cond, c.steps], named: other ? [{ name: 'else', pos: c.at.pos, end: c.at.end, value: other }] : [], pos: c.at.pos, end };
            other = { k: 'list', items: [made], pos: made.pos, end };
        }
        return { ...made, pos: k.pos };
    }
    /** `for (var i = 1; i <= 3; i++) { … }` → loop(1, 3, [ … ]); the counter is always i ({{i}}) */
    forExpr(k) {
        const form = 'for (var i = 1; i <= 3; i++) { … }';
        const name = () => { const t = this.want('id', `i – ${form}`); if (t.v !== 'i')
            this.fail(`The counter of a for is always i, read as '{{i}}' – ${form}`, t); };
        this.want('(', '"(" after for');
        if (this.peek().t === 'id' && ['var', 'int'].includes(this.peek().v))
            this.next();
        name();
        this.want('=', `"=" – ${form}`);
        const from = this.expr();
        this.want(';');
        name();
        const op = this.next();
        if (!['<', '<=', '>', '>='].includes(op.t))
            this.fail(`Expected one of < <= > >= – ${form}`, op);
        let to = this.expr();
        this.want(';');
        name();
        const step = this.next(), dir = op.t[0] === '<' ? 1 : -1;
        if (step.t !== (dir > 0 ? '++' : '--'))
            this.fail(`Expected ${dir > 0 ? 'i++ (counts up to' : 'i-- (counts down to'} the last value) – ${form}`, step);
        if (op.t.length === 1) {
            if (to.k !== 'lit' || typeof to.v !== 'number')
                this.fail(`Use ${op.t}= with a value that is not written as a number`, op);
            to = { ...to, v: to.v - dir };
        }
        const named = this.condArgs(), steps = this.block('for (…)');
        return { k: 'call', name: 'loop', block: true, dir, args: [from, to, steps], named, pos: k.pos, end: steps.end };
    }
    expr() {
        const k = this.next();
        if (k.t === 'str') {
            // Adjacent strings are joined, as in Dart: 'a' 'b'
            let v = k.v, end = k.end;
            while (this.peek().t === 'str') {
                const s = this.next();
                v += s.v;
                end = s.end;
            }
            return { k: 'lit', v, pos: k.pos, end };
        }
        if (k.t === 'num')
            return { k: 'lit', v: k.v, pos: k.pos, end: k.end };
        if (k.t === '-' && this.peek().t === 'num') {
            const n = this.next();
            return { k: 'lit', v: -n.v, pos: k.pos, end: n.end };
        }
        if (k.t === '[') {
            const items = [];
            while (this.peek().t !== ']') {
                if (this.peek().t === '.' && this.peek(1).t === '.')
                    this.fail('Spread (...) is not needed: a list inside a list of steps is flattened');
                items.push(this.expr());
                this.sep(items, ']');
            }
            return { k: 'list', items, pos: k.pos, end: this.next().end };
        }
        if (k.t === '{') {
            const entries = [];
            while (this.peek().t !== '}') {
                // `{name: 'x'}` is `{'name': 'x'}`
                const bare = this.peek().t === 'id' && this.peek(1).t === ':' ? this.next() : null;
                const key = bare ? { k: 'lit', v: bare.v, pos: bare.pos, end: bare.end } : this.expr();
                this.want(':', '":" after the map key');
                entries.push({ key, value: this.expr() });
                if (this.peek().t !== '}')
                    this.want(',', '"," or "}"');
            }
            return { k: 'map', entries, pos: k.pos, end: this.next().end };
        }
        if (k.t === 'id') {
            const name = k.v;
            if (name === 'true' || name === 'false')
                return { k: 'lit', v: name === 'true', pos: k.pos, end: k.end };
            if (name === 'null')
                return { k: 'lit', v: null, pos: k.pos, end: k.end };
            if (name === 'const' && ['[', '{'].includes(this.peek().t))
                return this.expr();
            if (this.peek().t === '(') {
                if (name === 'if' || name === 'while')
                    return this.condExpr(k);
                if (name === 'switch')
                    return this.switchExpr(k);
                if (name === 'for')
                    return this.forExpr(k);
                if (OLD_LOOPS[name])
                    this.fail(`${name}(…) is not used in a .bist file any more – write ${OLD_LOOPS[name]}`, k);
            }
            if (VALUE_ROOTS.includes(name) && this.peek().t === '.') {
                let path = name, end = k.end;
                while (this.peek().t === '.') {
                    this.next();
                    const part = this.want('id', `a name after "${path}." (letters without accents, digits, _)`);
                    path += `.${part.v}`;
                    end = part.end;
                }
                if (name === 'setting' && path.split('.').length > 2)
                    throw new BistSyntaxError(`A setting is one value: ${path.split('.').slice(0, 2).join('.')}`, k.pos, end);
                if (name === 'arb') {
                    if (path.split('.').length > 2)
                        throw new BistSyntaxError(`A text of the app has one name: ${path.split('.').slice(0, 2).join('.')}`, k.pos, end);
                    if (this.peek().t !== '(')
                        return { k: 'member', name: path, pos: k.pos, end };
                    this.next();
                    const named = [];
                    while (this.peek().t !== ')') {
                        const n = this.want('id', `the name of a value: ${path}(name: …)`);
                        this.want(':', '":"');
                        const value = this.expr();
                        named.push({ name: n.v, pos: n.pos, end: value.end, value });
                        if (this.peek().t !== ')')
                            this.want(',', '"," or ")"');
                    }
                    return { k: 'member', name: path, named, pos: k.pos, end: this.next().end };
                }
                if (this.peek().t === '(')
                    throw new BistSyntaxError(`${path} is a value, not a function`, k.pos, end);
                return { k: 'member', name: path, pos: k.pos, end };
            }
            let full = name, end = k.end;
            if (this.peek().t === '.' && this.peek(1).t === 'id') {
                this.next();
                let m = this.next();
                // `Bist.testcase.ITA_0301(…)`, as in Dart
                if (name === 'Bist' && (m.v === 'testcase' || m.v === 'components') && this.peek().t === '.' && this.peek(1).t === 'id') {
                    this.next();
                    const fn = this.next();
                    m = { ...fn, v: `${m.v}.${fn.v}` };
                    full = '';
                }
                full = full ? `${name}.${m.v}` : m.v;
                end = m.end;
                if (this.peek().t !== '(')
                    return { k: 'member', name: full, pos: k.pos, end };
            }
            if (this.peek().t !== '(') {
                if (name === 'else')
                    this.fail('else goes right after the } of an if, with no comma', k);
                if (DART_WORDS.has(name) && !['type'].includes(name))
                    this.fail(`"${name}" is not supported in a .bist file (only calls, strings, numbers, lists, maps)`, k);
                return { k: 'ref', name, pos: k.pos, end };
            }
            this.next();
            const args = [], named = [];
            while (this.peek().t !== ')') {
                if (this.peek().t === 'id' && this.peek(1).t === ':') {
                    const n = this.next();
                    this.next();
                    if (named.some((x) => x.name === n.v))
                        this.fail(`Parameter "${n.v}" is given twice`, n);
                    named.push({ name: n.v, pos: n.pos, end: n.end, value: this.expr() });
                }
                else {
                    if (named.length)
                        this.fail('Positional arguments must come before named ones (name: value)');
                    args.push(this.expr());
                }
                if (this.peek().t !== ')')
                    this.want(',', '"," or ")"');
            }
            return { k: 'call', name: full, args, named, pos: k.pos, end: this.next().end };
        }
        if (k.t === 'eof')
            this.fail('Unexpected end of the file', k);
        this.fail(`Unexpected ${k.v != null ? `"${k.v}"` : `"${k.t}"`}`, k);
    }
    /** The file: helper functions and one call such as `suite(…);` (root; null = functions only) */
    program() {
        const helpers = new Map();
        const imports = [];
        let root = null, end = 0;
        while (this.peek().t !== 'eof') {
            const t = this.peek();
            if (t.t === 'id' && t.v === 'import' && this.peek(1).t === 'str' && /\.bist$/i.test(this.peek(1).v)) {
                if (root || helpers.size)
                    this.fail('Imports go at the top of the file, before the functions', t);
                this.next();
                const im = { target: this.next().v, pos: t.pos, end: 0 };
                if (this.peek().t === 'id' && this.peek().v === 'as') {
                    this.next();
                    im.asTok = this.want('id', 'a name after "as"');
                    im.as = im.asTok.v;
                    if (BIST_SIGNATURES[im.as] || RESERVED_NAMES.includes(im.as) || BIST_ENUMS[im.as] || im.as === 'BistSetting' || DART_WORDS.has(im.as))
                        this.fail(`"${im.as}" already means something – give the import another name`, im.asTok);
                }
                im.end = this.want(';', '";" at the end of the import (import \'x.bist\'; or import \'x.bist\' as x;)').end;
                imports.push(im);
                continue;
            }
            if (t.t === 'id' && (t.v === 'import' || t.v === 'library' || t.v === 'part')) {
                while (this.peek().t !== ';' && this.peek().t !== 'eof')
                    this.next();
                this.want(';');
                continue;
            }
            if (t.t === 'id' && FILE_CALLS.includes(t.v) && this.peek(1).t === '(') {
                if (root)
                    this.fail(`A file holds one item, this one has ${root.name}(…) already – put tests in a suite(…), or in a file of their own`, t);
                root = this.expr();
                end = this.want(';', `";" at the end of ${t.v}(…)`).end;
                continue;
            }
            // Optional return type: `List<Object> login(…)`
            if (t.t === 'id' && (this.peek(1).t === 'id' || this.peek(1).t === '<' || this.peek(1).t === '?'))
                this.skipType();
            const name = this.want('id', 'suite(…); or a function like login(user) => [ … ];');
            if (name.v === 'main')
                this.fail('Write the item by itself: script(…); suite(…); sequence(…); or test(…);', name);
            if (BIST_BLOCKS[name.v])
                this.fail(`"${name.v}" is a word of the language – give the helper another name`, name);
            if (RESERVED_NAMES.includes(name.v))
                this.fail(`"${name.v}" already means something – give the helper another name`, name);
            if (BIST_SIGNATURES[name.v])
                this.fail(`"${name.v}" is a BIST command – give the helper another name`, name);
            this.want('(', '"(" – the top level only has functions, name(a, b) => …; and one item, such as suite(…);');
            const params = [];
            while (this.peek().t !== ')') {
                if (this.peek().t === 'id' && (this.peek(1).t === 'id' || this.peek(1).t === '<' || this.peek(1).t === '?'))
                    this.skipType();
                const pn = this.want('id', 'a parameter name');
                if (RESERVED_NAMES.includes(pn.v))
                    this.fail(`"${pn.v}" already means something – give the parameter another name`, pn);
                if (params.includes(pn.v))
                    this.fail(`Parameter "${pn.v}" is declared twice`, pn);
                params.push(pn.v);
                if (this.peek().t !== ')')
                    this.want(',', '"," or ")"');
            }
            this.next();
            if (this.peek().t === '{')
                this.fail('Use `=> …;` – function bodies { } are not supported');
            this.want('=>', '"=>"');
            const body = this.expr();
            end = this.want(';', '";" at the end of the function').end;
            const h = { name: name.v, params, body, pos: name.pos, end };
            if (helpers.has(h.name))
                this.fail(`Function ${h.name} is declared twice`, name);
            helpers.set(h.name, h);
        }
        for (const im of imports)
            if (im.as && helpers.has(im.as))
                this.fail(`"${im.as}" is also a function of this file – give the import another name`, im.asTok);
        return { helpers, root, imports, end };
    }
    /** Exactly one expression (the code of one item in BIST Editor), an optional "," or ";" after it */
    single() {
        if (this.peek().t === 'eof')
            this.fail('Write one test(…), suite(…) or sequence(…)');
        const a = this.expr();
        if (this.peek().t === ',' || this.peek().t === ';')
            this.next();
        if (this.peek().t !== 'eof')
            this.fail('Only one item here – the code of one test(…), suite(…) or sequence(…)');
        return a;
    }
    /** `pre: [ … ], steps: [ … ]` – the code of one item in BIST Editor */
    sections() {
        const out = [];
        while (this.peek().t !== 'eof') {
            const n = this.want('id', 'a section like steps: [ … ]');
            this.want(':', '":"');
            if (out.some((x) => x.name === n.v))
                this.fail(`"${n.v}" is given twice`, n);
            out.push({ name: n.v, pos: n.pos, end: n.end, value: this.expr() });
            if (this.peek().t !== 'eof')
                this.want(',', '","');
        }
        return out;
    }
}
// ---- Evaluation: AST → script JSON ----
const kindOf = new WeakMap();
const posOf = new WeakMap();
/** The call that made a unit / script (its named arguments: the source of pre, units… for writing a node again) */
const astOf = new WeakMap();
/** Units / steps made inside a helper: the helper call in the script that made them */
const viaOf = new WeakMap();
/** The test, suite or sequence that is a whole file of a project, and the group it is in */
const fileOf = new WeakMap();
/** A suite of a project that stands for a folder, or for the files with the same `group:` */
const groupOf = new WeakMap();
/** `group:` of a unit, `order:`, `texts:` of a script: not in the JSON */
const givenOf = new WeakMap();
/** Stands for a helper parameter while matching a helper against steps (never in real text: control characters + a tag) */
const MARK = '\u0001\u0002bist-param-';
const isMarker = (v) => typeof v === 'string' && v.startsWith(MARK) && /^\d+$/.test(v.slice(MARK.length));
const flatDeep = (v) => v.flatMap((x) => (Array.isArray(x) ? flatDeep(x) : [x]));
const issueAt = (message, pos, end) => ({ line: pos.line, col: pos.col, from: pos.off, to: Math.max(end, pos.off + 1), message });
const enumHint = (g) => Object.keys(BIST_ENUMS[g]).map((v) => `${g}.${v}`).join(' | ');
/** Closest name (for "did you mean") */
function closest(word, names) {
    const d = (a, b) => {
        const m = Array.from({ length: a.length + 1 }, (_, i) => [i, ...Array(b.length).fill(0)]);
        for (let j = 1; j <= b.length; j++)
            m[0][j] = j;
        for (let i = 1; i <= a.length; i++)
            for (let j = 1; j <= b.length; j++)
                m[i][j] = Math.min(m[i - 1][j] + 1, m[i][j - 1] + 1, m[i - 1][j - 1] + (a[i - 1].toLowerCase() === b[j - 1].toLowerCase() ? 0 : 1));
        return m[a.length][b.length];
    };
    let best = null, bd = Math.max(2, Math.floor(word.length / 3)) + 1;
    for (const n of names) {
        const x = d(word, n);
        if (x < bd) {
            bd = x;
            best = n;
        }
    }
    return best;
}
/** `{account: choice(…)}` → the settings of the JSON, each with its name as id */
const settingList = (named) => Object.entries(named).filter(([, s]) => s).map(([id, s]) => ({ id, ...s }));
class BistEval {
    helpers;
    lenient;
    file;
    texts;
    issues = [];
    via = null;
    /** Units with a group: only the one that is the whole file can have it */
    grouped = [];
    /** Every data.x and setting.x read, to check the names when all of them are known */
    reads = [];
    constructor(helpers, lenient = false, file, texts = null) {
        this.helpers = helpers;
        this.lenient = lenient;
        this.file = file;
        this.texts = texts;
    }
    bad(message, n) {
        if (this.lenient)
            return;
        const file = 'file' in n ? n.file : this.file;
        this.issues.push({ ...issueAt(message, n.pos, n.end), ...(file ? { file } : {}) });
    }
    read(root, name, n) { this.reads.push({ root, name, at: { pos: n.pos, end: n.end, file: this.file } }); }
    /** Says which data.x and setting.x are not there. [data], [setting]: the names there are, `user.name` for those in a map */
    checkReads(data, setting) {
        for (const { root, name, at } of this.reads) {
            const [own, other, where] = root === 'data' ? [data, setting, 'setting'] : [setting, data, 'data'];
            const [first] = name.split('.');
            // Inside a value whose names are not written as a map (what a function gives): not known here
            if (own.has(name) || (own.has(first) && ![...own].some((x) => x.startsWith(`${first}.`))))
                continue;
            const near = closest(name, [...own]);
            this.bad(other.has(first) ? `"${first}" is in ${where}: write ${where}.${name}` : `Nothing is called ${root}.${name}${near ? ` – did you mean ${root}.${near}?` : ''}`, at);
        }
    }
    /** The names in the maps of [n], a value of data */
    checkNames(n) {
        for (const x of n.items ?? [])
            this.checkNames(x);
        for (const { key, value } of n.entries ?? []) {
            if (key.k === 'lit' && typeof key.v === 'string' && !DATA_KEY.test(key.v))
                this.bad(`The ${nameRule(key.v)}`, key);
            this.checkNames(value);
        }
    }
    /** Runs [f] as code of the file where [h] is declared */
    inside(h, f) {
        const { helpers, file } = this;
        if (h.scope) {
            this.helpers = h.scope;
            this.file = h.file;
        }
        try {
            return f();
        }
        finally {
            this.helpers = helpers;
            this.file = file;
        }
    }
    /** The groups given to units that are not [whole] (the units that are a whole file) */
    checkGroups(whole = []) {
        for (const g of this.grouped)
            if (!whole.includes(g.unit))
                this.bad('group is only for the test, suite or sequence that is a whole file of components, screens or workflows', { ...(g.at.named.find((x) => x.name === 'group') ?? g.at), ...(g.file ? { file: g.file } : {}) });
    }
    /** `arb.added(name: 'Tea')` → `{{arb.added(name: 'Tea')}}`: the text is put in when the .json is made ([withTexts]) */
    arb(n, env, depth) {
        const key = n.name.slice(4), before = this.issues.length, args = {};
        for (const x of n.named ?? []) {
            const v = this.ev(x.value, env, depth);
            if (this.lenient && typeof v === 'string' && v.includes(MARK))
                throw new Error('a text with a parameter in it');
            if (x.name in args)
                this.bad(`${x.name} is already given`, x);
            else if (typeof v === 'string' || typeof v === 'number')
                args[x.name] = v;
            else if (v !== undefined)
                this.bad(`arb.${key}: ${x.name} must be a text or a number`, x);
        }
        const t = this.texts;
        if (t && this.issues.length === before) {
            if (!Object.hasOwn(t.of[t.base], key)) {
                const near = closest(key, Object.keys(t.of[t.base]));
                this.bad(`The app has no text called ${key}${near ? ` – did you mean arb.${near}?` : ''}`, n);
            }
            else {
                const params = arbParams(t, key), named = Object.keys(args), form = `arb.${key}(${params.map((p) => `${p}: …`).join(', ')})`;
                const more = named.find((x) => !params.includes(x)), less = params.filter((p) => !(p in args));
                if (more)
                    this.bad(params.length ? `arb.${key} has no "${more}" – ${form}` : `arb.${key} takes no values`, n.named.find((x) => x.name === more));
                else if (less.length)
                    this.bad(`arb.${key} needs ${less.join(', ')} – ${form}`, n);
                else
                    for (const l of Object.keys(t.of)) {
                        const r = arbText(t, key, l, args);
                        if ('error' in r) {
                            this.bad(`arb.${key}: ${r.error}`, n);
                            break;
                        }
                    }
            }
        }
        return this.issues.length === before ? `{{arb.${arbCode(key, args)}}}` : undefined;
    }
    /** [operand]: a side of the comparison of an `if` */
    ev(n, env, depth, operand = false) {
        if (n.k === 'lit') {
            // In a text: '{{setting.account}}'
            return typeof n.v !== 'string' ? n.v : n.v.replace(/\{\{arb\.([^{}]+)\}\}/g, (_, x) => {
                const a = arbAst(x);
                return a ? String(this.arb({ ...a, pos: n.pos, end: n.end }, env, depth) ?? '') : (this.bad(`{{arb.${x}}} can't be read – write {{arb.key}}`, n), '');
            }).replace(/\{\{(setting|data)\.([A-Za-z0-9_.]+)\}\}/g, (_, g, x) => { this.read(g, x, n); return valueText(g, x); });
        }
        if (n.k === 'list')
            return n.items.map((x) => this.ev(x, env, depth));
        if (n.k === 'map') {
            const o = {};
            for (const { key, value } of n.entries) {
                const k = this.ev(key, env, depth);
                if (typeof k !== 'string') {
                    this.bad('Map keys must be strings', key);
                    continue;
                }
                if (Object.hasOwn(o, k))
                    this.bad(`The key '${k}' is given twice`, key);
                o[k] = this.ev(value, env, depth);
            }
            kindOf.set(o, 'map');
            return o;
        }
        if (n.k === 'ref') {
            if (n.name in env)
                return env[n.name];
            if (BIST_ENUMS[n.name])
                return void this.bad(`Write a value: ${enumHint(n.name)}`, n);
            const enumOwner = Object.keys(BIST_ENUMS).find((g) => n.name in BIST_ENUMS[g]);
            this.bad(`Unknown name "${n.name}"${operand ? ` – a value stored during the run is written '{{${n.name}}}'` : enumOwner ? ` – did you mean ${enumOwner}.${n.name}?` : Object.keys(env).length ? ` (parameters: ${Object.keys(env).join(', ')})` : ''}`, n);
            return undefined;
        }
        if (n.k === 'member') {
            const [g, v] = n.name.split('.');
            if (g === 'arb')
                return this.arb(n, env, depth);
            if (VALUE_ROOTS.includes(g)) {
                if (g !== 'env')
                    this.read(g, n.name.slice(g.length + 1), n);
                return valueText(g, n.name.slice(g.length + 1));
            }
            if (BIST_ENUMS[g] && v in BIST_ENUMS[g])
                return BIST_ENUMS[g][v];
            this.bad(BIST_ENUMS[g] ? `${g} has no value "${v}" – ${enumHint(g)}` : `Unknown name "${n.name}"`, n);
            return undefined;
        }
        return this.call(n, env, depth);
    }
    call(n, env, depth) {
        const name = n.name;
        if (depth > 40) {
            this.bad('Helper functions call each other too deeply (a loop?)', n);
            return undefined;
        }
        const user = this.helpers.get(name);
        if (user) {
            if (n.named.length)
                this.bad(`${name}(…) takes no named arguments`, n.named[0]);
            if (n.args.length !== user.params.length)
                this.bad(`${name} takes ${user.params.length} argument(s) (${user.params.join(', ')}), not ${n.args.length}`, n);
            const e = {};
            user.params.forEach((p, i) => (e[p] = n.args[i] ? this.ev(n.args[i], env, depth) : undefined));
            const outer = this.via === null;
            if (outer)
                this.via = { name, pos: n.pos, end: n.end, file: this.file };
            try {
                return this.inside(user, () => this.ev(user.body, e, depth + 1));
            }
            finally {
                if (outer)
                    this.via = null;
            }
        }
        const sig = sigOf(name);
        if (!sig) {
            const group = /^(testcase|components)\./.exec(name)?.[1];
            const near = closest(name, [...(group ? bistLibNames()[group].map((x) => `${group}.${x}`) : Object.keys(BIST_SIGNATURES)), ...this.helpers.keys()]);
            this.bad(`Unknown command "${name}"${near ? ` – did you mean ${near}?` : ''}`, { pos: n.pos, end: n.pos.off + name.length });
            for (const a of n.args)
                this.ev(a, env, depth);
            for (const a of n.named)
                this.ev(a.value, env, depth);
            return undefined;
        }
        const before = this.issues.length;
        const slots = [...sig.pos, ...(sig.text ? [['label', 'str']] : [])];
        const vals = {};
        n.args.forEach((a, i) => {
            const v = this.ev(a, env, depth, name === 'compare');
            if (i >= slots.length)
                return this.bad(`${name} takes ${slots.length} positional argument(s)${slots.length ? ` (${slots.map((s) => s[0]).join(', ')})` : ''} – give the others by name, e.g. ${Object.keys(sig.named)[0] ?? 'id'}: …`, a);
            vals[slots[i][0]] = this.conv(slots[i][1], v, a, name, slots[i][0]);
        });
        for (const x of n.named) {
            const ty = sig.named[x.name] ?? sig.open;
            const v = this.ev(x.value, env, depth);
            if (sig.kind === 'data' || (x.name === 'data' && ty === 'map'))
                this.checkNames(x.value);
            if (!ty) {
                const near = closest(x.name, Object.keys(sig.named));
                this.bad(`${name} has no parameter "${x.name}"${near ? ` – did you mean ${near}?` : ''} (has: ${Object.keys(sig.named).join(', ') || 'none'})`, x);
                continue;
            }
            if (x.name in vals) {
                this.bad(`${x.name} is already given`, x);
                continue;
            }
            vals[x.name] = this.conv(ty, v, x.value, name, x.name);
        }
        for (const [k] of sig.pos)
            if (!(k in vals))
                this.bad(`${name} needs ${k} – ${name}(${sig.pos.map((s) => s[0]).join(', ')}${Object.keys(sig.named).length ? ', …' : ''})`, n);
        // A template (toBist) can't tell the direction of a loop between two parameters
        if (n.dir === -1 && [vals.from, vals.to].some((x) => typeof x === 'string' && x.startsWith(MARK)))
            throw new Error('counts down between parameters');
        if (n.dir && typeof vals.from === 'number' && typeof vals.to === 'number' && (vals.to - vals.from) * n.dir < 0)
            this.bad(`This for never runs: from ${vals.from} to ${vals.to}`, n);
        const lib = Object.hasOwn(BIST_SIGNATURES, name) ? undefined : libSig(name);
        return lib ? this.ready(name, lib.need, vals, n, before) : this.make(name, sig, vals, n, before);
    }
    /** `testcase.…`: its steps, `components.…`: its suite; made here, so like those of a helper they are changed at the call */
    ready(name, need, vals, n, before) {
        for (const k of need)
            if (vals[k] === undefined)
                this.bad(`${name} needs ${k}`, n);
        if (this.issues.length !== before)
            return undefined;
        // While looking for its calls in steps: only values that go into the steps as they are
        if (this.lenient && Object.entries(vals).some(([k, v]) => isMarker(v) && KEY_TYPES[k] !== 'str'))
            return undefined;
        const [group, fn] = name.split('.');
        let made;
        try {
            made = JSON.parse(JSON.stringify(group === 'components' ? componentSuite(fn, vals) : fn in AUTO_CASES ? autoCase(fn, vals, libFind(vals)) : testerCase(fn, vals)));
        }
        catch (e) {
            if (this.lenient)
                throw e;
            return void this.bad(`${name}: ${e.message}`, n);
        }
        const at = { pos: n.pos, end: n.end, file: this.file }, via = this.via ?? { name, ...at };
        const tag = (o) => {
            kindOf.set(o, o.cmd ? 'step' : 'unit');
            posOf.set(o, at);
            viaOf.set(o, via);
            if (o.condition)
                tag(o.condition);
            for (const k of ['pre', 'after', 'steps', 'else', 'conditions', 'onError', 'units'])
                if (Array.isArray(o[k]))
                    o[k].forEach(tag);
        };
        [made].flat().forEach(tag);
        return made;
    }
    /** Checks a value against the parameter type; returns undefined (and reports) when wrong */
    conv(ty, v, at, fn, key) {
        if (v === undefined || v === null)
            return undefined;
        if (this.lenient && (isMarker(v) || (Array.isArray(v) && flatDeep(v).some(isMarker))))
            return v;
        const wrong = (what) => void this.bad(`${fn}: ${key} must be ${what}`, at);
        switch (ty) {
            case 'str': return typeof v === 'string' ? v : wrong('a string');
            case 'int': return typeof v === 'number' && Number.isInteger(v) ? v : wrong('a whole number');
            case 'num': return typeof v === 'number' ? v : wrong('a number');
            // `enable: true` is the default: not written, so that apps with an older BIST still read the file
            case 'bool': return typeof v !== 'boolean' ? wrong('true or false') : key === 'enable' && v ? undefined : v;
            case 'scalar': return ['string', 'number', 'boolean'].includes(typeof v) ? v : wrong('a text, a number or true / false');
            case 'since': return v === 'case' || v === 'run' || (typeof v === 'number' && Number.isInteger(v)) ? v : wrong("'case', 'run' or a step number");
            case 'body': return typeof v === 'string' || (typeof v === 'object' && !kindOf.has(v)) || kindOf.get(v) === 'map' || Array.isArray(v) ? v : wrong('JSON text, a map or a list');
            case 'any': return v;
            case 'enum': {
                const g = ENUM_OF[key], vals = Object.values(BIST_ENUMS[g]);
                return typeof v === 'string' && vals.includes(v) ? v : wrong(enumHint(g));
            }
            case 'map': return v && typeof v === 'object' && !Array.isArray(v) && kindOf.get(v) === 'map' ? v : wrong("a map like {'key': 'value'}");
            case 'strMap': return v && typeof v === 'object' && !Array.isArray(v) && kindOf.get(v) === 'map' && Object.values(v).every((x) => typeof x === 'string') ? v : wrong("a map of strings like {'android:com.example.app': '1.0.0'}");
            case 'strList': return Array.isArray(v) && v.every((x) => typeof x === 'string') ? v : wrong("a list of strings like ['a', 'b']");
            case 'stepsMap': {
                if (!v || typeof v !== 'object' || kindOf.get(v) !== 'map')
                    return wrong("a map of steps like {'ITA-0102': [tap('Save')]}");
                return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, this.conv('steps', x, at, fn, `${key} '${k}'`)]));
            }
            case 'step': return v && typeof v === 'object' && kindOf.get(v) === 'step' ? v : wrong('a command like expect(…)');
            case 'setting': return v && typeof v === 'object' && kindOf.get(v) === 'setting' ? v : wrong('text(…), bool(…) or choice(…)');
            case 'settings': {
                if (!v || typeof v !== 'object' || kindOf.get(v) !== 'map')
                    return wrong("a map like {account: choice('Account', ['a', 'b'], 'a')}");
                if (at.k === 'map')
                    this.checkNames(at);
                return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, this.conv('setting', x, at.entries?.find((e) => e.key.v === k)?.value ?? at, fn, k)]));
            }
            case 'steps':
            case 'units': {
                if (!Array.isArray(v))
                    return wrong(`a list [ … ] of ${ty === 'steps' ? 'commands' : 'test(…) / suite(…) / sequence(…)'}`);
                const want = ty === 'steps' ? 'step' : 'unit';
                const out = [];
                for (const x of flatDeep(v)) {
                    if (x === undefined)
                        continue;
                    if (this.lenient && isMarker(x)) {
                        out.push(x);
                        continue;
                    }
                    if (!x || typeof x !== 'object' || kindOf.get(x) !== want) {
                        this.bad(`${fn}: ${key} must only contain ${want === 'step' ? 'commands' : 'test(…), suite(…), sequence(…)'}${kindOf.get(x) === 'unit' ? ' – a test is not a step' : kindOf.get(x) === 'step' ? ` – ${x.cmd}(…) is a step, put it in steps: […]` : ''}`, posOf.get(x) ?? at);
                        continue;
                    }
                    out.push(x);
                }
                return out;
            }
        }
        return v;
    }
    make(name, sig, vals, n, before = this.issues.length) {
        if (sig.kind === 'value') {
            const s = (k) => (typeof vals[k] === 'string' ? vals[k] : '');
            return tc(s('group'), s('field'));
        }
        if (sig.kind === 'data' || sig.kind === 'settings') {
            const o = { [sig.kind]: sig.kind === 'data' ? vals : settingList(vals) };
            kindOf.set(o, sig.kind);
            return o;
        }
        if (vals.setting)
            vals.settings = settingList(vals.setting);
        const o = {};
        if (sig.kind === 'step')
            o.cmd = name;
        else if (sig.kind === 'unit')
            o.type = name === 'test' ? 'case' : name;
        else if (sig.kind === 'script') {
            o.bist = FORMAT;
            o.type = 'script';
        }
        else if (sig.kind === 'setting')
            vals.type = name;
        for (const k of sig.order)
            if (vals[k] !== undefined && vals[k] !== null && !(k in o))
                o[k] = vals[k];
        if (sig.kind === 'script') {
            delete o.texts;
            o.bist = formatFor(o);
        }
        if (name === 'test' && o.steps === undefined)
            o.steps = [];
        if ((name === 'suite' || name === 'sequence') && o.units === undefined)
            this.bad(`${name} needs units: [ … ]`, n);
        if (o.locales && o.locale === undefined)
            this.bad('locales needs locale: the language it runs in first', n.named.find((x) => x.name === 'locales'));
        if (vals.group !== undefined || vals.order !== undefined || vals.texts !== undefined)
            givenOf.set(o, { ...(vals.texts === undefined ? {} : { texts: vals.texts }), ...(vals.group === undefined ? {} : { group: vals.group }), ...(vals.order === undefined ? {} : { order: vals.order }) });
        if (vals.group !== undefined)
            this.grouped.push({ unit: o, at: n, file: this.file });
        kindOf.set(o, sig.kind);
        posOf.set(o, { pos: n.pos, end: n.end, file: this.file });
        if (sig.kind === 'unit' || sig.kind === 'script')
            astOf.set(o, n);
        if (this.via)
            viaOf.set(o, this.via);
        if (sig.kind === 'step' && !this.lenient && this.issues.length === before)
            this.checkStep(o, n);
        return o;
    }
    /** Rules of validateStep on this step only (its nested steps were checked when they were made) */
    checkStep(o, n) {
        const cmd = o.cmd;
        const shallow = { ...o };
        if (Array.isArray(o.onError)) {
            shallow.onError = [];
            for (const s of o.onError)
                if (Array.isArray(s.onError) && s.onError.length)
                    this.bad('Commands inside onError cannot have their own onError (one level only)', posOf.get(s) ?? n);
        }
        if (Array.isArray(o.steps) && o.steps.length)
            shallow.steps = [{ cmd: 'back' }];
        if (Array.isArray(o.else) && o.else.length)
            shallow.else = [{ cmd: 'back' }];
        const stub = (c) => {
            const cmp = { cmd: 'compare', left: 1, op: '==', right: 1 };
            return c?.cmd === 'expect' || c?.cmd === 'notExpect' ? { cmd: c.cmd, label: 'x' } : c?.cmd === 'compare' ? cmp : c?.cmd === 'and' || c?.cmd === 'or' ? { cmd: c.cmd, conditions: [cmp, cmp] } : c?.cmd === 'not' ? { cmd: 'not', condition: cmp } : { cmd: c?.cmd };
        };
        if (Array.isArray(o.conditions))
            shallow.conditions = o.conditions.map(stub);
        if (o.condition && typeof o.condition === 'object') {
            const c = o.condition;
            shallow.condition = stub(c);
        }
        const e = [];
        validateStep(shallow, cmd, false, e);
        for (const m of e.filter((x) => !/ is missing "/.test(x)))
            this.bad(m.replace(new RegExp(`^${cmd}: (${cmd} )?`), `${cmd}: `), n);
    }
}
// ==== Folders of a project ====
/** Folders every project has, beside project.bist; the scripts of each are a group of the tree: `<id>.screens` */
export const PROJECT_FOLDERS = ['api', 'components', 'screens', 'workflows'];
/** Files every project has, beside project.bist: `data(…);` and `setting(…);` */
export const PROJECT_FILES = ['data.bist', 'setting.bist'];
/** The folder of a project for the .arb files of its texts. Not needed: without them the app's own are read */
export const TEXTS_FOLDER = 'localizations';
export const PROJECT_FILE = 'project.bist';
const baseName = (p) => p.slice(p.lastIndexOf('/') + 1);
const baseId = (p) => baseName(p).replace(/\.bist$/i, '');
const folderOf = (p) => (p.includes('/') ? p.slice(0, p.indexOf('/')) : '');
/** [file] (path from the folder of the project) is one of its .arb files */
export const isProjectText = (file) => /\.arb$/i.test(file) && file === `${TEXTS_FOLDER}/${baseName(file)}`;
/** [file] (path from the folder of the project file [main]) is a part of the project: everything else there is ignored */
export function inProject(file, main = PROJECT_FILE) {
    return file === main || PROJECT_FILES.includes(file) || PROJECT_FOLDERS.includes(folderOf(file)) || isProjectText(file);
}
/** Why [file] can't be in the project of [main] */
export const outsideProject = (file, main = PROJECT_FILE) => `${file} is not part of the project: beside ${main} only the folders ${PROJECT_FOLDERS.join(', ')} and the files ${PROJECT_FILES.join(', ')} are read, and the .arb files of ${TEXTS_FOLDER}`;
/** [file] is the file of a project */
export const isProjectFile = (file) => baseName(file) === PROJECT_FILE;
/** What is missing in the layout of a project; what is wrong in its files is told by [parseBist]. [file]: its project file; [files]: every .bist beside it; [dirs]: the folders there (missing: not checked) */
export function projectIssues(file, files, dirs) {
    const out = [], top = (message) => out.push({ line: 1, col: 1, from: 0, to: 0, message });
    if (dirs) {
        const have = new Set(dirs), missing = PROJECT_FOLDERS.filter((d) => !have.has(d));
        if (missing.length)
            top(`Missing folder${missing.length > 1 ? 's' : ''} ${missing.join(', ')}: every project has ${PROJECT_FOLDERS.join(', ')} beside ${file} (an empty one: put a .gitkeep in it)`);
    }
    const have = new Set(files), none = PROJECT_FILES.filter((f) => !have.has(f));
    if (none.length)
        top(`Missing file${none.length > 1 ? 's' : ''} ${none.join(', ')}: every project has ${PROJECT_FILES.join(', ')} beside ${file}`);
    return out;
}
/** The files of a new project: one small item in every folder, to start from */
export function newProjectFiles(name) {
    const q = dartString;
    const item = (group, one, label, steps = "expect('Hello')") => `suite(${q(`${label} 1`)}, id: ${q(one)}, units: [\n  test('Test 1', id: ${q(`${one}.1`)}, ${group === 'workflows' ? "tags: ['main'], " : ''}steps: [\n    ${steps},\n  ]),\n]);\n`;
    const files = [
        [PROJECT_FILE, `// Every test, suite or sequence in components, screens, workflows is a part of the project by itself\nscript(${q(name)}, id: 'project');\n`],
        ['api/sample_api.bist', "// Fake answers of the API. true: fake, false: the real API\nmockSample() => true;\n\nsampleList() => [\n  mockApi('/sample', enable: mockSample(), body: {'data': []}),\n];\n"],
        ['components/component_1.bist', `// Called by other tests with runTest, not run with the project\n${item('components', 'component_1', 'Component')}`],
        ['data.bist', "// Values the steps read, here with data.customer\ndata(customer: 'BIST');\n"],
        ['screens/screen_1.bist', item('screens', 'screen_1', 'Screen')],
        ['setting.bist', "// Asked before a run; the steps read it with setting.language\nsetting(\n  language: choice('Language', ['en', 'vi'], 'en'),\n);\n"],
        ['workflows/workflow_1.bist', item('workflows', 'workflow_1', 'Workflow', "runTest('component_1.1')")],
    ];
    return new Map(files.map(([p, t]) => [p, formatBist(t)]));
}
export const BIST_LIBRARY_NOTE = 'Only functions for other files: nothing to export';
/** What to say about a file that has no script of its own */
export const bistNote = (r) => r.unit ? `A ${r.holds}(…) on its own gives no .json: put it in the folder components, screens or workflows of a project, or in the units of a script(…)`
    : r.holds === 'data' || r.holds === 'setting' ? `The ${r.holds === 'data' ? 'data' : 'settings'} of a project` : BIST_LIBRARY_NOTE;
function syntaxIssue(e) {
    if (e instanceof BistSyntaxError)
        return issueAt(e.message, e.pos, e.end);
    throw e;
}
/** Reads [src] and every file it imports; each file only sees its own functions and those it imports itself */
function loadBist(src, o) {
    const issues = [], files = new Map(), at = new Map();
    const top = bistResolve('', o.file ?? '');
    const project = o.project ?? (isProjectFile(top) ? top : undefined);
    const broken = new Set();
    const load = (text, path, file, chain, entry) => {
        const report = (i) => issues.push(file ? { ...i, file } : i);
        let prog;
        try {
            prog = new BistParser(lexBist(text)).program();
        }
        catch (e) {
            report(syntaxIssue(e));
            return null;
        }
        const me = { text, helpers: prog.helpers, scope: new Map(), imports: [], root: prog.root, file, end: prog.end };
        const plain = new Map();
        const prefixes = new Map();
        for (const im of prog.imports) {
            const bad = (m) => report(issueAt(m, im.pos, im.end));
            const target = bistResolve(path, im.target);
            const here = entry ?? { line: im.pos.line, col: im.pos.col, from: im.pos.off, to: im.end };
            if (im.as && prefixes.has(im.as) && prefixes.get(im.as) !== target) {
                bad(`"as ${im.as}" is used for two files: ${prefixes.get(im.as)} and ${target}`);
                continue;
            }
            if (im.as)
                prefixes.set(im.as, target);
            me.imports.push({ file: target, ...(im.as ? { as: im.as } : {}), from: im.pos.off, to: im.end });
            if (project != null) {
                const dir = project.slice(0, project.lastIndexOf('/') + 1);
                if (!target.startsWith(dir) || !inProject(target.slice(dir.length), project.slice(dir.length))) {
                    bad(`Can't import it: ${outsideProject(target, project.slice(dir.length))}`);
                    continue;
                }
            }
            if (chain.includes(target)) {
                bad(`Files import each other in a circle: ${[...chain.slice(chain.indexOf(target)), target].join(' → ')} – move what they share to a third file`);
                continue;
            }
            let other = files.get(target);
            if (!other && !broken.has(target)) {
                const t = o.read?.(target);
                if (t == null) {
                    bad(o.read ? `File not found: ${target}` : `${im.target} can't be read here – open the folder that holds the files`);
                    continue;
                }
                at.set(target, here);
                const l = load(t, target, target, [...chain, target], here);
                if (l)
                    files.set(target, (other = l));
                else
                    broken.add(target);
            }
            if (!other)
                continue;
            for (const h of other.helpers.values()) {
                if (im.as) {
                    me.scope.set(`${im.as}.${h.name}`, { ...h, name: `${im.as}.${h.name}`, decl: h.name });
                    continue;
                }
                const was = plain.get(h.name);
                if (was && was.file !== h.file) {
                    bad(`${h.name} is declared in both ${was.file} and ${h.file} – import one of them with a name: import '${im.target}' as x;`);
                    continue;
                }
                plain.set(h.name, h);
            }
        }
        // The file's own functions win over imported ones (as in Dart)
        for (const [k, h] of plain)
            if (!prog.helpers.has(k))
                me.scope.set(k, h);
        for (const h of prog.helpers.values()) {
            if (file)
                h.file = file;
            h.scope = me.scope;
            me.scope.set(h.name, h);
        }
        return me;
    };
    const main = load(src, top, undefined, [top], undefined);
    /** A file nothing imports */
    const more = (file, entry) => {
        const had = files.get(file);
        if (had || broken.has(file))
            return had ?? null;
        const t = o.read?.(file);
        if (t == null)
            return null;
        at.set(file, entry);
        const l = load(t, file, file, [file], entry);
        if (l)
            files.set(file, l);
        else
            broken.add(file);
        return l;
    };
    return { main, files, issues, at, top, more };
}
const sourceOf = (l, file) => ({ file, text: l.text, helpers: [...l.scope.values()], imports: l.imports, library: !l.root });
/** The files of a folder of a project in the order they run: those in [order] first, the others by name */
function inOrder(files, order) {
    const at = (p) => { const i = order.indexOf(p.replace(/\.bist$/i, '')); return i < 0 ? order.length : i; };
    return [...files].sort((a, b) => at(a) - at(b) || (a < b ? -1 : a > b ? 1 : 0));
}
const TITLES = { components: 'Components', screens: 'Screens', workflows: 'Workflows' };
/** Folders whose files are in the tree */
const TREE_FOLDERS = Object.keys(TITLES);
/** Id of the suite of the files with `group: '[name]'` */
const groupId = (root, name) => `${root}.${ascii(name).toLowerCase().split(/[^a-z0-9]+/).filter(Boolean).join('_') || 'group'}`;
/** The groups of a project: one suite for each folder that has items, in it one for each `group:` (at the place of its first file) */
function projectUnits(id, items) {
    const out = [];
    for (const folder of TREE_FOLDERS) {
        const units = [], groups = new Map();
        for (const x of items) {
            if (x.folder !== folder)
                continue;
            if (!x.group) {
                units.push(x.unit);
                continue;
            }
            let g = groups.get(x.group);
            if (!g) {
                groups.set(x.group, (g = []));
                const s = { type: 'suite', id: groupId(id, x.group), name: x.group, units: g };
                kindOf.set(s, 'unit');
                groupOf.set(s, { folder, name: x.group });
                units.push(s);
            }
            g.push(x.unit);
        }
        if (!units.length)
            continue;
        const s = { type: 'suite', id: `${id}.${folder}`, name: TITLES[folder], units };
        kindOf.set(s, 'unit');
        groupOf.set(s, { folder });
        out.push(s);
    }
    return out;
}
/** Puts the parts of a script in the usual order */
const sorted = (o) => Object.fromEntries(SCRIPT_KEYS.filter((k) => o[k] !== undefined).map((k) => [k, o[k]]));
/** [now] keeps what is known about [old] (where it is written…) */
function sameAs(old, now) {
    for (const m of [kindOf, posOf, astOf, viaOf, givenOf])
        if (m.has(old))
            m.set(now, m.get(old));
    return now;
}
/** What the call of a file of the project gives the JSON: `setting(…)` → `settings` */
const PART = { data: 'data', setting: 'settings' };
/** The project of [root], the script(…) of project.bist: its files are read and put in the tree */
function projectScript(root, load, ev, o) {
    const ast = astOf.get(root), dir = load.top.slice(0, load.top.lastIndexOf('/') + 1);
    const entry = { line: ast.pos.line, col: ast.pos.col, from: ast.pos.off, to: ast.end };
    const where = (k) => ast.named.find((x) => x.name === k) ?? ast;
    if (root.units !== undefined)
        ev.bad(`A project has no units here: the files of ${TREE_FOLDERS.join(', ')} are in it by themselves`, where('units'));
    for (const k of ['data', 'setting'])
        if (root[PART[k]] !== undefined)
            ev.bad(`Write it in ${k}.bist, ${k}(name: ${k === 'data' ? "'value'" : "choice('Label', ['a', 'b'], 'a')"});`, where(k));
    if (!o.list) {
        ev.bad('The files of the project can\'t be read here – open the folder that holds them', ast);
        return root;
    }
    const all = [...new Set([...o.list()].filter((p) => p.startsWith(dir)).map((p) => p.slice(dir.length)))].filter((p) => /\.bist$/i.test(p) && p !== PROJECT_FILE && inProject(p));
    const order = givenOf.get(root)?.order ?? [];
    const list = where('order');
    order.forEach((x, i) => {
        if (order.indexOf(x) !== i)
            ev.bad(`order has '${x}' twice`, list);
        else if (!all.some((p) => p.replace(/\.bist$/i, '') === x && TREE_FOLDERS.includes(folderOf(p))))
            ev.bad(`order: no file ${x}.bist${x.endsWith('.bist') ? ' (write it without .bist)' : ''}`, list);
    });
    const inside = (l, f) => { const { helpers, file } = ev; ev.helpers = l.scope; ev.file = l.file; try {
        return f();
    }
    finally {
        ev.helpers = helpers;
        ev.file = file;
    } };
    const items = [], out = { ...root };
    delete out.units;
    delete out.data;
    delete out.settings;
    for (const p of inOrder(all, order)) {
        const l = load.more(dir + p, entry), folder = folderOf(p), one = PROJECT_FILES.includes(p) ? p.replace('.bist', '') : null;
        if (!l?.root)
            continue;
        const a = l.root, holds = a.name, unit = ['test', 'suite', 'sequence'].includes(holds);
        inside(l, () => {
            if (one ? holds !== one : !unit || !TREE_FOLDERS.includes(folder)) {
                ev.bad(one ? `${p} holds ${one}(…), not ${holds}(…)` : !TREE_FOLDERS.includes(folder) ? `${folder}/ only has functions: put ${holds}(…) in ${TREE_FOLDERS.join(', ')}` : holds === 'script' ? `script(…) is only in ${PROJECT_FILE}: write suite(…), sequence(…) or test(…) here` : `${holds}(…) goes in ${holds}.bist`, { pos: a.pos, end: a.pos.off + holds.length });
                return;
            }
            const made = ev.ev(a, {}, 0);
            if (!made)
                return;
            if (one) {
                const v = made[PART[one]];
                if (Object.keys(v).length)
                    out[PART[one]] = v;
                return;
            }
            const data = a.named.find((x) => x.name === 'data');
            if (data)
                ev.bad('The data of a whole file goes in data.bist (a test inside it can have its own)', data);
            const u = made.id === undefined ? sameAs(made, { type: made.type, id: baseId(p), ...made }) : made;
            const group = givenOf.get(u)?.group;
            if (group !== undefined && !group.trim())
                ev.bad('group is empty', a.named.find((x) => x.name === 'group'));
            if (u !== made)
                for (const g of ev.grouped)
                    if (g.unit === made)
                        g.unit = u;
            fileOf.set(u, { file: dir + p, ...(group ? { group } : {}) });
            items.push({ folder, ...(group ? { group } : {}), unit: u });
        });
    }
    const id = out.id, names = new Map();
    for (const x of items) {
        if (!x.group)
            continue;
        const gid = groupId(id, x.group), was = names.get(gid), l = load.files.get(fileOf.get(x.unit).file);
        const bad = (m) => inside(l, () => ev.bad(m, l.root.named.find((n) => n.name === 'group')));
        if (was && was !== `${x.folder}\n${x.group}`)
            bad(`This group and "${was.split('\n')[1]}" of ${was.split('\n')[0]} would have the same id ${gid} – give one another name`);
        if (TREE_FOLDERS.includes(gid.slice(id.length + 1)))
            bad(`"${x.group}" is the name of a folder – give the group another name`);
        names.set(gid, was ?? `${x.folder}\n${x.group}`);
    }
    out.units = projectUnits(id, items);
    return sameAs(root, sorted(out));
}
/** The names in the `data` of [u] and of what is in it */
function dataNames(u, to = new Set()) {
    const add = (map, at) => { for (const [k, v] of Object.entries(map)) {
        to.add(at + k);
        if (v && typeof v === 'object' && !Array.isArray(v))
            add(v, `${at}${k}.`);
    } };
    add(u.data ?? {}, '');
    for (const c of [u.pre, u.units, u.after].flatMap((x) => (Array.isArray(x) ? x : [])))
        if (c.type)
            dataNames(c, to);
    return to;
}
/** A name is in data or in setting, not in both: which one would the steps read? */
function checkTwice(root, settings, ev) {
    const look = (u) => {
        const p = posOf.get(u);
        if (p)
            for (const k of Object.keys(u.data ?? {}))
                if (settings.has(k))
                    ev.bad(`"${k}" is in data and in setting – give one of them another name`, p);
        for (const c of [u.pre, u.units, u.after].flatMap((x) => (Array.isArray(x) ? x : [])))
            if (c.type)
                look(c);
    };
    if (settings.size)
        look(root);
}
/** The names in data.bist, setting.bist of the project [file] is in; null: they can't be read here */
export function projectNames(o) {
    if (!o.project || !o.read)
        return null;
    const dir = o.project.slice(0, o.project.lastIndexOf('/') + 1);
    const names = (k) => {
        const to = new Set();
        const add = (name, v) => { to.add(name); if (k === 'data' && v.k === 'map')
            for (const { key, value } of v.entries ?? [])
                if (key.k === 'lit')
                    add(`${name}.${key.v}`, value); };
        try {
            for (const x of parseProgram(o.read(`${dir}${k}.bist`) ?? '').root?.named ?? [])
                add(x.name, x.value);
            return to;
        }
        catch {
            return null;
        }
    };
    const data = names('data'), setting = names('setting');
    return data && setting && { data, setting };
}
/** The texts of the app as the project says, read with [o]; [root]: the script(…) of project.bist, when it is the text itself */
export function appTexts(o, root) {
    if (!o.texts)
        return null;
    if (!root && o.project && o.read)
        try {
            root = parseProgram(o.read(o.project) ?? '').root ?? undefined;
        }
        catch { /* its own problem */ }
    const v = root?.named?.find((x) => x.name === 'texts')?.value;
    return o.texts(v?.k === 'lit' && typeof v.v === 'string' ? v.v : '');
}
/** The script around the one unit of a file */
const aroundUnit = (u, file) => { const rest = { type: 'script', id: u.id ?? (file ? baseId(file) : 'script'), name: u.name, units: [u] }; return { bist: formatFor(rest), ...rest }; };
/** Reads a .bist file (Dart subset), the files it imports – for project.bist: every file of the project – into the script JSON. No code is run. */
export function parseBist(src, options = {}) {
    const load = loadBist(src, options), { main, issues, at } = load;
    // A problem in a helper is found by each call of it: said once
    const once = (list) => { const seen = new Set(); return list.filter((i) => { const k = `${i.file ?? ''}:${i.from}:${i.message}`; return !seen.has(k) && !!seen.add(k); }); };
    const entry = (list) => once(list).map((i) => (i.file && at.get(i.file) ? { ...i, at: at.get(i.file) } : i));
    const end = (json, list, more = {}) => ({
        json, issues: entry(list), helpers: main ? [...main.scope.values()] : [], files: new Map([...load.files].map(([k, l]) => [k, sourceOf(l, k)])), ...(main?.root ? { holds: main.root.name } : {}), ...more,
    });
    if (!main)
        return end(null, issues);
    const root = main.root, project = isProjectFile(load.top);
    if (project && root?.name !== 'script')
        return end(null, issues.length ? issues : [issueAt(`${PROJECT_FILE} holds script('Name', id: 'project');`, root?.pos ?? { line: 1, col: 1, off: 0 }, root ? root.pos.off + root.name.length : 0)]);
    // Only functions: checked, nothing to export
    if (!root)
        return end(null, issues, { library: true });
    // A missing import makes every call of it unknown: only say what is wrong with the import
    if (issues.length && !project)
        return end(null, issues);
    const texts = appTexts(options, root.name === 'script' ? root : undefined);
    const ev = new BistEval(main.scope, false, undefined, texts);
    let out = ev.ev(root, {}, 0);
    const done = (json, list, more = {}) => end(json, list, { texts, ...more });
    if (!out)
        return done(null, [...issues, ...ev.issues]);
    if (root.name === 'data' || root.name === 'setting')
        return done(null, ev.issues, { library: true });
    if (root.name !== 'script') {
        ev.checkGroups([out]);
        const names = projectNames(options);
        if (names) {
            checkTwice(out, names.setting, ev);
            ev.checkReads(dataNames(out, names.data), names.setting);
        }
        fileOf.set(out, { file: load.top, ...(givenOf.get(out)?.group ? { group: givenOf.get(out).group } : {}) });
        return done(aroundUnit(out, options.file), ev.issues, { unit: true });
    }
    if (project) {
        out = projectScript(out, load, ev, options);
        // Files that can't be read: what they would hold is missing, so nothing else is said
        if (issues.length)
            return done(null, issues, { project });
    }
    else if (out.units === undefined)
        ev.bad('script needs units: [ … ]', root);
    else if (givenOf.get(out)?.order)
        ev.bad(`order is only for ${PROJECT_FILE}`, root.named.find((x) => x.name === 'order'));
    const whole = [], look = (u) => { if (fileOf.has(u))
        whole.push(u);
    else if (Array.isArray(u.units))
        u.units.forEach(look); };
    if (project)
        look(out);
    ev.checkGroups(whole);
    const settings = new Set((out.settings ?? []).map((s) => s.id));
    checkTwice(out, settings, ev);
    ev.checkReads(dataNames(out), settings);
    return done(out, ev.issues, project ? { project } : {});
}
/** Reads the code of one test(…) / suite(…) / sequence(…) (BIST Editor: the code of the selected item) with the file's [helpers] */
export function parseBistUnit(src, helpers = [], texts = null) {
    let a;
    try {
        a = new BistParser(lexBist(src)).single();
    }
    catch (e) {
        return { json: null, issues: [syntaxIssue(e)] };
    }
    const ev = new BistEval(new Map(helpers.map((h) => [h.name, h])), false, undefined, texts);
    const out = ev.ev(a, {}, 0);
    if (!out || typeof out !== 'object' || Array.isArray(out) || kindOf.get(out) !== 'unit') {
        if (out !== undefined || !ev.issues.length)
            ev.bad('Here the code must be one test(…), suite(…) or sequence(…)', a);
        return { json: null, issues: ev.issues };
    }
    ev.checkGroups();
    return { json: ev.issues.length ? null : out, issues: ev.issues };
}
const lineIndent = (src, off) => { const s = src.lastIndexOf('\n', off - 1) + 1; return /^[ \t]*/.exec(src.slice(s, off))[0]; };
let placeCache = { src: '', r: null };
/** [parseBist], read once while the text and the files it uses stay the same (do not change the result) */
export function bistParsed(src, options = {}) {
    const c = placeCache, list = isProjectFile(options.file ?? '') && options.list ? [...options.list()].sort().join('\n') : undefined, texts = options.texts?.('') ?? null;
    const fresh = c.r && c.src === src && c.file === options.file && c.list === list && c.texts === texts && !c.r.issues.length && [...(c.r.files ?? [])].every(([k, f]) => options.read?.(k) === f.text);
    if (!fresh)
        placeCache = { src, file: options.file, list, texts, r: parseBist(src, options) };
    return placeCache.r;
}
/** The file a parsed unit is the whole of, else undefined */
export const bistUnitFile = (o) => fileOf.get(o)?.file;
/** The folder a suite of a project stands for; [name]: only its files with `group: '[name]'`. undefined: a unit someone wrote */
export const bistGroup = (o) => groupOf.get(o);
/** The file a parsed unit is written in; undefined = the text itself */
export const bistFileOf = (o) => fileOf.get(o)?.file ?? posOf.get(o)?.file;
export function bistUnitAt(src, path, options = {}) {
    const r = bistParsed(src, options);
    let o = r.issues.length ? null : r.json;
    for (const [k, i] of path)
        o = o && Array.isArray(o[k]) ? o[k][i] : undefined;
    if (!o || typeof o !== 'object')
        return null;
    const textOf = (f) => (f ? r.files?.get(f)?.text ?? '' : src);
    const p = posOf.get(o), v = viaOf.get(o);
    if (!p)
        return null;
    const via = v ? { name: v.name, from: v.pos.off, to: v.end, ind: lineIndent(textOf(v.file), v.pos.off), ...(v.file ? { file: v.file } : {}) } : null;
    if (fileOf.has(o))
        return { ...(p.file ? { file: p.file } : {}), from: 0, to: textOf(p.file).length, ind: '', via: null, whole: true };
    return { ...(p.file ? { file: p.file } : {}), from: p.pos.off, to: p.end, ind: lineIndent(textOf(p.file), p.pos.off), via };
}
/** [src0]: the list in the text, [olds]: the units it makes – the item of the list that makes olds[j] and nothing else */
function itemOf(src0, olds, j) {
    const v = viaOf.get(olds[j]), p = v ?? posOf.get(olds[j]);
    if (!p || (v && olds.filter((x) => viaOf.get(x)?.pos.off === v.pos.off && viaOf.get(x)?.file === v.file).length > 1))
        return undefined;
    return src0.items.find((it) => it.k === 'call' && it.pos.off === p.pos.off);
}
/** [text] from [from] to [to] with the [edits] (places of the whole text) made */
function editText(text, edits, from = 0, to = text.length) {
    let out = text.slice(from, to);
    for (const e of [...edits].sort((a, b) => b.from - a.from))
        out = out.slice(0, e.from - from) + e.text + out.slice(e.to - from);
    return out;
}
/** What to change in the text of [old] so that it is [now]: only other ids and names, written as plain text. null: more than that */
function nameEdits(old, now) {
    const ast = astOf.get(old), out = [];
    if (!ast || viaOf.has(old))
        return null;
    for (const [k, a] of [['name', ast.args?.[0]], ['id', ast.named?.find((x) => x.name === 'id')?.value]]) {
        if (old[k] === now[k])
            continue;
        if (k === 'id' && !a && typeof now.id === 'string' && ast.args?.[0]) {
            out.push({ from: ast.args[0].end, to: ast.args[0].end, text: `, id: ${dartString(now.id)}` });
            continue;
        }
        if (typeof now[k] !== 'string' || (a?.k !== 'lit' || typeof a.v !== 'string'))
            return null;
        out.push({ from: a.pos.off, to: a.end, text: dartString(now[k]) });
    }
    for (const k of new Set([...Object.keys(old), ...Object.keys(now)])) {
        if (k === 'name' || k === 'id' || jsonEquals(old[k], now[k]))
            continue;
        const a = old[k], b = now[k];
        if (!['pre', 'units', 'after'].includes(k) || !Array.isArray(a) || !Array.isArray(b) || a.length !== b.length)
            return null;
        for (let i = 0; i < a.length; i++) {
            if (jsonEquals(a[i], b[i]))
                continue;
            const e = nameEdits(a[i], b[i]);
            if (!e)
                return null;
            out.push(...e);
        }
    }
    return out;
}
/** Text of a file put into a written Doc as it is: [ind] = indentation of the line it starts on (its next lines are indented from there) */
class RawTexts {
    raws = [];
    add(src, from, to) {
        this.raws.push({ text: src.slice(from, to), ind: lineIndent(src, from) });
        return { t: 'atom', s: `\u0003${this.raws.length - 1}\u0003` };
    }
    /** An item of a list with its comments: those above it, the one after its comma; [tail]: those after the last item */
    addItem(src, list, i, edits = []) {
        const items = list.items, it = items[i], gap = (k) => src.slice(k ? items[k - 1].end : list.pos.off + 1, k < items.length ? items[k].pos.off : list.end - 1);
        const split = (k) => {
            const m = k ? /^\s*,(?:[ \t]*(\/\/[^\n]*|\/\*[^\n]*?\*\/)(?=[ \t]*(?:\n|$)))?/.exec(gap(k)) : /^/.exec(gap(k));
            return { trail: m?.[1], own: m ? gap(k).slice(m[0].length) : k < items.length ? '' : gap(k) };
        };
        const lead = split(i).own, at = it.pos.off - (/\S/.test(lead) ? lead.trimStart().length : 0), next = split(i + 1);
        this.raws.push({ text: editText(src, edits, at, it.end), ind: lineIndent(src, it.pos.off), trail: next.trail?.trimEnd(), blank: i > 0 && /^[ \t]*\n[ \t]*\n/.test(lead) });
        return { t: 'atom', s: `\u0003${this.raws.length - 1}\u0003` };
    }
    /** The comments between the last item of [list] and its end stay after [doc] */
    addTail(src, list, doc) {
        const last = list.items[list.items.length - 1], own = last && src.slice(last.end, list.end - 1).replace(/^\s*,?[^\n]*/, '');
        if (own && /\S/.test(own) && doc.t === 'atom')
            this.raws[Number(doc.s.slice(1, -1))].tail = own.trim().split('\n').map((l) => l.trim());
    }
    /** Writes [doc] after [prefix] (the text before it on its line) */
    render(doc, prefix, ind) {
        let text = renderDoc(doc, prefix.length, ind);
        for (let i = 0; i < this.raws.length; i++) {
            const m = `\u0003${i}\u0003`, at = text.indexOf(m);
            if (at < 0)
                continue;
            const full = prefix + text.slice(0, at), newInd = /^[ \t]*/.exec(full.slice(full.lastIndexOf('\n') + 1))[0];
            const { text: t, ind: oldInd, trail, tail, blank } = this.raws[i];
            const moved = t.split('\n').map((l, k) => (k && l ? newInd + (l.startsWith(oldInd) ? l.slice(oldInd.length) : l.replace(/^[ \t]*/, '')) : l)).join('\n');
            const line = text.lastIndexOf('\n', at - 1) + 1, sep = text[at + m.length] === ',' ? ',' : '';
            const after = (trail ? ' ' + trail : '') + (tail ?? []).map((l) => '\n' + (l ? newInd + l : '')).join('');
            text = text.slice(0, line) + (blank && line && !/\S/.test(text.slice(line, at)) && text[line - 2] !== '[' ? '\n' : '') + text.slice(line, at) + moved + (sep ? sep + after : '') + text.slice(at + m.length + sep.length);
        }
        return text;
    }
}
/** `name: 'x'` of the call [root] in [text] set to [value] (Dart code; null: taken away). A new one goes after the id */
function setArg(text, key, value) {
    const root = parseProgram(text).root, had = root.named.find((x) => x.name === key);
    if (had && value != null)
        return text.slice(0, had.value.pos.off) + value + text.slice(had.value.end);
    if (had) {
        const before = Math.max(...[...root.args, ...root.named.map((x) => x.value)].map((a) => a.end).filter((e) => e <= had.pos.off));
        return text.slice(0, before) + text.slice(had.value.end);
    }
    if (value == null)
        return text;
    const id = root.named.find((x) => x.name === 'id'), end = id ? id.value.end : root.args[0].end, start = id ? id.pos.off : root.args[0].pos.off;
    // One argument a line: this one too
    const own = !/\S/.test(text.slice(text.lastIndexOf('\n', start - 1) + 1, start));
    return `${text.slice(0, end)},${own ? `\n${lineIndent(text, start)}` : ' '}${key}: ${value}${text.slice(end)}`;
}
const orderText = (order) => (order.length < 2 ? `[${order.map(dartString).join('')}]` : `[\n${order.map((x) => `  ${dartString(x)},\n`).join('')}]`);
/** What a project (script JSON, with the changes of an editor) holds: null when it has something a project can't have there */
function projectItems(was, now) {
    const named = new Set(), out = [];
    for (const f of was.units)
        for (const u of f.units)
            if (groupOf.has(u))
                named.add(u.id);
    const plain = (u) => u.type === 'suite' && Array.isArray(u.units) && Object.keys(u).every((k) => ['type', 'id', 'name', 'units'].includes(k));
    for (const f of now.units ?? []) {
        const folder = TREE_FOLDERS.find((d) => f.id === `${was.id}.${d}` || f.id === `${now.id}.${d}`);
        if (!folder || !plain(f) || f.name !== TITLES[folder])
            return null;
        for (const u of f.units) {
            if (!named.has(u.id) && !(u.type === 'suite' && u.id === groupId(now.id, String(u.name)))) {
                out.push({ folder, unit: u });
                continue;
            }
            if (!plain(u) || !String(u.name ?? '').trim())
                return null;
            for (const x of u.units)
                out.push({ folder, group: u.name, unit: x });
        }
    }
    return out;
}
/** A path in [folder] for the new file of [unit] that no file of [taken] (lower case) has */
function newFile(folder, unit, taken) {
    const slug = (x) => ascii(String(x ?? '')).split(/[^A-Za-z0-9_-]+/).filter(Boolean).join('_').toLowerCase();
    const base = `${folder}/${slug(unit.id) || slug(unit.name).slice(0, 40) || 'test'}`;
    let p = `${base}.bist`;
    for (let i = 2; taken.has(p.toLowerCase()); i++)
        p = `${base}_${i}.bist`;
    return p;
}
/** [json] as reading the files again would give it (groups named after what they stand for, an id for every file); null: not possible */
function asRead(r, json) {
    const old = r.json;
    if (r.unit) {
        const u = json.units?.[0];
        return u && json.units.length === 1 ? { ...aroundUnit(u), ...(u.id === undefined ? { id: old.id } : {}) } : null;
    }
    if (!r.project)
        return json;
    const items = projectItems(old, json);
    if (!items)
        return null;
    const taken = new Set([...r.files.keys()].map((p) => p.toLowerCase()));
    for (const x of items)
        if (x.unit.id === undefined) {
            const p = newFile(x.folder, x.unit, taken);
            taken.add(p);
            x.unit = { type: x.unit.type, id: baseId(p), ...x.unit };
        }
    const { units: _units, ...head } = json;
    for (const k of ['data', 'settings'])
        if (head[k] && !Object.keys(head[k]).length)
            delete head[k];
    const now = sorted({ ...head, units: projectUnits(json.id, items) });
    return { ...now, bist: formatFor(now) };
}
/**
 * The .bist text [src] changed to hold [json]: only the items whose own fields changed are written again (their lists of
 * steps / units that did not change keep their text, comments and helper calls); the rest of the file stays as it is.
 * null when that is not possible (the file has errors, an item made by a helper changed…) – then write the file with toBist.
 * With several files use [patchBistFiles]: here a change in another one gives null.
 */
export function patchBist(src, json, options = {}) {
    const r = patchBistFiles(src, json, options);
    return r && !r.files.size && !r.moved.size && !r.removed.length ? r.text : null;
}
/** Like [patchBist], each item written in the file it is in. In a project a unit added to a folder gets a file, one taken away loses it */
export function patchBistFiles(src, json, options = {}) {
    const r = parseBist(src, options);
    if (!r.json || r.issues.length)
        return null;
    const { texts: _texts, ...plain } = migrate(json);
    const neu = asRead(r, plain);
    if (!neu)
        return null;
    if (jsonEquals(r.json, neu))
        return { text: src, files: new Map(), moved: new Map(), removed: [] };
    // With the text of the items moved, copied or changed deeper inside; when that does not give [json]: only of those that stay in their list
    return patchParsed(src, r, neu, options, true) ?? patchParsed(src, r, neu, options, false);
}
function patchParsed(src, r, neu, options, deep) {
    const textOf = (f) => (f ? r.files.get(f).text : src);
    // Every item that has its own text in a list: where a moved or copied one is written from
    const all = [];
    const collect = (o) => {
        for (const k of ['pre', 'units', 'after']) {
            const l = o[k], list = astOf.get(o)?.named?.find((x) => x.name === k)?.value;
            if (!Array.isArray(l))
                continue;
            l.forEach((u, j) => {
                const it = !viaOf.has(o) && list?.k === 'list' ? itemOf(list, l, j) : undefined;
                if (it && !viaOf.has(u))
                    all.push({ u, list: list, i: list.items.indexOf(it), file: posOf.get(u)?.file });
                if (u?.type && u.type !== 'case')
                    collect(u);
            });
        }
    };
    if (deep)
        collect(r.json);
    const writers = new Map();
    const writer = (f) => {
        let w = writers.get(f ?? '');
        if (!w)
            writers.set(f ?? '', (w = new BistWriter(helperTemplates(f ? r.files.get(f).helpers : options.helpers ?? r.helpers), neu.settings)));
        return w;
    };
    const edits = [];
    const kids = (o, script) => (script ? ['pre', 'units', 'after'] : o.type === 'case' ? [] : ['units']);
    const head = (o, keys) => { const h = {}; for (const [k, v] of Object.entries(o))
        if (!keys.includes(k))
            h[k] = v; return h; };
    const listOf = (o, k) => o[k] ?? [];
    const diff = (old, now, script) => {
        if (jsonEquals(old, now))
            return true;
        const keys = kids(old, script);
        const same = old.type === now.type && jsonEquals(head(old, keys), head(now, keys)) && keys.every((k) => listOf(old, k).length === listOf(now, k).length);
        if (same && keys.every((k) => jsonEquals(old[k], now[k]) || !swapped(listOf(old, k), listOf(now, k)))) {
            return keys.every((k) => listOf(old, k).every((x, i) => diff(x, listOf(now, k)[i], false)));
        }
        const e = rewrite(old, now, script);
        if (!e)
            return false;
        edits.push(e);
        return true;
    };
    // The order changed: the list is written again, each unit with its own text and comments
    const swapped = (a, b) => a.some((x, i) => !jsonEquals(x, b[i]) && b.some((y) => jsonEquals(x, y)));
    const rewrite = (old, now, script) => {
        const ast = astOf.get(old), file = posOf.get(old)?.file, text = textOf(file), w = writer(file);
        if (!ast || (!script && viaOf.has(old)))
            return null;
        const doc = script ? w.script(now) : w.unit(now, '');
        if (doc.t !== 'call')
            return null;
        const raws = new RawTexts(), raw = (a) => raws.add(text, a.pos.off, a.end);
        // As it is written: one per line when there is a comma after the last one, else by the width
        const comma = (a) => /,\s*$/.test(text.slice(a.pos.off, a.end - 1));
        doc.force = comma(ast);
        const unitKeys = script ? ['pre', 'units', 'after'] : ['units'];
        for (const arg of doc.args) {
            if (!arg.name)
                continue;
            const k = arg.name, src0 = ast.named.find((x) => x.name === k)?.value;
            if (!src0 || old[k] === undefined)
                continue;
            if (jsonEquals(old[k], now[k])) {
                arg.v = raw(src0);
                continue;
            }
            if (src0.k === 'list' && arg.v.t === 'list' && comma(src0))
                arg.v.force = true;
            // A list of units that changed: units that are the same keep their text (moved, added, deleted units)
            if (unitKeys.includes(k) && src0.k === 'list' && arg.v.t === 'list') {
                const olds = old[k], nows = now[k], used = new Set(), made = arg.v.items;
                let end = { n: -1, doc: null };
                const take = (same, change) => {
                    const j = olds.findIndex((x, jj) => !used.has(jj) && same(x) && itemOf(src0, olds, jj));
                    if (j < 0)
                        return null;
                    const n = src0.items.indexOf(itemOf(src0, olds, j)), it = src0.items[n];
                    let inside = [];
                    if (change) {
                        // Its own changes are made in its text; those in other files stay in the list of edits
                        const at = edits.length;
                        if (!diff(olds[j], change, false)) {
                            edits.length = at;
                            return null;
                        }
                        inside = edits.slice(at).filter((e) => e.file === file && e.from >= it.pos.off && e.to <= it.end);
                        edits.push(...edits.splice(at).filter((e) => !inside.includes(e)));
                    }
                    used.add(j);
                    const doc = raws.addItem(text, src0, n, inside);
                    if (n >= end.n)
                        end = { n, doc };
                    return { old: olds[j], doc };
                };
                const items = nows.map((u, i) => take((x) => jsonEquals(x, u))?.doc ?? null);
                for (let i = 0; i < items.length; i++) {
                    if (items[i])
                        continue;
                    const u = nows[i], named = (x) => x.type === u.type && (u.id !== undefined ? x.id === u.id : x.name === u.name);
                    const t = deep ? take(named, u) : null;
                    items[i] = t?.doc ?? null;
                    if (items[i])
                        continue;
                    // From another list, or a copy under other ids
                    const from = all.find((x) => x.file === file && jsonEquals(x.u, u)) ?? all.find((x) => x.file === file && nameEdits(x.u, u));
                    items[i] = from ? raws.addItem(text, from.list, from.i, nameEdits(from.u, u)) : made[i];
                }
                if (end.doc)
                    raws.addTail(text, src0, end.doc);
                arg.v = { t: 'list', force: true, items: items };
            }
        }
        const start = ast.pos.off, prefix = text.slice(text.lastIndexOf('\n', start - 1) + 1, start);
        return { ...(file ? { file } : {}), from: start, to: ast.end, text: raws.render(doc, prefix, lineIndent(text, start)) };
    };
    // ---- What to write again ----
    const old = r.json, out = new Map(), moved = new Map(), removed = [];
    const applyEdits = () => { for (const e of edits.splice(0).sort((a, b) => b.from - a.from)) {
        const t = out.get(e.file ?? '') ?? textOf(e.file);
        out.set(e.file ?? '', t.slice(0, e.from) + e.text + t.slice(e.to));
    } };
    /** Writing a call again leaves out what is not in the JSON: put back */
    const keepArg = (file, key, value) => {
        const t = out.get(file) ?? textOf(file || undefined), has = parseProgram(t).root.named.find((x) => x.name === key);
        if (!has !== (value == null) || (has && value != null && t.slice(has.value.pos.off, has.value.end) !== value && !(has.value.k === 'lit' && dartString(has.value.v) === value)))
            out.set(file, setArg(t, key, value));
    };
    if (r.project) {
        const top = bistResolve('', options.file ?? ''), dir = top.slice(0, top.lastIndexOf('/') + 1);
        const known = [...new Set([...(options.list?.() ?? []), ...r.files.keys()])], taken = new Set(known.map((p) => p.toLowerCase()));
        const olds = projectItems(old, old).map((x) => ({ ...x, file: fileOf.get(x.unit).file })), nows = projectItems(old, neu);
        const pairs = new Map(), free = new Set(olds);
        const match = (same) => { for (const n of nows)
            if (!pairs.has(n))
                for (const o of free)
                    if (same(n, o)) {
                        pairs.set(n, o);
                        free.delete(o);
                        break;
                    } };
        const inside = (u) => u.units ?? u.steps;
        match((n, o) => n.folder === o.folder && jsonEquals(n.unit, o.unit));
        match((n, o) => jsonEquals(n.unit, o.unit));
        match((n, o) => n.unit.id === o.unit.id);
        match((n, o) => n.folder === o.folder && (n.unit.name === o.unit.name || jsonEquals(inside(n.unit), inside(o.unit))) && !nows.some((x) => x.unit.id === o.unit.id));
        // The script, its data and settings
        const head = (j) => { const { units: _u, data: _d, settings: _s, bist: _b, ...x } = j; return x; };
        if (!diff(sameAs(old, { ...head(old), bist: FORMAT }), { ...head(neu), bist: FORMAT }, true))
            return null;
        for (const k of ['data', 'settings']) {
            if (jsonEquals(old[k], neu[k]))
                continue;
            const call = k === 'data' ? 'data' : 'setting', file = `${dir}${call}.bist`, l = r.files.get(file), text = l?.text ?? '', root = l ? parseProgram(text).root : null;
            const w = writer(l ? file : undefined), raws = new RawTexts(), byName = (j) => new Map(k === 'data' ? Object.entries(j.data ?? {}) : (j.settings ?? []).map((s) => [s.id, s]));
            // Values that stay the same keep their text
            const parts = root?.named ?? [], from = root ? text.indexOf('(', root.pos.off) : 0, olds0 = byName(old);
            const seq = { ...root, pos: { ...root?.pos, off: from }, items: parts.map((x) => ({ pos: x.pos, end: x.value.end })) }, items = [];
            let last = null, lastAt = -1;
            for (const [key, v] of byName(neu)) {
                const code = (at) => renderDoc(k === 'data' ? w.val(v, 'data') : w.setting(v, 'settings'), at, '  '), i = parts.findIndex((x) => x.name === key);
                if (i < 0) {
                    items.push({ t: 'atom', s: `${key}: ${code(key.length + 4)}` });
                    continue;
                }
                const at = parts[i].value, d = raws.addItem(text, seq, i, jsonEquals(olds0.get(key), v) ? [] : [{ from: at.pos.off, to: at.end, text: code(key.length + 4) }]);
                if (i > lastAt) {
                    last = d;
                    lastAt = i;
                }
                items.push(d);
            }
            if (last)
                raws.addTail(text, seq, last);
            const force = items.length > 1 || (!!root && /,\s*$/.test(text.slice(from, root.end - 1)));
            const body = raws.render({ t: 'list', items, force: force && items.length > 0 }, call, '').slice(1, -1);
            out.set(file, root ? `${text.slice(0, from)}(${body})${text.slice(root.end)}` : `${text.trimEnd()}${text.trim() ? '\n' : ''}${call}(${body});\n`);
        }
        // The files that stay
        for (const [n, o] of pairs)
            if (!diff(o.unit, n.unit, false))
                return null;
        // New ones
        const made = new Map();
        for (const n of nows) {
            if (pairs.has(n))
                continue;
            const file = dir + newFile(n.folder, n.unit, new Set([...taken].map((p) => p.slice(dir.length))));
            taken.add(file.toLowerCase());
            const copy = olds.find((o) => jsonEquals(o.unit, n.unit)) ?? olds.find((o) => nameEdits(o.unit, n.unit));
            const part = all.find((x) => jsonEquals(x.u, n.unit)) ?? all.find((x) => nameEdits(x.u, n.unit));
            let text;
            if (options.made && jsonEquals(options.made.unit, n.unit))
                text = options.made.text;
            else if (copy)
                text = moveText(editText(textOf(copy.file), nameEdits(copy.unit, n.unit)), copy.file, file);
            else if (part)
                text = unitFile(textOf(part.file), part.file ?? top, part.list.items[part.i], new Map((part.file ? r.files.get(part.file).helpers : r.helpers).map((h) => [h.name, h])), file, nameEdits(part.u, n.unit));
            else
                text = renderDoc(new BistWriter([], neu.settings).unit(n.unit, ''), 0, '') + ';\n';
            out.set(file, text);
            made.set(n, file);
        }
        applyEdits();
        for (const o of free) {
            removed.push(o.file);
            out.delete(o.file);
        }
        for (const [n, o] of pairs)
            if (n.folder !== o.folder) {
                const file = dir + newFile(n.folder, { id: baseId(o.file) }, new Set([...taken].map((p) => p.slice(dir.length))));
                taken.add(file.toLowerCase());
                moved.set(o.file, file);
            }
        for (const n of nows)
            keepArg(made.get(n) ?? pairs.get(n).file, 'group', n.group ? dartString(n.group) : null);
        if (moved.size) {
            const texts = new Map(known.filter((p) => !removed.includes(p)).map((p) => [p, out.get(p === top ? '' : p) ?? (p === top ? src : options.read?.(p) ?? '')]));
            for (const f of made.values())
                texts.set(f, out.get(f));
            const m = moveBist(texts, moved);
            if ('error' in m)
                return null;
            for (const [a, b] of moved) {
                out.set(b, m.files.get(b) ?? texts.get(a));
                out.delete(a);
            }
            for (const [p, t] of m.files)
                out.set(p === top ? '' : p, t);
        }
        // The order: written down only when it is not the one of the names
        const place = (n) => (made.get(n) ?? moved.get(pairs.get(n).file) ?? pairs.get(n).file).slice(dir.length);
        const flat = (order, folder) => {
            const mine = new Map(nows.filter((n) => n.folder === folder).map((n) => [place(n), n]));
            const list = inOrder([...mine.keys()], order).map((p) => ({ folder, group: mine.get(p).group, unit: { p } }));
            const go = (u) => (u.p ? [u.p] : u.units.flatMap(go));
            return projectUnits('x', list).flatMap(go);
        };
        const want = (folder) => nows.filter((n) => n.folder === folder).map(place), right = (order) => TREE_FOLDERS.every((d) => jsonEquals(flat(order, d), want(d)));
        const was = givenOf.get(old)?.order ?? [], left = new Set(nows.map(place).map((p) => p.replace(/\.bist$/i, '')));
        let order = was.map((x) => (moved.get(`${dir}${x}.bist`)?.slice(dir.length) ?? `${x}.bist`).replace(/\.bist$/i, '')).filter((x) => left.has(x));
        if (!right(order))
            order = TREE_FOLDERS.flatMap((d) => (jsonEquals(flat([], d), want(d)) ? [] : want(d).map((p) => p.replace(/\.bist$/i, ''))));
        if (!jsonEquals(order, was))
            out.set('', setArg(out.get('') ?? src, 'order', order.length ? orderText(order) : null));
        else if (was.length && !parseProgram(out.get('') ?? src).root.named.some((x) => x.name === 'order'))
            out.set('', setArg(out.get('') ?? src, 'order', orderText(was)));
    }
    else if (r.unit) {
        const u = old.units[0];
        if (!diff(u, neu.units[0], false))
            return null;
        applyEdits();
        const group = givenOf.get(u)?.group;
        keepArg('', 'group', group === undefined ? null : dartString(group));
    }
    else {
        if (!diff(old, neu, true))
            return null;
        applyEdits();
    }
    const was = givenOf.get(old)?.texts;
    if (was !== undefined)
        keepArg('', 'texts', dartString(was));
    const text = out.get('') ?? src;
    out.delete('');
    for (const [p, t] of out)
        if (r.files.get(p)?.text === t)
            out.delete(p);
    const check = parseBist(text, over(options, out, [...removed, ...moved.keys()]));
    return check.json && !check.issues.length && jsonEquals(check.json, neu) ? { text, files: out, moved, removed } : null;
}
/** [options] with the texts of [files] on top, without the files [gone] */
function over(options, files, gone = []) {
    const { file, project, read, list, texts } = options, off = new Set(gone.filter((p) => !files.has(p)));
    return { file, project, ...(texts ? { texts } : {}), read: (f) => (off.has(f) ? null : files.get(f) ?? read?.(f)), ...(list ? { list: () => new Set([...[...list()].filter((p) => !off.has(p)), ...[...files.keys()].filter(Boolean)]) } : {}) };
}
// ---- Moving an item to a file of its own ----
/** Names called in [a] */
function callsIn(a, out = new Set()) {
    if (a.k === 'call')
        out.add(a.name);
    for (const x of [...(a.items ?? []), ...(a.args ?? []), ...(a.entries ?? []).map((e) => e.value), ...(a.named ?? []).map((e) => e.value)])
        callsIn(x, out);
    return out;
}
const parseProgram = (text) => new BistParser(lexBist(text)).program();
/** Functions of [own] that [names] need, also through each other; the other names stay in [rest] */
function needed(own, names) {
    const res = { own: new Set(), rest: new Set() };
    const go = (n) => {
        const h = own.get(n);
        if (!h) {
            if (!sigOf(n))
                res.rest.add(n);
            return;
        }
        if (res.own.has(n))
            return;
        res.own.add(n);
        callsIn(h.body).forEach(go);
    };
    for (const n of names)
        go(n);
    return res;
}
/** Everything used by the item of a file and the functions it needs */
const usedNames = (p) => needed(p.helpers, p.root ? callsIn(p.root) : p.helpers.keys());
/** Start of the line of [h] (a function, an item) with the comments right above it */
function declStart(text, h) {
    let from = text.lastIndexOf('\n', h.pos.off - 1) + 1;
    for (;;) {
        const prev = text.lastIndexOf('\n', from - 2) + 1;
        if (from === 0 || !/^\s*\/\//.test(text.slice(prev, from)))
            return from;
        from = prev;
    }
}
function removeDecls(text, list) {
    for (const h of [...list].sort((a, b) => b.pos.off - a.pos.off))
        text = text.slice(0, declStart(text, h)) + text.slice(h.end).replace(/^[ \t]*\n(\s*\n)?/, '');
    return text;
}
const importLine = (from, target, as) => `import ${dartString(bistRelative(from, target))}${as ? ` as ${as}` : ''};`;
/** End of the line [off] is on when only a comment follows (it belongs to what is before it) */
const afterComment = (text, off) => off + (/^[ \t]*\/\/[^\n]*/.exec(text.slice(off))?.[0].length ?? 0);
function addImports(text, lines) {
    if (!lines.length)
        return text;
    const old = parseProgram(text).imports, at = old.length ? afterComment(text, old[old.length - 1].end) : 0;
    // Keep a comment at the top of the file above the imports
    const top = at || (/^(?:[ \t]*\/\/[^\n]*\n)+(?=\s*\n)/.exec(text)?.[0].length ?? 0);
    return at ? `${text.slice(0, at)}\n${lines.join('\n')}${text.slice(at)}` : `${text.slice(0, top)}${top ? '\n' : ''}${lines.join('\n')}\n\n${text.slice(top).replace(/^\s*\n/, '')}`;
}
/** The text of the file [from] at the path [to]: its imports lead to the same files */
function moveText(text, from, to) {
    return editText(text, refsIn(text).imports.filter((i) => bistResolve(to, i.target) !== bistResolve(from, i.target)).map((i) => ({ from: i.from, to: i.to, text: dartString(bistRelative(to, bistResolve(from, i.target))) })));
}
/** The call [ast] of the file [me] as the file [target]: with the functions of [me] it needs ([scope]: all it can call) and its imports */
function unitFile(text, me, ast, scope, target, edits = []) {
    const own = parseProgram(text).helpers, raws = new RawTexts(), ind = lineIndent(text, ast.pos.off);
    const first = !/\S/.test(text.slice(text.lastIndexOf('\n', ast.pos.off - 1) + 1, ast.pos.off));
    raws.raws.push({ text: editText(text, edits, first ? declStart(text, ast) + ind.length : ast.pos.off, ast.end), ind });
    const code = raws.render({ t: 'atom', s: '\u00030\u0003' }, '', '') + ';\n';
    const need = needed(own, callsIn(ast));
    const decls = [...own.values()].filter((h) => need.own.has(h.name)).map((h) => text.slice(declStart(text, h), h.end).trimEnd());
    const lines = new Set();
    for (const n of need.rest) {
        const h = scope.get(n);
        if (h?.file && h.file !== me)
            lines.add(importLine(target, h.file, n.includes('.') ? n.split('.')[0] : undefined));
    }
    return [lines.size ? [...lines].join('\n') : '', ...decls, code].filter(Boolean).join('\n\n');
}
/**
 * Moves the unit at [path] to the new file [target] of the project (in components, screens or workflows), with the functions
 * and imports it needs.
 */
export function splitBist(src, path, target, options = {}) {
    target = bistResolve('', target);
    if (!/\.bist$/i.test(target))
        target += '.bist';
    const r = parseBist(src, options);
    if (!r.json || r.issues.length)
        return { error: 'Fix the problems of the file first' };
    const top = bistResolve('', options.file ?? ''), dir = top.slice(0, top.lastIndexOf('/') + 1);
    if (!r.project)
        return { error: `Only a project has several files of tests: a folder with ${PROJECT_FILE}` };
    if (options.read?.(target) != null || target === top)
        return { error: `${target} already exists` };
    if (!target.startsWith(dir) || !TREE_FOLDERS.includes(folderOf(target.slice(dir.length))))
        return { error: `Put it in ${TREE_FOLDERS.join(', ')}` };
    const at = (j, p) => p.reduce((o, [k, i]) => o?.[k]?.[i], j);
    const u = at(r.json, path), ast = u && astOf.get(u);
    if (u && fileOf.has(u))
        return { error: `It is already in its own file: ${fileOf.get(u).file}` };
    if (!u || !path.length || !ast)
        return { error: 'Choose a test, suite or sequence' };
    if (viaOf.has(u))
        return { error: `It is made by ${viaOf.get(u).name}(…) – write it out first` };
    if (u.data !== undefined)
        return { error: 'It has data of its own, and the data of a whole file goes in data.bist: move that first' };
    const file = posOf.get(u).file, text = file ? r.files.get(file).text : src, me = file ?? top;
    const left = JSON.parse(JSON.stringify(r.json)), from = at(left, path.slice(0, -1)), [k, i] = path[path.length - 1];
    from[k].splice(i, 1);
    if (k === 'units' && !from.units.length)
        return { error: `It is all that "${from.name}" has: move or rename that file instead` };
    if (k !== 'units' && !from[k].length)
        delete from[k];
    const p = patchBistFiles(src, left, options);
    if (!p)
        return { error: "Can't take it out of its file" };
    const made = unitFile(text, me, ast, new Map((file ? r.files.get(file).helpers : r.helpers).map((h) => [h.name, h])), target);
    // Functions nobody needs any more go (not when another file uses them)
    const notes = [], files = new Map([...(p.text === src ? [] : [['', p.text]]), ...p.files, [target, made]]);
    const need = needed(parseProgram(text).helpers, callsIn(ast)), mine = files.get(file ?? ''), after = parseProgram(mine), still = usedNames(after).own;
    const id = u.id ?? baseId(target);
    const fine = (f) => {
        const back = parseBist(f.get('') ?? src, over(options, f)), find = (x) => (fileOf.get(x)?.file === target ? x : (x.units ?? []).map(find).find(Boolean));
        const got = back.issues.length ? undefined : find(back.json);
        return got && jsonEquals(got, { ...u, id }) ? null : back.issues[0] ? `${back.issues[0].file ? `${back.issues[0].file}: ` : ''}${back.issues[0].message}` : 'the item would not stay the same';
    };
    const clean = dropImports(removeDecls(mine, [...after.helpers.values()].filter((h) => need.own.has(h.name) && !still.has(h.name))), me, [...need.rest].map((n) => r.files.get(me)?.helpers.find((h) => h.name === n)?.file).filter((f) => !!f));
    const tidy = new Map([...files, [file ?? '', clean]]), all = fine(tidy) == null, bad = all ? null : fine(files);
    if (bad)
        return { error: `Can't do it: ${bad}` };
    const both = [...need.own].filter((n) => !all || still.has(n));
    if (both.length)
        notes.push(`${both.join(', ')}: used in both files, so ${target} got a copy – move it to components/common.bist, that both import, if it should stay the same`);
    if (u.id === undefined)
        notes.push(`The item had no id: it is "${id}" now (the file name)`);
    return { files: all ? tidy : files, notes };
}
/** Removes the imports of [targets] that the text does not use any more */
function dropImports(text, me, targets) {
    const p = parseProgram(text), used = usedNames(p).rest;
    for (const im of [...p.imports].reverse()) {
        const f = bistResolve(me, im.target);
        if (!targets.includes(f))
            continue;
        const on = im.as ? [...used].some((n) => n.startsWith(`${im.as}.`)) : used.size && [...used].some((n) => !n.includes('.'));
        if (!on)
            text = text.slice(0, im.pos.off) + text.slice(afterComment(text, im.end)).replace(/^[ \t]*\n/, '');
    }
    return text.replace(/^\s*\n/, '');
}
/** The imports and runTest('…') of a text, as written; also when the file has errors */
function refsIn(text) {
    const imports = [], runs = [];
    let toks;
    try {
        toks = lexBist(text);
    }
    catch {
        for (const m of text.matchAll(/^([ \t]*import\s+)(['"])([^'"\n]+\.bist)\2/gim)) {
            const from = m.index + m[1].length;
            imports.push({ target: m[3], from, to: from + m[3].length + 2 });
        }
        return { imports, runs };
    }
    toks.forEach((t, i) => {
        if (t.t !== 'id')
            return;
        const a = toks[i + 1], b = toks[i + 2];
        if (t.v === 'import' && a?.t === 'str' && typeof a.v === 'string' && /\.bist$/i.test(a.v))
            imports.push({ target: a.v, from: a.pos.off, to: a.end });
        if (t.v === 'runTest' && a?.t === '(' && b?.t === 'str' && typeof b.v === 'string')
            runs.push({ id: b.v, from: b.pos.off, to: b.end });
    });
    return { imports, runs };
}
/** The files that import [target] ([files]: path → text) */
export function bistImporters(files, target) {
    return [...files].filter(([p, t]) => p !== target && refsIn(t).imports.some((i) => bistResolve(p, i.target) === target)).map(([p]) => p);
}
/**
 * Renames / moves files ([moves]: old path → new path): the imports that lead to them and their own imports are corrected.
 * An item whose id is its file name gets the new name as id, also in runTest('…').
 * [files]: path → text of every file of the folder. Returns the texts that change, by new path.
 */
export function moveBist(files, moves) {
    const to = (p) => moves.get(p) ?? p, seen = new Map();
    for (const p of files.keys()) {
        const q = to(p), was = seen.get(q.toLowerCase());
        if (was)
            return { error: `${q} already exists` };
        seen.set(q.toLowerCase(), p);
    }
    const notes = [], ids = new Map(), own = new Map();
    for (const [p, q] of moves) {
        const text = files.get(p), was = baseId(p), now = baseId(q);
        if (text == null || was === now)
            continue;
        let root = null;
        try {
            root = parseProgram(text).root;
        }
        catch { /* has errors: only its imports are corrected */ }
        const id = root?.k === 'call' ? root.named?.find((x) => x.name === 'id')?.value : undefined;
        if (id?.k !== 'lit' || id.v !== was)
            continue;
        if (!/^[A-Za-z0-9_.-]+$/.test(now)) {
            notes.push(`The id of ${q} is still "${was}": "${now}" can't be an id (letters, digits, _ . - only)`);
            continue;
        }
        own.set(p, { from: id.pos.off, to: id.end, id: now });
        ids.set(was, now);
        notes.push(`The id "${was}" is now "${now}" (the same as its file name)`);
    }
    const out = new Map();
    for (const [p, text] of files) {
        const refs = refsIn(text), edits = [];
        for (const i of refs.imports) {
            const want = to(bistResolve(p, i.target));
            if (bistResolve(to(p), i.target) !== want)
                edits.push({ from: i.from, to: i.to, text: dartString(bistRelative(to(p), want)) });
        }
        for (const r of refs.runs)
            if (ids.has(r.id))
                edits.push({ from: r.from, to: r.to, text: dartString(ids.get(r.id)) });
        if (isProjectFile(p)) {
            // The files named in its order
            let list;
            try {
                list = parseProgram(text).root?.named?.find((x) => x.name === 'order')?.value;
            }
            catch { /* has errors */ }
            for (const x of list?.items ?? []) {
                const was = x.k === 'lit' ? bistResolve(p, `${x.v}.bist`) : '', want = to(was);
                if (x.k === 'lit' && want !== was)
                    edits.push({ from: x.pos.off, to: x.end, text: dartString(bistRelative(to(p), want).replace(/\.bist$/i, '')) });
            }
        }
        const me = own.get(p);
        if (me)
            edits.push({ from: me.from, to: me.to, text: dartString(me.id) });
        if (!edits.length)
            continue;
        let t = text;
        for (const e of edits.sort((a, b) => b.from - a.from))
            t = t.slice(0, e.from) + e.text + t.slice(e.to);
        out.set(to(p), t);
    }
    return { files: out, notes };
}
function findRegex(query, o) {
    const src = o.regex ? query : query.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), flags = 'g' + (o.case ? '' : 'i');
    if (!o.word)
        return new RegExp(src, flags);
    // \b only knows a-z: "Đăng" has none before it
    try {
        return new RegExp(`(?<![\\p{L}\\p{M}\\p{N}_])(?:${src})(?![\\p{L}\\p{M}\\p{N}_])`, flags + 'u');
    }
    catch {
        return new RegExp(`\\b(?:${src})\\b`, flags);
    }
}
/**
 * Finds [query] in the files ([files]: path → text), line by line. [replace]: every hit also says what would replace it
 * (with [regex]: `$1`, `$&`, `$<name>` are the parts found). [more]: there are more than [limit] hits.
 */
export function findBist(files, query, options = {}, replace) {
    const hits = [], limit = options.limit ?? 2000;
    if (!query)
        return { hits, more: false };
    let re;
    try {
        re = findRegex(query, options);
    }
    catch (e) {
        return { error: e.message };
    }
    const one = new RegExp(re.source, re.flags.replace('g', 'y'));
    // The words as the app shows them: every arb.<key> that says them in one of the languages
    const says = new Map(), t = options.regex ? null : options.texts;
    for (const of of Object.values(t?.of ?? {}))
        for (const [k, v] of Object.entries(of)) {
            re.lastIndex = 0;
            if (!says.has(k) && re.test(v))
                says.set(k, v);
        }
    for (const [file, src] of files) {
        let off = 0, line = 0;
        for (const text of src.split('\n')) {
            line++;
            re.lastIndex = 0;
            for (let m = re.exec(text); m; m = re.exec(text)) {
                if (!m[0]) {
                    re.lastIndex++;
                    continue;
                }
                if (hits.length >= limit)
                    return { hits, more: true };
                const hit = { file, line, col: m.index + 1, from: off + m.index, to: off + m.index + m[0].length, text };
                if (replace != null) {
                    one.lastIndex = m.index;
                    const now = options.regex ? text.replace(one, replace) : '';
                    hit.with = options.regex ? now.slice(m.index, now.length - (text.length - m.index - m[0].length)) : replace;
                }
                hits.push(hit);
            }
            if (says.size)
                for (const m of text.matchAll(/(?<![\w.$])arb\.([A-Za-z_]\w*)/g)) {
                    const from = off + m.index, to = from + m[0].length;
                    if (!says.has(m[1]) || hits.some((h) => h.file === file && h.from < to && h.to > from))
                        continue;
                    if (hits.length >= limit)
                        return { hits, more: true };
                    hits.push({ file, line, col: m.index + 1, from, to, text, says: says.get(m[1]) });
                }
            off += text.length + 1;
        }
    }
    return { hits, more: false };
}
/**
 * Puts `with` of every hit in its place. [files]: the texts that change. [broken]: files that could be read before and can't
 * be read after it, with their first problem (a quote in a text, a function that another file still calls by its old name…).
 */
export function replaceBist(files, hits) {
    const out = new Map();
    for (const [p, text] of files) {
        let t = text;
        for (const h of hits.filter((x) => x.file === p && x.with != null).sort((a, b) => b.from - a.from))
            t = t.slice(0, h.from) + h.with + t.slice(h.to);
        if (t !== text)
            out.set(p, t);
    }
    const broken = [];
    const issue = (p, at) => parseBist(at(p), { file: p, read: at }).issues[0];
    if (out.size)
        for (const p of files.keys()) {
            const now = issue(p, (f) => out.get(f) ?? files.get(f));
            if (now && !issue(p, (f) => files.get(f)))
                broken.push({ file: p, issue: now });
        }
    return { files: out, broken };
}
/** Settings [u] reads, of those of the script */
const settingsOf = (u, root) => { const body = JSON.stringify(u); return (root.settings ?? []).filter((s) => body.includes(`{{data.${s.id}}}`) || body.includes(`{{data.${s.id}.`)); };
/**
 * The unit at [path] as a .bist file of its own that needs no other file (a backup, or to use in another script): `suite(…);`,
 * or a script(…) with the settings it reads. Functions of the same file go with it; what comes from other files is written
 * out ([expanded]).
 */
export function exportBist(src, path, options = {}) {
    const r = parseBist(src, options);
    if (!r.json || r.issues.length)
        return { error: 'Fix the problems of the file first' };
    const alone = (t) => !refsIn(t).imports.length;
    if (r.unit && !path.length)
        path = [['units', 0]];
    if (!path.length)
        return !r.project && alone(src) ? { text: src, expanded: false } : { text: toBist(r.json), expanded: true };
    const u = path.reduce((o, [k, i]) => o?.[k]?.[i], r.json);
    if (!u)
        return { error: 'Choose a test, suite or sequence' };
    const uses = settingsOf(u, r.json), id = u.id ?? identFrom(String(u.name ?? ''), 'test'), ast = astOf.get(u);
    const around = (code) => ({ bist: FORMAT, type: 'script', id, name: u.name, ...(r.json.appIds ? { appIds: r.json.appIds } : {}), settings: uses, units: [code] });
    if (ast && !viaOf.has(u)) {
        const file = posOf.get(u).file, text = file ? r.files.get(file).text : src;
        let t = unitFile(text, file ?? bistResolve('', options.file ?? ''), ast, new Map((file ? r.files.get(file).helpers : r.helpers).map((h) => [h.name, h])), `export~/${id}.bist`);
        if (alone(t)) {
            if (parseProgram(t).root.named.some((x) => x.name === 'group'))
                t = setArg(t, 'group', null);
            if (!uses.length)
                return { text: t, expanded: false };
            const a = parseProgram(t).root, raws = new RawTexts(), doc = new BistWriter([]).script(around({ type: 'case', name: '', steps: [] }));
            doc.args.find((x) => x.name === 'units').v.items = [raws.add(t, a.pos.off, a.end)];
            return { text: t.slice(0, a.pos.off) + raws.render(doc, '', '') + t.slice(a.end), expanded: false };
        }
    }
    return { text: uses.length ? toBist(around(u)) : `${renderDoc(new BistWriter([]).unit(u, ''), 0, '')};\n`, expanded: true };
}
/**
 * A file that holds a script(…) as a file with the unit it is in another script: a suite; with pre / after units a sequence,
 * so that they still run once; a script around one test, the test. [src] reads without problems and imports no units.
 */
export function scriptToUnit(src, options = {}) {
    const r = parseBist(src, options);
    if (!r.json || r.issues.length)
        return { error: r.issues.length ? `The file can't be read: line ${r.issues[0].line}: ${r.issues[0].message}` : r.library ? 'This file has no item, only functions: put it in the folder and import it instead' : 'Not a BIST script' };
    if (r.unit)
        return { text: src, unit: r.json.units[0], settings: [] };
    const s = r.json, call = astOf.get(s), list = (k) => s[k] ?? [];
    const pre = list('pre'), units = list('units'), after = list('after').filter((u) => !isOff(u));
    const rest = { settings: list('settings'), ...(s.data ? { data: s.data } : {}), ...(s.appIds ? { appIds: s.appIds } : {}) };
    const own = ['writes', 'locale', 'tags'], named = (a, k) => a.named.find((x) => x.name === k)?.value;
    const raws = new RawTexts(), w = new BistWriter(helperTemplates(r.helpers), s.settings);
    const keep = (d, a, keys) => { if (d.t === 'call')
        for (const x of d.args) {
            const v = x.name && keys.includes(x.name) && named(a, x.name);
            if (v)
                x.v = raws.add(src, v.pos.off, v.end);
        } };
    let unit, doc;
    const u = units[0];
    if (units.length === 1 && !pre.length && !list('after').length && u.name === s.name && (u.id === undefined || u.id === s.id) && !own.some((k) => s[k] !== undefined)) {
        unit = { type: u.type, ...(s.id === undefined ? {} : { id: s.id }), ...u, ...(s.export === undefined ? {} : { export: s.export }) };
        doc = w.unit(unit, '');
        const a = named(call, 'units')?.items?.[0];
        if (a?.k === 'call' && !viaOf.has(u))
            keep(doc, a, ['units', 'steps', 'pre', 'after', 'data', 'tags']);
    }
    else {
        unit = { type: pre.length || after.length ? 'sequence' : 'suite' };
        for (const k of ['id', 'name', 'export', ...own])
            if (s[k] !== undefined)
                unit[k] = s[k];
        if (unit.type === 'suite')
            unit.units = units;
        else {
            const odd = after.find((x) => x.type !== 'case' || x.manual || x.locale || x.data);
            if (odd)
                return { error: `"${odd.name}", an after unit of the script, must be a plain test – no suite, manual, locale or data` };
            const steps = after.flatMap((x) => [x.pre, x.steps, x.after].flatMap((y) => y ?? []));
            if (steps.length)
                unit.after = steps;
            unit.units = [...pre, { type: 'suite', name: 'Tests', units }];
        }
        doc = w.unit(unit, '');
        if (doc.t !== 'call')
            return { error: 'Not a BIST script' };
        if (unit.type === 'suite')
            keep(doc, call, ['units', 'tags']);
        else {
            const items = doc.args.find((x) => x.name === 'units').v.items, pre0 = named(call, 'pre'), at = pre0?.k === 'list' ? pre0 : null;
            if (at)
                pre.forEach((_x, i) => { const a = itemOf(at, pre, i); if (a)
                    items[i] = raws.addItem(src, at, at.items.indexOf(a)); });
            keep(items[items.length - 1], call, ['units']);
            // The steps of the after tests, as they are written
            const after0 = named(call, 'after'), d = doc.args.find((x) => x.name === 'after');
            if (d && after0?.k === 'list' && after.every((x) => !viaOf.has(x) && itemOf(after0, list('after'), list('after').indexOf(x)))) {
                const docs = [];
                for (const x of after)
                    for (const k of ['pre', 'steps', 'after']) {
                        const l = named(astOf.get(x), k);
                        if (l?.k === 'list') {
                            l.items.forEach((_, i) => docs.push(raws.addItem(src, l, i)));
                            if (l.items.length)
                                raws.addTail(src, l, docs[docs.length - 1]);
                        }
                        else if (l)
                            docs.push(raws.add(src, l.pos.off, l.end));
                    }
                d.v = { t: 'list', items: docs, force: docs.length > 1 };
            }
        }
    }
    const text = src.slice(0, call.pos.off) + raws.render(doc, '', '') + src.slice(call.end);
    const back = parseBist(text, options), clean = JSON.parse(JSON.stringify(unit));
    if (!back.json || back.issues.length || !jsonEquals(back.json.units[0], clean))
        return { error: back.issues[0]?.message ?? 'The script would not stay the same' };
    return { text, unit: clean, ...rest };
}
/** The item of the file [theirs] (path [from]) in the place [place] of [text] (path [me]), with the functions and imports it needs */
function embed(text, me, place, theirs, from) {
    const mine = parseProgram(text), other = parseProgram(theirs), root = other.root, raws = new RawTexts();
    const before = text.slice(text.lastIndexOf('\n', place.from - 1) + 1, place.from);
    const code = raws.render(raws.add(theirs, root.pos.off, root.end), before, lineIndent(text, place.from));
    const need = usedNames(other), add = [], lines = [];
    for (const h of other.helpers.values()) {
        if (!need.own.has(h.name))
            continue;
        const was = mine.helpers.get(h.name);
        if (!was)
            add.push(theirs.slice(declStart(theirs, h), h.end).trimEnd());
        else if (text.slice(was.pos.off, was.end) !== theirs.slice(h.pos.off, h.end))
            return { error: `Both files have a function ${h.name} and they differ – rename one of them first` };
    }
    for (const im of other.imports) {
        const t = bistResolve(from, im.target);
        if (mine.imports.some((x) => x.as === im.as && bistResolve(me, x.target) === t))
            continue;
        if (im.as && (mine.imports.some((x) => x.as === im.as) || mine.helpers.has(im.as)))
            return { error: `"${im.as}" means something else in ${me || 'this file'} – rename one of them first` };
        lines.push(importLine(me, t, im.as));
    }
    let out = text.slice(0, place.from) + code + text.slice(place.to);
    if (add.length) {
        const p = parseProgram(out), at = [...p.helpers.values()].filter((h) => !p.root || h.pos.off < p.root.pos.off)[0] ?? p.root, off = declStart(out, at);
        out = `${out.slice(0, off)}${add.join('\n\n')}\n\n${out.slice(off)}`;
    }
    return addImports(out, lines);
}
/**
 * Puts the item of the file [text] (.bist, or the JSON of the app) into the list `units` of the item at [parent], at [index]
 * (in a folder of a project: as a file of its own). Its functions and settings come along. Ids that are already used get a
 * number. [path]: where the new item is.
 */
export function importBist(src, parent, index, text, options = {}) {
    const r = parseBist(src, options);
    if (!r.json || r.issues.length)
        return { error: 'Fix the problems of the open file first' };
    text = text.replace(/\r\n/g, '\n');
    if (/^\s*\{/.test(text)) {
        try {
            text = toBist(migrate(JSON.parse(text)));
        }
        catch (e) {
            return { error: `Not a BIST script: ${e.message}` };
        }
    }
    const tmp = 'import~.bist', one = scriptToUnit(text, { file: tmp });
    if ('error' in one)
        return one;
    const at = [...parent, ['units', index]], unit = JSON.parse(JSON.stringify(one.unit)), notes = [];
    text = one.text;
    if (parseProgram(text).root.named.some((x) => x.name === 'group'))
        text = setArg(text, 'group', null);
    // Written for other apps: taken, but said
    const mine = Object.keys(r.json.appIds ?? {}), its = Object.keys(one.appIds ?? {});
    if (its.length && !(mine.length && mine.every((k) => its.includes(k))))
        notes.push(`It was written for ${its.join(', ')}: check that it fits this app`);
    // Its settings, data
    const settings = [...(r.json.settings ?? [])], data = { ...(r.json.data ?? {}) };
    for (const s of one.settings) {
        const was = settings.find((x) => x.id === s.id);
        if (!was)
            settings.push(s);
        else if (!jsonEquals(was, s))
            return { error: `The setting "${s.id}" differs from the one of this script – same id, so it must be the same setting` };
    }
    for (const [k, v] of Object.entries(one.data ?? {})) {
        if (!(k in data))
            data[k] = v;
        else if (!jsonEquals(data[k], v))
            return { error: `The data "${k}" differs from the one of this script – give one of them another name` };
    }
    const taken = new Set(), each = (u, fn) => { fn(u); for (const k of ['pre', 'units', 'after'])
        for (const c of u[k] ?? [])
            if (c.type)
                each(c, fn); };
    each(r.json, (x) => { if (x.id)
        taken.add(x.id); });
    const renamed = new Map();
    each(unit, (x) => {
        const id = x.id;
        if (!id)
            return;
        let n = id;
        for (let i = 2; taken.has(n); i++)
            n = `${id}_${i}`;
        if (n !== id) {
            renamed.set(id, n);
            x.id = n;
        }
        taken.add(n);
    });
    // Items that need a renamed one: the copy it came with
    each(unit, (x) => { if (Array.isArray(x.needs))
        x.needs = x.needs.map((n) => renamed.get(n) ?? n); });
    if (renamed.size)
        notes.push(`These ids were already used, so the copies got a number: ${[...renamed].map(([a, b]) => `${a} → ${b}`).join(', ')}`);
    const put = (u) => {
        const j = JSON.parse(JSON.stringify(r.json));
        const o = parent.reduce((x, [k, i]) => x?.[k]?.[i], j);
        if (!o || o.type === 'case' || !Array.isArray(o.units))
            return null;
        o.units.splice(index, 0, u);
        if (settings.length)
            j.settings = settings;
        if (Object.keys(data).length)
            j.data = data;
        return j;
    };
    // The new ids in its text; not possible when a function makes the item
    let asWritten = true;
    if (renamed.size) {
        const edits = [];
        each(parseBist(text, { file: tmp }).json.units[0], (x) => {
            if (Array.isArray(x.needs) && x.needs.some((n) => renamed.has(n))) {
                const list = astOf.get(x)?.named?.find((n) => n.name === 'needs')?.value;
                for (const it of (list?.k === 'list' && !viaOf.has(x) ? list.items ?? [] : [])) {
                    const to = it.k === 'lit' ? renamed.get(it.v) : undefined;
                    if (to)
                        edits.push({ from: it.pos.off, to: it.end, text: dartString(to) });
                }
                if (list?.k !== 'list' || viaOf.has(x) || list.items?.some((it) => it.k !== 'lit'))
                    asWritten = false;
            }
            const id = renamed.get(x.id), a = astOf.get(x)?.named?.find((n) => n.name === 'id')?.value;
            if (!id)
                return;
            if (a?.k === 'lit' && typeof a.v === 'string' && !viaOf.has(x))
                edits.push({ from: a.pos.off, to: a.end, text: dartString(id) });
            else
                asWritten = false;
        });
        if (asWritten)
            text = editText(text, edits);
    }
    if (r.project && !parent.length)
        return { error: 'Choose a folder of the project, or a suite in it, to put it in' };
    const home = parent.reduce((x, [k, i]) => x?.[k]?.[i], r.json);
    const done = (p) => ({ files: new Map([['', p.text], ...p.files]), notes, path: at });
    if (home && groupOf.has(home)) {
        const j = put(unit), p = (asWritten ? patchBistFiles(src, j, { ...options, made: { unit, text } }) : null) ?? patchBistFiles(src, j, options);
        return p ? done(p) : { error: "It can't be put here" };
    }
    // As it is written: a place is made for it, then its text goes there
    const hole = put({ type: 'case', name: 'import', steps: [] });
    if (!hole)
        return { error: 'Choose a suite, a sequence or the script to put it in' };
    const made = asWritten ? patchBistFiles(src, hole, options) : null;
    if (made) {
        const o1 = over(options, made.files), place = bistUnitAt(made.text, at, o1);
        if (place && !place.via && !place.whole) {
            const t = embed(place.file ? made.files.get(place.file) : made.text, place.file ?? bistResolve('', options.file ?? ''), place, text, tmp);
            if (typeof t === 'string') {
                const files = new Map([['', made.text], ...made.files, [place.file ?? '', t]]);
                const back = parseBist(files.get(''), over(options, new Map([...files].filter(([f]) => f))));
                const o = back.issues.length ? undefined : at.reduce((x, [k, i]) => x?.[k]?.[i], back.json);
                if (o && jsonEquals(o, unit))
                    return { files, notes, path: at };
            }
        }
    }
    // Else written out: without its functions
    const p = patchBistFiles(src, put(unit), options);
    if (!p)
        return { error: "It can't be put here: this place is made by a function. Choose another suite" };
    if (parseProgram(text).helpers.size)
        notes.push('Its functions were written out as plain steps');
    return done(p);
}
/** Position (line, column, offsets) in the .bist text of each unit / step of the last parse – for jumping from the tree to the code */
export function bistPosition(o) {
    const p = posOf.get(o);
    return p ? { line: p.pos.line, col: p.pos.col, from: p.pos.off, to: p.end, ...(p.file ? { file: p.file } : {}) } : null;
}
/**
 * Reads the code of one item in BIST Editor: `pre: [ … ], steps: [ … ], after: [ … ]` ([sections] = the allowed names and
 * whether they hold steps or units; [helpers] = the helper functions of the file). Missing sections are [].
 */
export function parseBistSections(src, sections, helpers = []) {
    let list;
    try {
        list = new BistParser(lexBist(src)).sections();
    }
    catch (e) {
        return { values: null, issues: [syntaxIssue(e)] };
    }
    const ev = new BistEval(new Map(helpers.map((h) => [h.name, h])));
    const values = {};
    for (const k of Object.keys(sections))
        values[k] = [];
    for (const s of list) {
        if (!(s.name in sections)) {
            ev.bad(`Unknown section "${s.name}" – this item has ${Object.keys(sections).join(', ')}`, s);
            continue;
        }
        const v = ev.conv(sections[s.name], ev.ev(s.value, {}, 0), s.value, s.name, s.name);
        if (Array.isArray(v))
            values[s.name] = v;
    }
    return { values: ev.issues.length ? null : values, issues: ev.issues };
}
const isGroup = (p) => 'open' in p;
const isBlock = (p) => isGroup(p) && (p.kind === 'block' || p.kind === 'switch');
const wordOf = (p) => (p && !isGroup(p) && p.k === 'id' ? p.s : '');
const CLOSE = { '(': ')', '[': ']', '{': '}' };
/**
 * Formats .bist code (a whole file or one item) and keeps its comments, imports and calls. As in Dart: a comma after the last
 * parameter / item puts each one on its own line; without it they stay on one line while it fits in 110 columns.
 * Text that can't be read (a string or bracket not closed) is returned as it is.
 */
export function formatBist(src) {
    src = src.replace(/\r\n/g, '\n');
    let toks;
    try {
        toks = lexBist(src);
    }
    catch {
        return src;
    }
    let i = 0, pos = 0;
    // Comments and blank lines in front of the next token
    const gap = () => {
        const text = src.slice(pos, toks[i].pos.off), same = [], own = [];
        let rest = text, nl = pos === 0, blank = false;
        for (let m; (m = /^(\s*)(\/\/[^\n]*|\/\*[\s\S]*?\*\/)/.exec(rest)); rest = rest.slice(m[0].length)) {
            if (m[1].includes('\n')) {
                nl = true;
                if (!own.length && /\n\s*\n/.test(m[1]))
                    blank = true;
                else if (/\n\s*\n/.test(m[1]))
                    own.push('');
            }
            (nl ? own : same).push(m[2].trimEnd());
        }
        if (/\n\s*\n/.test(rest)) {
            if (own.length)
                own.push('');
            else
                blank = true;
        }
        pos = toks[i].end;
        return { same, own, blank };
    };
    // [kind] cond / for: the ( ) of a block, block / switch: its { }
    const list = (close, sep, kind) => {
        const items = [];
        let cur = null, comma = false, tail = [];
        for (;;) {
            const g = gap(), t = toks[i];
            // The } of a block ends the item, with or without a comma
            if (cur && isBlock(cur.pieces[cur.pieces.length - 1]) && ![',', ';', close, 'eof'].includes(t.t) && t.v !== 'else') {
                items.push(cur);
                cur = null;
                comma = true;
            }
            // A comment on the line of the item before it belongs to that item
            const prev = cur ?? items[items.length - 1];
            if (g.same.length) {
                if (prev)
                    prev.trail.push(...g.same);
                else
                    g.own.unshift(...g.same);
            }
            if (t.t === close || t.t === 'eof') {
                if (t.t !== close)
                    throw new Error('not closed');
                if (cur)
                    items.push(cur);
                tail = g.own.filter((c, k) => c || (k && k < g.own.length - 1));
                return { items, comma, tail };
            }
            if (t.t === sep || ((kind === 'block' || kind === 'switch') && t.t === ';')) {
                if (!cur)
                    throw new Error('empty item');
                cur.lead.push(...g.own.filter(Boolean));
                items.push(cur);
                cur = null;
                comma = true;
                i++;
                continue;
            }
            if (!cur) {
                cur = { pieces: [], lead: g.own, trail: [], blank: g.blank && items.length > 0 };
                comma = false;
            }
            else
                cur.lead.push(...g.own.filter(Boolean));
            if (CLOSE[t.t]) {
                const before = cur.pieces[cur.pieces.length - 1];
                const w = wordOf(before), head = before && isGroup(before) && (before.kind === 'cond' || before.kind === 'for');
                const inner = t.t === '(' && (kind === 'cond' || kind === 'paren') && (!before || (!isGroup(before) && (before.k === 'op' || before.k === '!'))) ? 'paren' : t.t === '(' && BIST_BLOCKS[w] ? (w === 'for' ? 'for' : 'cond')
                    : t.t === '{' && (head || w === 'else') ? (head && wordOf(cur.pieces[cur.pieces.length - 2]) === 'switch' ? 'switch' : 'block') : undefined;
                i++;
                const l = list(CLOSE[t.t], ',', inner);
                cur.pieces.push({ open: t.t, ...l, end: toks[i].end, kind: inner });
                i++;
                continue;
            }
            if (')]}'.includes(t.t))
                throw new Error('not open');
            cur.pieces.push({ s: src.slice(t.pos.off, t.end), k: (kind === 'cond' || kind === 'paren' || kind === 'for') && (t.t === '=' || t.t === '&&' || t.t === '||' || COMPARE_OPS.includes(t.t)) ? 'op' : kind === 'for' && t.t === ';' ? ':' : t.t, end: t.end });
            i++;
            // case 'a':
            if (kind === 'switch' && t.t === ':' && ['case', 'default'].includes(wordOf(cur.pieces[0]))) {
                cur.label = true;
                items.push(cur);
                cur = null;
            }
        }
    };
    const word = (p) => !isGroup(p) && ['id', 'str', 'num'].includes(p.k);
    const space = (a, b) => {
        if (!a)
            return false;
        const ka = isGroup(a) ? ')' : a.k, kb = isGroup(b) ? b.open : b.k;
        if (ka === '=>' || kb === '=>' || ka === ':' || ka === 'op' || kb === 'op' || (kb === '(' && !!BIST_BLOCKS[wordOf(a)]) || isBlock(a) || isBlock(b))
            return true;
        return (word(a) || ka === '>' || ka === '?' || ka === ')') && (word(b) || (kb === '[' && ka === '>'));
    };
    const flat = (it) => {
        if (it.lead.length || it.trail.length)
            return null;
        let out = '';
        for (let k = 0; k < it.pieces.length; k++) {
            const p = it.pieces[k], t = isGroup(p) ? flatGroup(p) : p.s;
            if (t == null || t.includes('\n'))
                return null;
            out += (space(it.pieces[k - 1], p) ? ' ' : '') + t;
        }
        return out;
    };
    const flatGroup = (g) => {
        if (((g.comma || (g.kind && isBlock(g))) && g.items.length) || g.tail.length)
            return null;
        const parts = g.items.map(flat);
        return parts.some((x) => x == null) ? null : g.open + parts.join(', ') + CLOSE[g.open];
    };
    const lines = (items, ind, end) => items.map((it) => (it.blank ? '\n' : '') + it.lead.map((c) => (c ? ind + c : '') + '\n').join('') + ind + item(it, ind.length, ind, end.length) + end + it.trail.map((c) => ' ' + c).join('')).join('\n');
    const switchLines = (items, ind) => items.map((it, k) => {
        if (k === 0)
            it.blank = false;
        return lines([it], it.label ? ind : ind + '  ', it.label ? '' : ',');
    }).join('\n');
    const group = (g, col, ind, after) => {
        const f = flatGroup(g);
        if (f != null && (g.kind === 'paren' || col + f.length + after <= WIDTH))
            return f;
        const close = CLOSE[g.open], last = g.items[g.items.length - 1];
        if (!g.items.length && !g.tail.length)
            return g.open + close;
        // Hug the last list / map: test('Name', id: 'x', steps: [ … ])
        const lp = last?.pieces[last.pieces.length - 1];
        if (g.open === '(' && !g.comma && !g.tail.length && lp && isGroup(lp) && lp.open !== '(' && !last.lead.length && !last.trail.length && last.pieces.slice(0, -1).every((p) => !isGroup(p))) {
            const before = g.items.slice(0, -1).map(flat);
            if (before.every((x) => x != null)) {
                let head = '(' + before.map((x) => x + ', ').join('');
                last.pieces.slice(0, -1).forEach((p, k) => { head += (space(last.pieces[k - 1], p) ? ' ' : '') + p.s; });
                if (last.pieces.length > 1 && space(last.pieces[last.pieces.length - 2], lp))
                    head += ' ';
                if (col + head.length + 1 <= WIDTH)
                    return head + group(lp, col + head.length, ind, after + 1) + ')';
            }
        }
        const ind2 = ind + '  ';
        return g.open + '\n' + [g.items.length ? (g.kind === 'switch' ? switchLines(g.items, ind2) : lines(g.items, ind2, ',')) : '', ...g.tail.map((c) => (c ? ind2 + c : ''))].filter((x, k) => k || x).join('\n') + '\n' + ind + close;
    };
    const item = (it, col, ind, after) => {
        let out = '';
        it.pieces.forEach((p, k) => {
            if (space(it.pieces[k - 1], p))
                out += ' ';
            const nl = out.lastIndexOf('\n');
            // Room the rest of the item needs on the same line
            const rest = k < it.pieces.length - 1 && !it.pieces.slice(k + 1).some(isGroup) ? it.pieces.slice(k + 1).reduce((a, x) => a + x.s.length + 1, 0) : 0;
            out += isGroup(p) ? group(p, nl < 0 ? col + out.length : out.length - nl - 1, ind, after + rest) : p.s;
        });
        return out;
    };
    try {
        const { items, comma, tail } = list('eof', ';');
        const end = (k) => (k < items.length - 1 || comma ? ';' : '');
        const out = items.map((it, k) => lines([it], '', end(k)));
        const text = [...out, ...(tail.length ? [(/\n\s*\n\s*\/[/*]/.test(src.slice(items.length ? items[items.length - 1].pieces.slice(-1)[0].end : 0)) && items.length ? '\n' : '') + tail.join('\n')] : [])].join('\n');
        return src.endsWith('\n') ? text + '\n' : text;
    }
    catch {
        return src;
    }
}
/** The language of an .arb file: its `@@locale`, or the end of its name: `app_zh_Hant.arb` → `zh-Hant` */
function arbLocale(name, json) {
    if (typeof json['@@locale'] === 'string')
        return json['@@locale'].replace(/_/g, '-');
    const m = /(?:^|_)([a-z]{2,3}(?:_[A-Z][a-z]{3})?(?:_(?:[A-Z]{2}|\d{3}))?)\.arb$/.exec(baseName(name));
    return m ? m[1].replace(/_/g, '-') : null;
}
/** Reads the .arb files of an app. [template]: the name of the one the others are translated from (missing: the one with the most keys) */
export function readTexts(files, template, escaping = false) {
    const of = {}, values = {}, raw = new Map();
    let base = '';
    for (const { name, text } of files) {
        let json;
        try {
            json = JSON.parse(text.replace(/^\uFEFF/, ''));
        }
        catch (e) {
            return { error: `${name}: not valid JSON (${e.message})` };
        }
        const l = arbLocale(name, json);
        if (!l)
            return { error: `${name}: the language is not known – name it like app_en.arb` };
        of[l] = Object.fromEntries(Object.entries(json).filter(([k, v]) => !k.startsWith('@') && typeof v === 'string'));
        raw.set(l, json);
        if (template && baseName(name) === baseName(template))
            base = l;
    }
    const all = Object.keys(of);
    if (!all.length)
        return { error: 'no .arb files' };
    if (template && !base)
        return { error: `${template} is not there` };
    // The template also says what the values in a message are (`@key`): it wins when the others have all its texts too
    const keys = (l) => Object.keys(raw.get(l)).length;
    base ||= all.reduce((a, b) => (keys(b) > keys(a) ? b : a));
    for (const [k, v] of Object.entries(raw.get(base))) {
        const p = k.startsWith('@') && !k.startsWith('@@') ? v?.placeholders : null;
        if (p && typeof p === 'object')
            values[k.slice(1)] = Object.fromEntries(Object.entries(p).map(([n, x]) => [n, { ...x }]));
    }
    return { base, of, values, ...(escaping ? { escaping } : {}) };
}
/** What l10n.yaml says: where the .arb files are and which one is the template */
export function readL10nYaml(text) {
    const v = (k) => new RegExp(`^${k}:[ \\t]*(.*)$`, 'm').exec(text)?.[1].replace(/\s+#.*$/, '').trim().replace(/^(['"])(.*)\1$/, '$2');
    return { dir: v('arb-dir') || 'lib/l10n', template: v('template-arb-file') || 'app_en.arb', escaping: v('use-escaping') === 'true' };
}
/** The language of [t] that is [locale], else null */
export const textsLocale = (t, locale) => Object.keys(t.of).find((l) => sameLocale(l, locale)) ?? null;
/** [path] seen from the folder [dir] (both with `/`), without `.` and `..` inside: `test/bist` + `../../lib` → `lib`; it can start with `..` */
function pathFrom(dir, path) {
    const out = [];
    for (const p of `${dir}/${path}`.split('/'))
        if (p === '..' && out.length && out[out.length - 1] !== '..')
            out.pop();
        else if (p && p !== '.')
            out.push(p);
    return out.join('/');
}
/**
 * The texts among the [files] of an app (its .arb files, l10n.yaml: path → text, all from the same folder) for the project in
 * [dir]: those in its folder localizations, else those of [pattern], the `texts:` of project.bist, else those of the nearest l10n.yaml above it, else the only .arb files.
 */
export function findAppTexts(files, dir = '', pattern = '') {
    const dirOf = (p) => p.slice(0, Math.max(0, p.lastIndexOf('/')));
    const at = (d, ok = () => true) => [...files].filter(([p]) => p.endsWith('.arb') && dirOf(p) === d && ok(baseName(p))).sort(([x], [y]) => (x < y ? -1 : 1)).map(([name, text]) => ({ name, text }));
    const own = at(pathFrom(dir, TEXTS_FOLDER));
    if (own.length)
        return readTexts(own);
    if (pattern) {
        const p = pathFrom(dir, pattern), [a, z] = baseName(p).split('{locale}');
        if (z === undefined)
            return { error: `texts: '${pattern}' needs {locale} in the file name: '../lib/l10n/app_{locale}.arb'` };
        const list = at(dirOf(p), (n) => n.startsWith(a) && n.endsWith(z) && n.length > a.length + z.length);
        return list.length ? readTexts(list) : { error: `texts: no file ${pattern}` };
    }
    for (let d = pathFrom(dir, ''), i = 0; i < 12; d = pathFrom(d, '..'), i++) {
        const yaml = files.get(d ? `${d}/l10n.yaml` : 'l10n.yaml');
        if (yaml === undefined)
            continue;
        const c = readL10nYaml(yaml), list = at(pathFrom(d, c.dir));
        return list.length ? readTexts(list, c.template, c.escaping) : null;
    }
    const dirs = [...new Set([...files.keys()].filter((p) => p.endsWith('.arb')).map(dirOf))];
    if (!dirs.length)
        return null;
    return dirs.length === 1 ? readTexts(at(dirs[0])) : { error: `.arb files in several folders (${dirs.slice(0, 3).join(', ')}): write texts: '…/app_{locale}.arb' in ${PROJECT_FILE}` };
}
/** A .zip of [[path, text]]; [deflate] (raw, no header) makes it smaller, without it the files are stored as they are */
function zipOf(list, deflate) {
    const enc = new TextEncoder(), out = [], dir = [], now = new Date();
    const crcOf = (b) => { let c = ~0; for (const x of b) {
        c ^= x;
        for (let i = 0; i < 8; i++)
            c = (c >>> 1) ^ (0xedb88320 & -(c & 1));
    } return ~c >>> 0; };
    const date = ((now.getFullYear() - 1980) << 9) | ((now.getMonth() + 1) << 5) | now.getDate(), time = (now.getHours() << 11) | (now.getMinutes() << 5) | (now.getSeconds() >> 1);
    const block = (sig, ...f) => { const v = new DataView(new ArrayBuffer(4 + f.reduce((a, [n]) => a + n, 0))); v.setUint32(0, sig, true); let o = 4; for (const [n, x] of f) {
        if (n === 2)
            v.setUint16(o, x, true);
        else
            v.setUint32(o, x, true);
        o += n;
    } return new Uint8Array(v.buffer); };
    let at = 0, dirSize = 0;
    for (const [path, text] of list) {
        const name = enc.encode(path), raw = enc.encode(text), crc = crcOf(raw), small = deflate?.(raw, path), data = small && small.length < raw.length ? small : raw;
        // 0x0800: the names are UTF-8
        const same = [[2, 20], [2, 0x0800], [2, data === raw ? 0 : 8], [2, time], [2, date], [4, crc], [4, data.length], [4, raw.length], [2, name.length], [2, 0]];
        out.push(block(0x04034b50, ...same), name, data);
        const d = block(0x02014b50, [2, 20], ...same, [2, 0], [2, 0], [2, 0], [4, 0], [4, at]);
        dir.push(d, name);
        dirSize += d.length + name.length;
        at += 30 + name.length + data.length;
    }
    const all = [...out, ...dir, block(0x06054b50, [2, 0], [2, 0], [2, list.length], [2, list.length], [4, dirSize], [4, at], [2, 0])];
    const zip = new Uint8Array(all.reduce((a, x) => a + x.length, 0));
    let o = 0;
    for (const x of all) {
        zip.set(x, o);
        o += x.length;
    }
    return zip;
}
/** The .zip of [files] (path → text). A folder every project has stays in it when it is empty: with a .gitkeep, as on disk */
export function projectZip(files, deflate) {
    const list = [...files];
    for (const p of files.keys())
        if (isProjectFile(p)) {
            const at = p.slice(0, -PROJECT_FILE.length);
            for (const d of PROJECT_FOLDERS)
                if (![...files.keys()].some((f) => f.startsWith(`${at}${d}/`)))
                    list.push([`${at}${d}/.gitkeep`, '']);
        }
    return zipOf(list, deflate);
}
const BUILD_LINE = /^\/\/ Build: .*\n/;
/**
 * The files of a project to give out with a build: [files] (path → text) with the [arbs] of the app in its folder localizations.
 * [build]: which build they belong to, written on the first line of project.bist
 */
export function packProject(files, arbs, build = '') {
    const out = new Map([...files].filter(([p]) => inProject(p)));
    if (![...out.keys()].some(isProjectText))
        for (const a of arbs)
            out.set(`${TEXTS_FOLDER}/${a.name}`, a.text);
    const main = (out.get(PROJECT_FILE) ?? '').replace(BUILD_LINE, '');
    out.set(PROJECT_FILE, build ? `// Build: ${build.replace(/\s+/g, ' ').trim()}\n${main}` : main);
    return new Map([...out].sort(([a], [b]) => (a < b ? -1 : 1)));
}
const arbParsed = new Map();
/** The parts of an ICU message, as gen-l10n reads it; null: it can't be read */
function arbParts(msg, escaping) {
    const id = (escaping ? "'" : ' ') + msg, had = arbParsed.get(id);
    if (had !== undefined)
        return had;
    let i = 0;
    const name = () => { const m = /^\s*([A-Za-z_=][A-Za-z0-9_=]*)\s*/.exec(msg.slice(i)); if (!m)
        throw new Error('name'); i += m[0].length; return m[1]; };
    const want = (c) => { if (msg[i] !== c)
        throw new Error(c); i++; };
    const parts = (inner) => {
        const out = [];
        let text = '';
        const flush = () => { if (text)
            out.push(text); text = ''; };
        while (i < msg.length && !(inner && msg[i] === '}')) {
            if (escaping && msg[i] === "'") {
                if (msg[i + 1] === "'") {
                    text += "'";
                    i += 2;
                    continue;
                }
                const j = msg.indexOf("'", i + 1);
                if (j < 0)
                    throw new Error("'");
                text += msg.slice(i + 1, j);
                i = j + 1;
                continue;
            }
            if (msg[i] !== '{') {
                text += msg[i++];
                continue;
            }
            flush();
            i++;
            const value = name();
            if (msg[i] === '}') {
                i++;
                out.push({ value });
                continue;
            }
            want(',');
            const kind = name();
            if (kind !== 'plural' && kind !== 'select')
                throw new Error(kind);
            want(',');
            const cases = {};
            while (/^\s*[^\s}]/.test(msg.slice(i))) {
                const k = name();
                want('{');
                cases[k] = parts(true);
                want('}');
            }
            i += /^\s*/.exec(msg.slice(i))[0].length;
            want('}');
            out.push({ value, kind, cases });
        }
        flush();
        return out;
    };
    let r;
    try {
        r = parts(false);
    }
    catch {
        r = null;
    }
    arbParsed.set(id, r);
    return r;
}
/** The values a text needs, in the order the function of the app has them */
export function arbParams(t, key) {
    const out = new Set(Object.keys(t.values[key] ?? {}));
    const look = (l) => { for (const p of l)
        if (typeof p !== 'string') {
            out.add(p.value);
            if ('kind' in p)
                Object.values(p.cases).forEach(look);
        } };
    look(arbParts(t.of[t.base][key] ?? '', t.escaping) ?? []);
    return [...out];
}
/** The text of [key] in [locale] with the values [args]; that of the template where it is not translated ([missing]), as in the app */
export function arbText(t, key, locale, args = {}) {
    const own = t.of[locale]?.[key], msg = own ?? t.of[t.base][key], lang = own === undefined ? t.base : locale;
    if (msg === undefined)
        return { error: 'no such text' };
    const parts = arbParts(msg, t.escaping);
    if (!parts)
        return { error: `the text "${msg}" (${lang}) can't be read` };
    const write = (l) => l.map((p) => {
        if (typeof p === 'string')
            return p;
        const v = args[p.value];
        if (!('kind' in p)) {
            const format = t.values[key]?.[p.value]?.format;
            if (typeof v !== 'number' || !format)
                return String(v ?? `{${p.value}}`);
            if (format !== 'decimalPattern')
                throw new Error(`the app formats ${p.value} – give it as the text shown, e.g. ${p.value}: '${v}'`);
            return new Intl.NumberFormat(lang).format(v);
        }
        if (p.kind === 'select')
            return write(p.cases[String(v)] ?? p.cases.other ?? []);
        if (v === undefined)
            return write(p.cases.other ?? []);
        if (typeof v !== 'number')
            throw new Error(`${p.value} must be a number: the text depends on it`);
        const exact = ['zero', 'one', 'two'][v];
        return write(p.cases[`=${v}`] ?? (exact && p.cases[exact]) ?? p.cases[new Intl.PluralRules(lang).select(v)] ?? p.cases.other ?? []);
    }).join('');
    try {
        return { text: write(parts).trim(), ...(own === undefined ? { missing: true } : {}) };
    }
    catch (e) {
        return { error: e.message };
    }
}
/** `added(name: 'Tea')`: how a text is written, also its name in the JSON. No { } in it: it goes in {{ }} */
function arbCode(key, args) {
    const names = Object.keys(args);
    const value = (v) => {
        if (typeof v === 'number')
            return String(v);
        const d = valueDoc(v);
        return /[{}]/.test(d.s) ? `'${v.replace(/[^\x20-\x7e\u00a0-\uffff]|[{}'\\$]/g, (c) => `\\u${c.charCodeAt(0).toString(16).padStart(4, '0')}`)}'` : d.s;
    };
    return names.length ? `${key}(${names.map((k) => `${k}: ${value(args[k])}`).join(', ')})` : key;
}
/** `added(name: 'Tea')` → what it calls; null: not that */
function arbAst(code) {
    try {
        const p = new BistParser(lexBist(`arb.${code}`)), a = p.expr();
        return p.peek().t === 'eof' && a.k === 'member' && a.name.startsWith('arb.') ? a : null;
    }
    catch {
        return null;
    }
}
/** The text a step finds by, and whether all of it must be the same (`match:` not written) */
function labelsOf(a) {
    const sig = Object.hasOwn(BIST_SIGNATURES, a.name) ? BIST_SIGNATURES[a.name] : undefined;
    if (sig?.kind !== 'step' || !FIELDS[a.name]?.find)
        return [];
    const whole = !a.named.some((x) => x.name === 'match');
    return [sig.text ? a.args[sig.pos.length] : undefined, a.named.find((y) => y.name === 'label')?.value].flatMap((at) => (at ? [{ at, whole }] : []));
}
const insideOf = (a) => [...(a.args ?? []), ...(a.items ?? []), ...(a.named ?? []).map((y) => y.value), ...(a.entries ?? []).map((y) => y.value)];
/** The parameters of the functions in [srcs] a step finds by: `open(tab) => [tap(tab)]` → open: [{whole: true}] */
export function arbHelpers(srcs) {
    const out = new Map(), all = srcs.flatMap((s) => { try {
        return [...parseProgram(s).helpers];
    }
    catch {
        return [];
    } });
    for (let more = true; more;) {
        more = false;
        for (const [name, h] of all) {
            const seen = out.get(name) ?? [];
            const use = (at, whole) => {
                const i = at.k === 'ref' ? h.params.indexOf(at.name) : -1;
                if (i < 0 || (seen[i] && (seen[i].whole === whole || !seen[i].whole)))
                    return;
                seen[i] = { whole };
                out.set(name, seen);
                more = true;
            };
            const look = (a) => {
                if (a.k === 'call') {
                    for (const x of labelsOf(a))
                        use(x.at, x.whole);
                    a.args.forEach((x, i) => { const p = out.get(a.name)?.[i]; if (p)
                        use(x, p.whole); });
                }
                insideOf(a).forEach(look);
            };
            look(h.body);
        }
    }
    return out;
}
/** The texts written in [src] that are texts of the app in [locale] → `arb.<key>`: those that are one text only. [unsure]: the others to look at. [helpers]: the functions of the other files ([arbHelpers]) */
export function toArb(src, t, locale, helpers = arbHelpers([src])) {
    const l = textsLocale(t, locale) ?? t.base, by = new Map(), forms = [];
    for (const key of Object.keys(t.of[t.base])) {
        const parts = arbParts(t.of[l][key] ?? t.of[t.base][key], t.escaping) ?? [];
        if (parts.every((p) => typeof p === 'string')) {
            const x = parts.join('').trim();
            if (x)
                by.set(x, [...(by.get(x) ?? []), key]);
            continue;
        }
        if (parts.some((p) => typeof p !== 'string' && 'kind' in p) || !parts.some((p) => typeof p === 'string' && /\p{L}/u.test(p)))
            continue;
        forms.push({ key, params: parts.flatMap((p) => (typeof p === 'string' ? [] : [p.value])), re: new RegExp(`^${parts.map((p) => (typeof p === 'string' ? p.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') : '(.+?)')).join('')}$`, 's') });
    }
    const edits = [], unsure = [], unknown = [];
    const text = (a, whole) => {
        if (a.k !== 'lit' || typeof a.v !== 'string' || !/\p{L}/u.test(a.v.replace(VALUE_PATTERN, '')))
            return;
        const keys = by.get(a.v.trim()) ?? [], line = a.pos.line;
        // Several keys with the same text in every language: any of them is right
        const says = (k) => JSON.stringify(Object.keys(t.of).map((x) => t.of[x][k] ?? null));
        // Only a part of what is shown: other languages may put it in other words
        if (!whole) {
            if (keys.length)
                unsure.push({ line, text: a.v, keys: keys.map((k) => `arb.${k}`).slice(0, 5) });
            return;
        }
        if (keys.length && keys.every((k) => says(k) === says(keys[0])))
            return void edits.push({ from: a.pos.off, to: a.end, text: `arb.${keys[0]}` });
        const like = keys.length ? keys.map((k) => `arb.${k}`) : forms.flatMap((f) => { const m = f.re.exec(a.v); return m ? [`arb.${f.key}(${f.params.map((p, i) => `${p}: ${dartString(m[i + 1])}`).join(', ')})`] : []; });
        if (like.length)
            unsure.push({ line, text: a.v, keys: like.slice(0, 5) });
        else
            unknown.push({ line, text: a.v });
    };
    const look = (a) => {
        if (a.k === 'call') {
            for (const x of labelsOf(a))
                text(x.at, x.whole);
            a.args.forEach((x, i) => { const p = helpers.get(a.name)?.[i]; if (p)
                text(x, p.whole); });
        }
        insideOf(a).forEach(look);
    };
    const p = parseProgram(src);
    for (const h of p.helpers.values())
        look(h.body);
    if (p.root)
        look(p.root);
    let out = src;
    const once = [...new Map(edits.map((e) => [e.from, e])).values()].sort((a, b) => b.from - a.from);
    for (const e of once)
        out = out.slice(0, e.from) + e.text + out.slice(e.to);
    return { text: out, changed: once.length, unsure, unknown };
}
/** Each `arb.<key>` written in [src] that is a text of the app, and what it says in [locale] ([missing]: not translated, that of the template) */
export function arbMarks(src, t, locale) {
    const l = textsLocale(t, locale) ?? t.base, out = [];
    for (const m of src.matchAll(/(?<![\w.$])arb\.([A-Za-z_]\w*)(\((?:[^()'"]|'(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*")*\))?/g)) {
        const key = m[1];
        if (!Object.hasOwn(t.of[t.base], key))
            continue;
        const args = {};
        for (const x of (m[2] && arbAst(key + m[2])?.named) || [])
            try {
                args[x.name] = new BistEval(new Map(), true).ev(x.value, {}, 0);
            }
            catch { /* a value known when the test runs */ }
        let r = arbText(t, key, l, args);
        if ('error' in r)
            r = arbText(t, key, l);
        if (!('error' in r))
            out.push({ from: m.index, to: m.index + m[0].length, key, text: r.text, ...(r.missing ? { missing: true } : {}) });
    }
    return out;
}
/** Every `{{arb.…}}` in [json]: what is in the braces after `arb.` */
export function arbUses(json) {
    const out = new Set();
    const look = (v) => {
        if (typeof v === 'string')
            for (const m of v.matchAll(/\{\{arb\.([^{}]+)\}\}/g))
                out.add(m[1]);
        else if (Array.isArray(v))
            v.forEach(look);
        else if (v && typeof v === 'object')
            for (const [k, x] of Object.entries(v))
                if (k !== 'texts')
                    look(x);
    };
    look(json);
    return [...out].sort();
}
/**
 * [json] with the `texts` its steps read, in the languages it runs in (those of `locales`, else its `locale`, else all of
 * the app's). [warnings]: languages without a translation, or without a file.
 */
export function withTexts(json, t) {
    const { texts: _old, ...rest } = json, uses = arbUses(rest), warnings = [];
    const asked = (rest.locales ?? (rest.locale ? [rest.locale] : null)), names = [];
    if (t)
        for (const l of asked ?? Object.keys(t.of)) {
            const own = textsLocale(t, l) ?? textsLocale(t, l.split(/[-_]/)[0]);
            if (own)
                names.push([l, own]);
            else if (uses.length || rest.locales)
                warnings.push(`the app has no texts in ${l} (there are ${Object.keys(t.of).join(', ')})`);
        }
    if (!uses.length)
        return { json: rest, warnings };
    const missing = new Map();
    const texts = Object.fromEntries(uses.map((code) => {
        const a = t && arbAst(code), of = {}, args = {};
        for (const x of a?.named ?? [])
            args[x.name] = new BistEval(new Map(), true).ev(x.value, {}, 0);
        if (a)
            for (const [l, own] of names) {
                // A value that is a text of the app too: `arb.saved(name: arb.meals)`
                const values = Object.fromEntries(Object.entries(args).map(([k, v]) => [k, typeof v !== 'string' ? v : v.replace(/\{\{arb\.([A-Za-z_]\w*)\}\}/g, (all, x) => { const y = arbText(t, x, own, {}); return 'error' in y ? all : y.text; })]));
                const key = a.name.slice(4), r = arbText(t, key, own, values);
                if ('error' in r)
                    continue;
                of[l] = r.text;
                if (r.missing)
                    missing.set(l, (missing.get(l) ?? new Set()).add(key));
            }
        return [code, of];
    }));
    for (const [l, keys] of missing)
        warnings.push(`not translated to ${l} (the app shows the ${t.base} text): ${[...keys].join(', ')}`);
    const out = sorted({ ...rest, texts });
    return { json: out.bist ? { ...out, bist: formatFor(out) } : out, warnings };
}
const WIDTH = 110;
/** A Dart string literal: raw r'…' for regular expressions / backslashes, $ escaped */
export function dartString(s) {
    // eslint-disable-next-line no-control-regex
    const ctl = /[\u0000-\u001f\u007f]/;
    if (/[\\$]/.test(s) && !ctl.test(s) && (!s.includes("'") || !s.includes('"')))
        return s.includes("'") ? `r"${s}"` : `r'${s}'`;
    const q = s.includes("'") && !s.includes('"') ? '"' : "'";
    return q + s.replace(/[\\$\n\r\t]|[\u0000-\u001f\u007f]/g, (c) => ({ '\\': '\\\\', $: '\\$', '\n': '\\n', '\r': '\\r', '\t': '\\t' })[c] ?? `\\u{${c.charCodeAt(0).toString(16)}}`).replace(new RegExp(q, 'g'), `\\${q}`) + q;
}
/** A name with dots that can be written as it is: `user.name` */
const NAME_PATH = '[A-Za-z_][A-Za-z0-9_]*(?:\\.[A-Za-z_][A-Za-z0-9_]*)*';
/** [settings]: the names of the script's settings; the JSON reads them like data */
function valueDoc(v, key, settings = new Set()) {
    if (isMarker(v))
        return { t: 'atom', s: v };
    if (typeof v === 'string') {
        if (key && ENUM_OF[key]) {
            const g = ENUM_OF[key], name = Object.keys(BIST_ENUMS[g]).find((x) => BIST_ENUMS[g][x] === v);
            if (name)
                return { t: 'atom', s: `${g}.${name}` };
        }
        let m;
        if ((m = /^\{\{tc:([^{}.]+)\.([^{}]+)\}\}$/.exec(v)))
            return { t: 'atom', s: `tc(${dartString(m[1])}, ${dartString(m[2])})` };
        const text = v.replace(/\{\{data\.([A-Za-z0-9_]+)\}\}/g, (x, n) => (settings.has(n) ? `{{setting.${n}}}` : x));
        if ((m = /^\{\{(arb\.[^{}]+)\}\}$/.exec(v)) && arbAst(m[1].slice(4)))
            return { t: 'atom', s: m[1] };
        if ((m = new RegExp(`^\\{\\{(?:env:|((?:data|setting)\\.))(${NAME_PATH})\\}\\}$`).exec(text)))
            return { t: 'atom', s: `${m[1] ?? 'env.'}${m[2]}` };
        return { t: 'atom', s: dartString(text) };
    }
    if (typeof v === 'number' || typeof v === 'boolean' || v === null)
        return { t: 'atom', s: String(v) };
    if (Array.isArray(v))
        return { t: 'list', items: v.map((x) => valueDoc(x, key === 'data' ? key : undefined, settings)), force: false };
    if (v && typeof v === 'object') {
        const o = v;
        return { t: 'map', keys: Object.keys(o).map((k) => (key === 'data' && DATA_KEY.test(k) ? k : dartString(k))), items: Object.values(o).map((x) => valueDoc(x, key === 'data' ? key : undefined, settings)), force: false };
    }
    throw new Error(`Can't write the value ${String(v)}`);
}
function flatDoc(d) {
    if (d.t === 'atom')
        return d.s;
    if (d.t === 'block' || d.t === 'switch')
        return null;
    if (d.t === 'cmp')
        return `${flatDoc(d.left)} ${d.op} ${flatDoc(d.right)}`;
    if (d.t === 'for')
        return `var i = ${flatDoc(d.from)}; i ${d.up ? '<' : '>'}= ${flatDoc(d.to)}; i${d.up ? '++' : '--'}`;
    if (d.t === 'not')
        return d.item.t === 'cmp' || d.item.t === 'logic' ? `!(${flatDoc(d.item)})` : `!${flatDoc(d.item)}`;
    if (d.t === 'logic')
        return d.items.map((x) => (x.t === 'logic' && (x.or || !d.or) ? `(${flatDoc(x)})` : flatDoc(x))).join(d.or ? ' || ' : ' && ');
    if (d.t === 'call') {
        if (d.force)
            return null;
        const parts = [];
        for (const a of d.args) {
            const f = flatDoc(a.v);
            if (f == null)
                return null;
            parts.push(a.name ? `${a.name}: ${f}` : f);
        }
        return `${d.name}(${parts.join(', ')})`;
    }
    if (d.force)
        return null;
    const parts = [];
    for (let i = 0; i < d.items.length; i++) {
        const f = flatDoc(d.items[i]);
        if (f == null)
            return null;
        parts.push(d.keys ? `${d.keys[i]}: ${f}` : f);
    }
    return d.t === 'list' ? `[${parts.join(', ')}]` : `{${parts.join(', ')}}`;
}
/** Writes [d] starting at column [col] with indentation [ind] */
function renderDoc(d, col, ind) {
    const flat = flatDoc(d);
    if (flat != null && col + flat.length <= WIDTH)
        return flat;
    if (d.t === 'atom')
        return d.s;
    const ind2 = ind + '  ';
    if (d.t === 'cmp' || d.t === 'logic' || d.t === 'not' || d.t === 'for')
        return flat;
    if (d.t === 'block' || d.t === 'switch') {
        const lines = (l, at) => l.items.map((x) => at + renderDoc(x, at.length, at) + ',\n').join('');
        if (d.t === 'switch')
            return `switch (${flatDoc(d.value)}) {\n${d.cases.map((c) => `${ind2}${c.value ? `case ${flatDoc(c.value)}` : 'default'}:\n${lines(c.steps, ind2 + '  ')}`).join('')}${ind}}`;
        const head = renderDoc({ t: 'call', name: `${d.word} `, args: [{ v: d.cond }, ...d.args] }, col, ind);
        const only = d.other?.items.length === 1 ? d.other.items[0] : undefined;
        const other = !d.other ? '' : only?.t === 'block' && only.word === 'if' ? ` else ${renderDoc(only, ind.length + 7, ind)}` : ` else {\n${lines(d.other, ind2)}${ind}}`;
        return `${head} {\n${lines(d.steps, ind2)}${ind}}${other}`;
    }
    if (d.t === 'list' || d.t === 'map') {
        if (!d.items.length)
            return d.t === 'list' ? '[]' : '{}';
        const lines = d.items.map((x, i) => { const head = ind2 + (d.keys ? `${d.keys[i]}: ` : ''); return head + renderDoc(x, head.length, ind2) + ','; });
        return (d.t === 'list' ? '[' : '{') + '\n' + lines.join('\n') + '\n' + ind + (d.t === 'list' ? ']' : '}');
    }
    return renderCall(d, col, ind);
}
function renderCall(d, col, ind) {
    const ind2 = ind + '  ';
    // Hug the last list / map: test('Name', id: 'x', steps: [ … ])
    const last = d.args[d.args.length - 1];
    if (!d.force && last && (last.v.t === 'list' || last.v.t === 'map')) {
        const before = d.args.slice(0, -1).map((a) => { const f = flatDoc(a.v); return f == null ? null : a.name ? `${a.name}: ${f}` : f; });
        if (before.every((x) => x != null)) {
            const head = `${d.name}(${[...before, ''].join(', ')}${last.name ? `${last.name}: ` : ''}`;
            if (col + head.length + 1 <= WIDTH)
                return head + renderDoc(last.v, col + head.length, ind) + ')';
        }
    }
    const lines = d.args.map((a) => { const head = ind2 + (a.name ? `${a.name}: ` : ''); return head + renderDoc(a.v, head.length, ind2) + ','; });
    return `${d.name}(\n${lines.join('\n')}\n${ind})`;
}
function bindTemplate(t, v, bind) {
    if (isMarker(t)) {
        const i = Number(t.slice(MARK.length));
        if (bind[i] === undefined) {
            bind[i] = v;
            return true;
        }
        return JSON.stringify(bind[i]) === JSON.stringify(v);
    }
    if (Array.isArray(t))
        return Array.isArray(v) && v.length === t.length && t.every((x, i) => bindTemplate(x, v[i], bind));
    if (t && typeof t === 'object') {
        if (!v || typeof v !== 'object' || Array.isArray(v))
            return false;
        const a = Object.keys(t), b = Object.keys(v);
        return a.length === b.length && a.every((k, i) => k === b[i] && bindTemplate(t[k], v[k], bind));
    }
    return t === v;
}
/** Templates of the helpers of a parsed file (those that return steps and use all their parameters) */
function helperTemplates(helpers) {
    const map = new Map(helpers.map((h) => [h.name, h]));
    const out = [];
    for (const h of helpers) {
        const ev = new BistEval(h.scope ?? map, true);
        const env = {};
        h.params.forEach((p, i) => (env[p] = MARK + i));
        let v;
        try {
            v = ev.ev(h.body, env, 0);
        }
        catch {
            continue;
        }
        if (!Array.isArray(v))
            continue;
        const steps = flatDeep(v);
        if (!steps.length || steps.some((s) => !s || typeof s !== 'object' || kindOf.get(s) !== 'step'))
            continue;
        const text = JSON.stringify(steps);
        if (!h.params.every((_, i) => text.includes(JSON.stringify(MARK + i))))
            continue;
        out.push({ name: h.name, params: h.params, steps: JSON.parse(text) });
    }
    return out;
}
const ascii = (s) => s.normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/đ/g, 'd').replace(/Đ/g, 'D');
function identFrom(s, fallback) {
    const words = ascii(s).replace(/\{\{[^}]*\}\}/g, ' ').split(/[^A-Za-z0-9]+/).filter(Boolean).slice(0, 4);
    const id = words.map((w, i) => (i ? w[0].toUpperCase() + w.slice(1).toLowerCase() : w.toLowerCase())).join('');
    return /^[a-z][A-Za-z0-9]*$/.test(id) && id.length <= 30 ? id : fallback;
}
/** Every list of steps in a script (where a run of steps can become a helper call) */
function stepLists(json) {
    const out = [];
    const steps = (list) => {
        if (!Array.isArray(list))
            return;
        out.push(list);
        for (const s of list) {
            steps(s.onError);
            steps(s.steps);
            steps(s.else);
        }
    };
    const unit = (u) => {
        if (u.type === 'case')
            steps(u.steps);
        steps(u.pre);
        steps(u.after);
        if (Array.isArray(u.units))
            u.units.forEach(unit);
    };
    for (const k of ['pre', 'after', 'units'])
        if (Array.isArray(json[k]))
            json[k].forEach(unit);
    return out;
}
/**
 * Helpers for runs of steps repeated in the script (e.g. the same log-in steps in many tests): at least 3 steps twice, or
 * 2 steps three times; the strings that differ (at most 2) become parameters.
 */
function autoTemplates(json, taken) {
    const lists = stepLists(json);
    const HOLE = '\u0002';
    // Texts that can't become a parameter: the command, the operator of an if, constants
    const fixed = (k) => k === 'cmd' || k === 'op' || !!ENUM_OF[k];
    const shape = (v, key) => {
        if (typeof v === 'string')
            return key && fixed(key) ? v : HOLE;
        if (Array.isArray(v))
            return v.map((x) => shape(x));
        if (v && typeof v === 'object') {
            const o = {};
            for (const [k, x] of Object.entries(v))
                o[k] = shape(x, k);
            return o;
        }
        return v;
    };
    const leaves = (v, out = []) => {
        if (typeof v === 'string')
            out.push(v);
        else if (Array.isArray(v))
            v.forEach((x) => leaves(x, out));
        else if (v && typeof v === 'object')
            for (const [k, x] of Object.entries(v)) {
                if (!fixed(k))
                    leaves(x, out);
                else if (typeof x !== 'string')
                    leaves(x, out);
            }
        return out;
    };
    const groups = new Map();
    lists.forEach((l, li) => {
        for (let len = 2; len <= Math.min(12, l.length); len++) {
            for (let i = 0; i + len <= l.length; i++) {
                const win = l.slice(i, i + len);
                if (win.some((s) => s.cmd === 'runTest'))
                    continue;
                const key = JSON.stringify(shape(win));
                const g = groups.get(key) ?? { len, occ: [] };
                g.occ.push({ li, i });
                groups.set(key, g);
            }
        }
    });
    const used = lists.map((l) => new Array(l.length).fill(false));
    const result = [];
    const cands = [...groups.values()].filter((g) => g.occ.length >= 2).sort((a, b) => b.len * b.occ.length - a.len * a.occ.length);
    for (const g of cands) {
        if (result.length >= 8)
            break;
        const free = [];
        for (const o of g.occ) {
            if (used[o.li].slice(o.i, o.i + g.len).some(Boolean))
                continue;
            if (free.some((f) => f.li === o.li && o.i < f.i + g.len))
                continue;
            free.push(o);
        }
        if (free.length < 2 || (g.len === 2 && free.length < 3))
            continue;
        const wins = free.map((o) => lists[o.li].slice(o.i, o.i + g.len));
        const vals = wins.map((w) => leaves(w));
        const vary = vals[0].map((_, k) => vals.some((v) => v[k] !== vals[0][k]));
        const nParams = vary.filter(Boolean).length;
        if (nParams > 2 || vals[0].length - nParams < nParams * 2 + 1)
            continue;
        // Template: the first run, with the differing strings as markers
        let k = 0;
        const paramKeys = [];
        const mark = (v, key, owner) => {
            if (typeof v === 'string' && !(key && fixed(key))) {
                const j = k++;
                if (!vary[j])
                    return v;
                const idx = vary.slice(0, j).filter(Boolean).length;
                paramKeys[idx] = owner && key === 'value' && typeof owner.label === 'string' ? owner.label : key ?? 'value';
                return MARK + idx;
            }
            if (Array.isArray(v))
                return v.map((x) => mark(x));
            if (v && typeof v === 'object') {
                const o = {};
                for (const [kk, x] of Object.entries(v))
                    o[kk] = mark(x, kk, v);
                return o;
            }
            return v;
        };
        const steps = wins[0].map((s) => mark(s));
        const lastTap = [...wins[0]].reverse().find((s) => typeof s.label === 'string' && s.cmd !== 'expect' && s.cmd !== 'notExpect') ?? wins[0].find((s) => typeof s.label === 'string');
        let name = identFrom(lastTap ? String(lastTap.label) : '', `steps${result.length + 1}`);
        if (BIST_SIGNATURES[name] || DART_WORDS.has(name) || taken.has(name))
            name = `${name}Steps`;
        for (let n = 2; taken.has(name) || BIST_SIGNATURES[name]; n++)
            name = name.replace(/\d*$/, String(n));
        const params = [];
        paramKeys.forEach((p) => { let x = identFrom(p, 'value'); if (DART_WORDS.has(x) || BIST_SIGNATURES[x])
            x += 'Value'; while (params.includes(x))
            x += '2'; params.push(x); });
        taken.add(name);
        result.push({ name, params, steps });
        for (const o of free)
            for (let j = o.i; j < o.i + g.len; j++)
                used[o.li][j] = true;
    }
    return result;
}
class BistWriter {
    templates;
    used = new Set();
    settings;
    /** [settings]: those of the script the code is for */
    constructor(templates, settings = []) {
        this.templates = templates;
        this.settings = new Set((settings ?? []).map((s) => s.id));
    }
    val(v, key) { return valueDoc(v, key, this.settings); }
    steps(list, path) {
        const items = [];
        for (let i = 0; i < list.length;) {
            let hit = false;
            for (const t of this.templates) {
                if (i + t.steps.length > list.length)
                    continue;
                const bind = [];
                if (!bindTemplate(t.steps, list.slice(i, i + t.steps.length), bind))
                    continue;
                items.push({ t: 'call', name: t.name, args: bind.map((v) => ({ v: this.val(v) })) });
                this.used.add(t);
                i += t.steps.length;
                hit = true;
                break;
            }
            if (!hit) {
                items.push(this.step(list[i], `${path}[${i + 1}]`));
                i++;
            }
        }
        return { t: 'list', items, force: items.length > 1 };
    }
    step(s, path) {
        if (!s || typeof s !== 'object' || typeof s.cmd !== 'string')
            throw new Error(`${path}: not a command`);
        const sig = BIST_SIGNATURES[s.cmd];
        if (!sig || sig.kind !== 'step')
            throw new Error(`${path}: unknown command "${s.cmd}"`);
        const args = [];
        const done = new Set(['cmd']);
        const cases = this.cases(s, path);
        if (cases)
            return cases;
        const c = s.condition;
        const block = (s.cmd === 'if' || s.cmd === 'loopWhile') && !!c && CONDITIONS.includes(c.cmd) && Array.isArray(s.steps);
        if (block)
            for (const k of ['condition', 'steps', ...(Array.isArray(s.else) ? ['else'] : [])])
                done.add(k);
        else if (s.cmd === 'if' || s.cmd === 'loopWhile')
            throw new Error(`${path}: ${s.cmd} needs a condition and steps`);
        else if (s.cmd === 'loop' && !Array.isArray(s.steps))
            throw new Error(`${path}: loop needs steps`);
        else
            for (const [k] of sig.pos) {
                if (s[k] === undefined)
                    break;
                args.push({ v: this.arg(s.cmd, k, s[k], path) });
                done.add(k);
            }
        if (sig.text && typeof s.label === 'string') {
            args.push({ v: this.val(s.label) });
            done.add('label');
        }
        for (const [k, v] of Object.entries(s)) {
            if (done.has(k) || v === undefined)
                continue;
            if (!sig.named[k])
                throw new Error(`${path}: ${s.cmd} has no parameter "${k}"`);
            args.push({ name: k, v: this.arg(s.cmd, k, v, path) });
        }
        if (block) {
            const cond = this.condition(c, `${path} condition`);
            return { t: 'block', word: s.cmd === 'if' ? 'if' : 'while', cond, args, steps: this.steps(s.steps, `${path} steps`), other: Array.isArray(s.else) ? this.steps(s.else, `${path} else`) : undefined };
        }
        if (s.cmd === 'loop')
            return { t: 'block', word: 'for', cond: { t: 'for', from: args[0].v, to: args[1].v, up: !(Number(s.from) > Number(s.to)) }, args: args.slice(3), steps: args[2].v };
        return { t: 'call', name: s.cmd, args };
    }
    condition(c, path) {
        const only = (...keys) => Object.keys(c).every((k) => k === 'cmd' || keys.includes(k));
        if (c.cmd === 'compare' && c.op === '==' && c.right === true && typeof c.left === 'string' && /^\{\{[^{}]+\}\}$/.test(c.left) && only('left', 'op', 'right'))
            return this.val(c.left);
        if (c.cmd === 'not' && only('condition') && isCondition(c.condition))
            return { t: 'not', item: this.condition(c.condition, path) };
        if (c.cmd === 'compare' && COMPARE_OPS.includes(c.op) && only('left', 'op', 'right'))
            return { t: 'cmp', left: this.val(c.left), op: c.op, right: this.val(c.right) };
        const list = c.conditions;
        if ((c.cmd === 'and' || c.cmd === 'or') && only('conditions') && Array.isArray(list) && list.length > 1)
            return { t: 'logic', or: c.cmd === 'or', items: list.map((x, k) => this.condition(x, `${path} ${k + 1}`)) };
        return this.step(c, path);
    }
    /** if (v == 'a') … else if (v == 'b') … with one value v: a switch */
    cases(s, path) {
        const found = [];
        let first, at = s;
        while (at) {
            const c = at.condition;
            if (at.cmd !== 'if' || !Array.isArray(at.steps) || c?.cmd !== 'compare' || c.op !== '==' || Object.keys(c).length !== 4 || Object.keys(at).some((k) => !['cmd', 'condition', 'steps', 'else'].includes(k)) || (first && c.left !== first.left))
                break;
            if (found.length && typeof c.right === 'string' && c.right.includes('{{'))
                break;
            first ??= c;
            const value = this.val(c.right);
            if (found.some((x) => flatDoc(x.value) === flatDoc(value)))
                return null;
            found.push({ value, steps: this.steps(at.steps, `${path} steps`) });
            const other = at.else;
            if (!other) {
                at = undefined;
                break;
            }
            const next = other.length === 1 && other[0].cmd === 'if' ? other[0] : undefined, nc = next?.condition;
            if (next && nc?.cmd === 'compare' && nc.left === first.left) {
                at = next;
                continue;
            }
            found.push({ steps: this.steps(other, `${path} else`) });
            at = undefined;
        }
        return at || !first || found.filter((c) => c.value).length < 2 ? null : { t: 'switch', value: this.val(first.left), cases: found };
    }
    arg(cmd, k, v, path) {
        const ty = BIST_SIGNATURES[cmd].named[k] ?? KEY_TYPES[k];
        if (ty === 'steps' && Array.isArray(v))
            return this.steps(v, `${path} ${k}`);
        if (ty === 'step' && v && typeof v === 'object')
            return this.step(v, `${path} ${k}`);
        return this.val(v, k);
    }
    unit(u, path) {
        const fn = u.type === 'case' ? 'test' : u.type === 'suite' || u.type === 'sequence' ? u.type : null;
        if (!fn)
            throw new Error(`${path}: unknown type "${u.type}" – must be case, suite or sequence`);
        const where = `${path}${typeof u.name === 'string' ? ` "${u.name}"` : ''}`;
        if (typeof u.name !== 'string')
            throw new Error(`${where}: name is missing`);
        const sig = BIST_SIGNATURES[fn];
        const args = [{ v: this.val(u.name) }];
        for (const [k, v] of Object.entries(u)) {
            if (k === 'type' || k === 'name' || v === undefined)
                continue;
            if (!sig.named[k])
                throw new Error(`${where}: unknown field "${k}"`);
            if (k === 'pre' || k === 'after' || k === 'steps')
                args.push({ name: k, v: this.steps(v, `${where} ${k}`) });
            else if (k === 'units')
                args.push({ name: k, v: { t: 'list', items: v.map((x, i) => this.unit(x, `${path}.${i + 1}`)), force: true } });
            else
                args.push({ name: k, v: this.val(v, k) });
        }
        return { t: 'call', name: fn, args };
    }
    setting(s, path) {
        const fn = SETTINGS.includes(s.type) ? s.type : null;
        if (!fn)
            throw new Error(`${path}: setting type must be text, bool or choice`);
        for (const k of Object.keys(s))
            if (!['id', 'label', 'type', 'default', 'options', 'hint'].includes(k))
                throw new Error(`${path}: unknown field "${k}"`);
        const args = [{ v: this.val(s.label) }];
        if (fn === 'choice')
            args.push({ v: this.val(s.options) });
        args.push({ v: this.val(s.default) });
        if (s.hint != null)
            args.push({ name: 'hint', v: this.val(s.hint) });
        return { t: 'call', name: fn, args };
    }
    script(j) {
        const args = [{ v: this.val(j.name) }];
        for (const [k, v] of Object.entries(j)) {
            if (k === 'bist' || k === 'schema' || k === 'type' || k === 'name' || k === 'texts' || v === undefined)
                continue;
            if (!SCRIPT_ARGS[k] && k !== 'settings')
                throw new Error(`Script: unknown field "${k}"`);
            if (k === 'pre' || k === 'after' || k === 'units')
                args.push({ name: k, v: { t: 'list', items: v.map((x, i) => this.unit(x, k === 'units' ? String(i + 1) : `${k}${i + 1}`)), force: true } });
            else if (k === 'settings')
                args.push({ name: 'setting', v: { t: 'map', keys: v.map((x) => String(x.id)), items: v.map((x, i) => this.setting(x, `settings[${i + 1}]`)), force: v.length > 1 } });
            else
                args.push({ name: k, v: this.val(v, k) });
        }
        return { t: 'call', name: 'script', args, force: true };
    }
}
/**
 * Writes a script JSON (BIST format 1.0; the old format is converted first) as a .bist file: one step per line, so a Git diff
 * shows only the changed steps. Runs of steps made by the [options.helpers] of the original file, and runs repeated in the
 * script, are written as helper calls. `parseBist(toBist(json)).json` equals the JSON.
 */
export function toBist(json, options = {}) {
    const root = migrate(json);
    if (root.type !== 'script')
        throw new Error('The root must be a BistScript');
    if (newerFormat(root))
        throw new Error(formatError(root));
    if (typeof root.name !== 'string')
        throw new Error('Script: name is missing');
    const known = helperTemplates((options.helpers ?? []).filter((h) => !h.file));
    const taken = new Set(known.map((t) => t.name));
    const auto = options.autoHelpers === false ? [] : autoTemplates(root, taken);
    const all = [...known, ...auto].sort((a, b) => b.steps.length - a.steps.length);
    const w = new BistWriter(all, root.settings);
    const main = renderDoc(w.script(root), 0, '') + ';';
    const helpers = all.filter((t) => w.used.has(t)).sort((a, b) => [...known, ...auto].indexOf(a) - [...known, ...auto].indexOf(b)).map((t) => {
        const env = {};
        t.params.forEach((p, i) => (env[MARK + i] = { t: 'atom', s: p }));
        const sub = (d) => {
            if (d.t === 'atom')
                return env[d.s] ?? d;
            if (d.t === 'call')
                return { ...d, args: d.args.map((a) => ({ ...a, v: sub(a.v) })) };
            if (d.t === 'cmp')
                return { ...d, left: sub(d.left), right: sub(d.right) };
            if (d.t === 'for')
                return { ...d, from: sub(d.from), to: sub(d.to) };
            if (d.t === 'not')
                return { ...d, item: sub(d.item) };
            if (d.t === 'logic')
                return { ...d, items: d.items.map(sub) };
            if (d.t === 'block')
                return { ...d, cond: sub(d.cond), args: d.args.map((a) => ({ ...a, v: sub(a.v) })), steps: sub(d.steps), other: d.other && sub(d.other) };
            if (d.t === 'switch')
                return { ...d, value: sub(d.value), cases: d.cases.map((c) => ({ value: c.value && sub(c.value), steps: sub(c.steps) })) };
            return { ...d, items: d.items.map(sub) };
        };
        const head = `${t.name}(${t.params.join(', ')}) => `;
        const body = sub(new BistWriter([], root.settings).steps(t.steps, t.name));
        return head + renderDoc(body.t === 'list' ? { ...body, force: true } : body, head.length, '') + ';';
    });
    const text = [...helpers, main].join('\n\n') + '\n';
    return options.eol && options.eol !== '\n' ? text.replace(/\n/g, options.eol) : text;
}
/** The steps of one list as .bist code (BIST Editor: the code of an item); [ind] = indentation of the line; runs made by [helpers] are written as their calls */
export function stepsToBist(steps, ind = '', col = ind.length, helpers = [], settings = []) {
    return renderDoc(new BistWriter(helperTemplates(helpers), settings).steps(steps, 'steps'), col, ind);
}
/** One unit as .bist code (BIST Editor: Format of the selected item) */
export function unitToBist(unit, helpers = [], settings = []) {
    return renderDoc(new BistWriter(helperTemplates(helpers), settings).unit(unit, '1'), 0, '');
}
/** Units of a list as .bist code (the script's pre / after in BIST Editor) */
export function unitsToBist(units, ind = '', col = ind.length, helpers = [], settings = []) {
    const w = new BistWriter(helperTemplates(helpers), settings);
    return renderDoc({ t: 'list', items: units.map((u, i) => w.unit(u, String(i + 1))), force: units.length > 0 }, col, ind);
}
// ---- Completion and signature help (BIST Editor) ----
/** The texts of the app with [word] in their name or in what they say, without regard to accents: the best first */
export function findTexts(t, word, locale) {
    if (!t)
        return [];
    const l = (locale && textsLocale(t, locale)) || t.base, base = t.of[t.base], own = t.of[l], plain = (s) => ascii(s).toLowerCase();
    const w = plain(word).replace(/_/g, ' ').trim(), rank = (key, says) => {
        if (!w)
            return 0;
        const k = plain(key), s = plain(says), tight = w.replace(/ /g, '');
        if (k === tight || s === w)
            return 0;
        if (s.startsWith(w) || k.startsWith(tight))
            return 1;
        if (s.split(/[^a-z0-9]+/).join('').startsWith(tight))
            return 2;
        return ` ${s}`.includes(` ${w}`) ? 3 : k.includes(tight) || s.includes(w) || s.split(/[^a-z0-9]+/).join('').includes(tight) ? 4 : -1;
    };
    const hits = Object.keys(base).map((key) => ({ key, says: own[key] ?? base[key], at: rank(key, own[key] ?? base[key]) })).filter((x) => x.at >= 0);
    hits.sort((a, b) => a.at - b.at || a.says.length - b.says.length || (a.key < b.key ? -1 : 1));
    const same = new Map();
    for (const x of hits)
        same.set(x.says, (same.get(x.says) ?? 0) + 1);
    const other = ['en', t.base, ...Object.keys(t.of)].find((x) => x !== l && t.of[x]);
    return hits.slice(0, 100).map(({ key, says }) => {
        const params = arbParams(t, key);
        return { text: key, kind: 'value', detail: says + (same.get(says) > 1 && other && t.of[other][key] ? ` · ${t.of[other][key]}` : ''), ...(params.length ? { insert: `${key}(${params.map((p) => `${p}: `).join(', ')})` } : {}) };
    });
}
/** Where the cursor is: innermost open bracket, inside a string, the word being typed */
function scanContext(src, offset) {
    const stack = [{ ch: 'top', argIndex: 0, named: [] }];
    const prev = [];
    let i = 0;
    const top = () => stack[stack.length - 1];
    while (i < offset) {
        const c = src[i];
        if (src.startsWith('//', i)) {
            const j = src.indexOf('\n', i);
            if (j < 0 || j >= offset)
                return { comment: true, stack, prev, top: top() };
            i = j;
            continue;
        }
        if (src.startsWith('/*', i)) {
            const j = src.indexOf('*/', i + 2);
            if (j < 0 || j + 2 > offset)
                return { comment: true, stack, prev, top: top() };
            i = j + 2;
            continue;
        }
        const raw = (c === 'r' || c === 'R') && (src[i + 1] === "'" || src[i + 1] === '"') && !/[A-Za-z0-9_]/.test(src[i - 1] ?? '');
        if (c === "'" || c === '"' || raw) {
            const q0 = raw ? i + 1 : i, q = src[q0], triple = src.startsWith(q.repeat(3), q0), close = triple ? q.repeat(3) : q;
            let j = q0 + close.length;
            while (j < src.length && !src.startsWith(close, j) && (triple || src[j] !== '\n'))
                j += !raw && src[j] === '\\' ? 2 : 1;
            if (j >= offset || !src.startsWith(close, j))
                return { string: true, strStart: q0 + close.length, stack, prev, top: top() };
            prev.push({ t: 'str' });
            i = j + close.length;
            continue;
        }
        const m = /^[A-Za-z_][A-Za-z0-9_]*/.exec(src.slice(i, i + 100));
        if (m) {
            prev.push({ t: 'id', v: m[0] });
            i += m[0].length;
            continue;
        }
        if (c === '(') {
            const p1 = prev[prev.length - 1], p2 = prev[prev.length - 2], p3 = prev[prev.length - 3];
            const callee = p1?.t === 'id' ? (p2?.t === '.' && p3?.t === 'id' ? `${p3.v}.${p1.v}` : p1.v) : undefined;
            const t = top();
            stack.push({ ch: '(', callee, argIndex: 0, named: [], key: t.curKey, slot: t.argIndex, parent: t });
        }
        else if (c === '[' || c === '{') {
            const t = top();
            stack.push({ ch: c, argIndex: 0, named: [], block: c === '{' && (prev[prev.length - 1]?.t === ')' || prev[prev.length - 1]?.v === 'else'), key: t.ch === '(' || t.ch === 'top' ? t.curKey : t.key, slot: t.argIndex, parent: t });
        }
        else if (c === ')' || c === ']' || c === '}') {
            if (stack.length > 1)
                stack.pop();
        }
        else if (c === ',') {
            top().argIndex++;
            top().curKey = undefined;
        }
        else if (c === ':') {
            const p1 = prev[prev.length - 1];
            if (p1?.t === 'id' && (top().ch === '(' || top().ch === 'top')) {
                top().curKey = p1.v;
                top().named.push(p1.v);
            }
        }
        else if (c === ';' && top().block) {
            top().argIndex++;
        }
        else if (c === ';' && top().callee === 'for') {
            top().argIndex++;
        }
        else if (c === ';') {
            stack.length = 1;
            top().argIndex = 0;
            top().curKey = undefined;
            top().named = [];
        }
        if (!/\s/.test(c))
            prev.push({ t: c });
        if (prev.length > 50)
            prev.splice(0, 25);
        i++;
    }
    return { stack, prev, top: top() };
}
/** What the slot holds: steps, units, settings… (for the list / argument the cursor is in) */
function slotType(f) {
    if (!f)
        return null;
    if (f.ch === 'top')
        return 'section';
    if (f.ch === '(') {
        const sig = f.callee ? sigOf(f.callee) : undefined;
        if (!sig)
            return null;
        if (f.curKey)
            return sig.named[f.curKey] ?? null;
        const slots = [...sig.pos, ...(sig.text ? [['label', 'str']] : [])];
        return slots[f.argIndex]?.[1] ?? null;
    }
    if (f.block)
        return 'steps';
    const p = f.parent;
    if (!p)
        return null;
    if (p.ch === 'top')
        return f.key === 'units' ? 'units' : f.key === 'pre' || f.key === 'after' || f.key === 'steps' ? 'steps' : null;
    if (p.ch === '(') {
        const sig = p.callee ? sigOf(p.callee) : undefined;
        if (!sig)
            return p.callee ? 'steps' : null;
        if (f.key)
            return sig.named[f.key] ?? null;
        const slots = [...sig.pos, ...(sig.text ? [['label', 'str']] : [])];
        return slots[f.slot ?? 0]?.[1] ?? null;
    }
    return slotType(p);
}
/** Short signature: `tap([label], {id, type, …})` */
export function bistSignatureText(name) {
    const s = sigOf(name);
    if (!s)
        return '';
    if (name === 'if')
        return BIST_BLOCKS.if;
    if (OLD_LOOPS[name])
        return OLD_LOOPS[name];
    if (name === 'data')
        return "data(name: 'value', other: {name: 'value'}, …)";
    if (name === 'setting')
        return 'setting(name: text(…) | bool(…) | choice(…), …)';
    const pos = s.pos.map(([k]) => k);
    if (s.text)
        pos.push('[label]');
    const named = Object.keys(s.named).filter((k) => !s.pos.some(([p]) => p === k) && !(s.text && k === 'label'));
    return `${name}(${[...pos, ...(named.length ? [`{${named.join(', ')}}`] : [])].join(', ')})`;
}
/** Names of the types in help texts, as TypeScript writes them (enums: the name of the constant group, e.g. `TextMatch`) */
const TYPE_NAMES = {
    scalar: 'string | number | bool', str: 'string', int: 'int', num: 'number', bool: 'bool', steps: 'step[]', stepsMap: 'map<step[]>', step: 'step', units: 'unit[]', map: 'map', strMap: 'map<string>', strList: 'string[]',
    setting: 'setting', settings: 'map<setting>', since: "'case' | 'run' | int", body: 'JSON', any: 'any',
};
const typeName = (t, key) => (t === 'enum' ? ENUM_OF[key] ?? 'string' : t ? TYPE_NAMES[t] : '');
/** The parameters of a function with their types, for the help box: one line each. `optional`: may be left out (shown in [ ]) */
export function bistSignatureLines(name) {
    const s = sigOf(name);
    if (!s)
        return [];
    return [
        ...s.pos.map(([k, t]) => ({ name: k, type: typeName(t, k) })),
        ...(s.text ? [{ name: 'label', type: typeName('str', 'label'), optional: true }] : []),
        ...Object.entries(s.named).filter(([k]) => !s.pos.some(([p]) => p === k) && !(s.text && k === 'label')).map(([k, t]) => ({ name: k, type: typeName(t, k) })),
    ];
}
/** Anchor of a function in docs/references/scripts.md (each has an `<a id="…">` there; a test checks it) */
export const bistDocAnchor = (name) => (SETTINGS.includes(name) ? 'bistsetting' : name.split('.')[0].toLowerCase());
/** The page about a function on GitHub, at its row */
export const bistDocUrl = (name) => (libSig(name) ? `${REPO_URL}/blob/main/docs/testcase/${name.startsWith('testcase.') ? `catalog/${CASE_FILES[CASES[name.split('.')[1]][0]]}` : `components/${CHECKLISTS[name.split('.')[1]][0]}`}` : BIST_SIGNATURES[name] ? `${REPO_URL}/blob/main/docs/references/scripts.md#${bistDocAnchor(name)}` : '');
/**
 * Suggestions at [offset] of a .bist text (or of the code of one item when [o.sections] is given): commands and helpers in a
 * list of steps, test / suite / sequence in units, parameter names inside a call, constants (WidgetType.button), true /
 * false, ids in runTest('…'), the names after `data.`, `setting.`, `env.`. Returns the range the suggestion replaces.
 */
export function bistCompletions(src, offset, o = {}) {
    const ctx = scanContext(src, offset);
    if (ctx.comment)
        return null;
    const f = ctx.top;
    if (ctx.string) {
        if (f.ch === '(' && f.callee === 'runTest' && f.argIndex === 0 && !f.curKey && o.ids) {
            const typed = src.slice(ctx.strStart, offset);
            return { from: ctx.strStart, to: offset, items: o.ids.filter((x) => x.startsWith(typed)).map((x) => ({ text: x, kind: 'id' })) };
        }
        return null;
    }
    let from = offset;
    while (from > 0 && /[A-Za-z0-9_]/.test(src[from - 1]))
        from--;
    const word = src.slice(from, offset);
    const before = src.slice(0, from).replace(/\s+$/, '');
    const startsWith = (x) => !word || x.text.toLowerCase().startsWith(word.toLowerCase()) || (word.length > 1 && x.text.toLowerCase().includes(word.toLowerCase()));
    const done = (items) => ({ from, to: offset, items: items.filter(startsWith) });
    // data.user.| → the names there
    const value = src[from - 1] === '.' ? new RegExp(`(?:^|[^A-Za-z0-9_.])(${VALUE_ROOTS.join('|')})((?:\\.[A-Za-z0-9_]+)*)\\.$`).exec(before.slice(-200)) : null;
    if (value?.[1] === 'arb')
        return { from, to: offset, items: value[2] ? [] : findTexts(o.texts ?? null, word, o.locale) };
    if (value) {
        const path = value[2] ? `${value[2].slice(1)}.` : '', all = (o.names?.[value[1]] ?? []).filter((n) => n.startsWith(path)).map((n) => n.slice(path.length));
        return done([...new Set(all.map((n) => n.split('.')[0]))].map((n) => ({ text: n, kind: 'value' })));
    }
    // WidgetType.| → its values
    const mm = /([A-Za-z_][A-Za-z0-9_]*)\.$/.exec(before.slice(-60));
    if (src[from - 1] === '.' && mm && BIST_ENUMS[mm[1]])
        return done(Object.keys(BIST_ENUMS[mm[1]]).map((v) => ({ text: v, kind: 'value', detail: `'${BIST_ENUMS[mm[1]][v]}'` })));
    // testcase.| → the cases, also found by the words of their name; components.| → the kinds of widgets
    if (src[from - 1] === '.' && mm && (mm[1] === 'testcase' || mm[1] === 'components') && !(o.helpers ?? []).some((h) => h.startsWith(`${mm[1]}.`))) {
        if (mm[1] === 'components')
            return done(Object.keys(COMPONENTS).map((c) => ({ text: c, kind: 'unit', detail: COMPONENTS[c].doc })));
        const w = word.toLowerCase();
        return { from, to: offset, items: Object.entries(CASES).filter(([c, x]) => !w || c.toLowerCase().includes(w) || x[1].toLowerCase().includes(w)).map(([c, x]) => ({ text: c, kind: 'command', detail: x[1] })) };
    }
    // loi.| → functions of the file imported `as loi`
    if (src[from - 1] === '.' && mm)
        return done((o.helpers ?? []).filter((h) => h.startsWith(`${mm[1]}.`)).map((h) => ({ text: h.slice(mm[1].length + 1), kind: 'helper' })));
    const last = before[before.length - 1];
    const commands = () => [
        ...(o.helpers ?? []).map((h) => ({ text: h, kind: 'helper' })),
        ...COMMANDS.filter((c) => !OLD_LOOPS[c]).map((c) => ({ text: c, kind: 'command', detail: bistSignatureText(c) })),
        ...Object.keys(BIST_BLOCKS).filter((c) => c !== 'if').map((c) => ({ text: c, kind: 'command', detail: BIST_BLOCKS[c] })),
        { text: 'testcase.', kind: 'value', detail: 'a case of the test case catalog, by its code' },
    ];
    const units = () => [
        ...['test', 'suite', 'sequence'].map((c) => ({ text: c, kind: 'unit', detail: bistSignatureText(c) })),
        { text: 'components.', kind: 'value', detail: 'the test cases of a kind of widget' },
    ];
    const valuesOf = (ty, key) => {
        if (ty === 'steps' || ty === 'step' || (ty === 'stepsMap' && f.ch === '['))
            return commands();
        if (ty === 'units')
            return units();
        if (ty === 'setting')
            return SETTINGS.map((v) => ({ text: v, kind: 'unit', detail: bistSignatureText(v) }));
        if (ty === 'bool')
            return [{ text: 'true', kind: 'value' }, { text: 'false', kind: 'value' }];
        if (ty === 'enum' && key && ENUM_OF[key])
            return Object.keys(BIST_ENUMS[ENUM_OF[key]]).map((v) => ({ text: `${ENUM_OF[key]}.${v}`, kind: 'value' }));
        if (ty === 'str' || ty === 'scalar')
            return [...VALUE_ROOTS.map((v) => ({ text: `${v}.`, kind: 'value', detail: VALUE_HELP[v] })), { text: 'tc', kind: 'value', detail: bistSignatureText('tc') }];
        return [];
    };
    if (f.ch === 'top') {
        if (o.sections)
            return last === ':' ? done(valuesOf(f.curKey === 'units' ? 'units' : 'steps')) : done(o.sections.filter((s) => !f.named.includes(s)).map((s) => ({ text: s, kind: 'section' })));
        if (o.top === 'units')
            return done(units());
        if (last === '>' && before.endsWith('=>'))
            return done([...commands(), ...units()]);
        if (!last || last === ';')
            return done(FILE_CALLS.map((c) => ({ text: c, kind: 'unit', detail: bistSignatureText(c) })));
        return null;
    }
    if (f.ch === '(') {
        const sig = f.callee ? sigOf(f.callee) : undefined;
        if (last === ':' && f.curKey)
            return done(valuesOf(sig?.named[f.curKey] ?? sig?.open ?? null, f.curKey));
        if (f.callee && BIST_BLOCKS[f.callee]) {
            if (last === ',')
                return f.callee === 'if' || f.callee === 'while' ? done([...(f.callee === 'while' ? ['max'] : []), ...OPT].filter((k) => !f.named.includes(k)).map((k) => ({ text: `${k}: `, kind: 'param', detail: typeName(KEY_TYPES[k], k) }))) : null;
            if (f.callee === 'for' || !'(=<>!&|'.includes(last))
                return null;
            return done([...('(!&|'.includes(last) && f.callee !== 'switch' ? ['expect', 'notExpect'].map((c) => ({ text: c, kind: 'command', detail: bistSignatureText(c) })) : []), ...valuesOf('scalar')]);
        }
        if (last === '(' || last === ',') {
            const out = [];
            if (sig) {
                const given = new Set(f.named);
                const slots = [...sig.pos, ...(sig.text ? [['label', 'str']] : [])];
                if (!f.named.length && f.argIndex < slots.length)
                    out.push(...valuesOf(slots[f.argIndex][1], slots[f.argIndex][0]));
                for (const k of Object.keys(sig.named))
                    if (!given.has(k) && !(sig.pos.findIndex(([p]) => p === k) >= 0 && sig.pos.findIndex(([p]) => p === k) < f.argIndex))
                        out.push({ text: `${k}: `, kind: 'param', detail: typeName(sig.named[k], k) });
            }
            else if (f.callee && o.helpers?.includes(f.callee))
                out.push(...valuesOf('str'));
            return done(out);
        }
        return null;
    }
    // In a list / map
    if (f.ch === '{' && !f.block && last === ':' && slotType(f) === 'settings')
        return done(valuesOf('setting'));
    if ((f.ch === '[' || f.block) && (last === f.ch || last === ',' || last === '}' || (f.block && (last === ';' || last === ':'))))
        return done(valuesOf(slotType(f), f.key));
    return null;
}
/** The call the cursor is in, for the signature line: name, its parameters, the one being typed */
export function bistSignatureAt(src, offset) {
    const ctx = scanContext(src, offset);
    for (let k = ctx.stack.length - 1; k >= 0; k--) {
        const f = ctx.stack[k];
        const sig = f.ch === '(' && f.callee ? sigOf(f.callee) : undefined;
        if (!sig || !f.callee)
            continue;
        const slots = [...sig.pos, ...(sig.text ? [['label', 'str']] : [])];
        if (f.callee === 'if')
            return { name: 'if', text: bistSignatureText('if'), param: f.curKey ?? (f.argIndex ? undefined : 'condition') };
        return { name: f.callee, text: bistSignatureText(f.callee), param: f.curKey ?? (f.named.length ? undefined : slots[f.argIndex]?.[0]) };
    }
    return null;
}
/** Type of a parameter for help texts: `int`, `WidgetType`… ([of]: the function it belongs to, when known) */
export function bistParamType(key, of) {
    const sig = of ? sigOf(of) : undefined;
    return typeName(sig?.named[key] ?? sig?.pos.find(([p]) => p === key)?.[1] ?? KEY_TYPES[key] ?? UNIT_ARGS[key] ?? SCRIPT_ARGS[key], key);
}
/** Same JSON, key order aside (a script round trip JSON → .bist → JSON keeps every value) */
export function jsonEquals(a, b) {
    if (a === b)
        return true;
    if (Array.isArray(a) || Array.isArray(b))
        return Array.isArray(a) && Array.isArray(b) && a.length === b.length && a.every((x, i) => jsonEquals(x, b[i]));
    if (!a || !b || typeof a !== 'object' || typeof b !== 'object')
        return false;
    const ka = Object.keys(a).filter((k) => a[k] !== undefined), kb = Object.keys(b).filter((k) => b[k] !== undefined);
    return ka.length === kb.length && ka.every((k) => jsonEquals(a[k], b[k]));
}
// Minimal base types for type checking / completion in the browser (no TypeScript lib.d.ts there) – shared with editor.html
export const MINI_LIB = `
interface Array<T> { length: number; [n: number]: T; map<U>(f: (v: T, i: number) => U): U[]; filter(f: (v: T, i: number) => unknown): T[]; forEach(f: (v: T, i: number) => void): void; some(f: (v: T, i: number) => unknown): boolean; every(f: (v: T, i: number) => unknown): boolean; find(f: (v: T, i: number) => unknown): T | undefined; includes(v: T): boolean; indexOf(v: T): number; slice(a?: number, b?: number): T[]; join(s?: string): string; push(...v: T[]): number; concat(...v: (T | T[])[]): T[]; }
interface ArrayConstructor { from<T>(a: { length: number }, f?: (v: unknown, i: number) => T): T[]; isArray(v: unknown): v is unknown[]; }
declare const Array: ArrayConstructor;
interface ReadonlyArray<T> { length: number; readonly [n: number]: T; }
interface Boolean {} interface Function {} interface CallableFunction {} interface NewableFunction {} interface IArguments {}
interface Number { toString(r?: number): string; } interface Object {} interface RegExp {}
interface String { length: number; replace(a: string | RegExp, b: string): string; padStart(n: number, s?: string): string; toUpperCase(): string; toLowerCase(): string; trim(): string; }
interface TemplateStringsArray extends ReadonlyArray<string> {}
type Record<K extends keyof any, T> = { [P in K]: T };
type Partial<T> = { [P in keyof T]?: T[P] };
type Pick<T, K extends keyof T> = { [P in K]: T[P] };
type Exclude<T, U> = T extends U ? never : T;
type Omit<T, K extends keyof any> = Pick<T, Exclude<keyof T, K>>;
declare const console: { log(...a: unknown[]): void };
declare const Math: { random(): number; floor(n: number): number; ceil(n: number): number; round(n: number): number; min(...n: number[]): number; max(...n: number[]): number };
declare const JSON: { stringify(v: unknown, r?: unknown, s?: number | string): string; parse(s: string): any };
`;
/** Transpiles TS → CommonJS JS (import 'flutter_bist' / '@tlt/bist' becomes require) – [ts] is the `typescript` module */
export function transpile(ts, source, fileName) {
    const r = ts.transpileModule(source, { fileName, reportDiagnostics: true, compilerOptions: { target: ts.ScriptTarget.ES2022, module: ts.ModuleKind.CommonJS } });
    return { code: r.outputText, errors: toDiagnostics(ts, r.diagnostics ?? []) };
}
function toDiagnostics(ts, list) {
    return list.map((d) => ({
        line: d.file && d.start != null ? d.file.getLineAndCharacterOfPosition(d.start).line + 1 : 0,
        message: ts.flattenDiagnosticMessageText(d.messageText, '\n'),
    }));
}
/**
 * Type checks a script (command names, parameter names, value types). [bist]: the contents of `bist.d.ts`, or `bist.ts` itself (the browser
 * reads it directly, no build needed). [libFiles]: TypeScript lib files (the command line passes the real libs; the browser leaves it empty – minimal
 * base types are used). Only returns errors of the script file.
 */
export function typecheck(ts, source, fileName, bist, libFiles) {
    const lib = libFiles ?? { 'lib.mini.d.ts': MINI_LIB };
    const bistFile = /\bexport declare\b/.test(bist) ? 'node_modules/flutter_bist/index.d.ts' : 'node_modules/flutter_bist/index.ts';
    const files = { [fileName]: source, [bistFile]: bist, ...lib };
    const options = {
        target: libFiles ? ts.ScriptTarget.ES2022 : ts.ScriptTarget.ES5,
        module: ts.ModuleKind.ESNext,
        moduleResolution: ts.ModuleResolutionKind.Node10,
        noLib: true,
        strict: true,
        noEmit: true,
        types: [],
        skipLibCheck: true,
    };
    const host = {
        getSourceFile: (n, v) => (n in files ? ts.createSourceFile(n, files[n], v, true) : undefined),
        getDefaultLibFileName: () => Object.keys(lib)[0],
        writeFile: () => { },
        getCurrentDirectory: () => '',
        getDirectories: () => [],
        fileExists: (n) => n in files,
        readFile: (n) => files[n],
        getCanonicalFileName: (n) => n,
        useCaseSensitiveFileNames: () => true,
        getNewLine: () => '\n',
        resolveModuleNames: (names) => names.map((m) => (m === 'flutter_bist' || m === '@tlt/bist' ? { resolvedFileName: bistFile, extension: bistFile.endsWith('.d.ts') ? '.d.ts' : '.ts' } : undefined)),
    };
    const program = ts.createProgram([fileName, ...Object.keys(lib)], options, host);
    const sf = program.getSourceFile(fileName);
    return toDiagnostics(ts, [...program.getSyntacticDiagnostics(sf), ...program.getSemanticDiagnostics(sf)]);
}
function base64(s) {
    if (typeof btoa === 'function') {
        const bytes = new TextEncoder().encode(s);
        let bin = '';
        for (const b of bytes)
            bin += String.fromCharCode(b);
        return btoa(bin);
    }
    return globalThis.Buffer.from(s, 'utf8').toString('base64');
}
/**
 * Standalone `.mjs` file: the library embedded ([bistSource] = contents of `bist.mjs`) + the transpiled script ([code], CommonJS).
 * Run: `node <id>.mjs` (or import it in a module Web Worker) – prints JSON.
 */
export function bundleMjs(id, fileName, code, bistSource) {
    return `// ${id}.mjs – generated from ${fileName} (flutter_bist bin/bist.mjs), run: node ${id}.mjs
const __bist = await import('data:text/javascript;base64,${base64(bistSource)}');
const exports = {};
const module = { exports };
const require = (n) => { if (n === 'flutter_bist' || n === '@tlt/bist') return __bist; throw new Error('Only flutter_bist can be imported: ' + n); };
${code}
`;
}
// ==== Command line ====
//
//   node bin/bist.mjs <scripts dir | file.bist> <JSON dir> [--dart <file.dart>] [--entry <file.bist>] [--mjs <dir>]
//       .bist files (and the old .ts files) → <id>.json for the app (written with line breaks). Other files in <JSON dir>
//       are never deleted (a warning lists the .json files this run did not write).
//       A folder with project.bist is one project, one .json: every test, suite, sequence of its folders components,
//       screens, workflows, with data.bist and setting.bist. The layout is checked, other files are ignored.
//       --dart: also the JSON as the Dart list bistScripts, for Bist.init(scripts: bistScripts): a build whose main() does not
//       import that file does not have the scripts, while an asset is in every build.
//       Another folder is read with its sub-folders: every file with script(…) gives <id>.json, also the projects in it;
//       --entry <file.bist>: only that one. Items with `export: false` are left out, with everything in them.
//   node bin/bist.mjs --split <project.bist> <id> <screens/new.bist>      moves a suite / test to its own file
//   node bin/bist.mjs --format <file.bist | folder>…           formats the code (a comma after the last item = one per line)
//   node bin/bist.mjs --to-arb <file.bist | project folder>   texts of the app written in the steps → arb.<key>, those that are
//       one key only; lists the others. The .arb files are found by the l10n.yaml above the folder, or `texts:` of project.bist.
//   node bin/bist.mjs --pack <project folder> <out.zip> [--build "1.2.0 (34) a1b2c3d"]
//       the project to give out with a build: checked, with the .arb files of the app in its folder localizations
//   node bin/bist.mjs --to-bist <file.json | JSON dir> [<out dir>] [--force]
//       script JSON → .bist (Dart subset); checks that reading the .bist back gives the same JSON. Existing .bist files are
//       kept unless --force.
const imp = (m) => import(m);
async function main(argv) {
    const [fs, path, url, cp, mod] = await Promise.all(['node:fs', 'node:path', 'node:url', 'node:child_process', 'node:module'].map(imp));
    const self = url.fileURLToPath(import.meta.url);
    const here = path.dirname(self);
    const args = [...argv];
    const flag = (name) => { const i = args.indexOf(name); if (i < 0)
        return false; args.splice(i, 1); return true; };
    const rel = (p) => path.relative(process.cwd(), p) || '.';
    const lines = (t) => t.split('\n').length - (t.endsWith('\n') ? 1 : 0);
    const posix = (p) => p.split(path.sep).join('/');
    const readIn = (dir) => (f) => { try {
        return fs.readFileSync(path.resolve(dir, f), 'utf8').replace(/\r\n/g, '\n');
    }
    catch {
        return null;
    } };
    /** The .bist files under [dir], hidden folders and node_modules aside */
    const bistTree = (dir, at = '') => fs.readdirSync(dir, { withFileTypes: true }).flatMap((d) => d.isDirectory() ? (d.name.startsWith('.') || d.name === 'node_modules' ? [] : bistTree(path.join(dir, d.name), `${at}${d.name}/`)) : d.name.endsWith('.bist') ? [`${at}${d.name}`] : []);
    /** The .arb files for the scripts in [dir]: those in the folder localizations of the project, else [pattern] from there, else those of the l10n.yaml above it */
    const arbsOf = new Map();
    const textsIn = (dir) => {
        const had = new Map();
        const read = (at, names, template, escaping = false) => {
            const list = names.map((name) => ({ name, text: fs.readFileSync(path.join(at, name), 'utf8') }));
            const r = readTexts(list, template, escaping);
            if ('error' in r)
                throw new Error(`${rel(at)}: ${r.error}`);
            arbsOf.set(r, list);
            return r;
        };
        const arbs = (at) => (fs.existsSync(at) ? fs.readdirSync(at).filter((n) => n.endsWith('.arb')).sort() : []);
        let home = path.resolve(dir);
        while (!fs.existsSync(path.join(home, PROJECT_FILE)) && home !== path.dirname(home))
            home = path.dirname(home);
        const find = (pattern) => {
            const at = path.join(home, TEXTS_FOLDER), own = fs.existsSync(path.join(home, PROJECT_FILE)) ? arbs(at) : [];
            if (own.length)
                return read(at, own);
            if (pattern) {
                const p = path.resolve(dir, pattern), at = path.dirname(p), [a, b] = path.basename(p).split('{locale}');
                if (b === undefined)
                    throw new Error(`texts: '${pattern}' needs {locale} in the file name: '../lib/l10n/app_{locale}.arb'`);
                const names = fs.existsSync(at) ? fs.readdirSync(at).filter((n) => n.startsWith(a) && n.endsWith(b) && n.length > a.length + b.length).sort() : [];
                if (!names.length)
                    throw new Error(`texts: no file ${pattern}`);
                return read(at, names);
            }
            for (let d = path.resolve(dir);; d = path.dirname(d)) {
                const yaml = path.join(d, 'l10n.yaml'), own = fs.existsSync(yaml);
                if (own || fs.existsSync(path.join(d, 'pubspec.yaml'))) {
                    const c = readL10nYaml(own ? fs.readFileSync(yaml, 'utf8') : ''), at = path.resolve(d, c.dir);
                    const names = arbs(at);
                    return names.length ? read(at, names, own ? c.template : undefined, c.escaping) : null;
                }
                if (d === path.dirname(d))
                    return null;
            }
        };
        return (pattern) => { if (!had.has(pattern))
            had.set(pattern, find(pattern)); return had.get(pattern); };
    };
    const issueLine = (f, i) => `${i.file ?? f}:${i.line}:${i.col}: ${i.message}`;
    // JSON → .bist
    if (flag('--to-bist')) {
        const force = flag('--force');
        if (!args.length || args.length > 2) {
            console.error('Usage: node bist.mjs --to-bist <file.json | JSON dir> [<out dir>] [--force]');
            return 2;
        }
        const input = path.resolve(args[0]);
        const files = fs.statSync(input).isDirectory()
            ? fs.readdirSync(input).filter((f) => f.endsWith('.json')).sort().map((f) => path.join(input, f))
            : [input];
        const outDir = path.resolve(args[1] ?? (fs.statSync(input).isDirectory() ? input : path.dirname(input)));
        fs.mkdirSync(outDir, { recursive: true });
        let failed = 0;
        for (const f of files) {
            const out = path.join(outDir, path.basename(f).replace(/\.json$/, '') + '.bist');
            try {
                const text = fs.readFileSync(f, 'utf8');
                const json = JSON.parse(text);
                const bist = toBist(json);
                const back = parseBist(bist);
                if (back.issues.length)
                    throw new Error(`the .bist written can't be read back: ${back.issues[0].line}:${back.issues[0].col} ${back.issues[0].message}`);
                if (!jsonEquals(back.json, (({ texts: _, ...x }) => x)(migrate(json))))
                    throw new Error('reading the .bist back gives a different JSON');
                if (fs.existsSync(out) && !force)
                    throw new Error(`${rel(out)} exists – add --force to overwrite`);
                fs.writeFileSync(out, bist);
                console.log(`${rel(f)} (${lines(text)} lines) → ${rel(out)} (${lines(bist)} lines)`);
            }
            catch (e) {
                console.error(`${rel(f)}: ${e.message}`);
                failed++;
            }
        }
        return failed ? 1 : 0;
    }
    if (flag('--to-arb')) {
        if (args.length !== 1) {
            console.error('Usage: node bist.mjs --to-arb <file.bist | project folder>');
            return 2;
        }
        const at = path.resolve(args[0]), one = fs.statSync(at).isFile();
        let home = one ? path.dirname(at) : at;
        while (!fs.existsSync(path.join(home, PROJECT_FILE)) && home !== path.dirname(home))
            home = path.dirname(home);
        const project = fs.existsSync(path.join(home, PROJECT_FILE)) ? PROJECT_FILE : undefined;
        if (!project)
            home = one ? path.dirname(at) : at;
        let texts;
        try {
            texts = appTexts({ project, read: readIn(home), texts: textsIn(home) });
        }
        catch (e) {
            console.error(e.message);
            return 1;
        }
        if (!texts) {
            console.error(`${args[0]}: the .arb files of the app are not found: no l10n.yaml above it – put them in ${TEXTS_FOLDER}/, or write texts: '…/app_{locale}.arb' in ${PROJECT_FILE}`);
            return 1;
        }
        const locale = project ? parseProgram(readIn(home)(PROJECT_FILE)).root?.named?.find((x) => x.name === 'locale')?.value.v ?? texts.base : texts.base;
        const helpers = arbHelpers(bistTree(home).map((x) => fs.readFileSync(path.join(home, x), 'utf8').replace(/\r\n/g, '\n')));
        for (const f of one ? [at] : bistTree(at).map((x) => path.join(at, x))) {
            let r;
            try {
                r = toArb(fs.readFileSync(f, 'utf8').replace(/\r\n/g, '\n'), texts, locale, helpers);
            }
            catch (e) {
                console.error(`${rel(f)}: ${e.message}`);
                return 1;
            }
            if (r.changed)
                fs.writeFileSync(f, r.text);
            if (r.changed || r.unsure.length || r.unknown.length)
                console.log(`${rel(f)}: ${r.changed} changed, ${r.unsure.length} to choose, ${r.unknown.length} not a text of the app`);
            for (const x of r.unsure)
                console.log(`  ${x.line}: "${x.text}" → ${x.keys.join(' | ')}`);
            for (const x of r.unknown)
                console.log(`  ${x.line}: "${x.text}" – no such text in ${locale}: data, or written in the code of the app`);
        }
        return 0;
    }
    if (flag('--pack')) {
        const i = args.indexOf('--build'), build = i >= 0 ? args.splice(i, 2)[1] ?? '' : '';
        if (args.length !== 2 || !args[1].endsWith('.zip')) {
            console.error('Usage: node bist.mjs --pack <project folder> <out.zip> [--build "<version (build number) commit>"]');
            return 2;
        }
        const [dir, out] = args.map((a) => path.resolve(a));
        if (!fs.existsSync(path.join(dir, PROJECT_FILE))) {
            console.error(`${args[0]}: no ${PROJECT_FILE} in this folder`);
            return 1;
        }
        // Only scripts the app can read are given out: the same checks as the export
        const tmp = fs.mkdtempSync(path.join(path.dirname(out), '.bist-pack-'));
        try {
            if (cp.spawnSync(process.execPath, [self, dir, tmp], { stdio: ['ignore', 'ignore', 'inherit'] }).status)
                return 1;
        }
        finally {
            fs.rmSync(tmp, { recursive: true, force: true });
        }
        const arbs = path.join(dir, TEXTS_FOLDER), own = fs.existsSync(arbs) ? fs.readdirSync(arbs).filter((n) => /\.arb$/i.test(n)).map((n) => `${TEXTS_FOLDER}/${n}`) : [];
        const files = new Map([...bistTree(dir), ...own].map((f) => [f, fs.readFileSync(path.join(dir, f), 'utf8')]));
        const texts = appTexts({ project: PROJECT_FILE, read: readIn(dir), texts: textsIn(dir) });
        if (texts?.escaping)
            console.warn(`warning: use-escaping of l10n.yaml is not in the package: a text with '…' reads differently there`);
        const packed = packProject(files, texts ? arbsOf.get(texts) ?? [] : [], build);
        fs.writeFileSync(out, projectZip(packed, ((zlib) => (b) => zlib.deflateRawSync(b))(await imp('node:zlib'))));
        const n = [...packed.keys()].filter(isProjectText).length;
        console.log(`Wrote ${rel(out)}: ${packed.size - n} .bist, ${n} .arb`);
        return 0;
    }
    if (flag('--format')) {
        if (!args.length) {
            console.error('Usage: node bist.mjs --format <file.bist | folder>…');
            return 2;
        }
        const all = (p) => (fs.statSync(p).isDirectory() ? fs.readdirSync(p).filter((n) => !n.startsWith('.') && n !== 'node_modules').flatMap((n) => { const q = path.join(p, n); return fs.statSync(q).isDirectory() || n.endsWith('.bist') ? all(q) : []; }) : [p]);
        for (const f of args.flatMap(all)) {
            const text = fs.readFileSync(f, 'utf8'), eol = text.includes('\r\n') ? '\r\n' : '\n';
            if (/^\s*\{/.test(text))
                continue; // an old .bist holding JSON
            const out = formatBist(text).replace(/\n/g, eol);
            if (out !== text) {
                fs.writeFileSync(f, out);
                console.log(`Formatted ${rel(f)}`);
            }
        }
        return 0;
    }
    if (flag('--split')) {
        if (args.length !== 3) {
            console.error('Usage: node bist.mjs --split <project.bist> <id of a suite / test> <new.bist>');
            return 2;
        }
        const abs = path.resolve(args[0]), dir = path.dirname(abs), file = path.basename(abs), other = posix(path.relative(dir, path.resolve(args[2])));
        const options = { file, read: readIn(dir), list: () => bistTree(dir) }, text = fs.readFileSync(abs, 'utf8').replace(/\r\n/g, '\n');
        const r = parseBist(text, options);
        if (r.issues.length || !r.json) {
            console.error(r.issues.map((i) => issueLine(file, i)).join('\n') || `${file}: ${bistNote(r)}`);
            return 1;
        }
        let at = null;
        const look = (u, p) => {
            if (p.length && !at && u.id === args[1])
                at = p;
            for (const k of ['pre', 'units', 'after'])
                if (!at && Array.isArray(u[k]))
                    u[k].forEach((c, i) => { if (c.type)
                        look(c, [...p, [k, i]]); });
        };
        look(r.json, []);
        if (!at) {
            console.error(`No item with the id "${args[1]}" in ${args[0]}`);
            return 1;
        }
        const done = splitBist(text, at, other, options);
        if ('error' in done) {
            console.error(done.error);
            return 1;
        }
        for (const [f, t] of done.files) {
            const p = f ? path.join(dir, f) : abs;
            fs.mkdirSync(path.dirname(p), { recursive: true });
            fs.writeFileSync(p, t);
            console.log(`Wrote ${rel(p)}`);
        }
        for (const n of done.notes)
            console.log(`Note: ${n}`);
        return 0;
    }
    const entryFlag = args.indexOf('--entry');
    const entry = entryFlag >= 0 ? args.splice(entryFlag, 2)[1] : null;
    const dartFlag = args.indexOf('--dart');
    const dartArg = dartFlag >= 0 ? args.splice(dartFlag, 2)[1] ?? '' : null;
    const mjsFlag = args.indexOf('--mjs');
    const mjsArg = mjsFlag >= 0 ? args.splice(mjsFlag, 2)[1] : null;
    if (args.length !== 2 || (dartArg != null && !dartArg.endsWith('.dart'))) {
        console.error('Usage: node bist.mjs <scripts dir | file.bist> <JSON dir> [--dart <file.dart>] [--entry <file.bist>] [--mjs <.mjs dir>]\n       node bist.mjs --split <project.bist> <id> <new.bist>\n       node bist.mjs --format <file.bist | folder>…\n       node bist.mjs --pack <project folder> <out.zip> [--build <text>]\n       node bist.mjs --to-arb <file.bist | project folder>\n       node bist.mjs --to-bist <file.json | JSON dir> [<out dir>] [--force]');
        return 2;
    }
    const [srcArg, outDir] = args.map((a) => path.resolve(a));
    const isFile = fs.existsSync(srcArg) && fs.statSync(srcArg).isFile();
    const srcDir = isFile ? path.dirname(srcArg) : srcArg;
    // .bist: the whole folder tree (hidden folders, node_modules and the output folder aside); .ts: the folder itself
    const tree = (dir, at = '') => fs.readdirSync(dir, { withFileTypes: true }).flatMap((d) => d.isDirectory() ? (d.name.startsWith('.') || d.name === 'node_modules' || path.join(dir, d.name) === outDir ? [] : tree(path.join(dir, d.name), `${at}${d.name}/`))
        : d.name.endsWith('.bist') || (!at && d.name.endsWith('.ts') && !d.name.endsWith('.d.ts')) ? [`${at}${d.name}`] : []);
    const all = isFile ? [path.basename(srcArg)] : tree(srcDir).sort();
    if (entry && !all.includes(posix(path.normalize(entry)))) {
        console.error(`--entry ${entry}: no such file in ${srcDir}`);
        return 1;
    }
    // A folder with a project.bist is one project: one .json
    const only = entry ? posix(path.normalize(entry)) : !isFile && all.includes(PROJECT_FILE) ? PROJECT_FILE : null;
    // The files of a project deeper in the folder are read with its project.bist
    const homes = all.filter((f) => isProjectFile(f)).map((f) => f.slice(0, -PROJECT_FILE.length));
    const files = only ? [only] : isFile ? all : all.filter((f) => isProjectFile(f) || !homes.some((h) => f.startsWith(h)));
    // One file of many: a runTest of another script is only a warning
    const single = isFile || !!only;
    if (!files.length) {
        console.error(`No .bist or .ts files in ${srcDir}`);
        return 1;
    }
    const errors = [];
    const roots = new Map();
    const from = new Map();
    /** Ids of items with export: false → their file */
    const off = new Map();
    const add = (f, json, texts = null) => {
        const e = validate(json, f), id = json.id;
        let out = e.length ? null : bistForApp(migrate(json));
        if (out && (!('texts' in out) || texts)) {
            const uses = arbUses(out), full = withTexts(out, texts);
            if (uses.length && !texts)
                e.push(`arb.${uses[0]}: the .arb files of the app are not found: no l10n.yaml above the folder – put them in ${TEXTS_FOLDER}/, or write texts: '…/app_{locale}.arb' in ${PROJECT_FILE}`);
            else
                out = full.json;
            for (const w of full.warnings)
                if (texts)
                    console.warn(`${f}: warning: ${w}`);
        }
        const leftOut = [];
        const look = (u) => { if (isOff(u)) {
            if (u.id)
                leftOut.push(u.id);
        } for (const k of ['pre', 'units', 'after'])
            if (Array.isArray(u[k]))
                for (const c of u[k])
                    if (c?.type)
                        look(isOff(u) ? { ...c, export: false } : c); };
        look(json);
        for (const x of leftOut)
            off.set(x, f);
        if (!e.length && !out) {
            if (single)
                errors.push(`${f}: nothing to export – ${isOff(json) ? 'the script has' : 'all its items have'} export: false`);
            else
                console.log(`${f}: not exported (${isOff(json) ? 'the script has' : 'all its items have'} export: false)`);
            return;
        }
        if (e.length)
            errors.push(`${f}:\n  ${e.join('\n  ')}`);
        else if (roots.has(id))
            errors.push(`${f} and ${from.get(id)} would both be written to ${id}.json – rename one of them`);
        else {
            roots.set(id, out);
            from.set(id, f);
        }
        for (const w of [...formatWarnings(json), ...localeWarnings(json)])
            console.warn(`${f}: warning: ${w}`);
    };
    // .bist: read directly (an old .bist written by BIST Editor before is JSON)
    for (const f of files.filter((x) => x.endsWith('.bist'))) {
        const text = fs.readFileSync(path.join(srcDir, f), 'utf8').replace(/\r\n/g, '\n');
        if (/^\s*\{/.test(text)) {
            try {
                add(f, JSON.parse(text));
            }
            catch (e) {
                errors.push(`${f}: not valid JSON (${e.message})`);
            }
            continue;
        }
        let r;
        try {
            r = parseBist(text, { file: f, read: readIn(srcDir), list: () => bistTree(srcDir), texts: textsIn(path.join(srcDir, path.dirname(f))) });
        }
        catch (e) {
            errors.push(`${f}: ${e.message}`);
            continue;
        }
        // A problem of a shared file is found by every file that imports it: say it once
        if (r.issues.length) {
            for (const i of r.issues) {
                const l = issueLine(f, i);
                if (!errors.includes(l))
                    errors.push(l);
            }
        }
        else if (r.json && !r.unit)
            add(f, r.json, r.texts);
        else
            console.log(`${f}: ${bistNote(r)}`);
    }
    // The layout of the projects
    for (const f of files.filter((x) => isProjectFile(x))) {
        if (/^\s*\{/.test(readIn(srcDir)(f) ?? ''))
            continue;
        const dir = path.join(srcDir, path.dirname(f)), inIt = bistTree(dir), at = f.slice(0, -PROJECT_FILE.length);
        const dirs = fs.readdirSync(dir, { withFileTypes: true }).filter((d) => d.isDirectory()).map((d) => d.name);
        const ignored = [...new Set(inIt.filter((x) => !inProject(x)).map((x) => x.replace(/\/.*/, '/')))];
        if (ignored.length)
            console.log(`Ignored, not part of the project: ${ignored.map((x) => at + x).join(', ')}`);
        for (const i of projectIssues(PROJECT_FILE, inIt, dirs))
            errors.push(issueLine(f, i));
    }
    // .ts (old way of writing scripts): type check, run, read the printed JSON – needs the typescript package
    const tsFiles = files.filter((x) => x.endsWith('.ts'));
    let mjsDir = '';
    if (tsFiles.length) {
        mjsDir = path.resolve(mjsArg ?? path.join(srcDir, 'build'));
        let ts;
        for (const from of [self, path.join(here, '..', 'tools', 'editor', 'x.js'), path.join(process.cwd(), 'x.js')]) {
            try {
                ts = mod.createRequire(from)('typescript');
                break;
            }
            catch {
                // try the next location
            }
        }
        if (!ts) {
            try {
                const root = cp.execSync('npm root -g', { encoding: 'utf8' }).trim();
                ts = mod.createRequire(path.join(root, 'x.js'))('typescript');
            }
            catch {
                console.error('Missing the typescript package (needed for .ts scripts): run `npm install` in flutter_bist/tools/editor (or `npm i -g typescript`), or convert them to .bist');
                return 2;
            }
        }
        const bistSource = fs.readFileSync(self, 'utf8');
        const dtsPath = path.join(here, 'bist.d.ts');
        if (!fs.existsSync(dtsPath)) {
            console.error(`Missing ${dtsPath}: run \`npm run build\` in flutter_bist/tools/editor`);
            return 2;
        }
        const dts = fs.readFileSync(dtsPath, 'utf8');
        const libDir = path.dirname(ts.getDefaultLibFilePath({ target: ts.ScriptTarget.ES2022 }));
        const libFiles = {};
        for (const f of fs.readdirSync(libDir))
            if (/^lib\.es(5|20\d\d)(\.[a-z]+)*\.d\.ts$/.test(f) || f === 'lib.decorators.d.ts' || f === 'lib.decorators.legacy.d.ts')
                libFiles[f] = fs.readFileSync(path.join(libDir, f), 'utf8');
        const libOrdered = { 'lib.es2022.d.ts': libFiles['lib.es2022.d.ts'], ...libFiles };
        // tsconfig.json for VS Code (import 'flutter_bist' / '@tlt/bist' → this library), created if missing
        const tsconfig = path.join(srcDir, 'tsconfig.json');
        if (!fs.existsSync(tsconfig)) {
            const target = path.join(here, 'bist.d.ts');
            const relTarget = path.relative(srcDir, target).split(path.sep).join('/');
            const cfg = { compilerOptions: { target: 'ES2022', module: 'ESNext', moduleResolution: 'Bundler', strict: true, noEmit: true, skipLibCheck: true, lib: ['ES2022'], types: [], paths: { flutter_bist: [relTarget], '@tlt/bist': [relTarget] } }, include: ['*.ts'] };
            fs.writeFileSync(tsconfig, JSON.stringify(cfg, null, 2) + '\n');
            console.log(`Created ${rel(tsconfig)}`);
        }
        fs.mkdirSync(mjsDir, { recursive: true });
        for (const f of tsFiles) {
            const id = f.replace(/\.ts$/, '');
            const source = fs.readFileSync(path.join(srcDir, f), 'utf8');
            const diag = typecheck(ts, source, f, dts, libOrdered);
            if (diag.length) {
                errors.push(`${f}:\n  ${diag.map((d) => `Line ${d.line}: ${d.message}`).join('\n  ')}`);
                continue;
            }
            const { code } = transpile(ts, source, f);
            const mjs = path.join(mjsDir, `${id}.mjs`);
            fs.writeFileSync(mjs, bundleMjs(id, f, code, bistSource));
            let out;
            try {
                out = cp.execFileSync(process.execPath, [mjs], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] });
            }
            catch (e) {
                errors.push(`${f}: ${`${e.stderr ?? e.message}`.trim().split('\n').filter((l) => !l.startsWith('    at ')).join('\n')}`);
                continue;
            }
            try {
                add(f, JSON.parse(out.slice(out.indexOf('{'))));
            }
            catch (e) {
                errors.push(`${f}: couldn't read JSON (${e.message}) – the file must call printJson(root)`);
            }
        }
    }
    // The app looks for a runTest id in the same script first, then in the others
    const owner = new Map();
    const own = new Map([...roots].map(([id, root]) => [id, new Set(collectIds(root).ids)]));
    for (const [f, ids] of own)
        for (const id of ids)
            owner.set(id, [...(owner.get(id) ?? []), f]);
    // (not when a file could not be read: the ids in it would all be reported missing)
    if (!errors.length)
        for (const [script, root] of roots) {
            const file = from.get(script);
            for (const id of collectIds(root).runTests) {
                // runTest('login.{{data.account}}'): every id it can become must exist
                const ids = runTestIds(id, root);
                if (ids == null) {
                    console.warn(`${file}: warning: runTest("${id}") – not checked: the values of its {{…}} are not known (only {{data.<key>}} of a setting or of data)`);
                    continue;
                }
                for (const x of ids) {
                    if (own.get(script).has(x))
                        continue;
                    const others = (owner.get(x) ?? []).map((o) => from.get(o)), what = x === id ? 'this id' : `the id "${x}"`;
                    if (!others.length && off.has(x)) {
                        errors.push(`${file}: runTest("${id}") – ${what} is left out of the .json (export: false in ${off.get(x)})`);
                        continue;
                    }
                    if (!others.length) {
                        if (!single)
                            errors.push(`${file}: runTest("${id}") – no item has ${what}`);
                        else if (only)
                            console.warn(`${file}: warning: runTest("${id}") – no item of this script has ${what}`);
                    }
                    if (others.length > 1)
                        console.warn(`${file}: warning: runTest("${id}") – ${what} is in ${others.join(' and ')}: the app runs the first one it loads`);
                }
            }
        }
    if (errors.length) {
        console.error(errors.join('\n'));
        return 1;
    }
    fs.mkdirSync(outDir, { recursive: true });
    const written = new Set();
    for (const [id, json] of roots) {
        fs.writeFileSync(path.join(outDir, `${id}.json`), JSON.stringify(toRootJson(json), null, 2) + '\n');
        written.add(`${id}.json`);
    }
    if (dartArg != null) {
        // r'''…''' takes every character but ''' itself; in JSON a ' only stands inside a text
        const list = [...roots].map(([id, json]) => `  // ${id}.json\n  r'''${JSON.stringify(toRootJson(json)).replace(/'/g, '\\u0027')}''',\n`);
        fs.mkdirSync(path.dirname(path.resolve(dartArg)), { recursive: true });
        fs.writeFileSync(path.resolve(dartArg), `// Written by bin/bist.mjs of flutter_bist from the .bist files – do not edit.\n// Import it only where BIST starts: Bist.init(scripts: bistScripts).\n\nconst bistScripts = <String>[\n${list.join('')}];\n`);
    }
    // Never delete: a .json in the folder may be a script written by hand
    if (!single) {
        const other = fs.readdirSync(outDir).filter((f) => f.endsWith('.json') && !written.has(f));
        if (other.length)
            console.warn(`Kept (not written by this run, delete them if they are old exports): ${other.join(', ')}`);
    }
    console.log(`BIST: ${roots.size} script(s) → ${rel(outDir)}${dartArg ? `, ${rel(path.resolve(dartArg))}` : ''}${mjsDir ? ` (.mjs in ${rel(mjsDir)})` : ''}`);
    return 0;
}
// Run the command line when called directly as `node bist.mjs ...` (not when imported by a script / the browser)
// (compares the file name, not the path: when called through a symlink, import.meta.url is the real path)
if (typeof process !== 'undefined' && import.meta.url.startsWith('file:') && /[\\/]bist\.m?js$/.test(process.argv?.[1] ?? '')) {
    main(process.argv.slice(2)).then((code) => process.exit(code));
}

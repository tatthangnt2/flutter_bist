# Hồ sơ lỗi: bàn phím

[English](../../../testcase/known-issues/keyboard.md) · *Tiếng Việt*

Tệp gom mọi lỗi bàn phím ảo đã gặp: bàn phím không tắt, kẹt, tự bật lại, che ô nhập… Mỗi lỗi có mã `KB-<chữ>`: triệu chứng, cơ chế, cách soát code, cách phòng. Ca kiểm thử nằm trong kho (mã `IKB-…`), tệp này chỉ dẫn mã. Gặp lỗi bàn phím mới thì thêm vào đây, không tạo tệp khác.

| Mã | Lỗi | Nền tảng |
|---|---|---|
| KB-A | Bàn phím mồ côi: mở giao diện gốc của iOS (chọn ảnh, camera, chọn tệp, chia sẻ…) khi ô đang focus, quay về thì ô mất focus mà bàn phím vẫn hiện, kẹt tới khi tắt app | iOS 26 trở lên, gặp trên iOS 27.2.x; Flutter 3.47.5 |
| KB-B | Khó hạ bàn phím khi đang gõ trong danh sách cuộn | Mọi nền tảng, rõ nhất trên iOS |
| KB-C | Bấm nút phải giữ bàn phím (nút Gửi của chat) mà bàn phím vẫn ẩn | Flutter, gặp trên Android |

## 1. Triệu chứng

| Mã | Người dùng thấy | Mức |
|---|---|---|
| KB-A | **Bàn phím kẹt**: ô không còn focus (không con trỏ, không viền) mà bàn phím vẫn hiện; rời màn, về màn khác bàn phím vẫn còn. Chạm hay kéo ở đâu cũng không tắt, phải tắt hẳn app rồi mở lại. Cách làm lại (iPhone iOS 27.2.x): mở màn soạn bài, gõ vài chữ, bấm nút Ảnh (bàn phím vẫn đang lên) → trình chọn ảnh của iOS → chọn ảnh → ✓ → về màn soạn bài: ô đã mất focus, bàn phím còn đó | Cao: chặn dùng app |
| KB-B | **Khó hạ bàn phím khi đang gõ**: kéo danh sách không tắt; phím Return chỉ xuống dòng; chạm ra ngoài lại trúng nút hay ảnh nên bàn phím vẫn còn | Vừa |
| KB-C | **Gửi xong là mất bàn phím**: mỗi lần bấm Gửi bàn phím ẩn đi, phải chạm lại ô mới nhắn tiếp được. Có thể chỉ xảy ra ở vài loại hội thoại | Vừa |

## 2. Cơ chế

### 2.1. KB-A: bàn phím mồ côi

1. Ô nhập đang giữ focus, bàn phím đang lên. Người dùng bấm một nút mở **giao diện gốc của iOS** (một `UIViewController` trình bày đè lên Flutter): trình chọn ảnh (PHPicker), camera, chọn tệp, bảng chia sẻ, trình duyệt trong app (SFSafariViewController), Quick Look; hoặc vuốt sang app khác.
   - Nút đó thường nằm trong vùng của ô (thanh công cụ soạn bài) hoặc là thứ bấm được, nên cơ chế "chạm ra ngoài thì bỏ focus" không chạy. `NavigatorObserver` bỏ focus khi mở trang cũng không chạy, vì giao diện gốc không đi qua Navigator của Flutter.
2. Giao diện gốc lấy "first responder": view nhập liệu của Flutter bị nhả, engine báo `TextInputClient.onConnectionClosed`, framework bỏ focus ô và coi như kết nối đã đóng (không gửi `TextInput.clearClient` / `TextInput.hide`).
3. Giao diện gốc đóng. **Từ iOS 26, UIKit tự trả first responder cho view nhập liệu cũ**: bàn phím hiện lại. Engine Flutter (trước bản sửa ở Flutter PR #191781) không báo việc này cho framework, nên **không ô nào giữ focus mà bàn phím vẫn lên**.
4. Từ đây:
   - chạm ra ngoài không có tác dụng, vì cơ chế này chạy qua ô đang focus, mà không còn ô nào;
   - kéo danh sách (`keyboardDismissBehavior.onDrag`) chỉ `unfocus` focus hiện tại, mà focus đó không phải ô nhập;
   - đóng trang cũng không gửi "ẩn bàn phím", vì không ô nào bị huỷ trong lúc đang focus.

   → Chỉ còn cách tắt app.

**Đã tái hiện** (iPhone 17 Simulator iOS 27.2, Flutter 3.47.5, image_picker 1.2.3, bàn phím phần cứng tắt): gõ → nút Ảnh → chọn ảnh → ✓ thì bàn phím cao 328 pt mà không ô nào focus; rời màn, kéo, chạm đều không hạ. Bỏ focus + `clearClient` + `hide` trước khi mở trình chọn (6.1): đạt. Lưới an toàn chỉ cần `TextInput.hide` (6.2): đạt.

Liên quan: Flutter issue #189051 (chuyển app nhanh), Flutter issue #189263 (để app ở nền khi bàn phím đang lên trong sheet). Bản sửa engine (Flutter PR #191781) đã vào nhánh chính của Flutter, chưa có trong Flutter 3.47.

**Đã thử và loại trừ** (iOS 27.2 Simulator): đóng trang ngay sau hộp hỏi "Lưu bản nháp?" → "Bỏ". Sau khi hộp đóng, Flutter trả focus về ô trong lúc trang đang trượt ra, nên bàn phím có nhấp lên (khoảng 55 pt) rồi hạ lại, nhưng 0/72 lần kẹt (3 cách làm, mỗi cách 24 lần). Luồng này không gây KB-A; bỏ focus trước khi mở hộp (6.4) vẫn nên làm để tránh bàn phím nhấp lên.

### 2.2. KB-B: khó hạ bàn phím khi đang gõ

- `ListView` / `SingleChildScrollView` mặc định `keyboardDismissBehavior: manual`: kéo không hạ bàn phím.
- Ô nhiều dòng (`maxLines: null`): phím Return chèn dòng mới; bàn phím iOS không có nút "Xong". Bàn phím số iOS không có cả phím Return.
- Cơ chế "chạm ra ngoài thì hạ bàn phím" thường được viết để bỏ qua chạm trúng thứ bấm được (nút, ảnh, hàng). Màn soạn bài có ô cao, ảnh đính kèm, thanh công cụ thì gần như không còn chỗ trống để chạm.

### 2.3. KB-C: nút trong vùng của ô vẫn làm mất bàn phím

- Flutter coi chạm vào `TextFieldTapRegion` (cùng nhóm với ô nhập) là chạm trong ô, nên bọc nút Gửi bằng widget này thì bàn phím giữ nguyên.
- `TextFieldTapRegion` chỉ biết có chạm khi widget con bên trong báo trúng. `MouseRegion(opaque: false)` luôn báo **không trúng** cho lớp cha (`RenderMouseRegion.hitTest` trả `super.hitTest(...) && _opaque`), dù nút bên trong vẫn chạy.
- Vì vậy, thêm một lớp có `MouseRegion(opaque: false)` (vd. lớp mở menu chuột phải) giữa `TextFieldTapRegion` và nút thì ô nhập tưởng người dùng chạm ra ngoài, gọi `unfocus`, bàn phím ẩn. Người thêm lớp này không sửa gì ở ô nhập nên rất dễ sót.

## 3. Tổng hợp theo tình huống (khi bàn phím đang mở)

| Tình huống | Hệ thống làm gì | Có lỗi không | Cách phòng |
|---|---|---|---|
| Chạm ra ngoài ô | Hạ bàn phím nếu chạm vào chỗ trống; chạm trúng thứ bấm được hoặc vùng của ô (thanh công cụ, gợi ý "@" / "#") thì giữ | KB-B ở màn soạn bài dài, có ảnh | 6.3; nút ẩn bàn phím nếu cần |
| Bấm Gửi trong chat, nút phục vụ ô | Giữ bàn phím nếu nút nằm trong `TextFieldTapRegion` và báo trúng cho lớp cha | **KB-C** khi có lớp chặn ở giữa | 6.6 |
| Cuộn / kéo | Chỉ hạ khi danh sách đặt `onDrag` | KB-B ở mọi danh sách để mặc định | 6.3 |
| Mở trang mới đè lên | Ô buông focus (cần một `NavigatorObserver` riêng; Flutter mặc định không làm) | Không, nếu đã có observer | Giữ observer |
| Đổi tab dưới (`IndexedStack`) | Flutter 3.47 bọc tab ẩn bằng `ExcludeFocus`, ô tự mất focus | Không | |
| Đóng trang bình thường (gửi xong, quay lại khi chưa gõ) | Ô bị huỷ, gửi một lần "ẩn" | Không | |
| **Mở giao diện gốc của iOS** (chọn ảnh, camera, chọn tệp, chia sẻ, trình duyệt trong app, Quick Look, mở app khác: trình duyệt ngoài, Cài đặt, app xem tệp) khi ô đang focus | UIKit lấy rồi tự trả bàn phím; Flutter đã bỏ focus ô | **KB-A** (đã tái hiện trên iPhone và iOS 27.2 Simulator) | 6.1, 6.2 |
| Đóng trang ngay sau hộp hỏi ("Bỏ", "Lưu bản nháp") | Hộp đóng thì trả focus về ô, bàn phím nhấp lên lúc trang đang đóng, rồi "ẩn" | Không kẹt (0/72 lần trên iOS 27.2 Simulator); chỉ nhấp lên một chút | 6.4 |
| Mở dialog, bottom sheet, menu của Flutter | Là route nên lấy focus: mở thì bàn phím hạ, đóng thì Flutter trả focus về ô và bàn phím lên lại | Có, nếu để mặc định: đóng xong bàn phím phải để đóng tới khi chạm lại ô (IKB-0502, IKB-0507) | Bỏ focus trước khi mở, đóng xong không focus lại; riêng hộp hỏi trước khi rời trang thì chọn ở lại mới focus lại (6.4) |
| Mở lớp phủ không phải route (gợi ý "@", bảng cảm xúc, thanh thông báo) | Không lấy focus, bàn phím giữ nguyên | Không (có chủ ý) | |
| Chuyển sang app khác rồi quay lại nhanh; để app ở nền lâu | UIKit có thể tự trả bàn phím lên mà không ô nào giữ focus | KB-A (theo Flutter issue #189051, #189263) | 6.2 |
| Ô trong WebView (trình duyệt trong app, cảnh 3D) | Bàn phím do trang web mở, Flutter không quản | Chưa gặp | 6.2 phải bỏ qua trường hợp này |

## 4. Ca kiểm thử

Ca nằm trong kho: [Bàn phím (Keyboard)](../catalog/interaction/keyboard.md) và [Giao diện gốc của hệ điều hành (Native UI)](../catalog/interaction/native_ui.md). Lỗi KB-A chạy IKB-0901–IKB-0907, IKB-0701, IKB-0702, IKB-0804, IKB-1101–IKB-1110; lỗi KB-B chạy IKB-0203, IKB-0205, IKB-0206, IKB-0207, IKB-0402; lỗi KB-C chạy IKB-0909, IKB-1201–IKB-1206, IKB-1209.

Chạy trên iPhone thật và iOS Simulator **iOS 27.2.x**; thêm một máy iOS 18 làm đối chứng nếu có. Simulator phải tắt bàn phím phần cứng (I/O > Keyboard > Connect Hardware Keyboard) để bàn phím ảo hiện. Sau mỗi ca, ở màn đích thử chạm vào chỗ trống và kéo danh sách. Chỗ hay sót: nút đính kèm ở ô chat, ô bình luận; đổi ảnh đại diện khi đang gõ ở form hồ sơ; nút mở Cài đặt để cấp quyền.

Test tự động (integration test trên iOS Simulator): IKB-0701, IKB-0702 chạy tự động được bằng cách cho test chờ trong lúc `xcrun simctl launch <máy> com.apple.Preferences` rồi mở lại app; trình chọn ảnh thì phải bấm tay hoặc dùng công cụ điều khiển simulator. Sau mỗi lần quay về 2,5 giây, đo `viewInsets.bottom` của `View` (không lấy từ `MediaQuery` của `Scaffold`) và kiểm focus hiện tại có thuộc `EditableText` không. Có bàn phím mà không ô nào giữ focus = lỗi. Test chạy với `IntegrationTestWidgetsFlutterBinding`, không đăng ký `testTextInput`, để bàn phím thật của iOS được gọi.

## 5. Soát code

| Tìm gì | Lệnh / từ khoá | Nghi khi |
|---|---|---|
| Mở giao diện gốc | Lệnh 1 dưới bảng | Gọi khi ô có thể đang focus mà trước đó không bỏ focus; tốt nhất mọi lần mở đều đi qua một hàm bọc dùng chung |
| Hộp hỏi trước khi rời trang | Lệnh 2 dưới bảng | Sau `await` hộp hỏi là `pop` mà trước đó không `unfocus` (bàn phím nhấp lên, không kẹt) |
| Widget dùng chung giữ trang khi có chữ (hỏi trước khi bỏ nội dung đang gõ) | Tên widget dùng chung của dự án | Một chỗ sửa phủ mọi màn dùng nó |
| Danh sách chứa ô nhập | `grep -rn "keyboardDismissBehavior" lib`, so với danh sách tệp có `TextField(` | Tệp có ô nhập trong danh sách cuộn mà không đặt `onDrag`, và `ScrollBehavior` chung chưa đặt mặc định |
| Ô nhiều dòng, ô số | `maxLines: null`, `minLines`, `TextInputType.number`, `TextInputType.phone` | Không có cách hạ bàn phím nào khác ngoài chạm chỗ trống |
| Nút phải giữ bàn phím | Lệnh 3 dưới bảng | Nút Gửi, nút định dạng không nằm trong `TextFieldTapRegion`; hoặc giữa hai lớp có `MouseRegion(opaque: false)`, kể cả nằm trong widget bọc dùng chung |
| Tự gọi focus | `requestFocus(`, `autofocus: true` | Gọi trong listener, `didChangeDependencies`, sau `await`, mà không kiểm trang còn đứng trên cùng |
| Gọi thẳng kênh bàn phím | `TextInput.hide`, `TextInput.show`, `SystemChannels.textInput` | Gọi "show" khi không có ô focus |

Lệnh 1, 2, 3 (để ngoài bảng vì dấu `|` trong ô bảng bị hiểu là hết ô):

```bash
# 1. Mở giao diện gốc
grep -rnE "ImagePicker|pickImage|pickMultipleMedia|FilePicker|pickFiles|SharePlus|Share\.|launchUrl|SafariViewController|QuickLook|OpenFilex|openFile" lib
# 2. Hộp hỏi trước khi rời trang
grep -rnE "showDialog|PopScope|onPopInvoked" lib
# 3. Nút phải giữ bàn phím
grep -rnE "TextFieldTapRegion|opaque: false|onTapOutside|onTapUpOutside" lib
```

## 6. Cách phòng và cách gỡ

### 6.1. Sửa gốc KB-A: bỏ focus trước khi mở giao diện gốc

Gom mọi lần mở giao diện gốc (chọn ảnh, camera, chọn tệp, chia sẻ, trình duyệt trong app, Quick Look) vào **một hàm bọc dùng chung**. Hàm này bỏ focus ô và đóng kết nối bàn phím **trước** khi mở, để UIKit không còn gì để trả lại khi giao diện gốc đóng:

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
    // tuỳ màn: muốn gõ tiếp ngay thì gọi focus lại; framework mở kết nối
    // mới nên bàn phím lại do Flutter quản
    // if (typing && field!.context != null) field.requestFocus();
  }
}
```

Có sẵn một hàm bọc mọi trình chọn (vd. hàm chỉ cho mở một trình chọn mỗi lúc) thì thêm vào đó, sửa một chỗ là phủ mọi màn. Các lời gọi giao diện gốc không đi qua hàm đó (chia sẻ, trình duyệt) thì đưa vào.

Chỉ bỏ focus khi ô đang focus thật sự là ô nhập (`primaryFocus` nằm trong một `EditableText`); không có ô nào thì không gửi gì, để không làm mất focus của trang hay của bàn phím ngoài.

Giữ cho mọi lời gọi về sau cũng đi qua hàm bọc: thêm một test quét `lib/` tìm lời gọi trực tiếp (vd. `SharePlus.instance.share(`, `launchUrl(`, `OpenFilex.open(`, trình chọn ảnh, tệp) không nằm trong hàm bọc, có thì test hỏng.

Test: widget test chặn kênh `SystemChannels.textInput`, kiểm có `TextInput.clearClient` / `TextInput.hide` trước khi `open` chạy; IKB-0901–IKB-0906, IKB-0701, IKB-0702 đạt trên iOS 27.2.x.

### 6.2. Lưới an toàn: phát hiện và gỡ bàn phím mồ côi

Một `WidgetsBindingObserver` gắn khi app khởi động (không bọc widget quanh các trang). Kiểm khi có sự kiện, không chạy đồng hồ liên tục:
- `didChangeMetrics` (bàn phím đổi độ cao);
- sau mỗi lần chuyển trang (một `NavigatorObserver`, kiểm sau khi chuyển cảnh xong);
- khi app quay lại trước mặt (`AppLifecycleState.resumed`) và khi một giao diện gốc đóng (trình chọn ảnh làm app qua `inactive` rồi `resumed`): kiểm thêm vài lần trong 2 giây đầu, vì UIKit có thể trả bàn phím lên trễ;
- muốn kiểm định kỳ: chỉ bật timer (vd. 2 giây) **khi** bàn phím đang lên, app đang ở trước mặt và không ô nào giữ focus; hết điều kiện thì huỷ timer.

Mồ côi = `View.viewInsets.bottom > 0`, focus hiện tại không thuộc `EditableText` (`primaryFocus?.context?.findAncestorStateOfType<EditableTextState>() == null`), và kéo dài quá khoảng 600 ms. Bỏ qua khi focus nằm trong platform view (WebView): ô của trang web tự mở bàn phím.

Gỡ theo bậc, dừng ở bậc nào bàn phím đã hạ, tối đa 2 lần mỗi lần mồ côi:
1. `SystemChannels.textInput.invokeMethod('TextInput.clearClient')` rồi `invokeMethod('TextInput.hide')` (cách gỡ nêu trong Flutter issue #189263).
2. Nếu vẫn còn: mở một kết nối tạm (`TextInput.attach` với một client rỗng), `show()`, rồi `close()` + `TextInput.hide`, để engine nhận view mới làm first responder rồi nhả ra.

Đo: mỗi lần mồ côi gửi **một** sự kiện báo lỗi / thống kê không chứa nội dung người dùng (tên sự kiện, mẫu đường dẫn trang, trang vừa đóng, bậc nào gỡ được, phiên bản hệ điều hành) để biết còn màn nào sót.

### 6.3. KB-B: kéo là hạ bàn phím

- Đặt mặc định cho cả app: lớp `ScrollBehavior` chung ghi đè `getKeyboardDismissBehavior(context)` trả `ScrollViewKeyboardDismissBehavior.onDrag`. Danh sách nào tự đặt (vd. khung chat kéo bàn phím theo ngón tay kiểu iMessage) vẫn giữ cách của nó.
- `onDrag` chỉ hạ khi ô đang focus nằm cùng `FocusScope` với danh sách (bình thường: cùng trang hoặc cùng sheet).
- Màn soạn nội dung dài: cân nhắc nút ẩn bàn phím trên thanh công cụ (có đổi giao diện).

### 6.4. Hộp hỏi trước khi rời trang

Không gây kẹt, nhưng bàn phím nhấp lên lúc trang đóng. Bỏ focus trước `showDialog`, chọn ở lại thì focus lại:

```dart
Future<bool> askDiscard(BuildContext context) async {
  final field = FocusManager.instance.primaryFocus;
  field?.unfocus();
  final discard = await showDialog<bool>(context: context, builder: _buildDialog) ?? false;
  if (!discard && field != null && field.context != null) field.requestFocus();
  return discard;
}
```

### 6.5. Nâng Flutter

Bản sửa engine (Flutter PR #191781, "Restore Flutter text focus after native responder recovery") đã vào nhánh chính của Flutter. Khi nâng lên bản stable có bản sửa này, chạy lại toàn bộ mục 4. Giữ 6.1 và 6.2 vì chúng không phụ thuộc engine.

### 6.6. KB-C: nút phải giữ bàn phím

- Bọc nút bằng `TextFieldTapRegion`. Không chữa bằng cách gọi `requestFocus` sau khi gửi, vì bàn phím sẽ ẩn rồi hiện lại (nhấp nháy).
- Lớp bọc bên trong dùng `MouseRegion(hitTestBehavior: HitTestBehavior.deferToChild)` và để `opaque` mặc định, không dùng `opaque: false`.
- Test: widget test focus ô, chạm nút Gửi, kiểm ô còn focus; chạy cho từng dạng của nút (có và không có menu nhấn giữ). Test chỉ gọi thẳng hàm gửi thì không bắt được lỗi này, phải dùng `tester.tap`.

## 7. Tham khảo

- Flutter issue #189263: [iOS: framework never sends TextInput.clearClient after platform-initiated TextInputClient.onConnectionClosed](https://github.com/flutter/flutter/issues/189263)
- Flutter PR #191781: [[iOS] Restore Flutter text focus after native responder recovery](https://github.com/flutter/flutter/pull/191781)

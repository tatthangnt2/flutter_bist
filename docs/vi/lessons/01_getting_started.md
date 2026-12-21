# Phần I. Bắt đầu

Bốn bài đầu dẫn bạn từ chỗ chưa biết gì tới khi tự viết, chạy và đọc kết quả bài kiểm thử đầu tiên. Làm theo thứ tự, mỗi bài khoảng 5–10 phút. Bài nào cũng viết theo cùng một khung: mục đích, khi nào dùng, tình huống, cách làm, kịch bản hoàn chỉnh, kết quả mong đợi, lưu ý.

Chữ in đậm là chữ đúng như trên màn hình. Ứng dụng dùng để tập là bản demo trong thư mục `example/` của flutter_bist: một màn đăng nhập (**Username**, **Password**, nút **SIGN IN**) và một danh sách đơn hàng.

- [Bài 1. Kịch bản kiểm thử là gì](#bài-1-kịch-bản-kiểm-thử-là-gì)
- [Bài 2. Mở BIST Editor và ứng dụng có BIST](#bài-2-mở-bist-editor-và-ứng-dụng-có-bist)
- [Bài 3. Bài kiểm thử đầu tiên](#bài-3-bài-kiểm-thử-đầu-tiên)
- [Bài 4. Chạy và đọc kết quả](#bài-4-chạy-và-đọc-kết-quả)

## Bài 1. Kịch bản kiểm thử là gì

**Mục đích.** Hiểu BIST làm gì cho bạn trước khi bắt tay viết.

**Khi nào dùng.** Khi có những thao tác bạn phải lặp lại mỗi lần ứng dụng có bản mới: đăng nhập, tạo đơn, kiểm thông báo lỗi…

**Tình huống.** Bạn kiểm chức năng đăng nhập bằng tay theo bốn bước:

| Bước | Thao tác | Kết quả mong đợi |
|---|---|---|
| 1 | Mở màn hình đăng nhập | Thấy màn hình đăng nhập |
| 2 | Gõ `alice` vào ô **Username** | Ô hiện chữ vừa gõ |
| 3 | Để trống ô **Password** | Ô mật khẩu trống |
| 4 | Nhấn **SIGN IN** | Hiện thông báo **Please enter your username and password.** |

**Cách làm.** Kịch bản kiểm thử chính là bảng trên, viết lại thành từng dòng lệnh để BIST tự làm thay bạn trên ứng dụng thật. Mỗi dòng trong bảng thành một **bước** (step): mở màn hình là `nav`, gõ chữ là `input`, nhấn là `tap`, kiểm kết quả là `expect`. Một nhóm bước kiểm một việc gọi là **bài kiểm thử** (test). Một tệp gom nhiều bài kiểm thử của một ứng dụng gọi là **kịch bản** (script).

Viết một lần, lần sau chỉ cần nhấn chạy. BIST báo bài nào đạt, bài nào lỗi, lỗi ở bước nào, kèm ảnh chụp màn hình lúc lỗi.

**Kịch bản hoàn chỉnh.** Bảng trên viết thành bài kiểm thử ở [Bài 3. Bài kiểm thử đầu tiên](#bài-3-bài-kiểm-thử-đầu-tiên).

**Kết quả mong đợi.** Bạn nhìn một bảng thao tác bằng tay và biết dòng nào sẽ thành lệnh gì.

**Lưu ý.**
- Bạn không cần biết lập trình. Chỉ cần biết muốn kiểm gì, thao tác ra sao, và kết quả đúng phải trông thế nào.
- Nên viết bảng thao tác như trên trước, rồi mới chuyển thành kịch bản.

## Bài 2. Mở BIST Editor và ứng dụng có BIST

**Mục đích.** Có sẵn hai thứ để làm các bài sau: chỗ viết kịch bản (BIST Editor) và ứng dụng để chạy kịch bản.

**Khi nào dùng.** Lần đầu dùng BIST, hoặc khi đổi sang máy khác.

**Tình huống.** Bạn được giao kiểm ứng dụng demo và nhận thư mục flutter_bist từ lập trình viên (hoặc tự tải theo [Bước 1. Cài đặt](../../../README.vi.md#bước-1-cài-đặt)).

**Cách làm.**

1. Trong thư mục flutter_bist, bấm đúp tệp `bin/editor.html` để mở bằng Chrome hoặc Edge. Đó là BIST Editor, không cần cài gì thêm.
2. Bấm **New project…**, gõ tên ứng dụng khi được hỏi **Project name (e.g. My App):**, vd. `Demo`. Editor tạo sẵn một kịch bản có bài **Test 1**.
3. Nhìn màn hình Editor: bên trái là cây các bài kiểm thử (thẻ **Tests**), bên phải là các bước của bài đang chọn, bên dưới là phần báo lỗi. Gõ sai lệnh thì Editor gạch đỏ và nói sai gì ngay.
4. Nhờ lập trình viên cài ứng dụng demo lên máy ảo hoặc điện thoại (họ chạy `cd example && flutter run`). Ứng dụng có BIST thì góc màn hình có nút nổi **BIST**.
5. Chạm nút **BIST**: bảng BIST mở ra với ba mục **Test script**, **Test result**, **Test data**. Chạm **‹** để đóng.

<img src="../../images/bist-editor.png" alt="BIST Editor: cây bài kiểm thử bên trái, các bước bên phải, phần báo lỗi bên dưới" width="700">

<img src="../../images/bist-board.png" alt="Bảng BIST trong ứng dụng: Test data, Test script, Test result" width="220">

**Kịch bản hoàn chỉnh.** Chưa cần; bài này chỉ chuẩn bị công cụ.

**Kết quả mong đợi.** Editor đang mở với bài **Test 1**; ứng dụng demo đang chạy và mở được bảng BIST.

**Lưu ý.**
- Ứng dụng thật của dự án chỉ có nút **BIST** ở bản dành cho kiểm thử. Không thấy nút thì hỏi lập trình viên.
- Editor lưu tệp trên máy bạn; nhớ **Save** trước khi đóng trình duyệt.

## Bài 3. Bài kiểm thử đầu tiên

**Mục đích.** Chuyển bảng thao tác ở Bài 1 thành bài kiểm thử BIST chạy được.

**Khi nào dùng.** Mỗi khi kiểm một chức năng mới: viết bảng thao tác, rồi viết thành bài kiểm thử theo cách dưới.

**Tình huống.** Kiểm đăng nhập khi để trống mật khẩu: ứng dụng phải báo **Please enter your username and password.**

**Cách làm.**

1. Trong Editor, chọn bài **Test 1** ở cây bên trái, bấm **⋯** rồi **Rename**, đặt tên `Bỏ trống mật khẩu`.
2. Ở khung bên phải, xoá dòng `expect('Hello')` có sẵn và viết từng bước theo bảng ở Bài 1:
   - Mở màn hình đăng nhập: `nav('/login'),`. `'/login'` là tên màn hình lập trình viên đặt; hỏi họ danh sách tên màn hình.
   - Gõ tên đăng nhập: `input('alice', text: 'Username'),`. Chữ đầu là nội dung gõ vào, `text:` là nhãn của ô trên màn hình.
   - Để trống mật khẩu: `input('', text: 'Password'),`. Gõ chuỗi rỗng để chắc chắn ô trống.
   - Nhấn nút: `tap('SIGN IN', type: WidgetType.button),`. `type: WidgetType.button` nói rõ là nút, phòng khi chữ đó còn xuất hiện chỗ khác.
   - Kiểm kết quả: `expect('Please enter your username and password.'),`.
3. Gõ đến đâu, Editor gợi ý lệnh đến đó; phần báo lỗi bên dưới không còn dòng đỏ là được.
4. Bấm **Save** để lưu tệp `.bist`.

**Kịch bản hoàn chỉnh.** Cả tệp trông như sau (tệp mẫu [examples/lesson_login.bist](examples/lesson_login.bist)):

```dart
main() => script('Đăng nhập', id: 'lesson_login', locale: 'en',
  appIds: {'android:com.example.flutter_bist_example': '1.0.0', 'ios:com.example.flutterBistExample': '1.0.0'},
  units: [
    test('Bỏ trống mật khẩu', id: 'lesson_login.empty_password', steps: [
      nav('/login'),
      input('alice', text: 'Username'),
      input('', text: 'Password'),
      tap('SIGN IN', type: WidgetType.button),
      expect('Please enter your username and password.'),
    ]),
  ],
);
```

Dòng đầu Editor tự tạo: tên kịch bản, ngôn ngữ ứng dụng lúc chạy (`locale: 'en'`), và ứng dụng nào dùng kịch bản này (`appIds`, mã ứng dụng kèm phiên bản thấp nhất). Bạn chỉ cần viết phần trong `steps: [ … ]`.

**Kết quả mong đợi.** Phần báo lỗi của Editor trống; tệp đã lưu.

**Lưu ý.**
- Chữ trong lệnh phải giống hệt chữ trên màn hình, kể cả hoa thường và dấu chấm cuối câu.
- Ứng dụng có nhiều ngôn ngữ thì chữ trên màn hình đổi theo `locale`. Viết chữ theo đúng ngôn ngữ ghi ở dòng đầu.
- BIST chờ tối đa 5 giây để thấy phần tử; quá thời gian thì bước đó báo lỗi.
- Mỗi lệnh kết thúc bằng dấu phẩy `,`. Thiếu dấu phẩy, Editor báo lỗi ngay.

## Bài 4. Chạy và đọc kết quả

**Mục đích.** Chạy bài kiểm thử vừa viết trên ứng dụng và đọc kết quả.

**Khi nào dùng.** Sau khi viết hoặc sửa một bài kiểm thử, và mỗi lần có bản ứng dụng mới.

**Tình huống.** Chạy bài **Bỏ trống mật khẩu** trên ứng dụng demo.

**Cách làm.**

1. Trong Editor, bấm **JSON** ở góc trên bên phải rồi bấm **Copy** để chép kịch bản dạng ứng dụng đọc được.
2. Trên ứng dụng, chạm nút **BIST**, rồi chạm **⚙** ở góc trên bên phải bảng.
3. Chạm dòng đầu **BIST v…**. Danh sách nguồn kịch bản mở ra, ban đầu chỉ có **In the app (default)**.
4. Chạm **+ Add**. Điền **Name** (vd. `Bài học`), dán vào ô **URL or script JSON**, để nguyên dấu tick **Use it now**, chạm **Save**. Kịch bản có lỗi thì hộp báo chữ đỏ và chưa lưu.
5. Chạm **‹** hai lần để về bảng BIST.
6. Ở mục **Test script**, chạm **▶** trên dòng **Bỏ trống mật khẩu**.
7. Hộp thoại hiện bài sẽ chạy. Giữ tick **Screenshot on failure**, chạm **Run**.
8. Bảng BIST tự đóng, ứng dụng tự gõ, tự nhấn. Đừng chạm màn hình khi đang chạy.
9. Chạy xong, chạm lại nút **BIST**. Mục **Test result** có một dòng cho lần chạy vừa rồi: số bài đạt, lỗi, bỏ qua và thời gian. Chạm dòng đó để xem từng bài, chạm một bài để xem từng bước.

<p>
  <img src="../../images/bist-sources.png" alt="Danh sách nguồn kịch bản trong Cài đặt" width="200">
  <img src="../../images/bist-add.png" alt="Thêm nguồn kịch bản: Name, URL or script JSON, Use it now" width="200">
  <img src="../../images/bist-run.png" alt="Hộp thoại chạy: Screenshot on failure, Cancel, Run" width="200">
</p>

**Kịch bản hoàn chỉnh.** Dùng lại tệp ở [Bài 3. Bài kiểm thử đầu tiên](#bài-3-bài-kiểm-thử-đầu-tiên).

**Kết quả mong đợi.** Lần chạy có 1 bài đạt. Thử đổi dòng `expect` thành `expect('Wrong password.'),`, chép và chạy lại: bài báo lỗi ở bước cuối, kèm ảnh chụp màn hình đang hiện **Please enter your username and password.** Như vậy bạn đã thấy cả hai trường hợp đạt và lỗi. Nhớ sửa lại dòng `expect` như cũ.

**Lưu ý.**
- Bài lỗi chưa chắc ứng dụng có lỗi: đọc bước bị lỗi và ảnh chụp trước. Hay gặp nhất là chữ trong lệnh khác chữ trên màn hình.
- Sửa kịch bản xong phải chép JSON và **Save** nguồn lại thì ứng dụng mới chạy bản mới.
- Khi lập trình viên đã đưa kịch bản vào sẵn trong ứng dụng (**In the app (default)**), bạn bỏ qua bước 1–5.
- Có bản ứng dụng mới: mở bảng BIST, chạm **Check scripts** để xem bước nào không còn tìm thấy phần tử trên màn hình hiện tại.

---

Bạn đã viết và chạy được bài kiểm thử đầu tiên. Tiếp theo: [Phần II. Thao tác thường dùng](02_common_actions.md): nhấn, nhập, chọn, cuộn, chờ, kiểm kết quả.

Chi tiết kỹ thuật: [Viết kịch bản](../scripts.md), [Danh sách lệnh](../commands.md), [flutter_bist](../../../README.vi.md).

# Phần III. Tổ chức kịch bản

Khi đã viết được vài bài kiểm thử, bạn cần sắp xếp chúng: nhóm bài cùng chức năng, chạy bài theo trình tự, chuẩn bị trước và dọn dẹp sau, dùng chung dữ liệu, gọi lại bài có sẵn. Học xong [Phần II. Thao tác thường dùng](02_common_actions.md) rồi mới đọc phần này.

Kịch bản hoàn chỉnh của cả phần là [examples/lesson_organize.bist](examples/lesson_organize.bist). Mỗi bài dưới đây giải thích một đoạn của nó.

- [Bài 14. Nhóm bài và chạy theo trình tự](#bài-14-nhóm-bài-và-chạy-theo-trình-tự)
- [Bài 15. Chuẩn bị trước, dọn dẹp sau](#bài-15-chuẩn-bị-trước-dọn-dẹp-sau)
- [Bài 16. Dữ liệu chung, chọn dữ liệu khi chạy](#bài-16-dữ-liệu-chung-chọn-dữ-liệu-khi-chạy)
- [Bài 17. Gọi lại bài kiểm thử](#bài-17-gọi-lại-bài-kiểm-thử)

## Bài 14. Nhóm bài và chạy theo trình tự

**Mục đích.** Gom các bài cùng chức năng để chạy một lần, và xếp các bài phụ thuộc nhau theo đúng thứ tự.

**Khi nào dùng.** Kịch bản có từ 3–4 bài trở lên.

**Tình huống.** Có hai bài đăng nhập sai (không liên quan nhau) và hai bài đơn hàng (phải đăng nhập rồi mới thêm đơn).

**Cách làm.** Có hai loại nhóm:

| Loại nhóm | Viết | Dùng khi | Một bài lỗi thì |
|---|---|---|---|
| **Nhóm kiểm thử** (suite) | `suite('<tên>', id: '…', units: [ … ])` | Các bài độc lập, chạy riêng được | Các bài khác vẫn chạy |
| **Nhóm theo trình tự** (sequence) | `sequence('<tên>', id: '…', units: [ … ])` | Bài sau cần kết quả bài trước | Các bài sau bị bỏ qua |

Trong Editor: chọn một bài ở cây, bấm **⋯** rồi **Add suite below** để thêm nhóm ngay dưới bài đó; chọn một nhóm thì mục này là **Add suite inside** (thêm vào trong nhóm). Thêm bài thì dùng **Add test below** hoặc **Add test inside** theo cùng cách. Muốn nhóm theo trình tự thì sửa chữ `suite(` thành `sequence(` trong mã.

**Kịch bản hoàn chỉnh.**

```dart
suite('Đăng nhập sai', id: 'lesson_organize.login', pre: [nav('/login')], units: [
  test('Bỏ trống cả hai ô', id: 'lesson_organize.login.empty', steps: [ … ]),
  test('Sai mật khẩu', id: 'lesson_organize.login.wrong', steps: [ … ]),
]),
sequence('Đơn hàng', id: 'lesson_organize.orders', units: [
  test('Đăng nhập', id: 'lesson_organize.sign_in', steps: [ … ]),
  test('Thêm đơn', id: 'lesson_organize.add_order', steps: [ … ]),
]),
```

**Kết quả mong đợi.** Ở mục **Test script** của bảng BIST, mỗi nhóm là một dòng có **▶** riêng. Chạy riêng bài **Thêm đơn** thì BIST tự chạy bài **Đăng nhập** đứng trước nó trong nhóm theo trình tự.

**Lưu ý.**
- Mỗi bài, mỗi nhóm nên có `id` không trùng (chữ, số, dấu chấm, gạch). Nên đặt theo dạng `<kịch bản>.<nhóm>.<bài>` để dễ tìm.
- Mỗi bài chỉ kiểm một điều, khoảng 3–8 bước, tên đọc lên là hiểu.

## Bài 15. Chuẩn bị trước, dọn dẹp sau

**Mục đích.** Đưa ứng dụng về trạng thái đúng trước khi kiểm, và trả lại như cũ sau khi kiểm.

**Khi nào dùng.** Nhiều bài cùng bắt đầu từ một màn hình; hoặc cần đăng xuất, xoá dữ liệu thử sau khi chạy.

**Tình huống.** Mọi bài đăng nhập sai phải bắt đầu từ màn hình đăng nhập; chạy xong cả kịch bản thì về lại màn hình đăng nhập.

**Cách làm.** Có hai chỗ đặt phần chuẩn bị (`pre`) và dọn dẹp (`after`):

| Đặt ở | Chạy khi nào |
|---|---|
| `pre:` / `after:` của **kịch bản** | Một lần trước và một lần sau cả kịch bản |
| `pre:` / `after:` của **nhóm kiểm thử** | Trước và sau **từng** bài trong nhóm |

Trong Editor, phần chuẩn bị, dọn dẹp của kịch bản không hiện trong cây: chọn kịch bản (dòng trên cùng của cây), bấm **⋯** rồi **Add pre unit to the script code…** hoặc **Add after unit to the script code…**.

**Kịch bản hoàn chỉnh.**

```dart
pre: [
  test('Mở màn hình đăng nhập', id: 'lesson_organize.start', steps: [nav('/login'), expect('SIGN IN')]),
],
after: [
  test('Về màn hình đăng nhập', id: 'lesson_organize.end', steps: [nav('/login')]),
],
units: [
  suite('Đăng nhập sai', id: 'lesson_organize.login', pre: [nav('/login')], units: [ … ]),
  …
],
```

**Kết quả mong đợi.** Bài nào trong nhóm **Đăng nhập sai** cũng bắt đầu ở màn hình đăng nhập; chạy xong ứng dụng về màn hình đăng nhập.

**Lưu ý.**
- Phần dọn dẹp luôn chạy, kể cả khi bài lỗi.
- Phần chuẩn bị của kịch bản lỗi thì các bài không chạy và được ghi **Blocked** (bị chặn), không tính là lỗi từng bài: sửa phần chuẩn bị trước.

## Bài 16. Dữ liệu chung, chọn dữ liệu khi chạy

**Mục đích.** Ghi một giá trị một lần, dùng ở nhiều bước; cho người chạy chọn giá trị (tài khoản, ngôn ngữ…) trước mỗi lần chạy.

**Khi nào dùng.** Tên người dùng, sản phẩm, số tiền lặp lại nhiều chỗ; cần chạy cùng bài với nhiều tài khoản.

**Tình huống.** Đăng nhập bằng `alice` hoặc `bob`, chọn lúc bấm chạy.

**Cách làm.**
1. **Dữ liệu chung** (`data`) ở dòng đầu kịch bản: `data: {'user': 'alice'},`.
2. Trong bước, dùng giá trị bằng `dataValue('user')`.
3. **Cài đặt lần chạy** (`settings`): `BistSetting.choice('user', 'Sign in as', ['alice', 'bob'], 'alice')` là một lựa chọn tên **Sign in as**, hai giá trị, mặc định `alice`. Cài đặt cùng tên với dữ liệu chung thì giá trị chọn sẽ thay giá trị trong `data`.
4. Khi bạn chạm **▶** rồi tới hộp thoại chạy, ô **Sign in as** hiện ra để chọn, rồi chạm **Run**.

Ngoài lựa chọn còn có ô chữ `BistSetting.text('customer', 'Customer name', 'BIST shop')` và công tắc `BistSetting.toggle('slow', 'Wait for animations', false)` (minh hoạ).

**Kịch bản hoàn chỉnh.**

```dart
data: {'user': 'alice'},
settings: [
  BistSetting.choice('user', 'Sign in as', ['alice', 'bob'], 'alice'),
],
…
test('Sai mật khẩu', id: 'lesson_organize.login.wrong', steps: [
  input(dataValue('user'), text: 'Username'),
  input('x', text: 'Password'),
  tap('SIGN IN', type: WidgetType.button),
  expect('Wrong password.'),
]),
```

**Kết quả mong đợi.** Chọn **bob** thì ô **Username** được gõ `bob`.

**Lưu ý.**
- **Không bao giờ ghi mật khẩu, mã xác thực vào `data`**: kịch bản là chữ thường, ai mở cũng đọc được. Editor cảnh báo khi tên khoá trông giống mật khẩu. Ứng dụng thật có dữ liệu kiểm thử riêng, lấy bằng `tc('<nhóm>', '<trường>')`, vd. `input(tc('Admin', 'password'), text: 'Password')` (minh hoạ); hỏi lập trình viên tên nhóm, trường.
- Giá trị đã chọn được nhớ tới khi đóng ứng dụng.

## Bài 17. Gọi lại bài kiểm thử

**Mục đích.** Dùng lại một bài có sẵn (thường là đăng nhập) ở đầu bài khác, thay vì chép lại các bước.

**Khi nào dùng.** Nhiều bài cùng cần đăng nhập, mở cùng một màn hình qua nhiều bước.

**Tình huống.** Bài **Gọi lại bài đăng nhập** cần đăng nhập trước khi xem đơn.

**Cách làm.** Viết `runTest('<id của bài cần gọi>')`. BIST chạy bài đó ngay tại bước này rồi làm tiếp.

**Kịch bản hoàn chỉnh.**

```dart
test('Gọi lại bài đăng nhập', id: 'lesson_organize.reuse', steps: [
  runTest('lesson_organize.sign_in'),
  expect('Order 1'),
]),
```

**Kết quả mong đợi.** Bài đăng nhập chạy trước, rồi danh sách đơn hiện **Order 1**.

**Lưu ý.**
- Trong Editor, giữ Cmd (macOS) hoặc Ctrl (Windows) rồi bấm vào id trong `runTest('…')` để tới bài đó.
- Gọi lồng được tối đa 5 cấp.
- Bài được gọi phải nằm trong JSON của ứng dụng (không bỏ dấu **Include in the app's JSON**, xem [Phần IV. Quản lý kịch bản và thói quen tốt](04_managing_scripts.md)).

---

Tiếp theo: [Phần IV. Quản lý kịch bản và thói quen tốt](04_managing_scripts.md). Chi tiết kỹ thuật: [Viết kịch bản](../scripts.md).

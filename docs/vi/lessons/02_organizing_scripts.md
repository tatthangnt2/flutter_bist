# Bài 2. Tổ chức kịch bản

Khi đã có vài bài kiểm thử, bạn cần sắp xếp chúng: gom bài cùng chức năng, chạy các bài phụ thuộc nhau theo đúng thứ tự, chuẩn bị trước và dọn dẹp sau, dùng chung dữ liệu, gọi lại bài có sẵn thay vì chép lại. Bài này đi qua từng việc trên một kịch bản hoàn chỉnh, [examples/lesson_organize.bist](examples/lesson_organize.bist), chạy được trên ứng dụng demo. Học xong [Bài 1. Bắt đầu](01_getting_started.md) rồi mới đọc bài này.

## 1. Nhóm bài và chạy theo trình tự

Kịch bản ví dụ có hai bài đăng nhập sai không liên quan nhau, và hai bài đơn hàng mà bài sau cần bài trước (phải đăng nhập rồi mới thêm đơn được). BIST có hai loại nhóm cho hai trường hợp đó:

| Loại nhóm | Viết | Dùng khi | Một bài lỗi thì |
|---|---|---|---|
| **Nhóm kiểm thử** (suite) | `suite('<tên>', id: '…', units: [ … ])` | Các bài độc lập, chạy riêng được | Các bài khác vẫn chạy |
| **Nhóm theo trình tự** (sequence) | `sequence('<tên>', id: '…', units: [ … ])` | Bài sau cần kết quả bài trước | Các bài sau bị bỏ qua |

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

Trong Editor, chọn một bài ở cây rồi bấm **⋯** → **Add suite below** để thêm nhóm ngay dưới bài đó; chọn một nhóm thì mục này là **Add suite inside** (thêm vào trong nhóm). Thêm bài dùng **Add test below** hoặc **Add test inside** theo cùng cách. Muốn nhóm theo trình tự thì sửa chữ `suite(` thành `sequence(` trong mã. Chọn một nhóm, khung bên phải chỉ hiện mã của nhóm đó:

<img src="../../images/bist-editor-suite.png" alt="BIST Editor khi chọn một nhóm: khung bên phải chỉ hiện mã của nhóm" width="700">

Trên bảng BIST, mỗi nhóm là một dòng có **▶** riêng. Chạy riêng bài **Thêm đơn** thì BIST tự chạy bài **Đăng nhập** đứng trước nó trong nhóm theo trình tự. Mỗi bài, mỗi nhóm nên có `id` không trùng, đặt theo dạng `<kịch bản>.<nhóm>.<bài>` cho dễ tìm; mỗi bài chỉ kiểm một điều, khoảng 3–8 bước, tên đọc lên là hiểu.

## 2. Chuẩn bị trước, dọn dẹp sau

Mọi bài đăng nhập sai phải bắt đầu từ màn hình đăng nhập, và chạy xong cả kịch bản thì nên trả ứng dụng về màn hình đăng nhập. Phần chuẩn bị viết trong `pre:`, phần dọn dẹp trong `after:`, đặt ở một trong hai chỗ:

| Đặt ở | Chạy khi nào |
|---|---|
| `pre:` / `after:` của **kịch bản** | Một lần trước và một lần sau cả kịch bản |
| `pre:` / `after:` của **nhóm kiểm thử** | Trước và sau **từng** bài trong nhóm |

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

Phần chuẩn bị, dọn dẹp của kịch bản không hiện trong cây: chọn kịch bản (dòng trên cùng), bấm **⋯** rồi **Add pre unit to the script code…** hoặc **Add after unit to the script code…**. Phần dọn dẹp luôn chạy, kể cả khi bài lỗi. Phần chuẩn bị của kịch bản lỗi thì các bài không chạy và được ghi **Blocked** (bị chặn), không tính là lỗi từng bài: sửa phần chuẩn bị trước.

## 3. Dữ liệu chung, chọn dữ liệu khi chạy

Một giá trị lặp lại ở nhiều bước (tên người dùng, sản phẩm, số tiền) nên ghi một lần trong **dữ liệu chung** (`data`) ở dòng đầu kịch bản, rồi dùng trong bước bằng `dataValue('<khoá>')`. Muốn người chạy chọn giá trị trước mỗi lần chạy, vd. đăng nhập bằng `alice` hay `bob`, thì thêm một **cài đặt lần chạy** (`settings`) cùng khoá:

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

`BistSetting.choice('user', 'Sign in as', ['alice', 'bob'], 'alice')` là một lựa chọn tên **Sign in as** có hai giá trị, mặc định `alice`. Khi bạn chạm **▶**, hộp thoại chạy có thêm ô **Sign in as**; chọn **bob** rồi **Run** thì ô **Username** được gõ `bob`. Giá trị đã chọn được nhớ tới khi đóng ứng dụng. Ngoài lựa chọn còn có ô chữ `BistSetting.text('customer', 'Customer name', 'BIST shop')` và công tắc `BistSetting.toggle('slow', 'Wait for animations', false)`.

**Không bao giờ ghi mật khẩu, mã xác thực vào kịch bản**: kịch bản là chữ thường, ai mở cũng đọc được, và Editor cảnh báo khi tên khoá trông giống mật khẩu. Ứng dụng demo nhận mật khẩu `secret` nên ví dụ ghi thẳng. Ứng dụng thật có dữ liệu kiểm thử riêng, lấy bằng `tc('<nhóm>', '<trường>')`, vd. `input(tc('Admin', 'password'), text: 'Password')`; hỏi lập trình viên tên nhóm, trường.

## 4. Gọi lại bài kiểm thử

Nhiều bài cùng cần đăng nhập trước. Thay vì chép lại các bước đăng nhập, gọi lại bài có sẵn bằng `runTest('<id của bài>')`: BIST chạy bài đó ngay tại bước này rồi làm tiếp.

```dart
test('Gọi lại bài đăng nhập', id: 'lesson_organize.reuse', steps: [
  runTest('lesson_organize.sign_in'),
  expect('Order 1'),
]),
```

Trong Editor, giữ Cmd (macOS) hoặc Ctrl (Windows) rồi bấm vào id trong `runTest('…')` để tới bài đó. Gọi lồng được tối đa 5 cấp. Bài được gọi phải nằm trong JSON của ứng dụng (không bỏ dấu **Include in the app's JSON**, xem [Bài 3. Quản lý kịch bản và thói quen tốt](03_managing_scripts.md)).

---

Tiếp theo: [Bài 3. Quản lý kịch bản và thói quen tốt](03_managing_scripts.md). Chi tiết kỹ thuật: [Viết kịch bản](../scripts.md).

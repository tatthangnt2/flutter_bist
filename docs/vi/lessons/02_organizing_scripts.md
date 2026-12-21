# Bài 2. Tổ chức kịch bản

Kịch bản thường có tiền điều kiện (pre-condition) và nhiều thao tác lặp lại. Để kịch bản gọn và dễ sửa, chúng ta có thể gom các bài cùng chức năng, chạy các bài phụ thuộc nhau theo đúng thứ tự, gọi lại bài có sẵn thay vì chép lại, dùng chung dữ liệu, chuẩn bị trước và dọn dẹp sau. Kịch bản hoàn chỉnh ở [examples/lesson_organize.bist](examples/lesson_organize.bist), chạy được trên ứng dụng demo; các đoạn mã dưới đây trích từ tệp đó, chỗ `…` là phần lược bớt. Học xong [Bài 1. Bắt đầu](01_getting_started.md) rồi mới đọc bài này.

## 1. Nhóm kịch bản và nhóm theo trình tự

Hai bài đăng nhập sai không liên quan gì nhau: bài này lỗi thì bài kia vẫn nên chạy. Các bài như vậy gom vào **nhóm kịch bản** (suite). Ngược lại, bài "Thêm đơn thứ tư" chỉ đúng khi bài "Thêm đơn thứ ba" đã chạy xong. Các bài phụ thuộc nhau gom vào **nhóm theo trình tự** (sequence): BIST chạy lần lượt từ trên xuống, một bài lỗi thì các bài sau được bỏ qua.

```dart
suite( // nhóm các bài độc lập
  'Đăng nhập sai',
  id: 'lesson_organize.wrong',
  units: [
    test('Bỏ trống cả hai ô', …),
    test('Sai mật khẩu', …), // vẫn chạy dù bài trên lỗi
  ],
),
sequence( // nhóm các bài phải chạy theo thứ tự
  'Quản trị thêm đơn hàng',
  id: 'lesson_organize.orders',
  units: [
    test('Thêm đơn thứ ba', …),
    test('Thêm đơn thứ tư', …), // bị bỏ qua nếu bài trên lỗi
  ],
),
```

Trong Editor, chọn một bài ở cây rồi bấm **⋯** → **Add suite below** để thêm nhóm ngay dưới bài đó; chọn một nhóm thì mục này là **Add suite inside** (thêm vào trong nhóm). Thêm bài bằng **Add test below** hoặc **Add test inside** theo cùng cách. Muốn nhóm theo trình tự thì sửa chữ `suite(` thành `sequence(` trong mã. Chọn một nhóm, khung bên phải chỉ hiện mã của nhóm đó:

<img src="../../images/bist-editor-suite.png" alt="BIST Editor khi chọn một nhóm: khung bên phải chỉ hiện mã của nhóm" width="700">

Trên bảng BIST, mỗi nhóm là một dòng có **▶** riêng. Chạy riêng bài **Thêm đơn thứ tư** thì BIST tự chạy bài **Thêm đơn thứ ba** đứng trước nó.

## 2. Gọi lại bài kiểm thử

Nhiều bài cùng cần đăng nhập trước. Thay vì chép lại các bước đăng nhập, bạn đặt `id` cho bài đăng nhập, rồi bài khác gọi lại bằng `runTest('<id của bài>')`. Khi màn hình đăng nhập đổi, chỉ phải sửa một chỗ.

```dart
test(
  'Đăng nhập nhân viên',
  id: 'lesson_organize.sign_in.staff', // id để bài khác gọi lại
  steps: [
    nav('/login'),
    input(dataValue('staff'), text: 'Username'),
    input('secret', text: 'Password'),
    tap('SIGN IN', type: WidgetType.button),
    expect('(Staff)', match: TextMatch.contains),
  ],
),
test(
  'Nhân viên xem đơn hàng',
  id: 'lesson_organize.view_orders',
  steps: [
    runTest('lesson_organize.sign_in.staff'), // chạy lại bài Đăng nhập nhân viên
    expect('Order 1'), // rồi làm tiếp bước của bài này
  ],
),
```

`id` đặt được cho một bài (test) hoặc cho cả nhóm (suite, sequence); gọi `id` của nhóm thì mọi bài trong nhóm được chạy. `id` không được trùng nhau, chỉ gồm chữ không dấu, số, dấu chấm, gạch ngang và gạch dưới; nên đặt theo dạng `<kịch bản>.<nhóm>.<bài>` cho dễ tìm.

Bài được gọi mà lỗi thì bước `runTest` cũng lỗi. Bài được gọi có thể gọi tiếp bài khác, lồng nhau tối đa 5 cấp. Trong Editor, giữ Cmd (macOS) hoặc Ctrl (Windows) rồi bấm vào id trong `runTest('…')` để tới bài đó.

## 3. Dữ liệu dùng chung

Giá trị lặp lại ở nhiều bước (tên tài khoản, sản phẩm, số tiền) nên ghi một lần trong `data` ở đầu kịch bản:

```dart
data: { // dữ liệu dùng chung cho mọi bài
  'staff': 'alice', // tài khoản nhân viên
  'admin': 'bob', // tài khoản quản trị
},
```

Trong bước, lấy giá trị ra bằng `dataValue('<khoá>')`:

```dart
test(
  'Sai mật khẩu',
  id: 'lesson_organize.wrong.password',
  steps: [
    input(dataValue('staff'), text: 'Username'), // lấy tài khoản nhân viên trong data
    input('x', text: 'Password'),
    tap('SIGN IN', type: WidgetType.button),
    expect('Wrong password.'),
  ],
),
```

Muốn người chạy tự chọn giá trị trước mỗi lần chạy thì thêm `settings`, dùng cùng khoá với `data`:

```dart
settings: [ // hỏi người chạy trước mỗi lần chạy
  BistSetting.choice(
    'staff', // khoá trong data sẽ được thay
    'Staff account', // nhãn hiện trên hộp thoại chạy
    ['alice', 'carol'], // các giá trị để chọn
    'alice', // giá trị mặc định
  ),
],
```

Khi bạn chạm **▶**, hộp thoại chạy có thêm ô **Staff account**; chọn **carol** rồi **Run** thì mọi chỗ dùng `dataValue('staff')` nhận `carol`. Ngoài danh sách lựa chọn còn có ô chữ `BistSetting.text('customer', 'Customer name', 'BIST shop')` và công tắc `BistSetting.toggle('slow', 'Wait for animations', false)`.

**Không bao giờ ghi mật khẩu, mã xác thực vào kịch bản**, vì ai mở tệp cũng đọc được. Ứng dụng demo nhận mật khẩu `secret` nên ví dụ ghi thẳng. Ứng dụng thật có dữ liệu kiểm thử riêng, lấy bằng `tc('<nhóm>', '<trường>')`, vd. `input(tc('Admin', 'password'), text: 'Password')`; hỏi lập trình viên tên nhóm, tên trường.

## 4. Kiểm tra và chuẩn bị trước khi kiểm thử (pre-condition)

Bài kiểm thử chỉ đúng khi bắt đầu từ đúng chỗ: đúng tài khoản, đúng quyền, đúng màn hình. Phần kiểm tra và chuẩn bị đó viết trong `pre`, tách khỏi `steps`, để khi lỗi bạn biết ngay là chưa đủ điều kiện chạy chứ không phải chức năng hỏng. `pre` đặt ở đâu thì chạy theo cách của chỗ đó:

| `pre` của | Bên trong viết | Chạy khi nào | `pre` lỗi thì |
|---|---|---|---|
| Kịch bản (script) | Các bài `test(…)` | Một lần, trước mọi bài | Không bài nào chạy, tất cả ghi **Blocked** |
| Nhóm kịch bản (suite) | Các bước | Trước **từng** bài trong nhóm | Bài sắp chạy ghi **Precondition failed**, BIST chuyển sang bài kế tiếp |
| Nhóm theo trình tự (sequence) | Các bước | Một lần, trước bài đầu tiên của nhóm | Mọi bài trong nhóm ghi **Precondition failed** |

Một bài `test` cũng có `pre` riêng, chạy ngay trước các bước của bài đó. Bạn chạy riêng một bài thì BIST vẫn chạy `pre` của kịch bản và của nhóm chứa nó.

**Ở kịch bản**, `pre` dùng cho việc chỉ cần làm một lần, như đưa ứng dụng về màn hình đăng nhập:

```dart
pre: [ // chạy một lần, trước mọi bài
  test(
    'Mở màn hình đăng nhập',
    id: 'lesson_organize.start',
    steps: [
      nav('/login'),
      expect('SIGN IN'),
    ],
  ),
],
```

Phần này không hiện trong cây của Editor: chọn kịch bản (dòng trên cùng), bấm **⋯** → **Add pre unit to the script code…** để thêm.

**Ở nhóm kịch bản**, `pre` dùng khi bài nào trong nhóm cũng phải bắt đầu từ cùng một chỗ. Nhóm **Đăng nhập sai** mở lại màn hình đăng nhập trước từng bài:

```dart
pre: [ // chạy trước từng bài trong nhóm
  nav('/login'),
],
```

**Ở nhóm theo trình tự**, `pre` chuẩn bị cho cả chuỗi bài. Nhóm **Quản trị thêm đơn hàng** cần tài khoản quản trị và phải bắt đầu ở màn hình đơn hàng, nên kiểm lần lượt ba điều:

1. Đã đăng nhập chưa? Chưa thì gọi bài đăng nhập.
2. Tài khoản đang đăng nhập có đúng quyền không? Không đúng thì đăng xuất, rồi đăng nhập bằng tài khoản cần dùng.
3. Đang ở đúng màn hình bắt đầu chưa? Chưa thì mở màn hình đó.

Cách viết "chưa đúng thì làm…" là `expect` kèm `onError`: `expect` đạt thì bỏ qua `onError`; `expect` không đạt thì BIST chạy các bước trong `onError`, các bước đó đạt thì coi như đã chuẩn bị xong và đi tiếp.

```dart
pre: [ // chạy một lần, trước bài đầu tiên của nhóm
  // 1. Đã đăng nhập chưa? Chưa thì đăng nhập
  expect(
    'Signed in as',
    match: TextMatch.contains,
    timeout: 2000,
    onError: [
      runTest('lesson_organize.sign_in.admin'),
    ],
  ),
  // 2. Đúng tài khoản quản trị chưa? Chưa thì đăng xuất, đăng nhập lại
  expect(
    '(Admin)',
    match: TextMatch.contains,
    timeout: 2000,
    onError: [
      tap(icon: 'logout'),
      runTest('lesson_organize.sign_in.admin'),
    ],
  ),
  // 3. Đang ở màn hình đơn hàng chưa? Chưa thì mở màn hình đó
  expect(
    route: '/orders',
    timeout: 2000,
    onError: [
      nav('/orders'),
    ],
  ),
],
```

Nhờ kiểm trước, chỉ sai mới làm lại, BIST không đăng nhập lại khi tài khoản đã đúng. `timeout: 2000` để chỉ chờ 2 giây trước khi kết luận là chưa đúng.

Cách này cần màn hình có chữ cho biết tài khoản và quyền; ứng dụng demo hiện dòng **Signed in as bob (Admin)** phía trên danh sách đơn. Ứng dụng của bạn hiện ở màn hình khác, vd. trang cá nhân, thì thêm `nav(…)` tới màn hình đó ở đầu `pre`. Không hiện ở đâu cả thì nhờ lập trình viên cho BIST đọc được tài khoản đang đăng nhập, rồi kiểm bằng lệnh `getEnv` (xem [Danh sách lệnh](../commands.md)).

## 5. Dọn dẹp sau kiểm thử

Chạy xong nên trả ứng dụng về trạng thái ban đầu (đăng xuất, xoá dữ liệu vừa tạo, về màn hình đầu) để lần chạy sau không bị ảnh hưởng. Phần dọn dẹp viết trong `after`, đặt ở cùng những chỗ với `pre`: của kịch bản chạy một lần sau mọi bài, của nhóm kịch bản chạy sau từng bài, của nhóm theo trình tự chạy một lần sau bài cuối.

Nhóm **Quản trị thêm đơn hàng** đăng xuất tài khoản quản trị khi xong:

```dart
after: [ // chạy một lần, sau bài cuối của nhóm
  tap(icon: 'logout'),
],
```

Cả kịch bản kết thúc ở màn hình đăng nhập:

```dart
after: [ // chạy một lần, sau mọi bài
  test(
    'Về màn hình đăng nhập',
    id: 'lesson_organize.end',
    steps: [
      nav('/login'),
    ],
  ),
],
```

`after` luôn chạy, kể cả khi bài kiểm thử hoặc `pre` lỗi. Trong Editor, thêm `after` cho kịch bản bằng **⋯** → **Add after unit to the script code…**.

---

Tiếp theo: [Bài 3. Quản lý kịch bản và thói quen tốt](03_managing_scripts.md). Chi tiết kỹ thuật: [Viết kịch bản](../scripts.md).

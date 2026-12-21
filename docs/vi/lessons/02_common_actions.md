# Phần II. Thao tác thường dùng

Phần này dạy các lệnh bạn dùng hằng ngày: mở màn hình, nhấn, nhập chữ, chọn, cuộn, kiểm kết quả, chờ, tìm đúng phần tử, và làm gì khi bài thất bại. Học xong [Phần I. Bắt đầu](01_getting_started.md) rồi mới đọc phần này.

Bài nào cũng theo khung: mục đích, khi nào dùng, tình huống, cách làm, kịch bản hoàn chỉnh, kết quả mong đợi, lưu ý. Kịch bản hoàn chỉnh của cả phần là [examples/lesson_actions.bist](examples/lesson_actions.bist): đăng nhập đúng, thêm một đơn, đăng xuất trên ứng dụng demo. Các đoạn ngắn ghi "minh hoạ" là đoạn mẫu, bạn đổi chữ cho đúng ứng dụng của mình.

- [Bài 5. Mở màn hình](#bài-5-mở-màn-hình)
- [Bài 6. Nhấn](#bài-6-nhấn)
- [Bài 7. Nhập chữ](#bài-7-nhập-chữ)
- [Bài 8. Chọn giá trị, bật tắt](#bài-8-chọn-giá-trị-bật-tắt)
- [Bài 9. Cuộn, vuốt](#bài-9-cuộn-vuốt)
- [Bài 10. Kiểm tra kết quả](#bài-10-kiểm-tra-kết-quả)
- [Bài 11. Chờ kết quả hiện ra](#bài-11-chờ-kết-quả-hiện-ra)
- [Bài 12. Tìm đúng phần tử](#bài-12-tìm-đúng-phần-tử)
- [Bài 13. Khi bài kiểm thử thất bại](#bài-13-khi-bài-kiểm-thử-thất-bại)

## Bài 5. Mở màn hình

**Mục đích.** Đưa ứng dụng tới đúng màn hình cần kiểm trước khi thao tác.

**Khi nào dùng.** Bước đầu của hầu hết bài kiểm thử, để bài không phụ thuộc màn hình bài trước để lại.

**Tình huống.** Bắt đầu bài kiểm thử đăng nhập từ màn hình đăng nhập.

**Cách làm.** Viết `nav('<tên màn hình>')`. Tên màn hình (route) do lập trình viên đặt, vd. `/login`, `/orders`; xin họ danh sách. Muốn quay lại màn hình trước hoặc đóng hộp thoại thì dùng `back()`.

```dart
nav('/login'),
```

**Kịch bản hoàn chỉnh.** Bài **Đăng nhập đúng** trong [examples/lesson_actions.bist](examples/lesson_actions.bist) bắt đầu bằng `nav('/login')`.

**Kết quả mong đợi.** Ứng dụng hiện màn hình đăng nhập, bước tiếp theo chạy trên màn hình đó.

**Lưu ý.**
- Ứng dụng có thể tự chuyển sang màn hình khác (vd. chưa đăng nhập thì về màn đăng nhập). Bước vẫn đạt; muốn chắc đang ở đâu thì thêm `expect(route: '…')` (bài 10).
- Không biết tên màn hình thì có thể đi bằng cách nhấn như người dùng thật (bài 6).

## Bài 6. Nhấn

**Mục đích.** Nhấn nút, mục trong danh sách, biểu tượng… như ngón tay người dùng.

**Khi nào dùng.** Mọi thao tác chạm: **SIGN IN**, **Lưu**, mở một dòng, đóng hộp thoại.

**Tình huống.** Trên màn hình danh sách đơn, nhấn nút **+** để thêm đơn, rồi nhấn biểu tượng đăng xuất.

**Cách làm.** Viết `tap(…)` với một trong các cách chỉ phần tử:

| Bạn biết gì về phần tử | Viết | Ví dụ |
|---|---|---|
| Chữ trên nút | `tap('<chữ>')` | `tap('SIGN IN')` |
| Chữ, nhưng chữ đó còn ở chỗ khác | thêm loại phần tử | `tap('SIGN IN', type: WidgetType.button)` |
| Nút chỉ có biểu tượng | `tap(icon: '<tên biểu tượng>')` | `tap(icon: 'add')` |
| Chữ gợi ý hiện khi giữ lâu (tooltip) | như chữ | `tap('Log out')` |
| Mã nhận diện lập trình viên gắn cho nút | `tap(id: '<mã>')` | `tap(id: 'login-submit')` (minh hoạ) |

Nhấn giữ dùng `tapLong(…)`, nhấn đúp dùng `tapDouble(…)`, cách chỉ phần tử giống hệt `tap`.

**Kịch bản hoàn chỉnh.** Bài **Thêm một đơn** và **Đăng xuất**:

```dart
test('Thêm một đơn', id: 'lesson_actions.add_order', steps: [
  expect(r'^Order \d+$', match: TextMatch.regex, count: 2),
  tap(icon: 'add'),
  expect('Order 3'),
  notExpect('Order 4'),
]),
test('Đăng xuất', id: 'lesson_actions.log_out', steps: [
  tap('Log out'),
  expect('SIGN IN', type: WidgetType.button),
]),
```

**Kết quả mong đợi.** Danh sách có thêm **Order 3**; sau đó ứng dụng về màn hình đăng nhập.

**Lưu ý.**
- Ưu tiên mã nhận diện (`id`) nếu lập trình viên đã gắn: không đổi khi đổi chữ hay đổi ngôn ngữ.
- Tên biểu tượng là tên Material icon (`add`, `close`, `delete`, `edit`, `logout`, `menu`, `search`…). Không biết tên thì hỏi lập trình viên, hoặc xem bài 12.
- Phần tử nằm dưới cuối danh sách: BIST tự cuộn để tìm khi bạn chỉ bằng chữ đúng hoặc `id`.

## Bài 7. Nhập chữ

**Mục đích.** Gõ chữ vào ô nhập, hoặc xoá trắng ô.

**Khi nào dùng.** Ô tên đăng nhập, mật khẩu, tìm kiếm, ghi chú…

**Tình huống.** Gõ `alice` vào **Username**, `secret` vào **Password**.

**Cách làm.** Viết `input('<chữ cần gõ>', text: '<nhãn của ô>')`. Nhãn là chữ hiện trong hoặc ngay phía trên ô. Lệnh thay toàn bộ nội dung cũ của ô; muốn xoá trắng thì gõ `''`. Ô ngày dùng `inputDate('25/12/2026', text: '<nhãn>')` (minh hoạ).

**Kịch bản hoàn chỉnh.** Bài **Đăng nhập đúng**:

```dart
test('Đăng nhập đúng', id: 'lesson_actions.sign_in', steps: [
  nav('/login'),
  input('alice', text: 'Username'),
  input('secret', text: 'Password'),
  expect('Password', type: WidgetType.input, obscured: true),
  tap('SIGN IN', type: WidgetType.button),
  expect(route: '/orders', timeout: 3000),
]),
```

**Kết quả mong đợi.** Hai ô có chữ; ô mật khẩu che nội dung; nhấn **SIGN IN** thì sang màn hình danh sách đơn.

**Lưu ý.**
- Bàn phím che mất phần tử thì BIST tự đóng bàn phím, bạn không cần thêm bước.
- **Không ghi mật khẩu thật vào kịch bản.** Ứng dụng demo nhận mật khẩu `secret` nên ví dụ ghi thẳng; ứng dụng thật dùng dữ liệu kiểm thử có sẵn trong ứng dụng, xem [Bài 16. Dữ liệu chung, chọn dữ liệu khi chạy](03_organizing_scripts.md#bài-16-dữ-liệu-chung-chọn-dữ-liệu-khi-chạy).

## Bài 8. Chọn giá trị, bật tắt

**Mục đích.** Chọn một mục trong danh sách thả xuống, đánh dấu ô chọn, bật tắt công tắc.

**Khi nào dùng.** Biểu mẫu có ô chọn tỉnh thành, giới tính, đồng ý điều khoản…

**Tình huống (minh hoạ).** Màn hình đăng ký có danh sách thả xuống **City** và ô **I agree**.

**Cách làm.**
- Danh sách thả xuống: `input('<mục muốn chọn>', text: '<nhãn ô>')`, vd. `input('Hà Nội', text: 'City')`.
- Ô chọn, công tắc: nhấn vào nó bằng `tap('I agree', type: WidgetType.checkbox)`.
- Kiểm đã chọn chưa: `expect('I agree', type: WidgetType.checkbox, checked: true)`.

**Kịch bản hoàn chỉnh.** Ứng dụng demo không có ô chọn; đoạn minh hoạ:

```dart
input('Hà Nội', text: 'City'),
tap('I agree', type: WidgetType.checkbox),
expect('I agree', type: WidgetType.checkbox, checked: true),
```

**Kết quả mong đợi.** Ô **City** hiện **Hà Nội**; ô **I agree** được đánh dấu.

**Lưu ý.** `WidgetType.checkbox` tính cả công tắc (switch). Nút chọn một trong nhiều (radio) dùng `WidgetType.radio`.

## Bài 9. Cuộn, vuốt

**Mục đích.** Cuộn danh sách dài, vuốt trang.

**Khi nào dùng.** Thường **không cần**: khi bạn chỉ phần tử bằng chữ đúng hoặc `id`, BIST tự cuộn tới. Chỉ dùng khi muốn kiểm chính việc cuộn, kéo để làm mới, hoặc vuốt sang trang khác.

**Tình huống (minh hoạ).** Kéo danh sách xuống để làm mới.

**Cách làm.** `swipe('down')` kéo nội dung xuống (làm mới); `swipe('up')` xem phần bên dưới. Muốn vuốt trong một vùng cụ thể thì thêm phần tử nằm trong vùng đó: `swipe('up', text: 'Order 1')`.

**Kịch bản hoàn chỉnh.** Đoạn minh hoạ:

```dart
swipe('down'),
expect('Order 1'),
```

**Kết quả mong đợi.** Danh sách được kéo xuống, ứng dụng tải lại và vẫn hiện **Order 1**.

**Lưu ý.** Tìm bằng `match: TextMatch.contains`, `regex`, chỉ bằng loại hoặc chỉ bằng biểu tượng thì BIST không tự cuộn; khi đó cần `swipe` trước.

## Bài 10. Kiểm tra kết quả

**Mục đích.** Xác nhận ứng dụng làm đúng: chữ hiện ra, màn hình đúng, nút đúng trạng thái. Đây là phần quan trọng nhất của bài kiểm thử: không có `expect` thì bài chỉ thao tác mà không kiểm gì.

**Khi nào dùng.** Sau mỗi thao tác có kết quả cần kiểm, và ít nhất một lần ở cuối bài.

**Tình huống.** Sau khi thêm đơn: danh sách lúc đầu có đúng 2 đơn, sau đó có **Order 3**, và chưa có **Order 4**.

**Cách làm.**

| Muốn kiểm | Viết |
|---|---|
| Chữ hiện ra | `expect('Order 3')` |
| Chữ không còn / không có | `notExpect('Order 4')` |
| Đang ở màn hình nào | `expect(route: '/orders')` |
| Có đúng bao nhiêu phần tử | `expect(r'^Order \d+$', match: TextMatch.regex, count: 2)` |
| Nút đang tắt | `expect('SIGN IN', type: WidgetType.button, enabled: false)` (minh hoạ) |
| Ô có giá trị gì | `expect('Username', type: WidgetType.input, value: 'alice')` (minh hoạ) |
| Ô mật khẩu đang che | `expect('Password', type: WidgetType.input, obscured: true)` |

Cách so chữ: mặc định phải giống hệt. `match: TextMatch.contains` là chỉ cần chứa; `match: TextMatch.regex` cho mẫu chữ, vd. `r'^Order \d+$'` là "Order" theo sau là một số.

**Kịch bản hoàn chỉnh.** Bài **Thêm một đơn** ở bài 6.

**Kết quả mong đợi.** Cả ba lệnh kiểm đều đạt.

**Lưu ý.** Kiểm bằng `expect`, không dùng `wait(…)` rồi đoán. `expect` tự chờ tới khi kết quả hiện ra (bài 11).

## Bài 11. Chờ kết quả hiện ra

**Mục đích.** Cho ứng dụng đủ thời gian tải dữ liệu, chuyển màn hình.

**Khi nào dùng.** Sau thao tác gọi máy chủ, mở màn hình nặng.

**Tình huống.** Sau khi nhấn **SIGN IN**, ứng dụng có thể mất vài giây mới sang danh sách đơn.

**Cách làm.** Mọi lệnh tự chờ phần tử tối đa 5 giây. Cần lâu hơn thì thêm `timeout:` (mili giây) vào chính lệnh kiểm: `expect(route: '/orders', timeout: 15000)` chờ tối đa 15 giây, thấy sớm thì đi tiếp ngay.

**Kịch bản hoàn chỉnh.** Bài **Đăng nhập đúng** ở bài 7 dùng `expect(route: '/orders', timeout: 3000)`.

**Kết quả mong đợi.** Bài không lỗi vì ứng dụng chậm, cũng không chờ thừa.

**Lưu ý.** `wait(2000)` chờ cứng 2 giây dù kết quả đã có; chỉ dùng khi thật sự không có gì để `expect`, vd. chờ hiệu ứng.

## Bài 12. Tìm đúng phần tử

**Mục đích.** Chỉ cho BIST đúng phần tử khi màn hình có nhiều phần tử giống nhau.

**Khi nào dùng.** Bước báo không tìm thấy phần tử, hoặc nhấn nhầm chỗ.

**Tình huống.** Chữ **SIGN IN** vừa là tiêu đề vừa là chữ trên nút; danh sách có nhiều nút **Xoá**, mỗi dòng một nút.

**Cách làm.** Thêm điều kiện cho tới khi chỉ còn đúng một phần tử khớp:

| Điều kiện | Viết |
|---|---|
| Loại phần tử: nút, ô nhập, chữ, ảnh, ô chọn, nút chọn, danh sách thả xuống | `type: WidgetType.button` (`input`, `text`, `image`, `checkbox`, `radio`, `dropdown`) |
| Nằm trong thẻ, dòng có chữ khác | `tap('Xoá', inside: 'Order 2')` (minh hoạ) |
| Chỉ trên một màn hình | `route: '/orders'` |
| Mã nhận diện | `id: 'login-submit'` (minh hoạ) |

Không biết trên màn hình có gì: thêm bước `snapshot()` rồi chạy. Kết quả có tệp liệt kê mọi phần tử (loại, chữ, mã nhận diện, trạng thái), xem trong chi tiết bước ở **Test result**.

**Kịch bản hoàn chỉnh.** `tap('SIGN IN', type: WidgetType.button)` trong bài **Đăng nhập đúng**.

**Kết quả mong đợi.** BIST nhấn đúng nút.

**Lưu ý.**
- Nhờ lập trình viên gắn mã nhận diện (Key) cho các nút, ô bạn hay dùng: bài ổn định nhất.
- Tìm theo chữ thì dòng đầu kịch bản phải có `locale` đúng ngôn ngữ của chữ; thiếu thì Editor cảnh báo.

## Bài 13. Khi bài kiểm thử thất bại

**Mục đích.** Biết bài lỗi do ứng dụng hay do kịch bản, và sửa.

**Khi nào dùng.** Mỗi lần **Test result** có bài lỗi.

**Tình huống.** Bài **Đăng xuất** lỗi ở bước `tap('Log out')`.

**Cách làm.**
1. Chạm nút **BIST**, mục **Test result**, chạm lần chạy, chạm bài lỗi. Đọc bước lỗi và thông báo lỗi.
2. Mở ảnh chụp màn hình lúc lỗi (cần tick **Screenshot on failure** khi chạy).
3. Đối chiếu với các nguyên nhân hay gặp:

| Thông báo, hiện tượng | Thường do | Cách sửa |
|---|---|---|
| Không tìm thấy phần tử | Chữ trong lệnh khác chữ trên màn hình (hoa thường, dấu chấm, ngôn ngữ) | Sửa chữ cho giống hệt; hoặc dùng `id` |
| Tìm thấy nhiều phần tử | Chữ xuất hiện nhiều chỗ | Thêm `type`, `inside` (bài 12) |
| Hết thời gian chờ | Ứng dụng chậm, máy chủ chậm | Tăng `timeout` (bài 11) |
| Ảnh chụp ở màn hình khác | Bài trước để lại màn hình khác | Thêm `nav(…)` ở đầu bài (bài 5) |
| Màn hình đúng mà kết quả sai | **Có thể là lỗi ứng dụng** | Chạy lại bằng tay để chắc, rồi báo lỗi kèm ảnh chụp |

4. Có bản ứng dụng mới: trước khi chạy cả kịch bản, mở màn hình cần kiểm, mở bảng BIST, chạm **Check scripts** để xem bước nào không còn thấy phần tử.

**Kịch bản hoàn chỉnh.** Thử làm hỏng bài **Đăng xuất**: đổi `tap('Log out')` thành `tap('Logout')`, chạy lại, đọc lỗi, rồi sửa về như cũ.

**Kết quả mong đợi.** Bạn đọc được bước lỗi, ảnh chụp, và biết sửa kịch bản hay báo lỗi ứng dụng.

**Lưu ý.** Báo lỗi ứng dụng thì gửi kèm: tên bài, bước lỗi, ảnh chụp, phiên bản ứng dụng (ở thanh tiêu đề bảng BIST).

---

Tiếp theo: [Phần III. Tổ chức kịch bản](03_organizing_scripts.md). Mọi lệnh và tuỳ chọn: [Danh sách lệnh](../commands.md).

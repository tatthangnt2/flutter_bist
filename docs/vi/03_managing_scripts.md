# Bài 3. Quản lý kịch bản và thói quen tốt

[English](../03_managing_scripts.md) · *Tiếng Việt*

Bài cuối dạy cách lưu kịch bản, đưa vào ứng dụng, chia sẻ, chia thành nhiều tệp khi kịch bản dài, và các thói quen giúp kịch bản chạy lại được lâu dài qua nhiều bản ứng dụng. Kịch bản ví dụ là [examples/lesson_habits.bist](examples/lesson_habits.bist). Học xong [Bài 2. Tổ chức kịch bản](02_organizing_scripts.md) rồi mới đọc bài này.

## 1. Lưu, đưa vào ứng dụng, chia sẻ

Thường bạn viết kịch bản, chạy thử ngay trên điện thoại, sửa tới khi đạt, rồi giao cho lập trình viên đưa vào bản build sau. Các lệnh cần dùng đều ở menu của Editor:

| Muốn | Chọn | Kết quả |
|---|---|---|
| Lưu tệp kịch bản để sửa tiếp | **Save** (lưu bản khác: **Save as…**) | Tệp `<id>.bist` |
| Mở lại kịch bản | **Open project…** | |
| Chạy thử ngay, không cần bản build mới | **View JSON for the app** (hoặc nút **JSON** → **Copy**), rồi dán vào ứng dụng như [4. Chạy và đọc kết quả](01_getting_started.md#4-chạy-và-đọc-kết-quả) | Ứng dụng dùng kịch bản vừa dán |
| Giao cho lập trình viên đưa vào ứng dụng | **Save JSON for the app…** | Tệp `<id>.json`, lập trình viên đặt vào `assets/bist/` |
| Đánh dấu bản chính thức | **Publish…**, gõ tên bạn | Kịch bản ghi người, ngày xuất bản; bảng BIST hiện dưới tên kịch bản |
| Gửi một nhóm hoặc một bài sang kịch bản khác | **⋮** → **Export to a file…**; bên nhận dùng **⋮** → **Import from a file, below…** | Tệp `.bist` chỉ chứa mục đó |
| Bài chưa xong, chưa muốn chạy | **⋮** → bỏ dấu **Include in the app's JSON** | Bài vẫn nằm trong tệp, dòng hiện chữ "not exported", không có trong JSON |

Bài **Xoá đơn (chưa viết xong)** trong kịch bản ví dụ có `export: false`: đó chính là dấu **Include in the app's JSON** đã bỏ. Nhớ rằng chỉ **Save** thì ứng dụng chưa đổi: phải chép JSON lại hoặc giao tệp JSON mới. Firefox và Safari không ghi thẳng vào thư mục mà tải tệp về, nên dùng Chrome hoặc Edge.

## 2. Nhiều tệp, tìm và thay

Kịch bản dài thì nên tách mỗi component, màn hình, luồng nghiệp vụ một tệp, đặt trong ba thư mục `components`, `screens`, `workflows` (xem [Bài 2, mục 6](02_organizing_scripts.md#6-ghép-thành-cây-của-cả-dự-án)). Bấm **Open folder…** để mở cả thư mục và xem cả dự án trong một cây, mục nào chưa lưu thì có dấu chấm. Trong **⋮** của một mục, **Move to its own file…** tách mục ra tệp riêng; **Save** ghi mọi tệp đã đổi.

<img src="../images/bist_editor_folder.png" alt="BIST Editor khi mở một dự án: các thư mục, số bài trong mỗi mục" width="700">

Khi ứng dụng đổi chữ trên một nút, dùng khung tìm (nút kính lúp cạnh Undo, Redo, hoặc Ctrl/Cmd + Shift + F) để sửa mọi chỗ một lần: gõ chữ cũ, gõ chữ mới vào ô **Replace** để xem trước từng chỗ sẽ đổi, rồi **Replace All**.

<img src="../images/bist_editor_search.png" alt="BIST Editor khi mở khung tìm: thay Username bằng Email, xem trước từng chỗ" width="700">

Cả dự án xuất ra một tệp JSON cho ứng dụng, `<id dự án>.json`, có đủ mọi mục.

## 3. Thói quen tốt

Mười hai thói quen giúp kịch bản chạy lại được nhiều lần, trên nhiều bản ứng dụng, không làm hỏng dữ liệu. Đọc lại trước khi giao kịch bản:

1. **Dựng theo luồng chính trước**: mở ứng dụng, đăng nhập, việc chính, kiểm kết quả. Ca phụ thêm sau.
2. **Mỗi bài kiểm một điều**, 3–8 bước, tên đọc lên là hiểu.
3. **Bài nào cũng có `expect`**; kiểm bằng `expect`, không chờ cứng bằng `wait`.
4. **Đầu bài, kiểm trạng thái trước, chỉ làm lại khi sai** (xem ví dụ dưới).
5. **Đặt `id` cho bài đăng nhập** để bài khác gọi lại bằng `runTest`.
6. **Tìm phần tử bằng mã nhận diện** khi có; tìm theo chữ thì dòng đầu kịch bản phải có `locale` đúng ngôn ngữ.
7. **Giá trị thường để trong `data`; mật khẩu, mã xác thực lấy bằng `tc()`**, không bao giờ ghi vào kịch bản.
8. **Đánh dấu `writes: true`** cho bài tạo hoặc sửa dữ liệu: BIST từ chối chạy bài đó trên máy chủ chính thức (Production).
9. **Để bài đăng nhập sai, đăng xuất ở cuối**: chúng làm mất phiên đăng nhập của các bài sau.
10. **Ghi `appIds` đúng phiên bản và xuất bản bằng Publish…** để người chạy biết đang chạy bản nào; có bản ứng dụng mới thì chạy **Check scripts** trước.
11. **Thứ dùng lại thì viết một lần trong `components`** rồi gọi như một bước; không lặp lại thành một bài trong từng nhóm.
12. **Không để nhóm chỉ có một mục**: viết thẳng mục đó, bỏ `suite` hoặc `sequence` bọc ngoài.

Thói quen 4 trong kịch bản ví dụ: bài **Xem đơn hàng** cần đang đăng nhập, nhưng không muốn đăng nhập lại nếu đã đăng nhập sẵn. Bước đầu kiểm đang ở màn hình đơn hàng chưa; không phải thì chạy các bước trong `onError` (gọi bài đăng nhập), các bước đó đạt thì bước đầu được tính là đạt:

```dart
signIn(user) => [
  nav('/login'),
  input(user, label: 'Username'),
  input('secret', label: 'Password'),
  tap('SIGN IN', type: WidgetType.button),
  expect(route: '/orders', timeout: 3000),
];

script('Thói quen tốt', id: 'lesson_habits', locale: 'en',
  appIds: {'android:com.example.flutter_bist_example': '1.0.0', 'ios:com.example.flutterBistExample': '1.0.0'},
  units: [
    test('Đăng nhập', id: 'lesson_habits.sign_in', steps: signIn('alice')),
    test('Xem đơn hàng', id: 'lesson_habits.orders', steps: [
      expect(route: '/orders', timeout: 1000, onError: [runTest('lesson_habits.sign_in')]),
      expect('Order 1'),
    ]),
    test('Xoá đơn (chưa viết xong)', id: 'lesson_habits.delete', export: false, steps: [
      tap('Order 1'),
    ]),
  ],
);
```

`signIn(user) => [ … ];` ở trên cùng là **hàm trợ giúp**: một nhóm bước đặt tên để dùng nhiều lần, gọi như một lệnh (`signIn('alice')`). Đây là phần nâng cao, không bắt buộc; dùng `runTest` cũng được. Bài cần người thao tác bằng tay (vd. quét vân tay) thì ghi `manual: '<lý do>'`: kết quả hiện **Needs a tester**, không tính là lỗi.

## 4. Lỗi thường gặp, học tiếp ở đâu

Ngoài các lỗi khi chạy ở [5. Khi bài kiểm thử thất bại](01_getting_started.md#5-khi-bài-kiểm-thử-thất-bại), đây là những lỗi hay gặp khi viết và nạp kịch bản:

| Gặp | Nghĩa là | Làm gì |
|---|---|---|
| Editor gạch đỏ, phần báo lỗi có dòng, cột | Sai cú pháp: thiếu dấu phẩy, thiếu ngoặc, sai tên lệnh | Đến đúng dòng, cột; xem gợi ý khi gõ |
| Editor cảnh báo "finds by text but no locale is set" | Tìm theo chữ mà chưa ghi ngôn ngữ | Thêm `locale: 'vi'` (hoặc `'en'`) ở dòng đầu kịch bản |
| Editor cảnh báo `data "…" looks secret` | Có giá trị trông như mật khẩu trong `data` | Bỏ khỏi `data`, dùng `tc()` |
| Dán JSON vào ứng dụng thì hiện chữ đỏ, không lưu | Kịch bản lỗi | Sửa lỗi trong Editor, chép lại |
| Kịch bản hiện "Not applicable" | `appIds` không có ứng dụng này | Thêm đúng mã ứng dụng vào `appIds` (hỏi lập trình viên) |
| Cảnh báo khác phiên bản | Kịch bản viết cho phiên bản khác | Vẫn chạy được; chạy **Check scripts**, sửa bước hỏng, cập nhật `appIds` |
| Bài bị **Blocked** | Phần chuẩn bị (`pre`) của kịch bản lỗi | Sửa phần chuẩn bị trước |
| Bài bị từ chối trên Production | Bài có `writes: true` | Đúng như mong muốn; chạy trên máy chủ thử nghiệm |
| `runTest` báo không có bài | Sai `id`, hoặc bài đó đã bỏ dấu **Include in the app's JSON** | Sửa `id`, hoặc bật lại dấu |

Học tiếp: mọi lệnh và tùy chọn (vòng lặp, số ngẫu nhiên, hỏi người chạy nhập mã OTP, giả lập mất mạng…) ở [Danh sách lệnh](references/scripts.md#5-danh-sách-lệnh); viết kịch bản bằng TypeScript, Dart, dòng lệnh, định dạng JSON ở [Viết kịch bản](references/scripts.md); trợ lý AI trong Editor (không bắt buộc) viết hoặc sửa bước giúp bạn, cách bật ở [4.1. BIST Editor (không cần cài)](references/scripts.md#41-bist-editor-không-cần-cài).

---

Bạn đã học xong bộ bài học. Quay lại [Tài liệu](README.md#tài-liệu).

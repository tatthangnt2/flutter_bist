# Phần IV. Quản lý kịch bản và thói quen tốt

Phần cuối dạy cách lưu, đưa kịch bản vào ứng dụng, chia sẻ, chia nhiều tệp, và các thói quen giúp kịch bản chạy lại được lâu dài. Học xong [Phần III. Tổ chức kịch bản](03_organizing_scripts.md) rồi mới đọc phần này.

Kịch bản hoàn chỉnh của phần này là [examples/lesson_habits.bist](examples/lesson_habits.bist).

- [Bài 18. Lưu, đưa vào ứng dụng, chia sẻ, nhiều tệp](#bài-18-lưu-đưa-vào-ứng-dụng-chia-sẻ-nhiều-tệp)
- [Bài 19. Nguyên tắc viết tốt, bảo vệ dữ liệu](#bài-19-nguyên-tắc-viết-tốt-bảo-vệ-dữ-liệu)
- [Bài 20. Lỗi thường gặp, học tiếp ở đâu](#bài-20-lỗi-thường-gặp-học-tiếp-ở-đâu)

## Bài 18. Lưu, đưa vào ứng dụng, chia sẻ, nhiều tệp

**Mục đích.** Giữ kịch bản an toàn, đưa cho ứng dụng chạy, gửi cho người khác.

**Khi nào dùng.** Sau mỗi lần sửa; khi giao kịch bản cho lập trình viên đưa vào bản build; khi kịch bản dài.

**Tình huống.** Bạn viết xong kịch bản đơn hàng, muốn chạy thử ngay trên điện thoại, rồi nhờ lập trình viên đưa vào bản build sau.

**Cách làm.** Các lệnh ở menu của Editor:

| Muốn | Chọn | Kết quả |
|---|---|---|
| Lưu tệp kịch bản để sửa tiếp | **Save** (lần đầu, hoặc lưu bản khác: **Save as…**) | Tệp `<id>.bist` |
| Mở lại kịch bản | **Open project…** | |
| Chạy thử ngay, không cần bản build mới | **View JSON for the app** (hoặc nút **JSON** → **Copy**), rồi dán vào ứng dụng như [Bài 4. Chạy và đọc kết quả](01_getting_started.md#bài-4-chạy-và-đọc-kết-quả) | Ứng dụng dùng kịch bản vừa dán |
| Giao cho lập trình viên đưa vào ứng dụng | **Save JSON for the app…** | Tệp `<id>.json`, lập trình viên đặt vào `assets/bist/` |
| Đánh dấu bản chính thức | **Publish…**, gõ tên bạn | Kịch bản ghi người, ngày xuất bản; bảng BIST hiện dưới tên kịch bản |
| Gửi một nhóm hoặc một bài sang kịch bản khác | **⋯** → **Export to a file…**; bên nhận dùng **⋯** → **Import from a file, below…** | Tệp `.bist` chỉ chứa mục đó |
| Bài chưa xong, chưa muốn chạy | **⋯** → bỏ dấu **Include in the app's JSON** | Bài vẫn nằm trong tệp, dòng hiện chữ "not exported", không có trong JSON |

**Kịch bản dài, nhiều tệp.** Mỗi chức năng nên là một tệp. Bấm **Open folder…** để mở cả thư mục; nút **Folder** phía trên cây cho xem theo tệp. Trong **⋯** của một mục: **Move to its own file…** tách mục ra tệp riêng, **Merge into the file that uses it** gộp lại. **Save** ghi mọi tệp đã đổi.

**Tìm và thay ở mọi tệp.** Thẻ **Search** (Ctrl/Cmd + Shift + F): gõ chữ cần tìm, gõ chữ mới vào ô **Replace** để xem trước từng chỗ, rồi **Replace All**. Hữu ích khi ứng dụng đổi chữ trên nút.

**Kịch bản hoàn chỉnh.** Bài **Xoá đơn (chưa viết xong)** trong [examples/lesson_habits.bist](examples/lesson_habits.bist) có `export: false`: đó là dấu **Include in the app's JSON** đã bỏ.

**Kết quả mong đợi.** Tệp `.bist` lưu trên máy; ứng dụng chạy được kịch bản mới; bài chưa xong không hiện trên ứng dụng.

**Lưu ý.**
- Firefox và Safari không ghi thẳng vào thư mục mà tải tệp về; dùng Chrome hoặc Edge.
- Sửa kịch bản mà chỉ **Save** thì ứng dụng chưa đổi: phải chép JSON lại hoặc giao tệp JSON mới.
- Trong ứng dụng chỉ nạp kịch bản chung hoặc các tệp con, không nạp cả hai, vì các bài trùng `id`.

## Bài 19. Nguyên tắc viết tốt, bảo vệ dữ liệu

**Mục đích.** Viết kịch bản chạy lại được nhiều lần, trên nhiều bản ứng dụng, không làm hỏng dữ liệu.

**Khi nào dùng.** Mọi lúc; đọc lại trước khi giao kịch bản.

**Tình huống.** Bài **Xem đơn hàng** cần đang đăng nhập, nhưng không muốn đăng nhập lại mỗi lần nếu đã đăng nhập sẵn.

**Cách làm.** Mười thói quen:

1. **Dựng theo luồng chính trước**: mở ứng dụng, đăng nhập, việc chính, kiểm kết quả. Ca phụ thêm sau.
2. **Mỗi bài kiểm một điều**, 3–8 bước, tên đọc lên là hiểu.
3. **Bài nào cũng có `expect`**; kiểm bằng `expect`, không bằng `wait`.
4. **Đầu bài, kiểm trạng thái trước, chỉ làm lại khi sai**: `expect(…, onError: [runTest('…')])`. Bước kiểm lỗi thì chạy các bước trong `onError`; chúng đạt thì bước được tính là đạt.
5. **Đặt `id` cho bài đăng nhập** để bài khác gọi lại (Phần III, bài 17).
6. **Tìm phần tử bằng mã nhận diện** (`id`) khi có; tìm theo chữ thì đặt `locale`.
7. **Giá trị thường để trong `data`; mật khẩu, mã xác thực lấy bằng `tc()`**, không bao giờ ghi vào kịch bản.
8. **Đánh dấu `writes: true`** cho bài tạo hoặc sửa dữ liệu: BIST từ chối chạy bài đó trên máy chủ chính thức (Production).
9. **Để bài đăng nhập sai, đăng xuất ở cuối**: chúng làm mất phiên đăng nhập của các bài sau.
10. **Ghi `appIds` đúng phiên bản và xuất bản bằng Publish…** để người chạy biết đang chạy bản nào; có bản ứng dụng mới thì chạy **Check scripts** trước.

**Kịch bản hoàn chỉnh.**

```dart
signIn(user) => [
  nav('/login'),
  input(user, text: 'Username'),
  input('secret', text: 'Password'),
  tap('SIGN IN', type: WidgetType.button),
  expect(route: '/orders', timeout: 3000),
];

main() => script('Thói quen tốt', id: 'lesson_habits', locale: 'en',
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

`signIn(user) => [ … ];` ở trên cùng là **hàm trợ giúp**: một nhóm bước đặt tên để dùng nhiều lần, gọi như một lệnh (`signIn('alice')`). Đây là phần nâng cao, không bắt buộc; dùng `runTest` (Phần III, bài 17) cũng được.

**Kết quả mong đợi.** Bài **Xem đơn hàng** đạt dù ứng dụng đang ở màn hình nào: đang ở danh sách đơn thì kiểm ngay, chưa thì tự đăng nhập trước.

**Lưu ý.** Bài cần người thao tác bằng tay (vd. quét vân tay) thì ghi `manual: '<lý do>'`: kết quả hiện **Needs a tester**, không tính là lỗi.

## Bài 20. Lỗi thường gặp, học tiếp ở đâu

**Mục đích.** Tự xử lý các lỗi hay gặp, và biết tìm thêm ở đâu.

**Khi nào dùng.** Gặp lỗi không có trong [Bài 13. Khi bài kiểm thử thất bại](02_common_actions.md#bài-13-khi-bài-kiểm-thử-thất-bại); muốn học thêm lệnh.

**Tình huống.** Editor gạch đỏ; ứng dụng không nhận kịch bản; kịch bản hiện "Not applicable".

**Cách làm.**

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

**Kịch bản hoàn chỉnh.** Không có; bài này là bảng tra.

**Kết quả mong đợi.** Bạn tự sửa được phần lớn lỗi mà không cần hỏi lập trình viên.

**Lưu ý.** Học tiếp:
- Mọi lệnh và tuỳ chọn (vòng lặp, số ngẫu nhiên, hỏi người chạy nhập mã OTP, giả lập mất mạng…): [Danh sách lệnh](../commands.md).
- Viết kịch bản bằng TypeScript, Dart, dòng lệnh, nhiều tệp, định dạng JSON: [Viết kịch bản](../scripts.md).
- Trợ lý AI trong Editor (không bắt buộc) viết hoặc sửa bước giúp bạn; cách bật ở [4.1. BIST Editor (không cần cài)](../scripts.md#41-bist-editor-không-cần-cài).

---

Bạn đã học xong bộ bài học. Quay lại [Bài học BIST cho kiểm thử viên](README.md).

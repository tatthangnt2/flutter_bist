# Bài 1. Bắt đầu

[English](../01_getting_started.md) · *Tiếng Việt*

Bài này dẫn bạn từ chỗ chưa biết gì tới khi tự viết, chạy và đọc kết quả bài kiểm thử đầu tiên, khoảng 20–30 phút. Ứng dụng dùng để tập là bản demo trong thư mục `example/` của flutter_bist: một màn hình đăng nhập (ô **Username**, ô **Password**, nút **SIGN IN**) và một danh sách đơn hàng. Chữ in đậm trong bài là chữ đúng như trên màn hình.

## 1. Kịch bản kiểm thử là gì

Giả sử bạn kiểm chức năng đăng nhập bằng tay theo bốn bước:

| Bước | Thao tác | Kết quả mong đợi |
|---|---|---|
| 1 | Mở màn hình đăng nhập | Thấy màn hình đăng nhập |
| 2 | Gõ `alice` vào ô **Username** | Ô hiện chữ vừa gõ |
| 3 | Để trống ô **Password** | Ô mật khẩu trống |
| 4 | Nhấn **SIGN IN** | Hiện thông báo **Please enter your username and password.** |

Kịch bản kiểm thử chính là bảng này, viết lại thành từng dòng lệnh để BIST tự làm thay bạn trên ứng dụng thật. Mỗi dòng của bảng thành một **bước** (step); một nhóm bước kiểm một việc gọi là **bài kiểm thử** (test); các bài kiểm thử được xếp vào **nhóm** (suite) theo component, màn hình, luồng nghiệp vụ; tất cả gom lại thành **kịch bản** (script) của ứng dụng. Viết một lần, các lần sau chỉ cần nhấn chạy: BIST báo bài nào đạt, bài nào lỗi, lỗi ở bước nào, kèm ảnh chụp màn hình lúc lỗi.

Bạn không cần biết lập trình. Chỉ cần biết muốn kiểm gì, thao tác ra sao và kết quả đúng phải trông thế nào. Nên viết bảng thao tác như trên trước, rồi mới chuyển thành kịch bản.

## 2. Mở BIST Editor và ứng dụng có BIST

Bạn cần hai thứ: BIST Editor để viết kịch bản, và ứng dụng có BIST để chạy kịch bản. Thư mục flutter_bist nhận từ lập trình viên (hoặc tự tải theo [Bước 1. Cài đặt](README.md#bước-1-cài-đặt)) có sẵn cả hai.

1. Trong thư mục flutter_bist, bấm đúp tệp `bin/editor.html` để mở bằng Chrome hoặc Edge. Đó là BIST Editor, không cần cài gì thêm.
2. Bấm **New project…**, gõ tên ứng dụng khi được hỏi **Project name (e.g. My App):**, vd. `Demo`. Editor tạo sẵn một dự án có ba nhóm bài: **Components** (những gì bài khác dùng lại), **Screens** (từng màn hình), **Workflows** (từng luồng nghiệp vụ). Mỗi nhóm có sẵn một mục mẫu chứa bài **Test 1**. Bên trái là cây các bài kiểm thử (thẻ **Testcase**), bên phải là mã của mục đang chọn, bên dưới là phần báo lỗi:

   <img src="../images/bist_editor.png" alt="BIST Editor: cây bài kiểm thử bên trái, mã bên phải, phần báo lỗi bên dưới" width="700">

3. Nhờ lập trình viên cài ứng dụng demo lên máy ảo hoặc điện thoại (họ chạy `cd example && flutter run`). Ứng dụng có BIST thì góc màn hình có nút nổi **BIST**.
4. Chạm nút **BIST**: bảng BIST mở ra với ba mục **Test script** (kịch bản), **Test result** (kết quả), **Test data** (dữ liệu thử). Chạm **‹** để đóng.

   <img src="../images/bist_board.png" alt="Bảng BIST trong ứng dụng: Test data, Test script, Test result" width="220">

Ứng dụng thật của dự án chỉ có nút **BIST** ở bản dành cho kiểm thử; không thấy nút thì hỏi lập trình viên.

## 3. Viết bài kiểm thử đầu tiên

Giờ chuyển bảng ở mục 1 thành bài kiểm thử. Bài này kiểm màn hình đăng nhập nên nằm trong nhóm **Screens**. Ở cây bên trái, chọn **Screen 1**, bấm **⋮** rồi **Rename** để đặt tên `Đăng nhập`; chọn bài **Test 1** bên trong nó và đổi tên thành `Bỏ trống mật khẩu` theo cùng cách. Ở khung bên phải, xoá dòng `expect('Hello')` có sẵn và viết từng bước theo bảng, mỗi dòng một lệnh, kết thúc bằng dấu phẩy. Gõ đến đâu Editor gợi ý lệnh đến đó, gõ sai thì gạch đỏ và nói sai gì:

<img src="../images/bist_editor_errors.png" alt="BIST Editor gạch đỏ chỗ sai, danh sách lỗi kèm dòng, và gợi ý khi đang gõ tên lệnh" width="700">

Phần báo lỗi không còn dòng đỏ thì bấm **Save** rồi chọn một thư mục trống cho dự án; Editor ghi mọi tệp vào đó, màn hình bạn vừa viết nằm ở `screens/screen_1.bist`. Tệp đó giờ trông như sau:

```dart
suite(
  'Đăng nhập', // tên màn hình, hiện trên bảng BIST
  id: 'screen_1', // mã của màn hình, không trùng mục khác
  units: [ // các bài của màn hình này
    test(
      'Bỏ trống mật khẩu', // tên bài kiểm thử
      id: 'screen_1.1', // mã của bài, không trùng bài khác
      steps: [ // các bước, chạy lần lượt từ trên xuống
        nav('/login'), // mở màn hình đăng nhập
        input('alice', label: 'Username'), // gõ alice vào ô Username
        input('', label: 'Password'), // để trống ô Password
        tap('SIGN IN', type: WidgetType.button), // nhấn nút SIGN IN
        expect('Please enter your username and password.'), // phải hiện thông báo này
      ],
    ),
  ],
);
```

Những gì chung cho cả dự án nằm ở một chỗ, tệp `project.bist`. Bấm vào tên dự án, dòng trên cùng của cây, rồi thêm hai dòng `locale` và `appIds`:

```dart
script(
  'Demo', // tên dự án
  id: 'project',
  locale: 'en', // ngôn ngữ của chữ trên màn hình mà các bước dùng để tìm
  appIds: { // các bài viết cho ứng dụng nào, phiên bản nào
    'android:com.example.flutter_bist_example': '1.0.0', // bản Android
    'ios:com.example.flutterBistExample': '1.0.0', // bản iOS
  },
);
```

Chữ sau dấu `//` là chú thích cho người đọc, BIST bỏ qua; bạn không cần gõ theo. Phần bao ngoài Editor tự tạo sẵn, bạn chỉ cần viết phần trong `steps: [ … ]`. Tệp mẫu [examples/lesson_login.bist](examples/lesson_login.bist) gom tất cả vào một tệp để chạy thử riêng được. [Bài 2](02_organizing_scripts.md) nói các nhóm và thư mục còn lại của dự án dùng để làm gì. Mục mẫu nào chưa dùng tới thì cứ để đó hoặc xoá đi; nếu để lại thì chạy cả dự án sẽ báo lỗi ở mục đó.

Trong ví dụ trên, bạn tạo một kịch bản (script) để kiểm thử ứng dụng Android có mã ứng dụng (appId) là `com.example.flutter_bist_example` và ứng dụng iOS có mã `com.example.flutterBistExample`, đều viết cho phiên bản 1.0.0. Mở kịch bản trên ứng dụng có mã khác thì BIST không chạy và ghi **Not applicable**. Đúng ứng dụng nhưng khác phiên bản, kể cả bản mới hơn, thì BIST vẫn chạy và hiện cảnh báo, vì màn hình có thể đã đổi so với lúc viết.

Các bước bên trong bài **Bỏ trống mật khẩu**:

1. **Mở màn hình đăng nhập** bằng `nav('<route>')`. Route là đường dẫn đến màn hình, do thiết kế hoặc lập trình viên quy định; trong ví dụ là `'/login'`.
2. **Nhập chữ vào ô nhập** bằng `input(<giá trị>, <tiêu chí tìm ô nhập>)`. Trong ví dụ, BIST nhập `'alice'` vào ô có nhãn `'Username'`, rồi nhập `''` (không có chữ nào) để ô `'Password'` trống. Nội dung cũ trong ô luôn bị thay.
3. **Nhấn nút SIGN IN** bằng `tap(<nhãn>, type: <loại phần tử>)`. `type: WidgetType.button` cho BIST biết phải tìm nút; cần khi chữ đó còn xuất hiện ở chỗ khác, không thì bỏ được.
4. **Kiểm kết quả mong đợi** bằng `expect(<chữ phải thấy>)`. BIST chờ tới khi màn hình hiện `'Please enter your username and password.'`; không hiện thì bước lỗi và bài thất bại.

Chữ trong lệnh phải **giống hệt** chữ trên màn hình, kể cả hoa thường và dấu chấm cuối câu. Lập trình viên có gắn **mã nhận diện** (Key) cho phần tử thì nên tìm theo mã, vd. `tap(id: 'login-submit')`, vì mã không đổi khi đổi chữ hay đổi ngôn ngữ. Nút chỉ có biểu tượng thì tìm theo tên biểu tượng, vd. `tap(icon: 'add')`. Mỗi lệnh tự chờ phần tử tối đa 5 giây; ứng dụng chậm hơn thì thêm `timeout:` (mili giây), vd. `expect(route: '/orders', timeout: 15000)` chờ sang màn hình đơn hàng tối đa 15 giây.

Các lệnh khác (quay lại, nhấn giữ, vuốt, kiểm phần tử biến mất…) và mọi tùy chọn: [Danh sách lệnh](references/scripts.md#5-danh-sách-lệnh).

## 4. Chạy và đọc kết quả

Để chạy thử ngay mà không cần lập trình viên build lại ứng dụng, bạn chép kịch bản từ Editor dán vào ứng dụng:

1. Trong Editor, bấm **JSON** ở góc trên bên phải rồi bấm **Copy**.
2. Trên ứng dụng, chạm nút **BIST**, chạm **⚙** ở góc trên bên phải bảng, rồi chạm dòng đầu **BIST v…**. Danh sách nguồn kịch bản mở ra, ban đầu chỉ có **In the app (default)** (kịch bản có sẵn trong ứng dụng):

   <img src="../images/bist_sources.png" alt="Danh sách nguồn kịch bản trong Cài đặt" width="220">

3. Chạm **+ Add**. Điền **Name** (vd. `Bài học`), dán vào ô **URL or script JSON**, để nguyên dấu tick **Use it now**, chạm **Save**. Kịch bản có lỗi thì hộp báo chữ đỏ và chưa lưu:

   <img src="../images/bist_add.png" alt="Thêm nguồn kịch bản: Name, URL or script JSON, Use it now" width="220">

4. Chạm **‹** hai lần để về bảng BIST. Ở mục **Test script**, mở **Demo** → **Screens** → **Đăng nhập** rồi chạm **▶** trên dòng **Bỏ trống mật khẩu**.
5. Hộp thoại hiện bài sẽ chạy. Giữ tick **Screenshot on failure** (chụp màn hình khi lỗi), chạm **Run**:

   <img src="../images/bist_run.png" alt="Hộp thoại chạy: Screenshot on failure, Cancel, Run" width="220">

6. Bảng BIST tự đóng, ứng dụng tự gõ, tự nhấn; đừng chạm màn hình khi đang chạy. Chạy xong, chạm lại nút **BIST**: mục **Test result** có một dòng cho lần chạy vừa rồi với số bài đạt, lỗi, bỏ qua và thời gian. Chạm dòng đó để xem từng bài, chạm một bài để xem từng bước.

Lần chạy này có 1 bài đạt. Thử đổi dòng cuối thành `expect('Wrong password.'),`, chép và chạy lại: bài báo lỗi ở bước cuối, kèm ảnh chụp màn hình đang hiện **Please enter your username and password.** Vậy là bạn đã thấy cả hai trường hợp đạt và lỗi; nhớ sửa lại như cũ.

Sửa kịch bản xong phải chép JSON và **Save** nguồn lại thì ứng dụng mới chạy bản mới. Khi lập trình viên đã đưa kịch bản vào sẵn trong ứng dụng (**In the app (default)**), bạn bỏ qua bước 1–3.

## 5. Khi bài kiểm thử thất bại

Bài lỗi chưa chắc ứng dụng có lỗi. Mở bài lỗi trong **Test result**, đọc bước lỗi, thông báo lỗi và ảnh chụp, rồi đối chiếu:

| Thông báo, hiện tượng | Thường do | Cách sửa |
|---|---|---|
| Không tìm thấy phần tử | Chữ trong lệnh khác chữ trên màn hình (hoa thường, dấu chấm, ngôn ngữ) | Sửa chữ cho giống hệt, hoặc tìm theo mã nhận diện |
| Tìm thấy nhiều phần tử | Chữ xuất hiện ở nhiều chỗ | Thêm `type:`, hoặc `inside: '<chữ của dòng chứa nó>'` |
| Hết thời gian chờ | Ứng dụng, máy chủ chậm | Tăng `timeout:` |
| Ảnh chụp ở màn hình khác | Bài trước để lại màn hình khác | Thêm `nav(…)` ở đầu bài |
| Màn hình đúng mà kết quả sai | **Có thể là lỗi ứng dụng** | Làm lại bằng tay cho chắc, rồi báo lỗi kèm tên bài, bước lỗi, ảnh chụp, phiên bản ứng dụng (ở thanh tiêu đề bảng BIST) |

Có bản ứng dụng mới thì trước khi chạy cả kịch bản, mở màn hình cần kiểm, mở bảng BIST, chạm **Check scripts** để xem bước nào không còn thấy phần tử trên màn hình đó.

---

Tiếp theo: [Bài 2. Tổ chức kịch bản](02_organizing_scripts.md).

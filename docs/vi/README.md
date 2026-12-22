# flutter_bist

[English](../../README.md) · *Tiếng Việt* &emsp;&emsp;&emsp;&emsp; **Tổng quan** &emsp; [Kịch bản](references/scripts.md) &emsp; [Tập lệnh](references/commands.md) &emsp; [Cài đặt](references/install.md) &emsp; [MCP](references/mcp.md)  

**BIST** (**B**uilt-**I**n **S**elf-**T**est - Tự kiểm thử tích hợp sẵn): Kịch bản kiểm thử chạy *ngay bên trong* ứng dụng – trên thiết bị
thật, môi trường Debug/Profile/Release. Thao tác và kiểm tra nội dung trên màn hình từ đầu tới cuối (E2E) như người dùng.

- **Chạy ở bất cứ đâu**: Kịch bản kiểm thử chạy ngay bên trong app, nạp kịch bản dễ dàng, không cần framework, không cần cắm máy tính. 
- **Thao tác thật**: Nhập chuỗi bằng bàn phím, chạm, vuốt, cuộn, kiểm định dạng ô nhập và dữ liệu hoạt động y như với người dùng.
- **Kịch bản**: Viết bằng **BIST Editor** - một tệp HTML, chỉ cần tải về và mở trên trình duyệt, hoặc mở trong VS Code. Kịch bản là tệp `.bist` viết bằng Dart rút gọn (chỉ gọi lệnh, không biến, không vòng lặp), được kiểm ngay khi gõ và lưu ra JSON cho ứng dụng nạp, nên vẫn có thể soạn bằng bất kỳ ngôn ngữ lập trình nào mà bạn quen thuộc.
- **BistProvider**: Định nghĩa các phương thức nối: router, HTTP, log, máy chủ, widget riêng để dùng với mọi ứng dụng, thư viện mở rộng.
- **Hỗ trợ AI Agent**: MCP Server trong ứng dụng và MCP Bridge trên máy tính cho phép các Agent viết và chạy kịch bản hiệu quả và tối ưu.

## Tài liệu

| Tài liệu | Dành cho | Nội dung |
|---|---|---|
| **Tổng quan** (trang này) | Mọi người | BIST là gì, bắt đầu nhanh trong 4 bước, chạy kịch bản và đọc kết quả trên ứng dụng |
| [Bài 1. Bắt đầu](01_getting_started.md) | Kiểm thử viên mới | Kịch bản kiểm thử là gì; mở BIST Editor và ứng dụng; viết bài kiểm thử đầu tiên và hiểu từng lệnh; chạy, đọc kết quả, xử lý khi bài thất bại |
| [Bài 2. Tổ chức kịch bản](02_organizing_scripts.md) | Kiểm thử viên | Bổ sung dần kịch bản đăng nhập của Bài 1: nhóm kịch bản và nhóm theo trình tự, gọi lại bài kiểm thử, dữ liệu dùng chung, kiểm tra và chuẩn bị trước, dọn dẹp sau |
| [Bài 3. Quản lý kịch bản và thói quen tốt](03_managing_scripts.md) | Kiểm thử viên | Lưu, đưa vào ứng dụng, chia sẻ, nhiều tệp, mười thói quen tốt, lỗi thường gặp |
| [Kịch bản](references/scripts.md) | Kiểm thử viên, lập trình viên | Kịch bản gồm những gì, cách tìm phần tử trên màn, BIST Editor, TypeScript và Dart |
| [Tập lệnh](references/commands.md) | Người viết kịch bản | Mọi lệnh và tùy chọn (`tap`, `input`, `expect`, `snapshot`, `toggle`, `mockApi`…) |
| [Cài đặt](references/install.md) | Lập trình viên | Tích hợp và cấu hình BIST trong ứng dụng: nút BIST cho kiểm thử viên, nguồn kịch bản, `BistProvider` |
| [MCP](references/mcp.md) | Lập trình viên, AI Agent | MCP Server trong ứng dụng, MCP Bridge trên máy tính, danh sách công cụ |
| [Kho ca kiểm thử](testcase/README.md) | Kiểm thử viên, lập trình viên | 1.506 ca tổng quát cho web và ứng dụng theo 8 khía cạnh, bộ kiểm cho 15 thành phần giao diện; ghi mã ca vào `tags` của kịch bản |

Kiểm thử viên chưa dùng BIST: học Bài 1, 2, 3 theo thứ tự, đọc đến đâu làm thử đến đó trên ứng dụng demo, không cần biết lập trình. Chữ in đậm trong bài là chữ đúng như trên BIST Editor và bảng BIST. Mọi kịch bản ví dụ của bài học nằm ở [`examples/`](examples) và được chạy thử trên ứng dụng demo mỗi lần mã nguồn thay đổi. Tài liệu trong [`references/`](references) là tài liệu kỹ thuật, tra khi cần đủ mọi lệnh và tùy chọn.

## Bắt đầu nhanh

### Bước 1. Cài đặt

Tải flutter_bist về máy – cần cho editor và dòng lệnh:

```bash
git clone https://github.com/tatthangnt2/flutter_bist.git
```

Ứng dụng cần kiểm phải có sẵn BIST (lập trình viên thêm một lần: [Bước 4](#bước-4-cấu-hình-và-tích-hợp)). Muốn thử BIST mà
chưa có ứng dụng riêng, chạy bản demo trong [`example/`](../../example): một màn đăng nhập và một danh sách đơn hàng, kèm kịch bản
kiểm thử chúng (`cd example && flutter run`, hoặc `flutter test` để chạy kịch bản trong một bài test).

### Bước 2. Viết kịch bản

Mở `bin/editor.html` trong thư mục vừa tải bằng Chrome hoặc Edge (bấm đúp). Tạo một kịch bản (ghi kịch bản dành cho ứng dụng nào), thêm một bài kiểm thử, rồi viết
các bước – editor gợi ý lệnh và báo lỗi ngay khi gõ. Mọi lệnh: [Tập lệnh](references/commands.md); thêm về kịch bản:
[Kịch bản](references/scripts.md).

Ví dụ ngắn – đăng nhập với ô trống và kiểm tra thông báo lỗi:

```dart
main() => script('Login', id: 'login', locale: 'en', appIds: {'android:com.example.app': '1.0.0'}, units: [
  test('Missing fields', steps: [
    nav('/login'),
    input('', id: 'login-user'),
    input('', id: 'login-pass'),
    tap(id: 'login-submit'),
    expect('Please enter your username and password.'),
  ]),
]);
```

Lưu thành tệp `.bist`, rồi chọn **Save JSON for the app…** để có tệp cho `assets/bist/` của ứng dụng (hoặc `node bin/bist.mjs <thư mục> <app>/assets/bist`), hoặc dùng **View JSON for the app** để sao chép JSON rồi dán vào ứng dụng (Bước 3).

<img src="../images/bist_editor.png" alt="BIST Editor: cây bộ kiểm thử bên trái, mã .bist bên phải (cả kịch bản khi chọn kịch bản) và phần phân tích bên dưới" width="800">

### Bước 3. Chạy trên ứng dụng

<p>
  <img src="../images/bist_board.png" alt="Bảng BIST: Test data, Test script, Test result" width="200">
  <img src="../images/bist_sources.png" alt="Nguồn kịch bản trong Cài đặt" width="200">
  <img src="../images/bist_add.png" alt="Thêm nguồn kịch bản: tên và URL hoặc JSON kịch bản" width="200">
  <img src="../images/bist_run.png" alt="Hộp thoại chạy: những gì sẽ chạy, cài đặt lần chạy (Sign in as), Screenshot on failure, Cancel / Run" width="200">
</p>

Chữ dưới đây là chữ trên ứng dụng; trong ngoặc là chữ khi ứng dụng dùng tiếng Việt (`BistLocalizationVi`).

**Đưa kịch bản vào ứng dụng.** Kịch bản đã có sẵn trong `assets/bist/` của ứng dụng thì bỏ qua phần này.

1. Trong BIST Editor, bấm **JSON** ở góc trên bên phải rồi bấm **Copy**. Nếu tệp JSON đã nằm trên web thì sao chép URL của nó.
2. Mở ứng dụng, chạm nút nổi **BIST** (kéo được đi chỗ khác). Bảng BIST mở ra.
3. Chạm **⚙** (Cài đặt) ở góc trên bên phải của bảng.
4. Chạm dòng đầu tiên, **BIST v…**; dòng chữ nhỏ bên dưới ghi nguồn kịch bản đang dùng. Danh sách nguồn mở ra, ban đầu
   chỉ có **In the app (default)** (Trong app (mặc định)), tức kịch bản có sẵn trong ứng dụng.
5. Chạm **+ Add** (Thêm) ở dưới cùng.
6. Điền **Name** (Tên), dán JSON hoặc URL vào ô **URL or script JSON** (URL hoặc JSON kịch bản), để nguyên dấu tick
   **Use it now** (Dùng ngay), rồi chạm **Save** (Lưu). Nếu kịch bản có lỗi, lỗi hiện chữ đỏ ngay trong hộp và chưa lưu gì.
7. Nguồn mới có dấu ✓ xanh là đang được dùng. Chạm **‹** hai lần để về bảng BIST.

Muốn đổi nguồn, chạm **SET** ở nguồn khác trong danh sách đó; giữ lâu nguồn đã thêm để xoá. Ứng dụng nhớ các nguồn này, và
nguồn URL vẫn dùng được khi mất mạng nhờ bản đã lưu.

**Chạy và xem kết quả.**

1. Ở mục **Test script** (Kịch bản), chạm **▶** trên dòng muốn chạy: cả kịch bản, một bộ hoặc một bài. **▶** ở tiêu đề
   mục thì chạy tất cả.
2. Hộp thoại hiện những gì sẽ chạy. Chọn cài đặt lần chạy nếu kịch bản có (tài khoản nào, ngôn ngữ nào…), giữ hoặc bỏ
   **Screenshot on failure** (Chụp màn hình khi lỗi), rồi chạm **Run** (Chạy). **Cancel** (Huỷ) thì không chạy gì.
3. Bảng BIST tự đóng để các bước chạy trên màn hình thật. Khi một bước cần bạn trả lời (`confirm` hoặc `ask`), hộp thoại
   hiện lên.
4. Chạy xong, chạm lại nút **BIST**. Mục **Test result** (Kết quả) có một dòng cho lần chạy: đạt, lỗi, bỏ qua và thời gian.
   Chạm dòng đó để xem từng bài, chạm một bài để xem từng bước, lỗi và ảnh chụp bước lỗi.

**Những phần khác của bảng:**

- Thanh tiêu đề ghi phiên bản `flutter_bist`, nguồn kịch bản đang dùng và máy chủ. Chạm **‹**, hoặc vùng phía trên hay
  phía dưới bảng, để đóng.
- ☑ **Check scripts** (Kiểm kịch bản) liệt kê các bước mà phần tử không có trên màn hiện tại, hữu ích khi có bản build mới.
- **Test data** (Dữ liệu thử) dành cho dữ liệu, tệp đi kèm kịch bản, sẽ có sau.
- Cài đặt còn có các công tắc lập trình viên thêm cho tính năng đang thử.

Mỗi lần chạy cũng được in ra console thành các dòng `BIST|{...}` và lưu vào thư mục kết quả trên thiết bị, để lập trình
viên hoặc AI Agent đọc lại ([Cài đặt, bước 6](references/install.md#6-chạy-từ-dòng-lệnh-hoặc-ai-agent)).

### Bước 4. Cấu hình và tích hợp

Lập trình viên thêm BIST vào ứng dụng một lần:

```yaml
dependencies:
  flutter_bist:
    git:
      url: https://github.com/tatthangnt2/flutter_bist.git
      ref: main
flutter:
  assets:
    - assets/bist/
```

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Bist.init(scriptAssets: 'assets/bist/'); // thêm showBistOverlay: true cho bản Release gửi kiểm thử viên
  runApp(MaterialApp(
    navigatorObservers: [Bist.navigatorObserver],
    builder: BistView.overlay, // nút BIST nổi (mặc định ở bản debug / profile)
    routes: {...},
  ));
}
```

Nút hiện ở bản debug và profile; bản Release cho kiểm thử viên hiện nút khi có `showBistOverlay: true` hoặc
`--dart-define=SHOW_BIST_OVERLAY=true`. Không đưa nút vào bản phát hành lên store. Muốn nối router, HTTP client, tài
khoản kiểm thử và widget riêng thì kế thừa `BistProvider`. Hướng dẫn đầy đủ: [Cài đặt BIST](references/install.md).

Để AI Agent kiểm thử ứng dụng, bật MCP Server trong ứng dụng (`--dart-define=BIST_MCP_PORT=7357`) và thêm MCP Bridge vào
AI Agent (`claude mcp add bist -- dart run flutter_bist:bist_mcp`): [MCP](references/mcp.md).

## Giới hạn

BIST điều khiển những gì Flutter vẽ. Hộp thoại của hệ điều hành (quyền, bộ chọn tệp – trừ tệp xếp sẵn bằng `pickFile`),
WebView, bản đồ, camera và các platform view khác không điều khiển được (MCP Bridge cấp quyền và đọc hộp thoại hệ thống
giúp AI Agent). BIST không thay unit test; BIST lo các luồng đầu cuối mà kiểm thử viên lặp lại ở mỗi bản build.

## Cấu trúc repo

| Đường dẫn | |
|---|---|
| `lib/flutter_bist.dart` | Thư viện công khai duy nhất: mọi thứ bên dưới đều được export từ đây |
| `lib/src/bist.dart` | `Bist` (bộ chạy, nguồn kịch bản), `BistSource` |
| `lib/src/unit.dart` | Cây kịch bản: `BistUnit` / `BistCase` / `BistSuite` / `BistSequence`, kiểm tra hợp lệ |
| `lib/src/script.dart` | Gốc kịch bản `BistScript` (ứng dụng, thông tin xuất bản, `data`, `settings`, unit `pre` / `after`), `BistSetting`, chuyển định dạng cũ – là `part` của `unit.dart` |
| `lib/src/action.dart` | Lệnh kịch bản: `BistAction`, các class `<Command>BistAction` và tên lệnh (`tap`, `input`, …) – là `part` của `unit.dart` |
| `lib/src/provider.dart` | `BistProvider`, `BistToggle`, `BistNavigatorObserver` |
| `lib/src/bist_view.dart` | `BistView`, `BistView.overlay`, `BistView.units` / `BistView.results`, `BistView.theme`, `BistSettingItem` |
| `lib/src/localizations.dart` | `BistLocalizations` (chữ của `BistView`), `BistLocalizationVi`, `BistLocalizationsDelegate` |
| `lib/src/mcp.dart` | MCP Server bên trong ứng dụng (`BistMcpServer`) |
| `icon/logo.svg`, `icon/icon.svg` | Logo BIST (680 × 304) và biểu tượng (128 × 128); `BistLogo` / `BistIcon` vẽ giống hệt trong Flutter |
| `tools/editor/` | Mã nguồn editor và thư viện TS: `editor.html`, `bist.ts`. `npm run build` ghi ra `bin/` |
| `bin/` | Editor đã build (`editor.html`), dòng lệnh (`bist.mjs`), kiểu (`bist.d.ts`) – có trong git, CI kiểm khớp với mã nguồn |
| `bin/bist_mcp.dart` | MCP Bridge cho AI Agent (stdio → MCP Server của ứng dụng), kèm các công cụ `device_*` |
| `skills/bist-mcp/` | Skill cho AI Agent: kiểm thử ứng dụng qua cầu nối |
| `docs/` | Tài liệu (tiếng Anh); `docs/vi/` bản tiếng Việt; `docs/images/` ảnh chụp |
| `example/` | Ứng dụng và kịch bản demo; `example/bist/` kiểm chính BIST Editor (`npm run test:ui` trong `tools/editor`) |

Các nhánh: `main` là mã đã phát hành (ứng dụng lấy bằng `ref: main`), `develop` là phần đang làm cho bản sau.

- Việc mới: tách nhánh từ `develop`, mở pull request vào `develop`, chọn **Squash and merge**.
- Phát hành: mở pull request `develop` → `main`, chọn **Create a merge commit**, rồi đưa `main` về `develop` cũng bằng cách đó.
- Sửa gấp: tách nhánh `hotfix/*` từ `main`, mở pull request vào `main`, chọn **Create a merge commit**, rồi đưa `main` về `develop`.

## Giấy phép

MIT – xem [LICENSE](../../LICENSE).

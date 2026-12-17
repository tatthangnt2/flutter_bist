# flutter_bist

[English](README.md) · *Tiếng Việt* &emsp;&emsp;&emsp;&emsp; **Tổng quan** &emsp; [Kịch bản](docs/vi/scripts.md) &emsp; [Tập lệnh](docs/vi/commands.md) &emsp; [Cài đặt](docs/vi/install.md) &emsp; [MCP](docs/vi/mcp.md)  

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
| [Kịch bản](docs/vi/scripts.md) | Kiểm thử viên, lập trình viên | Kịch bản gồm những gì, cách tìm phần tử trên màn, BIST Editor, TypeScript và Dart |
| [Tập lệnh](docs/vi/commands.md) | Người viết kịch bản | Mọi lệnh và tùy chọn (`tap`, `input`, `expect`, `snapshot`, `toggle`, `mockApi`…) |
| [Cài đặt](docs/vi/install.md) | Lập trình viên | Tích hợp và cấu hình BIST trong ứng dụng: nút BIST cho kiểm thử viên, nguồn kịch bản, `BistProvider` |
| [MCP](docs/vi/mcp.md) | Lập trình viên, AI Agent | MCP Server trong ứng dụng, MCP Bridge trên máy tính, danh sách công cụ |
| [Kho ca kiểm thử](docs/vi/testcase/README.md) | Kiểm thử viên, lập trình viên | 1.413 ca tổng quát cho web và ứng dụng theo 8 khía cạnh, bộ kiểm cho 15 thành phần giao diện; ghi mã ca vào `tags` của kịch bản |

## Bắt đầu nhanh

### Bước 1. Cài đặt

Tải flutter_bist về máy – cần cho editor và dòng lệnh:

```bash
git clone https://github.com/tatthangnt2/flutter_bist.git
```

Ứng dụng cần kiểm phải có sẵn BIST (lập trình viên thêm một lần: [Bước 4](#bước-4-cấu-hình-và-tích-hợp)). Muốn thử BIST mà
chưa có ứng dụng riêng, chạy bản demo trong [`example/`](example): một màn đăng nhập và một danh sách đơn hàng, kèm kịch bản
kiểm thử chúng (`cd example && flutter run`, hoặc `flutter test` để chạy kịch bản trong một bài test).

### Bước 2. Viết kịch bản

Mở `bin/editor.html` trong thư mục vừa tải bằng Chrome hoặc Edge (bấm đúp). Tạo một kịch bản (ghi kịch bản dành cho ứng dụng nào), thêm một bài kiểm thử, rồi viết
các bước – editor gợi ý lệnh và báo lỗi ngay khi gõ. Mọi lệnh: [Tập lệnh](docs/vi/commands.md); thêm về kịch bản:
[Kịch bản](docs/vi/scripts.md).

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

<img src="docs/images/bist-editor.png" alt="BIST Editor: cây bộ kiểm thử bên trái, mã .bist bên phải (cả kịch bản khi chọn kịch bản) và phần phân tích bên dưới" width="800">

### Bước 3. Chạy trên ứng dụng

Mở ứng dụng và chạm nút tròn **BIST** (kéo được đi chỗ khác). Bảng BIST mở ra trên ứng dụng:

<p>
  <img src="docs/images/bist-board.png" alt="Bảng BIST: Test data, Test script, Test result" width="200">
  <img src="docs/images/bist-sources.png" alt="Nguồn kịch bản trong Cài đặt" width="200">
  <img src="docs/images/bist-add.png" alt="Thêm nguồn kịch bản: tên và URL hoặc JSON kịch bản" width="200">
  <img src="docs/images/bist-run.png" alt="Hộp thoại chạy: những gì sẽ chạy, cài đặt lần chạy (Sign in as), Screenshot on failure, Cancel / Run" width="200">
</p>

- **Thanh tiêu đề** ghi phiên bản BIST, nguồn kịch bản đang dùng và máy chủ. ‹ đóng bảng; chạm vào vùng phía trên hoặc
  phía dưới bảng cũng đóng. Bên dưới là ba mục, chạm tiêu đề để mở / gập (chữ tiếng Việt với `BistLocalizationVi`:
  Dữ liệu thử, Kịch bản, Kết quả):
- **Test data** – dữ liệu, tệp đi kèm kịch bản (sẽ có sau); gập khi chưa có gì.
- **Test script** liệt kê kịch bản đã nạp dạng cây, mỗi kịch bản kèm phiên bản ứng dụng nó viết cho và người xuất bản. Muốn
  chạy, chạm **▶** trên một dòng (kịch bản, bộ hoặc bài), chạm một bài, giữ lâu một dòng, hoặc chạm **▶** ở tiêu đề
  Test script để chạy tất cả. Luôn hiện hộp thoại trước: những gì sẽ chạy, **cài đặt lần chạy** của kịch bản nếu có (tài
  khoản nào, ngôn ngữ nào…), chụp màn hình khi lỗi, bỏ qua bài cần kiểm thử viên – chỉ khi chạm **Run** mới chạy
  (**Cancel** thì không chạy gì). ☑ **Check scripts** liệt kê các bước mà phần tử không có trên màn hiện tại – hữu ích
  khi có bản build mới.
- **Test result** mỗi lần chạy một dòng, kèm cây kết quả: đạt, lỗi, bỏ qua, "cần kiểm thử viên", thời gian và lỗi của từng
  bài. Chạm một bài để xem thư mục và log (mỗi bước một dòng, lỗi, log lỗi của ứng dụng, ảnh chụp bước lỗi). Khi một bước
  cần bạn – `confirm` hoặc `ask` – hộp thoại hiện lên để bạn trả lời.
- **⚙ Cài đặt** chọn nơi lấy kịch bản: **In the app (default)** – kịch bản có sẵn trong ứng dụng – hoặc nguồn bạn thêm.
  Chạm **Add**, đặt tên và dán URL (`https://…/scripts.bist`) hoặc JSON kịch bản từ editor, rồi **Save** ("Use it now" để
  dùng ngay). **SET** để chuyển giữa các nguồn; giữ lâu nguồn đã thêm để xoá. Ứng dụng nhớ các nguồn của bạn, URL vẫn
  dùng được khi mất mạng nhờ bản đã lưu. Cài đặt còn hiện các **công tắc tính năng thử** – công tắc lập trình viên thêm
  cho tính năng đang thử.

Mỗi lần chạy cũng được in ra console thành các dòng `BIST|{...}` và lưu vào thư mục kết quả trên thiết bị, để lập trình
viên hoặc AI Agent đọc lại ([Cài đặt, bước 6](docs/vi/install.md#6-chạy-từ-dòng-lệnh-hoặc-ai-agent)).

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
khoản kiểm thử và widget riêng thì kế thừa `BistProvider`. Hướng dẫn đầy đủ: [Cài đặt BIST](docs/vi/install.md).

Để AI Agent kiểm thử ứng dụng, bật MCP Server trong ứng dụng (`--dart-define=BIST_MCP_PORT=7357`) và thêm MCP Bridge vào
AI Agent (`claude mcp add bist -- dart run flutter_bist:bist_mcp`): [MCP](docs/vi/mcp.md).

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

MIT – xem [LICENSE](LICENSE).

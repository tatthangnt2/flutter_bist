# flutter_bist

[English](README.md) · Tiếng Việt

**Bộ công cụ tự kiểm thử tích hợp sẵn cho ứng dụng Flutter.**

Các kịch bản kiểm thử chạy *ngay bên trong* ứng dụng – trên điện thoại thật, trong bản Release, trước mặt người kiểm thử – và tương tác với giao diện như một ngón tay người dùng: chạm, nhập liệu, cuộn, kiểm tra nội dung hiển thị trên màn hình, giả lập lỗi API, yêu cầu người kiểm thử xác nhận những điều chỉ con người mới có thể đánh giá.

- **Chạy ở bất cứ đâu ứng dụng có thể chạy.** Không cần `flutter_driver`, không cần bộ công cụ kiểm thử riêng, không cần máy tính kết nối với thiết bị. Đóng gói các kịch bản cùng bản ứng dụng dành cho kiểm thử viên; họ (hoặc AI Agent đọc kết quả từ console) có thể chạy kịch bản thông qua một bảng điều khiển nổi.
- **Tương tác đầu vào thực tế.** Các thao tác chạm đi qua `GestureBinding.handlePointerEvent`, dữ liệu nhập đi qua luồng xử lý bàn phím. Vì vậy, các nút bị che khuất, nút bị vô hiệu hóa, bộ định dạng đầu vào và cơ chế kiểm tra dữ liệu đều hoạt động chính xác như khi người dùng thao tác.
- **Kịch bản là dữ liệu.** Một kịch bản là JSON (`.bist`), không phải mã nguồn thực thi – ứng dụng không bao giờ chạy mã được tải xuống. Có thể viết kịch bản bằng **BIST Editor** (một file HTML duy nhất, mở bằng cách nhấp đúp), TypeScript / JavaScript hoặc Dart.
- **Hoạt động với mọi ứng dụng, có thể mở rộng cho mọi thư viện.** `BistProvider` mặc định hoạt động với Flutter thuần (`Navigator`, các widget Material / Cupertino). Chỉ cần ghi đè một số phương thức để tích hợp router, HTTP client, hệ thống log, máy chủ hoặc widget tùy chỉnh.

| | flutter_test / integration_test | flutter_bist |
|---|---|---|
| Môi trường chạy | Máy tính / CI, bản Debug hoặc Profile | Bên trong ứng dụng, mọi bản build, mọi thiết bị |
| Người thực thi | Lập trình viên, CI | Lập trình viên, kiểm thử viên, AI Agent |
| Kịch bản | Mã Dart được biên dịch vào bài kiểm thử | Dữ liệu JSON được nạp khi chạy |
| Dữ liệu backend thực tế | Thường được giả lập | Máy chủ thực (từ chối các thao tác ghi trên môi trường Production), hoặc `mockApi` |
| Kiểm tra bởi con người | – | Hộp thoại `confirm` / `ask` |

## Cài đặt

```yaml
dependencies:
  flutter_bist:
    git:
      url: https://github.com/tatthangnt2/flutter_bist.git
      ref: main
```

## Bắt đầu nhanh

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // BistProvider mặc định (ứng dụng Flutter thuần); tải assets/bist/*.bist / *.json;
  // chạy các kịch bản `flutter run --dart-define=BIST_RUN_IDS=<id>` sau khi ứng dụng sẵn sàng (dartDefine: false để tắt)
  await Bist.init(scriptAssets: 'assets/bist/');

  runApp(MaterialApp(
    navigatorObservers: [Bist.navigatorObserver], // Theo dõi route cho nav / back / route:
    builder: BistView.overlay, // Nút nổi "BIST" → kịch bản và kết quả (bản Debug / Profile)
    routes: {...},
  ));
}
```

Thêm các kịch bản vào assets (`flutter: assets: [assets/bist/]`), chạy ứng dụng, nhấn **BIST**, sau đó nhấn **▶** tại kịch bản muốn chạy.
Bản build cho tester muốn hiện nút cả ở bản Release: `Bist.init(scriptAssets: 'assets/bist/', showBistOverlay: true)` hoặc `flutter build … --dart-define=SHOW_BIST_OVERLAY=true` (không đặt thì như cũ: chỉ bản Debug / Profile). Trong bảng, ⚙ Cài đặt có danh sách nguồn kịch bản giống danh sách server của TLT (trong app; thêm bằng nút Add với một ô nhập URL hoặc JSON kịch bản, SET một nguồn; nhớ qua các lần mở). Giao diện BIST dùng theme sáng riêng (`BistView.theme`), không theo theme của ứng dụng và công tắc tính năng thử của ứng dụng (`BistProvider.toggles`).

Xem [ `example/`](example) – ứng dụng mẫu gồm màn hình đăng nhập và danh sách đơn hàng, kèm kịch bản kiểm thử các chức năng này (`cd example && flutter test` để chạy kiểm thử).

## Viết kịch bản

Một kịch bản có cấu trúc dạng cây:

- **`BistSuite`**: Tập hợp các bài kiểm thử độc lập; các phần tử con chạy độc lập với nhau. `pre` / `after` được thực hiện trước / sau mỗi phần tử con.
- **`BistSequence`**: Chuỗi các bài kiểm thử; các phần tử con chạy tuần tự và dừng ngay khi có lỗi đầu tiên.
- **`BistCase`**: Một bài kiểm thử, bao gồm danh sách các bước thực hiện.

```ts
import { BistSuite, BistCase, WidgetType, expect, input, tap, tc, printJson } from 'flutter_bist';

const login = (user: string, pass: string) => [
  input(user, { text: 'Username' }),
  input(pass, { text: 'Password' }),
  tap({ text: 'SIGN IN', type: WidgetType.button }),
];

printJson(BistSuite({ id: 'login', name: 'Login', units: [
  BistCase({ name: 'Missing fields', steps: [...login('', ''), expect({ text: 'Please enter your username and password.' })] }),
  BistCase({ id: 'login.admin', name: 'Admin', steps: [...login(tc('Admin', 'userName'), tc('Admin', 'password')), expect({ route: '/home', timeout: 15000 })] }),
] }));
```

Có ba cách viết kịch bản – tất cả đều tạo ra cùng một định dạng JSON (`schema: 4`):

1. **BIST Editor** – [`bin/editor.html`](bin/editor.html). Tải file về và nhấp đúp để mở bằng Chrome / Edge. Giao diện gồm:
   - Cây các bộ kiểm thử và bài kiểm thử ở bên trái.
   - Các bước thực hiện ở giữa (gợi ý hoàn thành, chữ ký hàm, lỗi từ TypeScript Language Service).
   - Thuộc tính ở bên phải.
   - Tìm kiếm / thay thế, tìm kiếm trong toàn bộ dự án, hoàn tác / làm lại.
   - Trợ lý AI tùy chọn (Gemini, OpenRouter, Claude, ChatGPT, Ollama, bất kỳ máy chủ tương thích OpenAI nào hoặc WebLLM chạy ngay trên trình duyệt).

   Kết quả được lưu thành file `.bist`: JSON đã được tối giản hóa để ứng dụng nạp và thực thi.

2. **File TypeScript / JavaScript** – `node bin/bist.mjs <scripts dir> <JSON dir>` thực hiện kiểm tra kiểu dữ liệu cho tất cả file `<id>.ts`, chạy các file này và xuất ra `<id>.json`. (Cần chạy `npm install` một lần trong `tools/editor` để cài package `typescript`).

   VS Code hỗ trợ gợi ý mã ngay sau khi cấu hình. Một file `tsconfig.json` trỏ đến `bin/bist.d.ts` sẽ được tự động tạo.

3. **Dart** – `import 'package:flutter_bist/flutter_bist.dart';` cung cấp các hàm khởi tạo tương tự. Trong file kiểm thử, sử dụng `hide expect` để tránh trùng tên với `expect` của `flutter_test`. Gọi `script.printJson()` để in ra JSON.

**Tìm kiếm widget:**

Có thể xác định widget thông qua các thuộc tính:

- `text`: Văn bản hiển thị, nhãn / gợi ý của ô nhập liệu, tooltip, nhãn semantics.
- `id`: `ValueKey` của widget.
- `type`: Loại widget (`button`, `input`, `text`, `image`).
- `icon`: Tên Material icon hoặc tên file biểu tượng ảnh / SVG. Ví dụ: `ic_save.svg` → `save`.
- `route`: Route hiện tại.
- `inside`: Widget cha chứa một nội dung nhất định, ví dụ một card / row chứa văn bản.
- `match`: Cách so khớp (`exact`, `contains`, `regex`).

Một widget phải khớp với **tất cả** thuộc tính được cung cấp. BIST sẽ tự động chờ, cuộn màn hình và đóng bàn phím trong quá trình tìm kiếm widget.

Danh sách đầy đủ các lệnh: [docs/vi/commands.vi.md](docs/vi/commands.vi.md).

## Tích hợp ứng dụng: `BistProvider`

Chỉ cần một class, mọi phương thức đều có triển khai mặc định. Chỉ ghi đè những phương thức thực sự cần thiết:

```dart
class MyBistProvider extends BistProvider {
  @override
  String? get currentRoute => router.location; // go_router, beamer, …

  @override
  Future<void> go(String path) async => router.go(path);

  @override
  bool get isProduction => Env.server == Server.production; // Kịch bản có `writes: true` sẽ bị từ chối chạy

  @override
  String? testData(String group, String field) => testAccounts[group]?[field]; // {{tc:Admin.password}}

  @override
  void attachNetwork(BistNetworkHook hook) => dio.interceptors.insert(0, BistDioInterceptor(hook)); // mockApi / offline (interceptor: docs/vi/provider.vi.md)

  @override
  List<String?>? textsOf(Widget w) => w is MyButton ? [w.label] : null; // Widget tùy chỉnh
}

await Bist.init(provider: MyBistProvider(), scriptAssets: 'assets/bist/');
```

Giải thích chức năng của từng nhóm phương thức và cách viết network adapter: [docs/vi/provider.vi.md](docs/vi/provider.vi.md).

## Kết quả kiểm thử

- **Bảng điều khiển (Panel):** Mỗi lần chạy hiển thị một dòng, kèm cây kết quả (`BistResult`: một cây cho mỗi lần chạy, có cấu trúc tương ứng với kịch bản – trạng thái, thời gian thực hiện và lỗi của từng bài kiểm thử). Nhấn vào một bài kiểm thử để mở thư mục kết quả và các file log.

- **Console:** Mỗi bước đều in ra một dòng JSON có định dạng `BIST|{...}`. Có thể xem bằng `adb logcat -d | grep "BIST|"` hoặc trong kết quả lệnh `flutter run`.

  Nhờ đó, AI Agent có thể chạy kịch bản bằng `--dart-define=BIST_RUN_IDS=<id>` và đọc kết quả trực tiếp mà không cần ảnh chụp màn hình.

- **MCP:** Gọi `Bist.instance.serveMcp()` hoặc sử dụng `--dart-define=BIST_MCP_PORT=7357` để khởi chạy MCP server bên trong ứng dụng.

  Một AI Agent (ví dụ: `claude mcp add bist -- dart run flutter_bist:bist_mcp` – một cầu nối đồng thời thực hiện `adb forward`) có thể:
  - Liệt kê và chạy các kịch bản.
  - Chạy các bước kiểm thử do chính AI Agent viết.
  - Đọc kết quả, log và ảnh chụp màn hình.

  - Đọc nội dung màn hình dưới dạng văn bản (`snapshot`), đọc log lỗi của ứng dụng (`logs`).

  Tất cả đều thực hiện được trên thiết bị thật và trong bản Release. Xem thêm: [docs/vi/mcp.vi.md](docs/vi/mcp.vi.md).

  Cầu nối còn cấp quyền hệ thống, mở deep link và đọc chữ trên hộp thoại của hệ thống (OCR): [docs/vi/bridge.vi.md](docs/vi/bridge.vi.md). Skill cho AI Agent: [skills/bist-mcp](skills/bist-mcp/SKILL.vi.md).

- **Thư mục kết quả:** Mỗi lần chạy được lưu tại `BistProvider.tempDir()/bist/<yyyy-MM-dd HH-mm-ss>/`, mỗi bài kiểm thử có một thư mục riêng (`<number>/`, ví dụ `1.1.1/`), bao gồm:
  - `pre.log` / `step.log` / `after.log`: Mỗi dòng tương ứng với một hành động theo định dạng `<step> ✓|✗ <command>`, tiếp theo là thông tin lỗi, log lỗi ứng dụng và nội dung văn bản trên màn hình tại bước thất bại.
  - `error.log`: Chỉ chứa thông tin lỗi.
  - Ảnh chụp màn hình JPEG: `shot_<pre | step | after>_<step>.jpg` (được tạo tại các bước thất bại và những bước có `shot: true`).

  Các hành động `pre` / `after` của một suite được ghi vào log của bài kiểm thử tiếp theo / cuối cùng, theo định dạng `<suite number>_<n>`.

  Dòng `BIST|` của mỗi bài kiểm thử và mỗi lần chạy đều cung cấp đường dẫn thư mục kết quả (`dir`).

## Giới hạn

BIST chỉ điều khiển được những gì Flutter trực tiếp vẽ và quản lý.

Các thành phần sau không thể được điều khiển:
- Hộp thoại hệ điều hành (quyền truy cập, trình chọn tệp – ngoại trừ các file được đưa vào hàng đợi bằng `pickFile`).
- WebView.
- Bản đồ.
- Khung xem trước camera.
- Các Platform View và thành phần giao diện khác do nền tảng quản lý.

BIST không thay thế unit test; công cụ tập trung vào việc kiểm thử các luồng nghiệp vụ đầu cuối mà kiểm thử viên cần lặp lại trên mỗi bản build.

## Cấu trúc repository

| Đường dẫn | Mô tả |
|---|---|
| `lib/flutter_bist.dart` | Thư viện công khai duy nhất: xuất toàn bộ các thành phần bên dưới |
| `lib/src/unit.dart` | Cấu trúc cây kịch bản: `BistUnit` / `BistCase` / `BistSuite` / `BistSequence`, cùng chức năng kiểm tra tính hợp lệ |
| `lib/src/action.dart` | Các hành động trong kịch bản: `BistAction`, các class `<Command>BistAction` và tên lệnh (`tap`, `input`, …) – là một phần của `unit.dart` |
| `lib/flutter_bist.dart` | `Bist` (bộ thực thi), `BistProvider`, `BistTouch`, `BistResult` |
| `lib/src/bist_view.dart` | `BistView`, `BistView.overlay`, `BistView.units` / `BistView.results` |
| `icon/logo.svg`, `icon/icon.svg` | Logo BIST (680 × 304) và biểu tượng (128 × 128); `BistLogo` / `BistIcon` hiển thị cùng thiết kế trong Flutter |
| `lib/src/localizations.dart` | `BistLocalizations` (các nội dung văn bản của `BistView`), `BistLocalizationsDelegate` |
| `tools/editor/` | Mã nguồn của trình soạn thảo và thư viện TS: `editor.html`, `bist.ts`. Chạy `npm run build` để tạo nội dung trong `bin/` |
| `bin/` | Các thành phần đã build: trình soạn thảo (`editor.html`), công cụ dòng lệnh (`bist.mjs`), khai báo kiểu (`bist.d.ts`) – được commit vào repository; CI kiểm tra các file này có khớp với mã nguồn hay không |
| `bin/bist_mcp.dart` | Cầu nối MCP cho AI Agent (stdio → MCP server trong ứng dụng), kèm các công cụ `device_*` |
| `skills/bist-mcp/` | Skill hướng dẫn AI Agent kiểm thử ứng dụng qua cầu nối |
| `docs/vi/` | Bản dịch tiếng Việt của tài liệu |
| `example/` | Ứng dụng và kịch bản minh họa |

## Giấy phép

MIT – xem [LICENSE](LICENSE).
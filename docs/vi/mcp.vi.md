# BIST qua MCP – để AI Agent điều khiển ứng dụng

[English](../mcp.md) · Tiếng Việt

Ứng dụng có thể chạy một [MCP](https://modelcontextprotocol.io) server (Streamable HTTP, trả lời bằng JSON, không cần thêm package). Thông qua server này, một AI Agent như Claude Code, Cursor hoặc Codex có thể liệt kê và chạy kịch bản, chạy các bước do chính AI Agent viết ngay lúc đó, đọc kết quả / log / ảnh chụp màn hình và xem nội dung trên màn hình. Mọi thứ đều hoạt động trên thiết bị thật và trong bản Release.

## Khởi chạy server

Khởi chạy trong mã nguồn (chỉ ở các bản build dành cho kiểm thử):

```dart
await Bist.init(scriptAssets: 'assets/bist/');
if (isTestBuild) await Bist.instance.serveMcp(); // cổng 7357, chỉ nghe trên loopback
```

Hoặc bật khi build, không cần sửa mã nguồn (`Bist.init` sẽ tự khởi chạy):

```bash
flutter run --dart-define=BIST_MCP_PORT=7357
flutter build apk --dart-define=BIST_MCP_PORT=7357 --dart-define=BIST_MCP_TOKEN=<token>
```

| Tùy chọn | `serveMcp` | `--dart-define` | Ý nghĩa |
|---|---|---|---|
| Cổng | `port:` (mặc định 7357, `0` = cổng trống bất kỳ) | `BIST_MCP_PORT` | `0` hoặc không khai báo thì không khởi chạy server. |
| Mọi giao diện mạng | `shared: true` | `BIST_MCP_SHARED=true` | Dành cho thiết bị kết nối qua Wi-Fi. Nếu không bật, server chỉ nghe trên loopback. |
| Token | `token:` | `BIST_MCP_TOKEN` | AI Agent gửi kèm `Authorization: Bearer <token>`. Khi bật `shared` mà không cung cấp token, server tự tạo một token và in ra. |

Khi khởi chạy, ứng dụng in ra `BIST|{"mcp":"http://localhost:7357/mcp"}`. Gọi `Bist.instance.stopMcp()` để dừng server. Server không chạy trên nền tảng web.

## Kết nối AI Agent

### Qua cầu nối (khuyến nghị)

`bin/bist_mcp.dart` là một MCP server nhỏ chạy qua stdio, do AI Agent tự khởi chạy. Cầu nối chuyển tiếp mọi thông điệp tới server bên trong ứng dụng và tự thực hiện `adb forward` với Android. Cầu nối còn bổ sung các công cụ `device_*` chạy trên máy tính. Hướng dẫn đầy đủ: [bridge.vi.md](bridge.vi.md); skill cho AI Agent: [skills/bist-mcp](../../skills/bist-mcp/SKILL.vi.md). Chạy lệnh sau một lần trong dự án ứng dụng (dự án phụ thuộc vào flutter_bist):

```bash
claude mcp add bist -- dart run flutter_bist:bist_mcp
```

Các AI Agent khác: `.mcp.json` → `{"mcpServers": {"bist": {"command": "dart", "args": ["run", "flutter_bist:bist_mcp"]}}}`.

| Tùy chọn | Mặc định | Ý nghĩa |
|---|---|---|
| `--port <n>` | `$BIST_MCP_PORT` hoặc 7357 | Cổng của server trong ứng dụng. |
| `--device <id>` | `$ANDROID_SERIAL`, nếu không có thì thiết bị duy nhất trong `adb devices` (có nhiều thiết bị thì lấy thiết bị đầu tiên) | Thiết bị Android cần chuyển tiếp cổng. |
| `--token <t>` | `$BIST_MCP_TOKEN` | Token của server trong ứng dụng. |
| `--host <h>` | `localhost` | Thiết bị kết nối qua Wi-Fi: địa chỉ IP của thiết bị (khi đó không chạy `adb forward`). |
| `--no-adb` | – | iOS Simulator, ứng dụng desktop. |
| `--simulator <id>` | `booted` | iOS Simulator mà các công cụ `device_*` sử dụng. |
| `--out <dir>` | `$BIST_OUT` | Thư mục lưu tệp snapshot (`<dir>/snapshot/<nền tảng>/<tên màn>.txt`, mỗi màn một tệp, ghi đè mỗi lần) và đường dẫn tương đối của `out` khi `screenshot`. Không có thì không lưu gì. |

Những việc cầu nối tự xử lý:
- **Ứng dụng chưa chạy:** cầu nối tự trả lời AI Agent (chỉ có các công cụ `device_*`), kiểm tra lại mỗi 2 giây, và khi ứng dụng đã chạy thì gửi `notifications/tools/list_changed`. Các công cụ của ứng dụng sẽ xuất hiện mà không cần khởi động lại AI Agent.
- **Máy ảo khởi động lại hoặc ứng dụng được cài lại:** khi một request thất bại, cầu nối chạy lại `adb forward` và thử lại một lần.
- `adb` được tìm trong `ANDROID_HOME` / `ANDROID_SDK_ROOT` / `PATH`. Log của cầu nối ghi ra stderr; stdout chỉ chứa thông điệp MCP.

### Kết nối trực tiếp qua HTTP

| Nơi ứng dụng chạy | Cách làm |
|---|---|
| iOS Simulator, ứng dụng macOS / Windows / Linux | Không cần làm gì: `http://localhost:7357/mcp` |
| Máy ảo Android hoặc thiết bị cắm USB | `adb forward tcp:7357 tcp:7357`, sau đó dùng `http://localhost:7357/mcp` |
| Thiết bị kết nối qua Wi-Fi | `shared: true` kèm token, sau đó dùng `http://<IP của thiết bị>:7357/mcp` |

```bash
claude mcp add --transport http bist http://localhost:7357/mcp
claude mcp add --transport http bist http://192.168.1.20:7357/mcp --header "Authorization: Bearer <token>"
```

## Công cụ

| Công cụ | Tham số | Kết quả |
|---|---|---|
| `app_info` | – | Ứng dụng, phiên bản, thiết bị, máy chủ, `production`, `locale` (ngôn ngữ ứng dụng đang hiển thị), route hiện tại (`page`: trang mở bằng `Navigator.push` đè lên mà router không biết), có lần chạy nào đang diễn ra không, `network`: `offline` / `mockApi` còn giữ từ lần chạy trước (`keep: true`), `toggles`: công tắc tính năng thử của ứng dụng (`{id, label, on}`, bật bằng bước `toggle`). |
| `list_scripts` | `node?`, `depth?` | Dàn ý: `1.2.3 [case] Tên (id: …) – trạng thái lần chạy gần nhất {writes, tester, manual}`. |
| `get_script` | `node` | JSON của node (các bước, `pre` / `after`, node con). |
| `run` | `node`, `wait?` (true), `skipTester?` (true) | Chạy node cùng các điều kiện trước của nó, sau đó trả về cây kết quả: trạng thái, `error`, `dir` và `files` của từng bài kiểm thử. Các bài kiểm thử nằm ngoài node được chọn không được đưa vào. |
| `run_steps` | `steps`, `name?`, `writes?`, `locale?`, `find?`, `only?` | Chạy các bước vừa viết (JSON của kịch bản, ví dụ `{"cmd":"tap","text":"Save"}`) như một bài kiểm thử không được lưu lại, rồi cho biết màn hình lúc kết thúc (`Ended on: screen <tên> · route … · N elements`; có `find` / `only` thì kèm các dòng khớp, như `snapshot`). Cầu nối lưu tệp snapshot của màn đó, trừ khi các bước lỗi. Tên lệnh nằm ở khoá `cmd`; tên khoá AI Agent hay viết nhầm được đổi và liệt kê (`command` / `action` → `cmd`, `key` → `id`, `label` → `text`, runTest `id` → `script`, nav `route` → `path`…). Bước sai không được chạy: kết quả nêu từng bước, khoá sai và tên đúng, kèm `Screen now:` (màn hiện tại). `locale`: ngôn ngữ các bước được viết theo (chuyển trước, chạy xong chuyển lại); bước tìm theo chữ lỗi mà không có `locale` thì kết quả thêm một dòng nêu ngôn ngữ của ứng dụng. |
| `results` | `run?` | Danh sách các lần chạy (0 = mới nhất), hoặc cây kết quả của một lần chạy. |
| `read_file` | `path` | Tệp `.log` trả về dạng văn bản, tệp `.jpg` trả về dạng ảnh. Chỉ đọc các tệp trong `tempDir()/bist`. |
| `screenshot` | `out?` | Ảnh màn hình hiện tại (JPEG). Có `out` (chỉ qua cầu nối): lưu ra tệp đó (tương đối theo `--out`), chỉ trả đường dẫn, ảnh không vào ngữ cảnh của agent. |
| `screen` | – | Các văn bản đang hiển thị trên màn hình (tối đa 40) và route hiện tại. |
| `snapshot` | `find?`, `only?`, `max?` (60), `diff?` | Nội dung màn hình dưới dạng các dòng ngắn, mỗi phần tử một dòng: `e3 button "Save" #save disabled @x,y` (mã ref, loại, văn bản, `Key`, trạng thái, tâm), sau dòng đầu `screen <tên> · route … · N elements`. Chỉ trả các dòng khớp `find` (văn bản hoặc `Key` có chứa, không phân biệt hoa thường và dấu tiếng Việt) và `only` (loại, ví dụ `"button,input"`); không có cả hai thì trả nút, ô nhập, ô chọn, không trả văn bản thường. `find` không khớp thì gợi ý tối đa 3 dòng gần giống (so cả nhãn và `Key`, bỏ khoảng trắng / gạch nối: `logout` ~ `Log out`). Nhãn của nút gộp mọi chữ bên trong (tooltip, Semantics label, chữ; thẻ: `Tên · @tài-khoản · TB`, chữ viết tắt của ảnh đại diện để cuối), không có thì lấy tooltip ngay bên ngoài, cuối cùng mới tới `icon:<tên>`; nút nhỏ hơn nằm trong thẻ (Thích) có dòng riêng. Nhãn dài hơn 60 ký tự bị cắt (`…`), vẫn giữ `Key` (kể cả Key bên trong nút, vd. `KeyedSubtree` của thẻ), trạng thái và tâm. Văn bản nằm trong một nút đã liệt kê không lặp lại; ô mật khẩu hiển thị `***`. Qua cầu nối có `--out`, mọi phần tử được lưu vào tệp của màn (xem dưới); `diff: true` trả các dòng đổi so với tệp đó, `diff: "<đường dẫn>"` so với tệp khác. |
| `check_scripts` | – | Các bước của kịch bản đã nạp chạy ở màn này (sau `nav` tới route của màn mà chưa chạm gì, hoặc có `route:`) nhưng phần tử không có trên màn: kịch bản sẽ lỗi ở đây. Không chờ, không cuộn. Có bước như vậy thì `snapshot` thêm dòng `scripts: N steps not on this screen`. Sau đó là cảnh báo các bước tìm theo chữ trong bộ / ca không đặt `locale` (tối đa 20 dòng). Cùng báo cáo này: nút ☑ "Kiểm kịch bản" ở mục Scripts của bảng BIST. |
| `tap_ref` | `ref` | Chạm vào phần tử có mã ref này trong lần `snapshot` gần nhất, sau đó trả về snapshot mới. Mã ref chỉ dùng được tới lần snapshot tiếp theo. |
| `logs` | `errors?`, `tag?`, `find?`, `limit?` (30) | `find`: chỉ dòng có tag hoặc dữ liệu chứa chữ này (không phân biệt hoa thường, dấu tiếng Việt). Các log mới nhất của ứng dụng (lời gọi API, lỗi), mỗi log một dòng ngắn, cũ trước mới sau; giá trị của các khóa có vẻ là bí mật được ẩn đi. Kèm dòng của chính BIST: `BIST offline GET /đường-dẫn` cho mỗi request bị `offline` chặn, `BIST mockApi 404 GET /đường-dẫn` cho mỗi request được giả lập. |

**Tệp snapshot** (cầu nối có `--out`): `snapshot` và `run_steps` lưu mọi phần tử của màn vào
`<out>/snapshot/<nền tảng>/<tên màn>.txt`, không có mã ref và toạ độ, nên so được hai tệp theo từng dòng. Tên màn là route
bỏ tham số (`/post/123?x=1` → `post_id`), thêm `-page-<lớp>` khi một trang được mở bằng `Navigator.push` đè lên route của router (`explore-page-profile-screen`), `-dialog-<tiêu đề>` khi đang mở hộp thoại hoặc bottom sheet, hoặc
`-tab-<tab>` theo tab đang chọn của `TabBar`. Mỗi màn một tệp, ghi đè mỗi lần; các dòng đầu ghi ứng dụng, thiết bị, máy
chủ, route, thời gian. Không ghi đè khi máy chủ là production, khi đang hiện vòng tải, hoặc sau các bước lỗi. Agent chỉ
đọc tệp khi kết quả đã lọc chưa đủ.

Một node được chỉ định bằng số thứ tự (`1.2.3`) hoặc id. Mỗi lúc chỉ có một lần chạy: gọi `run` khi một lần chạy khác đang diễn ra sẽ nhận lỗi. Với các bộ kiểm thử dài, dùng `wait: false` rồi gọi `results`, vì một số AI Agent ngừng chờ sau khoảng một phút.

### Công cụ thiết bị (trong cầu nối)

Cầu nối bổ sung các công cụ chạy trên máy tính, cho những việc ứng dụng không tự làm được. Các công cụ này dùng được cả khi ứng dụng chưa chạy, ví dụ để cấp quyền trước lần mở đầu tiên.

| Công cụ | Tham số | Chức năng |
|---|---|---|
| `device_permission` | `app`, `permission`, `action?` (grant / revoke / reset), `platform?` | Dùng `xcrun simctl privacy` / `adb shell pm grant` để hộp thoại hỏi quyền của hệ thống không chặn bài kiểm thử. Trên iOS, hệ thống có thể khởi động lại ứng dụng, nên hãy cấp quyền trước khi ứng dụng chạy. iOS Simulator không cấp được quyền camera / thông báo theo cách này: hãy chạm vào hộp thoại hoặc kiểm thử thủ công. |
| `device_open_url` | `url`, `platform?` | Mở deep link / universal link / trang web (`simctl openurl`, `am start -d`). |
| `device_push` | `app`, `payload` | Gửi thông báo đẩy tới ứng dụng trên iOS Simulator (`simctl push`). |
| `device_ocr` | `find?`, `platform?` | Chụp toàn bộ màn hình thiết bị và đọc chữ bằng macOS Vision (tiếng Việt và tiếng Anh), mỗi văn bản một dòng kèm tọa độ tâm tính bằng pixel. Dùng cho hộp thoại hệ thống, cảnh 3D, video, bản đồ. Chỉ chạy trên macOS; lần gọi đầu tiên biên dịch một công cụ nhỏ và nạp mô hình (khoảng một phút). |

`platform` mặc định là `android` khi cầu nối đang chuyển tiếp tới một thiết bị Android, ngược lại là `ios`. Ví dụ và giới hạn: [bridge.vi.md](bridge.vi.md#31-công-cụ-thiết-bị).

## An toàn

- Bất kỳ ai truy cập được cổng đều có thể điều khiển ứng dụng, vì vậy chỉ bật server trong các bản build kiểm thử. Giữ server trên loopback (mặc định), hoặc dùng token khi bật `shared`.
- Các request có header `Origin` không phải localhost đều bị từ chối, nên một trang web đang mở trên cùng máy tính không thể truy cập server.
- Trên máy chủ Production (`BistProvider.isProduction`), các bài kiểm thử và bước được đánh dấu `writes` bị từ chối, giống như khi kiểm thử viên chạy. `app_info` cho AI Agent biết ứng dụng đang dùng máy chủ nào. Hướng dẫn của server yêu cầu AI Agent kiểm tra điều này trước và chỉ đọc dữ liệu trên Production.
- `read_file` chỉ đọc các tệp do BIST ghi ra.
- Nội dung bài kiểm thử nhập vào ô mật khẩu (`obscureText`) được hiển thị là `***` trong log của bước, dòng `BIST|`, thông báo lỗi, `snapshot` và `screen`.

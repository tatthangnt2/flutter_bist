# Cầu nối BIST MCP (`bist_mcp`) – là gì và cách sử dụng

[English](../bridge.md) · Tiếng Việt

Cầu nối là một chương trình nhỏ do AI Agent khởi chạy trên máy tính. Nhờ cầu nối, một AI Agent như Claude Code, Cursor hoặc Codex có thể điều khiển ứng dụng Flutter có BIST: chạy kịch bản, chạy các bước do chính AI Agent viết ngay lúc đó, đọc nội dung trên màn hình và đọc log của ứng dụng. Cầu nối còn làm những việc ứng dụng không tự làm được từ bên trong: cấp quyền hệ thống, mở deep link, gửi thông báo đẩy và đọc chữ trên toàn bộ màn hình thiết bị (kể cả hộp thoại của hệ thống).

Danh sách công cụ: [mcp.vi.md](mcp.vi.md). Skill cho AI Agent: [skills/bist-mcp/SKILL.vi.md](../../skills/bist-mcp/SKILL.vi.md).

## 1. Cách hoạt động

```text
 AI Agent (Claude Code…)         máy tính                                thiết bị / máy ảo
 ───────────────────────         ────────────────────────────            ─────────────────────────
  MCP qua stdio  ──────────────▶  bin/bist_mcp.dart  ── HTTP ──────────▶  ứng dụng: BistMcpServer :7357
                                  │  chuyển tiếp công cụ của ứng dụng     (run, run_steps, snapshot,
                                  │  tự chạy các công cụ device_*:          screen, logs, results…)
                                  │  xcrun simctl / adb / macOS Vision
                                  └─ adb forward (Android)
```

- Các công cụ của ứng dụng (`app_info`, `run_steps`, `snapshot`…) được chuyển tiếp tới MCP server bên trong ứng dụng.
- Các công cụ có tên bắt đầu bằng `device_` chạy trên máy tính và dùng được cả khi ứng dụng chưa chạy.
- Cầu nối chỉ dùng `dart:io`; ngoài flutter_bist không cần cài thêm package nào.

## 2. Cài đặt

### 2.1. Trong ứng dụng (một lần)

Ứng dụng phải gọi `Bist.init` (chỉ ở bản dev / bản dành cho kiểm thử viên) và khởi chạy MCP server, bằng mã nguồn hoặc bằng `--dart-define`:

```bash
flutter run --dart-define=BIST_MCP_PORT=7357
```

```dart
await Bist.instance.serveMcp(); // cổng 7357, chỉ nghe trên loopback
```

Không bao giờ bật server trong bản phát hành lên store: bất kỳ ai truy cập được cổng đều có thể điều khiển ứng dụng.

### 2.2. Trong AI Agent (một lần cho mỗi dự án)

Chạy trong dự án ứng dụng (dự án phụ thuộc vào flutter_bist, nên `dart run flutter_bist:bist_mcp` tìm được cầu nối):

| AI Agent | Lệnh hoặc cấu hình |
|---|---|
| Claude Code, Android | `claude mcp add bist -- dart run flutter_bist:bist_mcp` |
| Claude Code, iOS Simulator | `claude mcp add bist -- dart run flutter_bist:bist_mcp --no-adb` |
| Cursor, Codex và các AI Agent khác (`.mcp.json`) | `{"mcpServers": {"bist": {"command": "dart", "args": ["run", "flutter_bist:bist_mcp", "--no-adb"]}}}` |

Sau đó khởi động lại phiên của AI Agent để nạp server. Kiểm tra bằng `/mcp` (Claude Code): `bist` phải ở trạng thái đã kết nối.

### 2.3. Tùy chọn

| Tùy chọn | Mặc định | Dùng khi |
|---|---|---|
| `--port <n>` | `$BIST_MCP_PORT` hoặc 7357 | Ứng dụng dùng cổng khác. |
| `--device <id>` | `$ANDROID_SERIAL`, nếu không có thì thiết bị duy nhất | Có nhiều thiết bị Android đang kết nối. |
| `--token <t>` | `$BIST_MCP_TOKEN` | Server trong ứng dụng có token (`shared`). |
| `--host <h>` | `localhost` | Thiết bị kết nối qua Wi-Fi: địa chỉ IP của thiết bị (khi đó không chạy `adb forward`). |
| `--no-adb` | – | iOS Simulator, ứng dụng desktop. |
| `--simulator <id>` | `booted` | Có nhiều iOS Simulator đang bật: chọn máy mà các công cụ `device_*` sử dụng. |
| `--out <dir>` | `$BIST_OUT` | Lưu tệp snapshot (`<dir>/snapshot/<nền tảng>/<tên màn>.txt`) và tệp `out` của `screenshot` ([MCP](mcp.vi.md)). |

## 3. Sử dụng

AI Agent tự gọi các công cụ; người dùng chỉ cần mô tả bằng lời, ví dụ "mở Sổ ngày, thêm một bài và kiểm tra đã lưu". Một lượt kiểm thử thường gồm:

1. `app_info`: ứng dụng đang dùng máy chủ nào. Dừng lại nếu là Production.
2. `device_permission` (trước khi ứng dụng chạy) khi tính năng cần quyền ảnh, vị trí, micro…
3. `snapshot` kèm `find` / `only`: chỉ các dòng cần (`e3 button "Save" #save @120,640`), tốn ít token hơn nhiều so với ảnh chụp màn hình; cả màn nằm trong tệp snapshot (`--out`).
4. `tap_ref`, hoặc `run_steps` cho cả một luồng (`[{"cmd":"tap","text":"Diary"},{"cmd":"input","text":"Title","value":"Hi"}]`).
5. Khi một bước thất bại: `logs` với `errors: true`, sau đó `read_file` để đọc log của bước.
6. `screenshot` chỉ khi có người cần xem màn hình; có `out` thì ảnh được lưu ra tệp, chỉ trả đường dẫn.

### 3.1. Công cụ thiết bị

| Công cụ | Ví dụ | Ghi chú |
|---|---|---|
| `device_permission` | `{"app":"vn.butta.app","permission":"photos"}` | iOS: `simctl privacy`; Android: `pm grant` (một tên có thể ứng với nhiều quyền, ví dụ `location` = vị trí chính xác + vị trí gần đúng). `action`: `grant` (mặc định), `revoke`, `reset`. Trên iOS, hệ thống có thể khởi động lại ứng dụng, nên hãy cấp quyền trước khi ứng dụng chạy. iOS Simulator không cấp được `camera` hoặc `notifications` theo cách này: công cụ sẽ báo rõ; hãy chạm vào hộp thoại hoặc kiểm thử thủ công. |
| `device_open_url` | `{"url":"butta://post/12"}` | Deep link, universal link hoặc trang web. |
| `device_push` | `{"app":"vn.butta.app","payload":{"aps":{"alert":{"title":"Hi","body":"New post"}}}}` | Chỉ trên iOS Simulator. Thông báo đẩy trên Android cần máy chủ FCM của ứng dụng. |
| `device_ocr` | `{"find":"Allow"}` | Chụp toàn bộ màn hình thiết bị, đọc chữ bằng macOS Vision (tiếng Việt và tiếng Anh), mỗi văn bản một dòng kèm tọa độ tâm tính bằng pixel: `Not Now @382,1533`. Dùng cho hộp thoại hệ thống, cảnh 3D, video, bản đồ. Chỉ chạy trên macOS. Lần gọi đầu tiên biên dịch một công cụ nhỏ bằng `swiftc` và nạp mô hình: khoảng một phút; các lần sau dưới một giây. |

Tên quyền: `photos`, `photos-add`, `camera`, `microphone`, `location`, `location-always`, `contacts`, `calendar`, `notifications`, `motion`, `media-library`. `platform` (`ios` / `android`) mặc định là `android` khi cầu nối đang chuyển tiếp tới một thiết bị Android, ngược lại là `ios`.

Tọa độ của `device_ocr` tính theo pixel của ảnh chụp (màn hình 3x: 3 pixel cho mỗi point). BIST chạm theo văn bản, vì vậy ở các bước sau hãy dùng văn bản, không dùng tọa độ.

## 4. Khi gặp sự cố

| Hiện tượng | Nguyên nhân | Cách xử lý |
|---|---|---|
| Chỉ có các công cụ `device_*`, hướng dẫn báo "not reachable" | Ứng dụng chưa chạy, hoặc chạy mà không bật MCP server | Khởi chạy ứng dụng với `--dart-define=BIST_MCP_PORT=7357`. Các công cụ còn lại tự xuất hiện (không cần khởi động lại AI Agent). |
| `HTTP 401 (wrong or missing --token)` | Server bật `shared` và có token | Truyền `--token` hoặc đặt `BIST_MCP_TOKEN`. |
| Android: log của cầu nối báo "no Android device connected" | `adb devices` trống, hoặc không tìm thấy adb | Bật máy ảo; đặt `ANDROID_HOME`. |
| Các bước thất bại vì màn hình trống | Một hộp thoại hệ thống đang che ứng dụng | Dùng `device_ocr` để xem hộp thoại; dùng `device_permission` trước lần chạy sau. |
| `device_ocr`: "Could not build the OCR helper" | Chưa cài Xcode command line tools | `xcode-select --install` |
| `device_*` chạy trên nhầm máy ảo | Nhiều iOS Simulator đang bật | `--simulator <udid>` (`xcrun simctl list devices booted`) |

Cầu nối ghi log riêng ra stderr (AI Agent thường hiển thị trong log MCP của nó); stdout chỉ chứa thông điệp MCP.

## 5. Giới hạn

- Mỗi lúc chỉ có một lần chạy trong ứng dụng; với các bộ kiểm thử dài, dùng `run` với `wait: false`, sau đó gọi `results`.
- `device_push` không gửi được tới Android; `device_permission` không cấp được quyền camera / thông báo trên iOS Simulator.
- `device_ocr` cần macOS. Trên Android, công cụ đọc ảnh từ `adb exec-out screencap`.
- Hai ứng dụng cùng lúc (nhắn tin giữa hai người dùng): khởi chạy hai cầu nối với `--port` và tên khác nhau (`bist-a`, `bist-b`).

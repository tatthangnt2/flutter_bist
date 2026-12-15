# BIST qua MCP – để AI Agent điều khiển ứng dụng

[English](../mcp.md) · *Tiếng Việt* &emsp;&emsp;&emsp;&emsp; [Tổng quan](../../README.vi.md) &emsp; [Kịch bản](scripts.md) &emsp; [Tập lệnh](commands.md) &emsp; [Cài đặt](install.md) &emsp; **MCP**  

Một AI Agent như Claude Code, Cursor hoặc Codex có thể kiểm thử ứng dụng có BIST giống như kiểm thử viên: liệt kê và chạy
kịch bản, chạy các bước do chính AI Agent viết ngay lúc đó, đọc nội dung màn hình dưới dạng chữ, đọc kết quả, log và ảnh
chụp màn hình. Mọi thứ hoạt động trên máy ảo, trên thiết bị thật và trong bản Release. Có hai phần nhỏ:

- **MCP Server** – chạy *bên trong ứng dụng* (`Bist.instance.serveMcp()` hoặc `--dart-define=BIST_MCP_PORT=7357`).
  Đây là một [MCP](https://modelcontextprotocol.io) server qua Streamable HTTP, trả lời bằng JSON, không cần thêm package.
- **MCP Bridge** (cầu nối) – chạy *trên máy tính* (`bin/bist_mcp.dart`, AI Agent tự khởi chạy bằng
  `dart run flutter_bist:bist_mcp`). Cầu nối chuyển tiếp thông điệp của AI Agent tới ứng dụng, tự chạy `adb forward` với
  Android, và thêm các công cụ `device_*` cho những việc ứng dụng không tự làm được từ bên trong: cấp quyền hệ thống, mở
  deep link, gửi thông báo đẩy, đọc chữ trên toàn bộ màn hình thiết bị (kể cả hộp thoại của hệ thống).

```text
 AI Agent (Claude Code…)         máy tính                                thiết bị / máy ảo
 ───────────────────────         ────────────────────────────            ─────────────────────────
  MCP qua stdio  ──────────────▶  MCP Bridge                ── HTTP ───▶  ứng dụng: MCP Server :7357
                                  bin/bist_mcp.dart                       (run, run_steps, snapshot,
                                  │  chuyển tiếp công cụ của ứng dụng      screen, logs, results…)
                                  │  tự chạy các công cụ device_*:
                                  │  xcrun simctl / adb / macOS Vision
                                  └─ adb forward (Android)
```

- Các công cụ của ứng dụng (`app_info`, `run_steps`, `snapshot`…) được chuyển tiếp tới MCP Server bên trong ứng dụng.
- Các công cụ có tên bắt đầu bằng `device_` chạy trên máy tính và dùng được cả khi ứng dụng chưa chạy.
- Cầu nối chỉ dùng `dart:io`; ngoài flutter_bist không cần cài thêm gì.

Skill cho AI Agent (cách kiểm thử bằng các công cụ này): [skills/bist-mcp](../../skills/bist-mcp/SKILL.vi.md).

## 1. MCP Server (trong ứng dụng)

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

Khi khởi chạy, ứng dụng in ra `BIST|{"mcp":"http://localhost:7357/mcp"}`. Gọi `Bist.instance.stopMcp()` để dừng server. Trình duyệt không mở được cổng, nên trên web ứng dụng tự nối tới cầu nối ([2.5](#25-flutter-web-ứng-dụng-nối-tới-cầu-nối)).

Không bao giờ bật server trong bản phát hành lên store: bất kỳ ai truy cập được cổng đều có thể điều khiển ứng dụng (xem
[An toàn](#6-an-toàn)).

## 2. MCP Bridge (trên máy tính)

### 2.1. Thêm vào AI Agent (một lần cho mỗi dự án)

Chạy trong dự án ứng dụng (dự án phụ thuộc vào flutter_bist, nên `dart run flutter_bist:bist_mcp` tìm được cầu nối):

| AI Agent | Lệnh hoặc cấu hình |
|---|---|
| Claude Code, Android | `claude mcp add bist -- dart run flutter_bist:bist_mcp` |
| Claude Code, iOS Simulator | `claude mcp add bist -- dart run flutter_bist:bist_mcp --no-adb` |
| Cursor, Codex và các AI Agent khác (`.mcp.json`) | `{"mcpServers": {"bist": {"command": "dart", "args": ["run", "flutter_bist:bist_mcp", "--no-adb"]}}}` |

Sau đó khởi động lại phiên của AI Agent để nạp server. Kiểm tra bằng `/mcp` (Claude Code): `bist` phải ở trạng thái đã kết nối.

### 2.2. Tùy chọn

| Tùy chọn | Mặc định | Ý nghĩa |
|---|---|---|
| `--port <n>` | `$BIST_MCP_PORT` hoặc 7357 | Cổng của server trong ứng dụng, khi ứng dụng dùng cổng khác. |
| `--device <id>` | `$ANDROID_SERIAL`, nếu không có thì thiết bị duy nhất trong `adb devices` (có nhiều thiết bị thì lấy thiết bị đầu tiên) | Thiết bị Android cần chuyển tiếp cổng. |
| `--token <t>` | `$BIST_MCP_TOKEN` | Token của server trong ứng dụng (`shared`). |
| `--host <h>` | `localhost` | Thiết bị kết nối qua Wi-Fi: địa chỉ IP của thiết bị (khi đó không chạy `adb forward`). |
| `--no-adb` | – | iOS Simulator, ứng dụng desktop. |
| `--simulator <id>` | `booted` | Có nhiều iOS Simulator đang bật: chọn máy mà các công cụ `device_*` sử dụng. |
| `--ws-port <n>` | `$BIST_MCP_WS_PORT` | Flutter Web: chờ ứng dụng nối tới `ws://127.0.0.1:<n>/bist-ws` thay vì gọi vào ứng dụng ([2.5](#25-flutter-web-ứng-dụng-nối-tới-cầu-nối)); không chạy adb. |
| `--out <dir>` | `$BIST_OUT` | Thư mục lưu tệp snapshot (`<dir>/snapshot/<nền tảng>/<tên màn>.txt`, mỗi màn một tệp, ghi đè mỗi lần) và đường dẫn tương đối của `out` khi `screenshot`. Khi có `--ws-port`, lưu thêm tệp của mỗi lần `run` / `run_steps` (log, ảnh, `junit.xml`) vào `<dir>/runs/web/<lần chạy>/`, vì trình duyệt chỉ giữ chúng trong bộ nhớ. Không có thì không lưu gì. |

### 2.3. Những việc cầu nối tự xử lý

- **Ứng dụng chưa chạy:** cầu nối tự trả lời AI Agent (chỉ có các công cụ `device_*`), kiểm tra lại mỗi 2 giây, và khi ứng dụng đã chạy thì gửi `notifications/tools/list_changed`. Các công cụ của ứng dụng sẽ xuất hiện mà không cần khởi động lại AI Agent.
- **Máy ảo khởi động lại hoặc ứng dụng được cài lại:** khi một request thất bại, cầu nối chạy lại `adb forward` và thử lại một lần.
- `adb` được tìm trong `ANDROID_HOME` / `ANDROID_SDK_ROOT` / `PATH`. Log của cầu nối ghi ra stderr (AI Agent thường hiển thị trong log MCP của nó); stdout chỉ chứa thông điệp MCP.

### 2.4. Không dùng cầu nối: kết nối trực tiếp qua HTTP

| Nơi ứng dụng chạy | Cách làm |
|---|---|
| iOS Simulator, ứng dụng macOS / Windows / Linux | Không cần làm gì: `http://localhost:7357/mcp` |
| Máy ảo Android hoặc thiết bị cắm USB | `adb forward tcp:7357 tcp:7357`, sau đó dùng `http://localhost:7357/mcp` |
| Thiết bị kết nối qua Wi-Fi | `shared: true` kèm token, sau đó dùng `http://<IP của thiết bị>:7357/mcp` |

```bash
claude mcp add --transport http bist http://localhost:7357/mcp
claude mcp add --transport http bist http://192.168.1.20:7357/mcp --header "Authorization: Bearer <token>"
```

Không có cầu nối thì không có các công cụ `device_*` và không có tệp snapshot.

### 2.5. Flutter Web: ứng dụng nối tới cầu nối

Trang web trong trình duyệt không mở được cổng, nên chiều kết nối đảo lại: cầu nối nghe trên máy tính, ứng dụng nối tới nó qua
WebSocket. Các công cụ và kết quả giống hệt khi chạy trên điện thoại.

```bash
# 1. Thêm cầu nối vào AI Agent (một lần cho mỗi dự án)
claude mcp add bist -- dart run flutter_bist:bist_mcp --ws-port 7358 --token <token> --out build/bist

# 2. Chạy ứng dụng trên Chrome, chỉ tới cầu nối
flutter run -d chrome --dart-define=BIST_MCP_WS=ws://127.0.0.1:7358/bist-ws --dart-define=BIST_MCP_TOKEN=<token>
```

Hoặc nối trong code: `await Bist.instance.connectMcp(Uri.parse('ws://127.0.0.1:7358/bist-ws'), token: '<token>')`. Khi trang
tải lại hoặc cầu nối khởi động lại, ứng dụng tự nối lại sau mỗi 2 giây; cầu nối báo AI Agent là công cụ đã có lại.

- `flutter run -d chrome` mở Chrome với hồ sơ trống mỗi lần: những gì app lưu trong `localStorage` (máy chủ đã chọn,
  đăng nhập, nguồn kịch bản BIST) mất hết; sau mỗi lần chạy cần vài bước để đặt lại.
- Cầu nối chỉ nghe trên `127.0.0.1`, từ chối `Origin` không phải localhost (403) và token sai (401).
- Token được build vào JavaScript của trang: ai mở trang cũng đọc được. Chỉ dùng trên máy của dev, không bật trong bản gửi
  kiểm thử viên hay bản phát hành.
- Trên web, BIST giữ tệp của lần chạy trong bộ nhớ (20 lần gần nhất). Có `--out` thì sau mỗi `run` / `run_steps` cầu nối chép
  chúng về `<out>/runs/web/<lần chạy>/`. Kiểm thử viên không có cầu nối thì bấm nút tải trên dòng của lần chạy trong bảng BIST
  (một tệp HTML gồm log, ảnh, `junit.xml`).

## 3. Sử dụng

AI Agent tự gọi các công cụ; người dùng chỉ cần mô tả bằng lời, ví dụ "mở Sổ ngày, thêm một bài và kiểm tra đã lưu". Một lượt kiểm thử thường gồm:

1. `app_info`: ứng dụng đang dùng máy chủ nào. Dừng lại nếu là Production.
2. `device_permission` (trước khi ứng dụng chạy) khi tính năng cần quyền ảnh, vị trí, micro…
3. `snapshot` kèm `find` / `only`: chỉ các dòng cần (`e3 button "Save" #save @120,640`), tốn ít token hơn nhiều so với ảnh chụp màn hình; cả màn nằm trong tệp snapshot (`--out`).
4. `tap_ref`, hoặc `run_steps` cho cả một luồng (`[{"cmd":"tap","text":"Diary"},{"cmd":"input","text":"Title","value":"Hi"}]`).
5. Khi một bước thất bại: `logs` với `errors: true`, sau đó `read_file` để đọc log của bước.
6. `screenshot` chỉ khi có người cần xem màn hình; có `out` thì ảnh được lưu ra tệp, chỉ trả đường dẫn.

## 4. Công cụ

| Công cụ | Tham số | Kết quả |
|---|---|---|
| `app_info` | – | Ứng dụng, phiên bản, thiết bị, máy chủ, `production`, `locale` (ngôn ngữ ứng dụng đang hiển thị), route hiện tại (`page`: trang mở bằng `Navigator.push` đè lên mà router không biết), có lần chạy nào đang diễn ra không, `network`: `offline` / `mockApi` còn giữ từ lần chạy trước (`keep: true`), `toggles`: công tắc tính năng thử của ứng dụng (`{id, label, on}`, bật bằng bước `toggle`), `appId` (`<nền tảng>:<package>`, so với `appIds` của kịch bản). |
| `list_scripts` | `node?`, `depth?` | Dàn ý: `1 [script] Tên (id: …) {apps: …, published …, settings: account=test, old format, …}`, rồi `1.2.3 [case] Tên (id: …) – trạng thái lần chạy gần nhất {writes, tester, manual}`; các unit `pre` / `after` của kịch bản được liệt kê cùng. |
| `get_script` | `node` | JSON của node (các bước, `pre` / `after`, node con). |
| `run` | `node`, `wait?` (true), `skipTester?` (true), `settings?` | Chạy node cùng các điều kiện trước của nó (unit `pre` của kịch bản chạy đầu, unit `after` chạy cuối), sau đó trả về cây kết quả: trạng thái, `error`, `dir` và `files` của từng bài kiểm thử, và `warnings` (định dạng cũ, khác phiên bản). Các bài kiểm thử nằm ngoài node được chọn không được đưa vào. `settings: {"account": "review"}` đặt cài đặt lần chạy của kịch bản (thay hộp thoại của kiểm thử viên); id lạ hoặc giá trị sai bị từ chối, thiếu thì dùng mặc định. Unit `pre` hỏng cho kết quả "Blocked"; kịch bản cho ứng dụng khác là "Not applicable". |
| `run_steps` | `steps`, `name?`, `writes?`, `locale?`, `find?`, `only?` | Chạy các bước vừa viết (JSON của kịch bản, ví dụ `{"cmd":"tap","text":"Save"}`) như một bài kiểm thử không được lưu lại, rồi cho biết màn hình lúc kết thúc (`Ended on: screen <tên> · route … · N elements`; có `find` / `only` thì kèm các dòng khớp, như `snapshot`). Cầu nối lưu tệp snapshot của màn đó, trừ khi các bước lỗi. Tên lệnh nằm ở khoá `cmd`; tên khoá AI Agent hay viết nhầm được đổi và liệt kê (`command` / `action` → `cmd`, `key` → `id`, `label` → `text`, runTest `id` → `script`, nav `route` → `path`…). Bước sai không được chạy: kết quả nêu từng bước, khoá sai và tên đúng, kèm `Screen now:` (màn hiện tại). `locale`: ngôn ngữ các bước được viết theo (chuyển trước, chạy xong chuyển lại); bước tìm theo chữ lỗi mà không có `locale` thì kết quả thêm một dòng nêu ngôn ngữ của ứng dụng. |
| `results` | `run?` | Danh sách các lần chạy (0 = mới nhất), hoặc cây kết quả của một lần chạy. |
| `read_file` | `path` | Tệp `.log` trả về dạng văn bản, tệp `.jpg` trả về dạng ảnh. Chỉ đọc các tệp trong `tempDir()/bist`. |
| `screenshot` | `out?` | Ảnh màn hình hiện tại (JPEG). Có `out` (chỉ qua cầu nối): lưu ra tệp đó (tương đối theo `--out`), chỉ trả đường dẫn, ảnh không vào ngữ cảnh của agent. |
| `screen` | – | Các văn bản đang hiển thị trên màn hình (tối đa 40) và route hiện tại. |
| `snapshot` | `find?`, `only?`, `max?` (60), `diff?` | Nội dung màn hình dưới dạng các dòng ngắn, mỗi phần tử một dòng: `e3 button "Save" #save disabled @x,y` (mã ref, loại, văn bản, `Key`, trạng thái, tâm), sau dòng đầu `screen <tên> · route … · N elements`. Chỉ trả các dòng khớp `find` (văn bản hoặc `Key` có chứa, không phân biệt hoa thường và dấu tiếng Việt) và `only` (loại, ví dụ `"button,input"`); không có cả hai thì trả nút, ô nhập, ô chọn, không trả văn bản thường. `find` không khớp thì gợi ý tối đa 3 dòng gần giống (so cả nhãn và `Key`, bỏ khoảng trắng / gạch nối: `logout` ~ `Log out`). Nhãn của nút gộp mọi chữ bên trong (tooltip, Semantics label, chữ; thẻ: `Tên · @tài-khoản · TB`, chữ viết tắt của ảnh đại diện để cuối), không có thì lấy tooltip ngay bên ngoài, cuối cùng mới tới `icon:<tên>`; nút nhỏ hơn nằm trong thẻ (Thích) có dòng riêng. Nhãn dài hơn 60 ký tự bị cắt (`…`), vẫn giữ `Key` (kể cả Key bên trong nút, vd. `KeyedSubtree` của thẻ), trạng thái và tâm. Văn bản nằm trong một nút đã liệt kê không lặp lại; ô mật khẩu hiển thị `***`. Bước `tap` theo chữ nhận cả nhãn gộp chép từ dòng snapshot (`Me · AF`). Đang mở hộp thoại, bottom sheet hay menu thì phần tử nằm dưới lớp chắn bị bỏ, dòng đầu ghi `(N under the dialog left out)`. Qua cầu nối có `--out`, mọi phần tử được lưu vào tệp của màn (xem dưới); `diff: true` trả các dòng đổi so với tệp đó, `diff: "<đường dẫn>"` so với tệp khác. |
| `check_scripts` | – | Các bước của kịch bản đã nạp chạy ở màn này (sau `nav` tới route của màn mà chưa chạm gì, hoặc có `route:`) nhưng phần tử không có trên màn: kịch bản sẽ lỗi ở đây. Không chờ, không cuộn. Có bước như vậy thì `snapshot` thêm dòng `scripts: N steps not on this screen`. Sau đó là cảnh báo các bước tìm theo chữ trong bộ / ca không đặt `locale` (tối đa 20 dòng). Cùng báo cáo này: nút ☑ "Kiểm kịch bản" ở mục Test script (Kịch bản) của bảng BIST. |
| `tap_ref` | `ref` | Chạm vào phần tử có mã ref này trong lần `snapshot` gần nhất, sau đó trả về snapshot mới. Mã ref chỉ dùng được tới lần snapshot tiếp theo. |
| `logs` | `errors?`, `tag?`, `find?`, `limit?` (30) | `find`: chỉ dòng có tag hoặc dữ liệu chứa chữ này (không phân biệt hoa thường, dấu tiếng Việt). Các log mới nhất của ứng dụng (lời gọi API, lỗi), mỗi log một dòng ngắn, cũ trước mới sau; giá trị của các khóa có vẻ là bí mật được ẩn đi. Kèm dòng của chính BIST: `BIST offline GET /đường-dẫn` cho mỗi request bị `offline` chặn, `BIST mockApi 404 GET /đường-dẫn` cho mỗi request được giả lập. |

**Tệp snapshot** (cầu nối có `--out`): `snapshot` và `run_steps` lưu mọi phần tử của màn vào
`<out>/snapshot/<nền tảng>/<tên màn>.txt`, không có mã ref và toạ độ, nên so được hai tệp theo từng dòng. Tên màn là route
bỏ tham số (`/post/123?x=1` → `post_id`), thêm `-page-<lớp>` khi một trang được mở bằng `Navigator.push` đè lên route của router (`explore-page-profile-screen`), `-dialog-<tiêu đề>` khi đang mở hộp thoại hoặc bottom sheet, hoặc
`-tab-<tab>` theo tab đang chọn của `TabBar`. Mỗi màn một tệp, ghi đè mỗi lần; các dòng đầu ghi ứng dụng, thiết bị, máy
chủ, route, thời gian. Không ghi đè khi máy chủ là production, khi đang hiện vòng tải, hoặc sau các bước lỗi. Agent chỉ
đọc tệp khi kết quả đã lọc chưa đủ.

Một node được chỉ định bằng số thứ tự (`1.2.3`) hoặc id. Mỗi lúc chỉ có một lần chạy: gọi `run` khi một lần chạy khác đang diễn ra sẽ nhận lỗi. Với các bộ kiểm thử dài, dùng `wait: false` rồi gọi `results`, vì một số AI Agent ngừng chờ sau khoảng một phút.

### 4.1. Công cụ thiết bị (trong cầu nối)

Cầu nối bổ sung các công cụ chạy trên máy tính, cho những việc ứng dụng không tự làm được. Các công cụ này dùng được cả khi ứng dụng chưa chạy, ví dụ để cấp quyền trước lần mở đầu tiên.

| Công cụ | Tham số | Chức năng |
|---|---|---|
| `device_permission` | `app`, `permission`, `action?` (grant / revoke / reset), `platform?` | Dùng `xcrun simctl privacy` / `adb shell pm grant` để hộp thoại hỏi quyền của hệ thống không chặn bài kiểm thử. Trên iOS, hệ thống có thể khởi động lại ứng dụng, nên hãy cấp quyền trước khi ứng dụng chạy. iOS Simulator không cấp được quyền camera / thông báo theo cách này: hãy chạm vào hộp thoại hoặc kiểm thử thủ công. |
| `device_open_url` | `url`, `platform?` | Mở deep link / universal link / trang web (`simctl openurl`, `am start -d`). |
| `device_push` | `app`, `payload` | Gửi thông báo đẩy tới ứng dụng trên iOS Simulator (`simctl push`). |
| `device_ocr` | `find?`, `platform?` | Chụp toàn bộ màn hình thiết bị và đọc chữ bằng macOS Vision (tiếng Việt và tiếng Anh), mỗi văn bản một dòng kèm tọa độ tâm tính bằng pixel. Dùng cho hộp thoại hệ thống, cảnh 3D, video, bản đồ. Chỉ chạy trên macOS; lần gọi đầu tiên biên dịch một công cụ nhỏ và nạp mô hình (khoảng một phút). |

`platform` mặc định là `android` khi cầu nối đang chuyển tiếp tới một thiết bị Android, ngược lại là `ios`. Ví dụ ở dưới.

Ví dụ:

| Công cụ | Ví dụ | Ghi chú |
|---|---|---|
| `device_permission` | `{"app":"vn.butta.app","permission":"photos"}` | iOS: `simctl privacy`; Android: `pm grant` (một tên có thể ứng với nhiều quyền, ví dụ `location` = vị trí chính xác + vị trí gần đúng). `action`: `grant` (mặc định), `revoke`, `reset`. Trên iOS, hệ thống có thể khởi động lại ứng dụng, nên hãy cấp quyền trước khi ứng dụng chạy. iOS Simulator không cấp được `camera` hoặc `notifications` theo cách này: công cụ sẽ báo rõ; hãy chạm vào hộp thoại hoặc kiểm thử thủ công. |
| `device_open_url` | `{"url":"butta://post/12"}` | Deep link, universal link hoặc trang web. |
| `device_push` | `{"app":"vn.butta.app","payload":{"aps":{"alert":{"title":"Hi","body":"New post"}}}}` | Chỉ trên iOS Simulator. Thông báo đẩy trên Android cần máy chủ FCM của ứng dụng. |
| `device_ocr` | `{"find":"Allow"}` | Chụp toàn bộ màn hình thiết bị, đọc chữ bằng macOS Vision (tiếng Việt và tiếng Anh), mỗi văn bản một dòng kèm tọa độ tâm tính bằng pixel: `Not Now @382,1533`. Dùng cho hộp thoại hệ thống, cảnh 3D, video, bản đồ. Chỉ chạy trên macOS. Lần gọi đầu tiên biên dịch một công cụ nhỏ bằng `swiftc` và nạp mô hình: khoảng một phút; các lần sau dưới một giây. |

Tên quyền: `photos`, `photos-add`, `camera`, `microphone`, `location`, `location-always`, `contacts`, `calendar`, `notifications`, `motion`, `media-library`. `platform` (`ios` / `android`) mặc định là `android` khi cầu nối đang chuyển tiếp tới một thiết bị Android, ngược lại là `ios`.

Tọa độ của `device_ocr` tính theo pixel của ảnh chụp (màn hình 3x: 3 pixel cho mỗi point). BIST chạm theo văn bản, vì vậy ở các bước sau hãy dùng văn bản, không dùng tọa độ.

## 5. Khi gặp sự cố

| Hiện tượng | Nguyên nhân | Cách xử lý |
|---|---|---|
| Chỉ có các công cụ `device_*`, hướng dẫn báo "not reachable" | Ứng dụng chưa chạy, hoặc chạy mà không bật MCP server | Khởi chạy ứng dụng với `--dart-define=BIST_MCP_PORT=7357`. Các công cụ còn lại tự xuất hiện (không cần khởi động lại AI Agent). |
| `HTTP 401 (wrong or missing --token)` | Server bật `shared` và có token | Truyền `--token` hoặc đặt `BIST_MCP_TOKEN`. |
| Android: log của cầu nối báo "no Android device connected" | `adb devices` trống, hoặc không tìm thấy adb | Bật máy ảo; đặt `ANDROID_HOME`. |
| Các bước thất bại vì màn hình trống | Một hộp thoại hệ thống đang che ứng dụng | Dùng `device_ocr` để xem hộp thoại; dùng `device_permission` trước lần chạy sau. |
| `device_ocr`: "Could not build the OCR helper" | Chưa cài Xcode command line tools | `xcode-select --install` |
| `device_*` chạy trên nhầm máy ảo | Nhiều iOS Simulator đang bật | `--simulator <udid>` (`xcrun simctl list devices booted`) |

Cầu nối ghi log riêng ra stderr (AI Agent thường hiển thị trong log MCP của nó); stdout chỉ chứa thông điệp MCP.

## 6. An toàn

- Bất kỳ ai truy cập được cổng đều có thể điều khiển ứng dụng, vì vậy chỉ bật server trong các bản build kiểm thử. Giữ server trên loopback (mặc định), hoặc dùng token khi bật `shared`.
- Các request có header `Origin` không phải localhost đều bị từ chối, nên một trang web đang mở trên cùng máy tính không thể truy cập server.
- Flutter Web (`BIST_MCP_WS`): token nằm trong JavaScript của trang. Chỉ bật khi chạy trên máy của dev, không bật trong bản gửi kiểm thử viên.
- Trên máy chủ Production (`BistProvider.isProduction`), các bài kiểm thử và bước được đánh dấu `writes` bị từ chối, giống như khi kiểm thử viên chạy. `app_info` cho AI Agent biết ứng dụng đang dùng máy chủ nào. Hướng dẫn của server yêu cầu AI Agent kiểm tra điều này trước và chỉ đọc dữ liệu trên Production.
- `read_file` chỉ đọc các tệp do BIST ghi ra.
- Nội dung bài kiểm thử nhập vào ô mật khẩu (`obscureText`) được hiển thị là `***` trong log của bước, dòng `BIST|`, thông báo lỗi, `snapshot` và `screen`.

## 7. Giới hạn

- Mỗi lúc chỉ có một lần chạy trong ứng dụng; với các bộ kiểm thử dài, dùng `run` với `wait: false`, sau đó gọi `results`.
- `device_push` không gửi được tới Android; `device_permission` không cấp được quyền camera / thông báo trên iOS Simulator.
- `device_ocr` cần macOS. Trên Android, công cụ đọc ảnh từ `adb exec-out screencap`.
- Hai ứng dụng cùng lúc (nhắn tin giữa hai người dùng): khởi chạy hai cầu nối với `--port` và tên khác nhau (`bist-a`, `bist-b`).

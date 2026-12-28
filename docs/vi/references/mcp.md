# BIST qua MCP – để AI Agent điều khiển ứng dụng

[English](../../references/mcp.md) · *Tiếng Việt* &emsp;&emsp;&emsp;&emsp; [Tổng quan](../README.md) &emsp; [Kịch bản](scripts.md) &emsp; [Cài đặt](install.md) &emsp; **MCP**  

Một AI Agent như Claude Code, Cursor hay Codex có thể kiểm thử ứng dụng có BIST theo đúng cách một kiểm thử viên vẫn làm:
liệt kê và chạy kịch bản, chạy các bước do chính nó viết ngay lúc đó, đọc nội dung màn hình dưới dạng chữ, đọc kết quả,
log và ảnh chụp màn hình. Cách này dùng được trên máy ảo, trên thiết bị thật và cả trong bản Release.

Để làm được việc đó cần hai phần nhỏ:

- **MCP Server** chạy *bên trong ứng dụng*. Bạn bật nó trong mã nguồn bằng `Bist.instance.serveMcp()`, hoặc bật lúc
  build bằng `--dart-define=BIST_MCP_PORT=7357`. Đây là một [MCP](https://modelcontextprotocol.io) server dùng
  Streamable HTTP và trả lời bằng JSON, không cần cài thêm package nào.
- **MCP Bridge** (cầu nối) chạy *trên máy tính*. Mã của nó nằm ở `bin/bist_mcp.dart`, và AI Agent tự khởi chạy nó bằng
  `dart run flutter_bist:bist_mcp`. Cầu nối chuyển thông điệp của AI Agent tới ứng dụng và tự chạy `adb forward` khi dùng
  Android. Ngoài ra, cầu nối còn có thêm các công cụ `device_*` cho những việc ứng dụng không tự làm được từ bên trong:
  cấp quyền hệ thống, mở deep link, gửi thông báo đẩy, và đọc chữ trên toàn bộ màn hình thiết bị, kể cả hộp thoại của
  hệ thống.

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

Hai bên chia việc như sau:

- Các công cụ của ứng dụng (`app_info`, `run_steps`, `snapshot`…) được cầu nối chuyển tới MCP Server bên trong ứng dụng.
- Các công cụ có tên bắt đầu bằng `device_` chạy ngay trên máy tính, nên dùng được cả khi ứng dụng chưa chạy.
- Cầu nối chỉ dùng `dart:io`. Ngoài flutter_bist ra, bạn không phải cài thêm gì.

Skill [skills/bist-mcp](../skills/bist-mcp/SKILL.md) hướng dẫn AI Agent cách kiểm thử cho tốt bằng các công cụ này; skill [skills/bist-write](../skills/bist-write/SKILL.md) hướng dẫn cách viết kịch bản.

## 1. MCP Server (trong ứng dụng)

Server chỉ nên chạy trong các bản build dành cho kiểm thử. Bạn có thể khởi chạy nó trong mã nguồn:

```dart
await Bist.init(scriptAssets: 'assets/bist/');
if (isTestBuild) await Bist.instance.serveMcp(); // cổng 7357, chỉ nghe trên loopback
```

Hoặc bật lúc chạy hay build ứng dụng mà không cần sửa mã nguồn. Khi đó `Bist.init` sẽ tự khởi chạy server:

```bash
flutter run --dart-define=BIST_MCP_PORT=7357
flutter build apk --dart-define=BIST_MCP_PORT=7357 --dart-define=BIST_MCP_TOKEN=<token>
```

Mỗi tùy chọn có thể khai báo trong mã nguồn (tham số của `serveMcp`) hoặc lúc build (một `--dart-define`):

| Tùy chọn | Trong `serveMcp` | Bằng `--dart-define` | Tác dụng |
|---|---|---|---|
| Cổng | `port:`. Mặc định là 7357; `0` nghĩa là lấy một cổng trống bất kỳ. | `BIST_MCP_PORT` | Cổng mà server lắng nghe. Với `--dart-define`, giá trị `0` hoặc không khai báo nghĩa là không khởi chạy server. |
| Mọi giao diện mạng | `shared: true` | `BIST_MCP_SHARED=true` | Server nghe trên mọi giao diện mạng, để thiết bị kết nối qua Wi-Fi truy cập được. Nếu không bật, server chỉ nghe trên loopback. |
| Token | `token:` | `BIST_MCP_TOKEN` | AI Agent phải gửi kèm `Authorization: Bearer <token>`. Khi bật `shared` mà không đưa token, server tự tạo một token và in ra. |

Khi khởi chạy, ứng dụng in ra `BIST|{"mcp":"http://localhost:7357/mcp"}`. Gọi `Bist.instance.stopMcp()` để dừng server.

Trình duyệt không mở được cổng để lắng nghe, nên trên web chiều kết nối đảo lại: ứng dụng tự nối tới cầu nối (xem
[2.5](#25-flutter-web-ứng-dụng-nối-tới-cầu-nối)).

Không bao giờ bật server trong bản phát hành lên store. Bất kỳ ai truy cập được cổng đều có thể điều khiển ứng dụng (xem
[An toàn](#6-an-toàn)).

## 2. MCP Bridge (trên máy tính)

### 2.1. Thêm vào AI Agent (một lần cho mỗi dự án)

Chạy lệnh trong thư mục dự án ứng dụng. Dự án đã phụ thuộc vào flutter_bist, nên ở đó `dart run flutter_bist:bist_mcp`
mới tìm được cầu nối. Chọn dòng ứng với AI Agent và nền tảng bạn dùng:

| AI Agent | Lệnh hoặc cấu hình |
|---|---|
| Claude Code, Android | `claude mcp add bist -- dart run flutter_bist:bist_mcp` |
| Claude Code, iOS Simulator | `claude mcp add bist -- dart run flutter_bist:bist_mcp --no-adb` |
| Cursor, Codex và các AI Agent khác (`.mcp.json`) | `{"mcpServers": {"bist": {"command": "dart", "args": ["run", "flutter_bist:bist_mcp", "--no-adb"]}}}` |

Sau đó khởi động lại phiên của AI Agent để nó nạp server mới; chưa khởi động lại thì AI Agent chưa thấy các công cụ.
Trong Claude Code, kiểm tra bằng `/mcp`: `bist` phải ở trạng thái đã kết nối.

### 2.2. Tùy chọn

| Tùy chọn | Mặc định | Tác dụng |
|---|---|---|
| `--port <n>` | `$BIST_MCP_PORT`, nếu không có thì 7357 | Cổng của server trong ứng dụng. Đặt khi ứng dụng dùng cổng khác. |
| `--device <id>` | `$ANDROID_SERIAL`; nếu không có thì thiết bị duy nhất trong `adb devices`, hoặc thiết bị đầu tiên khi có nhiều thiết bị | Thiết bị Android cần chuyển tiếp cổng. |
| `--token <t>` | `$BIST_MCP_TOKEN` | Token của server trong ứng dụng, cần khi server bật `shared`. |
| `--host <h>` | `localhost` | Với thiết bị kết nối qua Wi-Fi, ghi địa chỉ IP của thiết bị. Khi đó cầu nối không chạy adb forward. |
| `--no-adb` | Tắt | Không dùng adb. Dùng cho iOS Simulator và ứng dụng desktop. |
| `--simulator <id>` | `booted` | Khi đang bật nhiều iOS Simulator, chọn máy mà các công cụ `device_*` sẽ dùng. |
| `--ws-port <n>` | `$BIST_MCP_WS_PORT` | Dành cho Flutter Web. Thay vì gọi vào ứng dụng, cầu nối chờ ứng dụng nối tới `ws://127.0.0.1:<n>/bist-ws` (xem [2.5](#25-flutter-web-ứng-dụng-nối-tới-cầu-nối)). Không dùng adb. |
| `--out <dir>` | `$BIST_OUT` | Thư mục cầu nối lưu tệp. Tệp snapshot nằm ở `<dir>/snapshot/<nền tảng>/<tên màn>.txt`, mỗi màn một tệp, ghi đè mỗi lần. Đường dẫn tương đối trong `out` của `screenshot` cũng tính từ thư mục này. Khi có `--ws-port`, cầu nối lưu thêm tệp của mỗi lần `run` / `run_steps` (log, ảnh, `junit.xml`) vào `<dir>/runs/web/<lần chạy>/`, vì trình duyệt chỉ giữ chúng trong bộ nhớ. Không đặt tùy chọn này thì không lưu gì. |

### 2.3. Những việc cầu nối tự xử lý

- **Ứng dụng chưa chạy.** Cầu nối tự trả lời AI Agent, khi đó chỉ có các công cụ `device_*`, và cứ 2 giây kiểm tra lại
  một lần. Khi ứng dụng đã chạy, cầu nối gửi `notifications/tools/list_changed`, và các công cụ của ứng dụng xuất hiện
  mà không cần khởi động lại AI Agent.
- **Máy ảo khởi động lại hoặc ứng dụng được cài lại.** Khi một request thất bại, cầu nối chạy lại `adb forward` và thử
  lại request đó một lần.
- **Tìm adb.** Cầu nối tìm adb trong `ANDROID_HOME`, `ANDROID_SDK_ROOT` và `PATH`.
- **Log.** Cầu nối ghi log ra stderr, AI Agent thường hiển thị phần này trong log MCP của nó. stdout chỉ chứa thông điệp
  MCP.

### 2.4. Không dùng cầu nối: kết nối trực tiếp qua HTTP

AI Agent cũng có thể nói chuyện thẳng với server trong ứng dụng. Cần làm gì tùy vào nơi ứng dụng chạy:

| Nơi ứng dụng chạy | Cách làm |
|---|---|
| iOS Simulator, hoặc ứng dụng macOS, Windows, Linux | Không cần cài đặt gì. Dùng `http://localhost:7357/mcp`. |
| Máy ảo Android hoặc thiết bị cắm USB | Chạy `adb forward tcp:7357 tcp:7357`, sau đó dùng `http://localhost:7357/mcp`. |
| Thiết bị kết nối qua Wi-Fi | Khởi chạy server với `shared: true` kèm token, sau đó dùng `http://<IP của thiết bị>:7357/mcp`. |

Trong Claude Code, dòng đầu dưới đây dùng cho địa chỉ trên máy, dòng thứ hai cho thiết bị qua Wi-Fi có token:

```bash
claude mcp add --transport http bist http://localhost:7357/mcp
claude mcp add --transport http bist http://192.168.1.20:7357/mcp --header "Authorization: Bearer <token>"
```

Không dùng cầu nối thì không có các công cụ `device_*` và không có tệp snapshot.

### 2.5. Flutter Web: ứng dụng nối tới cầu nối

Trang web trong trình duyệt không mở được cổng, nên chiều kết nối đảo lại. Cầu nối lắng nghe trên máy tính, còn ứng dụng
nối tới nó qua WebSocket. Mọi thứ khác, gồm các công cụ và kết quả, giống hệt khi chạy trên điện thoại.

Có hai bước: AI Agent khởi chạy cầu nối, rồi bạn chạy ứng dụng trên Chrome và trỏ nó tới cầu nối. Hai bên dùng chung
một token.

```bash
# 1. Thêm cầu nối vào AI Agent (một lần cho mỗi dự án)
claude mcp add bist -- dart run flutter_bist:bist_mcp --ws-port 7358 --token <token> --out build/bist

# 2. Chạy ứng dụng trên Chrome, chỉ tới cầu nối
flutter run -d chrome --dart-define=BIST_MCP_WS=ws://127.0.0.1:7358/bist-ws --dart-define=BIST_MCP_TOKEN=<token>
```

Thay cho `--dart-define`, bạn cũng có thể nối trong mã nguồn:
`await Bist.instance.connectMcp(Uri.parse('ws://127.0.0.1:7358/bist-ws'), token: '<token>')`.

Khi trang tải lại hoặc cầu nối khởi động lại, ứng dụng cứ 2 giây thử nối lại một lần, và cầu nối báo cho AI Agent biết các
công cụ đã có lại.

Những điều cần biết khi chạy trên web:

- `flutter run -d chrome` mỗi lần đều mở Chrome với một hồ sơ trống. Những gì ứng dụng lưu trong `localStorage` (máy chủ
  đã chọn, phiên đăng nhập, nguồn kịch bản BIST) đều mất, nên sau mỗi lần chạy cần vài bước để đặt lại.
- Cầu nối chỉ nghe trên `127.0.0.1`. Nó từ chối request có `Origin` không phải localhost (403) và request có token sai
  (401).
- Token được build vào JavaScript của trang, nên ai mở trang cũng đọc được. Chỉ dùng trên máy của lập trình viên, không
  bật trong bản gửi kiểm thử viên hay bản phát hành.
- Trên web, BIST giữ tệp của các lần chạy trong bộ nhớ, tối đa 20 lần gần nhất. Có `--out` thì sau mỗi `run` /
  `run_steps`, cầu nối chép chúng về `<out>/runs/web/<lần chạy>/`. Kiểm thử viên không có cầu nối thì bấm nút tải trên
  dòng của lần chạy trong bảng BIST để lưu lại; nút này cho một tệp HTML gồm log, ảnh và `junit.xml`.

## 3. Sử dụng

Bạn không phải tự gọi công cụ. AI Agent tự gọi; bạn chỉ cần nói bằng lời, ví dụ "mở Sổ ngày, thêm một bài và kiểm tra
đã lưu". Một lượt kiểm thử thường diễn ra như sau:

1. `app_info` cho biết ứng dụng đang dùng máy chủ nào. Nếu là Production thì dừng lại.
2. Khi tính năng cần quyền ảnh, vị trí, micro…, `device_permission` cấp quyền trước khi ứng dụng chạy.
3. `snapshot` kèm `find` hoặc `only` chỉ trả về các dòng cần, ví dụ `e3 button "Save" #save @120,640`. Cách này tốn ít
   token hơn nhiều so với ảnh chụp màn hình. Toàn bộ màn hình vẫn nằm trong tệp snapshot (khi có `--out`).
4. `tap_ref` chạm vào một phần tử, còn `run_steps` chạy cả một luồng
   (`[{"cmd":"tap","label":"Diary"},{"cmd":"input","label":"Title","value":"Hi"}]`).
5. Khi một bước thất bại, `logs` với `errors: true` cho thấy lỗi gì, sau đó `read_file` mở log của bước đó.
6. `screenshot` chỉ dùng khi có người cần xem màn hình. Có `out` thì ảnh được lưu ra tệp và chỉ trả về đường dẫn.

## 4. Công cụ

| Công cụ | Tham số | Kết quả |
|---|---|---|
| `app_info` | không có | Thông tin về ứng dụng, thiết bị và máy chủ ứng dụng đang dùng (chi tiết ở dưới). |
| `list_scripts` | `node?`, `depth?` | Dàn ý các kịch bản và ca kiểm thử (chi tiết ở dưới). |
| `get_script` | `node` | JSON của node: các bước, các unit `pre` / `after` và các node con. |
| `run` | `node`, `wait?` (true), `skipTester?` (true), `settings?`, `tags?`, `locales?`, `sizes?` | Chạy một kịch bản hoặc ca kiểm thử và trả về cây kết quả (chi tiết ở dưới). |
| `run_steps` | `steps`, `name?`, `writes?`, `locale?`, `find?`, `only?` | Chạy các bước vừa viết và cho biết màn hình lúc kết thúc (chi tiết ở dưới). |
| `results` | `run?` | Danh sách các lần chạy, trong đó 0 là lần mới nhất. Có `run` thì trả cây kết quả của lần chạy đó. |
| `read_file` | `path` | Tệp `.log` trả về dạng văn bản, tệp `.jpg` trả về dạng ảnh. Chỉ đọc được các tệp trong `tempDir()/bist`. |
| `screenshot` | `out?` | Ảnh màn hình hiện tại (JPEG). Có `out` (chỉ qua cầu nối) thì ảnh được lưu ra tệp đó, tính tương đối theo `--out`, và chỉ trả về đường dẫn, nhờ vậy ảnh không chiếm ngữ cảnh của AI Agent. |
| `screen` | không có | Các văn bản đang hiển thị (tối đa 40) và route hiện tại. |
| `snapshot` | `find?`, `only?`, `max?` (60), `diff?`, `look?` | Nội dung màn hình dưới dạng các dòng ngắn, mỗi phần tử một dòng (chi tiết ở dưới). |
| `check_scripts` | không có | Các bước của kịch bản đã nạp sẽ lỗi ở màn này (chi tiết ở dưới). |
| `tap_ref` | `ref` | Chạm vào phần tử có mã ref này trong lần `snapshot` gần nhất, rồi trả về snapshot mới. Mã ref chỉ dùng được tới lần snapshot tiếp theo. Nếu bảng BIST đang mở thì nó được đóng trước. |
| `logs` | `errors?`, `tag?`, `find?`, `limit?` (30) | Các log mới nhất của ứng dụng, mỗi log một dòng ngắn (chi tiết ở dưới). |

Giá trị trong ngoặc sau một tham số là giá trị mặc định của nó.

**`app_info`** cho AI Agent biết về ứng dụng đang kết nối:

- ứng dụng, phiên bản, thiết bị, máy chủ, và `production`;
- `locale`: ngôn ngữ ứng dụng đang hiển thị;
- route hiện tại, kèm `page` khi có một trang mở bằng `Navigator.push` đè lên mà router không biết;
- có lần chạy nào đang diễn ra không;
- `network`: các thiết lập `offline` và `mockApi` còn giữ từ lần chạy trước (`keep: true`);
- `toggles`: các công tắc thử nghiệm của ứng dụng, dạng `{id, label, on}`, bật tắt bằng bước `toggle`;
- `appId`, dạng `<nền tảng>:<package>`, dùng để so với `appIds` của kịch bản.

**`list_scripts`** trả về dàn ý. Dòng của một kịch bản có dạng
`1 [script] Tên (id: …) {apps: …, published …, settings: account=test, old format, …}`, dòng của một ca kiểm thử có
dạng `1.2.3 [case] Tên (id: …) – trạng thái lần chạy gần nhất {writes, tester, manual}`. Các unit `pre` và `after` của
kịch bản được liệt kê cùng với kịch bản.

**`run`** chạy node cùng các điều kiện trước của nó: unit `pre` của kịch bản chạy đầu tiên, unit `after` chạy cuối cùng.
Sau đó công cụ trả về cây kết quả: với mỗi bài kiểm thử có trạng thái, `error`, `appErrors` (lỗi ứng dụng ném ra trong lúc chạy, không làm bài hỏng), `dir` và `files`, kèm `warnings` như
định dạng cũ hay khác phiên bản. Các bài kiểm thử nằm ngoài node được chọn không được đưa vào.

- `settings: {"account": "review"}` đặt cài đặt lần chạy của kịch bản, thay cho hộp thoại mà kiểm thử viên chọn. Id lạ
  hoặc giá trị sai bị từ chối; cài đặt nào không ghi thì dùng giá trị mặc định.
- `locales: ["en"]`, `sizes: ["phone"]` chỉ chạy các [ngôn ngữ, khổ màn](scripts.md#locales) này của kịch bản. Không ghi thì chạy hết;
  từ hai lượt trở lên thì câu trả lời là `runs`, mỗi lượt một cây kết quả, kèm `variant`.
- `tags: ["DN-001"]` chỉ chạy các bài trong node có một trong các nhãn này, kèm những gì chúng cần, trong một lần chạy.
  Không có bài nào mang nhãn đó thì báo lỗi.
- `mode` là `quick` (chỉ các kịch bản chính, có cờ `main` trong `list_scripts`), `full` (mặc định) hoặc `deep` (chạy full rồi
  thêm các bài BIST tự sinh từ biểu mẫu; các bài này tạo dữ liệu và không bao giờ chạy trên Production). Xem
  [Quick test, Full test và Deep test](scripts.md#run-modes). Bài tự sinh có trạng thái `review` thì người hoặc AI Agent
  phải đọc `note` của nó rồi kết luận.
- Khi một unit `pre` hỏng, kết quả là "Blocked". Bài có `needs` chưa đạt cũng là "Blocked", kèm `id` của bài chưa đạt. Kịch bản dành cho ứng dụng khác cho kết quả "Not applicable".

**`run_steps`** chạy các bước AI Agent vừa viết, như một bài kiểm thử không được lưu lại. Các bước viết bằng JSON của
kịch bản, tên lệnh nằm ở khoá `cmd`, ví dụ `{"cmd":"tap","label":"Save"}` hoặc `{"cmd":"runTest","script":"login"}`.
`steps` cũng có thể là một chuỗi JSON hoặc chỉ một bước.

- Chạy xong, công cụ cho biết màn hình lúc kết thúc: `Ended on: screen <tên> · route … · N elements`. Có `find` hoặc
  `only` thì kèm các dòng khớp, giống `snapshot`. Cầu nối lưu tệp snapshot của màn đó, trừ khi các bước bị lỗi.
- AI Agent hay viết nhầm tên khoá. Các tên này được tự đổi và liệt kê lại: `command` / `action` → `cmd`, `key` → `id`,
  `text` → `label`, runTest `id` → `script`, nav `route` → `path`, mockApi `url` → `api`…
- Bước viết sai thì không được chạy. Kết quả có một dòng cho mỗi lỗi, ví dụ
  `step 2 (tap): tap has no parameter "labl" – did you mean "label"?`, rồi tới `Screen now:` (màn hình hiện tại).
- `locale` là ngôn ngữ mà các bước được viết theo. Ứng dụng chuyển sang ngôn ngữ đó trước, chạy xong thì chuyển lại. Nếu
  bước tìm theo chữ bị lỗi mà không có `locale`, kết quả thêm một dòng nêu ngôn ngữ của ứng dụng.

**`snapshot`** mô tả nội dung màn hình. Dòng đầu là `screen <tên> · route … · N elements`. Sau đó mỗi phần tử một dòng,
ví dụ `e3 button "Save" #save disabled @x,y`, lần lượt là mã ref, loại, văn bản, `Key`, trạng thái và tâm.

- Dòng nào được trả về: có `find` thì chỉ các phần tử có văn bản hoặc `Key` chứa chữ đó (không phân biệt hoa thường và
  dấu tiếng Việt). Có `only` thì chỉ các loại được liệt kê, ví dụ `"button,input"`. Không có cả hai thì trả nút, ô nhập,
  ô chọn, không trả văn bản thường.
- Khi `find` không khớp gì, công cụ gợi ý tối đa 3 dòng gần giống. Việc so sánh dựa trên nhãn hoặc `Key`, có cả khi bỏ
  khoảng trắng và gạch nối (`logout` ~ `Log out`).
- Nhãn của nút gộp mọi chữ bên trong nó: tooltip, Semantics label và văn bản. Ví dụ một thẻ sẽ có nhãn
  `Tên · @tài-khoản · TB`, chữ viết tắt của ảnh đại diện để cuối. Nút không có chữ bên trong thì lấy tooltip ngay bên
  ngoài, không có nữa thì dùng `icon:<tên>`. Nút nhỏ hơn nằm trong một thẻ bấm được, như nút Thích, có dòng riêng.
- Nhãn dài hơn 60 ký tự bị cắt (`…`). `Key` vẫn được giữ, kể cả Key nằm bên trong nút (ví dụ `KeyedSubtree` của thẻ),
  cùng với trạng thái và tâm.
- Văn bản nằm trong một nút đã liệt kê thì không lặp lại. Ô mật khẩu hiển thị `***`.
- Bước `tap` theo chữ nhận cả nhãn gộp chép từ một dòng snapshot (`Me · AF`).
- `look: true` thêm màu, nền, độ tương phản, phông và cỡ của từng phần tử vào dòng của nó, để so với thiết kế hoặc để
  viết [điều kiện giao diện](scripts.md#look).
- Khi đang mở hộp thoại, bottom sheet hay menu, phần tử nằm dưới lớp chắn của nó bị bỏ qua, và dòng đầu ghi
  `(N under the dialog left out)`.
- Khi dùng cầu nối có `--out`, mọi phần tử được lưu vào tệp của màn (xem "Tệp snapshot" ở dưới). `diff: true` trả về các
  dòng đã đổi so với tệp đó, `diff: "<đường dẫn>"` so với một tệp khác.

**`check_scripts`** tìm các bước của kịch bản đã nạp có chạy ở màn này nhưng phần tử của bước không có trên màn lúc này,
tức là kịch bản sẽ lỗi ở đây. Một bước được coi là chạy ở màn này khi nó nằm sau một `nav` tới route của màn mà chưa chạm
gì ở giữa, hoặc khi bước có `route:`. Công cụ không chờ và không cuộn. Khi có những bước như vậy, `snapshot` thêm dòng
`scripts: N steps not on this screen`. Tiếp theo là các cảnh báo, tối đa 20 dòng, cho những bước tìm theo chữ trong một
bộ hay ca kiểm thử không đặt `locale`. Kiểm thử viên xem được cùng báo cáo này qua nút ☑ "Kiểm kịch bản" ở mục Test
script (Kịch bản) của bảng BIST.

**`logs`** trả về các log mới nhất của ứng dụng, như lời gọi API và lỗi, mỗi log một dòng ngắn, cũ trước mới sau. Giá trị
của các khoá trông giống bí mật được ẩn đi. `find` chỉ giữ các dòng có tag hoặc dữ liệu chứa chữ đó (không phân biệt hoa
thường và dấu tiếng Việt). Kết quả có cả dòng của chính BIST: `BIST offline GET /đường-dẫn` cho mỗi request bị `offline`
chặn, và `BIST mockApi 404 GET /đường-dẫn` cho mỗi request được giả lập.

**Bảng BIST** (`BistView.overlay`) không xuất hiện trong `snapshot`, và các bước không bao giờ tìm thấy nó. Khi bảng đang
mở, `snapshot` báo `BIST panel is open over the app …`. `run`, `run_steps` và `tap_ref` đóng bảng trước khi thao tác với
ứng dụng, và bảng giữ nguyên trạng thái đóng, giống như sau một lần chạy bắt đầu từ bảng. Bước nhắm vào nút BIST sẽ lỗi
với thông báo `… cannot tap the BIST button …`.

**Tệp snapshot** (cầu nối có `--out`). `snapshot` và `run_steps` lưu mọi phần tử của màn vào
`<out>/snapshot/<nền tảng>/<tên màn>.txt`. Tệp không có mã ref và toạ độ, nên có thể so hai tệp theo từng dòng. AI Agent
chỉ đọc tệp này khi kết quả đã lọc chưa đủ.

- Tên màn là route bỏ tham số (`/post/123?x=1` → `post_id`).
- Một trang mở bằng `Navigator.push` đè lên route của router thì thêm `-page-<lớp>`, vì router vẫn báo route nằm bên
  dưới: `explore-page-profile-screen`. Trang có tên riêng thì dùng tên của nó.
- Đang mở hộp thoại hoặc bottom sheet thì thêm `-dialog-<tiêu đề>`, hoặc theo tab đang chọn của `TabBar` thì thêm
  `-tab-<tab>`.
- Mỗi màn một tệp, ghi đè mỗi lần. Các dòng đầu ghi ứng dụng, thiết bị, máy chủ, route và thời gian.
- Tệp không bị ghi đè khi máy chủ là Production, khi đang hiện vòng tải, hoặc sau các bước bị lỗi.

**Node và lần chạy.** Một node được chỉ định bằng số thứ tự (`1.2.3`) hoặc id. Mỗi lúc chỉ có một lần chạy: gọi `run`
khi một lần chạy khác đang diễn ra sẽ nhận lỗi. Với các bộ kiểm thử dài, dùng `wait: false` rồi gọi `results`, vì một
số AI Agent ngừng chờ sau khoảng một phút.

### 4.1. Công cụ thiết bị (trong cầu nối)

Cầu nối có thêm các công cụ chạy trên máy tính, cho những việc ứng dụng không tự làm được. Các công cụ này dùng được cả
khi ứng dụng chưa chạy, ví dụ để cấp quyền trước lần mở đầu tiên.

| Công cụ | Tham số | Chức năng |
|---|---|---|
| `device_permission` | `app`, `permission`, `action?` (grant / revoke / reset), `platform?` | Đặt quyền bằng `xcrun simctl privacy` hoặc `adb shell pm grant`, để hộp thoại hỏi quyền của hệ thống không chặn bài kiểm thử. |
| `device_open_url` | `url`, `platform?` | Mở deep link, universal link hoặc trang web (`simctl openurl`, `am start -d`). |
| `device_push` | `app`, `payload` | Gửi thông báo đẩy tới ứng dụng trên iOS Simulator (`simctl push`). |
| `device_ocr` | `find?`, `platform?` | Chụp toàn bộ màn hình thiết bị và đọc chữ bằng macOS Vision (tiếng Việt và tiếng Anh). Mỗi văn bản một dòng, kèm toạ độ tâm tính bằng pixel. |

Ví dụ:

| Công cụ | Ví dụ | Ghi chú |
|---|---|---|
| `device_permission` | `{"app":"com.example.app","permission":"photos"}` | iOS dùng `simctl privacy`; Android dùng `pm grant`, và một tên có thể ứng với nhiều quyền (ví dụ `location` gồm vị trí chính xác và vị trí gần đúng). `action` là `grant` (mặc định), `revoke` hoặc `reset`. Trên iOS, hệ thống có thể khởi động lại ứng dụng, nên hãy cấp quyền trước khi ứng dụng chạy. iOS Simulator không đặt được `camera` hoặc `notifications` theo cách này; công cụ sẽ báo rõ, và bạn chạm vào hộp thoại hoặc kiểm thử thủ công. |
| `device_open_url` | `{"url":"example://post/12"}` | Mở deep link, universal link hoặc trang web. |
| `device_push` | `{"app":"com.example.app","payload":{"aps":{"alert":{"title":"Hi","body":"New post"}}}}` | Chỉ chạy trên iOS Simulator. Thông báo đẩy trên Android cần máy chủ FCM của ứng dụng. |
| `device_ocr` | `{"find":"Allow"}` | Mỗi văn bản một dòng kèm toạ độ tâm tính bằng pixel, ví dụ `Not Now @382,1533`. Dùng cho hộp thoại hệ thống, cảnh 3D, video, bản đồ. Chỉ chạy trên macOS. Lần gọi đầu tiên biên dịch một công cụ nhỏ bằng `swiftc` và nạp mô hình, mất khoảng một phút; các lần sau dưới một giây. |

Tên quyền gồm `photos`, `photos-add`, `camera`, `microphone`, `location`, `location-always`, `contacts`, `calendar`,
`notifications`, `motion` và `media-library`. `platform` (`ios` hoặc `android`) mặc định là `android` khi cầu nối đang
chuyển tiếp tới một thiết bị Android, ngược lại là `ios`.

Toạ độ của `device_ocr` tính theo pixel của ảnh chụp; với màn hình 3x thì 3 pixel ứng với một point. BIST chạm theo văn
bản, nên ở các bước sau hãy dùng văn bản, không dùng toạ độ.

## 5. Khi gặp sự cố

| Hiện tượng | Nguyên nhân | Cách xử lý |
|---|---|---|
| Chỉ có các công cụ `device_*`, và hướng dẫn báo "not reachable". | Ứng dụng chưa chạy, hoặc chạy mà không bật MCP server. | Khởi chạy ứng dụng với `--dart-define=BIST_MCP_PORT=7357`. Các công cụ còn lại tự xuất hiện, không cần khởi động lại AI Agent. |
| `HTTP 401 (wrong or missing --token)` | Server bật `shared` và có token. | Truyền `--token` hoặc đặt `BIST_MCP_TOKEN`. |
| Android: log của cầu nối báo "no Android device connected". | `adb devices` không có thiết bị nào, hoặc không tìm thấy adb. | Bật máy ảo, và đặt `ANDROID_HOME`. |
| Các bước thất bại trên một màn hình trống. | Một hộp thoại hệ thống đang che ứng dụng. | Dùng `device_ocr` để xem hộp thoại, và dùng `device_permission` trước lần chạy sau. |
| `device_ocr` báo "Could not build the OCR helper". | Chưa cài Xcode command line tools. | Chạy `xcode-select --install`. |
| Các công cụ `device_*` chạy nhầm máy ảo. | Đang bật nhiều máy ảo. | Khởi chạy cầu nối với `--simulator <udid>`; `xcrun simctl list devices booted` cho biết các mã máy. |

Cầu nối ghi log riêng ra stderr, AI Agent thường hiển thị phần này trong log MCP của nó. stdout chỉ chứa thông điệp MCP.

## 6. An toàn

- Bất kỳ ai truy cập được cổng đều có thể điều khiển ứng dụng, vì vậy chỉ bật server trong các bản build kiểm thử. Giữ
  server trên loopback (mặc định), hoặc dùng token khi bật `shared`.
- Request có header `Origin` không phải localhost đều bị từ chối, nên một trang web đang mở trên cùng máy tính không thể
  truy cập server.
- Flutter Web (`BIST_MCP_WS`): token nằm trong JavaScript của trang. Chỉ bật khi chạy trên máy của lập trình viên, không
  bật trong bản gửi kiểm thử viên.
- Trên máy chủ Production (`BistProvider.isProduction`), các bài kiểm thử và bước được đánh dấu `writes` bị từ chối,
  giống như khi kiểm thử viên chạy. `app_info` cho AI Agent biết ứng dụng đang dùng máy chủ nào, và hướng dẫn của server
  yêu cầu AI Agent kiểm tra điều này trước, chỉ đọc dữ liệu khi ở Production.
- `read_file` chỉ đọc các tệp do BIST ghi ra.
- Những gì bài kiểm thử nhập vào ô mật khẩu (`obscureText`) được hiển thị là `***` trong log của bước, dòng `BIST|`,
  thông báo lỗi, `snapshot` và `screen`.

## 7. Giới hạn

- Mỗi lúc chỉ có một lần chạy trong ứng dụng. Với các bộ kiểm thử dài, gọi `run` với `wait: false`, sau đó gọi
  `results`.
- `device_push` không gửi được tới Android, và `device_permission` không đặt được quyền camera hay thông báo trên iOS
  Simulator.
- `device_ocr` cần macOS. Trên Android, công cụ đọc màn hình bằng `adb exec-out screencap`.
- Để điều khiển hai ứng dụng cùng lúc, ví dụ nhắn tin giữa hai người dùng, hãy khởi chạy hai cầu nối với `--port` khác
  nhau và tên khác nhau (`bist-a`, `bist-b`).

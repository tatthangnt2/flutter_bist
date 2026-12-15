# Danh sách lệnh

[English](../commands.md) · *Tiếng Việt* &emsp;&emsp;&emsp;&emsp; [Tổng quan](../../README.vi.md) &emsp; [Kịch bản](scripts.md) &emsp; **Tập lệnh** &emsp; [Cài đặt](install.md) &emsp; [MCP](mcp.md)  

Mọi lệnh kịch bản dùng được, kèm tùy chọn. Kịch bản gồm những gì và cách viết: [Kịch bản](scripts.md).

Kịch bản sử dụng định dạng JSON `schema: 5` (tệp `schema: 4` – gốc là `BistSuite` – vẫn nạp được, kèm cảnh báo "old format"). Các hàm khởi tạo (Builder) có cùng tên trong TypeScript (`import … from 'flutter_bist'`, truyền tùy chọn bằng object: `tap({ text: 'Send' }`) và Dart (`package:flutter_bist/flutter_bist.dart`, sử dụng named parameters: `tap(text: 'Send')`).

Trong Dart, mỗi lệnh là một class kế thừa `BistAction` (`<Command>BistAction`: `TapBistAction`, `InputBistAction`, …). Tên lệnh chính là hàm khởi tạo của class: `final tap = TapBistAction.new;` – `tap(...)` và `TapBistAction(...)` có cách hoạt động tương đương.

## Cấu trúc kịch bản

| Thành phần | Ý nghĩa |
|---|---|
| `BistScript` | Gốc của mọi tệp kịch bản, `id` trùng tên tệp. `appIds` (`{"android:vn.butta.app": "1.107.0"}`: `<nền tảng>:<package>` → số phiên bản kịch bản viết cho; ứng dụng khác thì cả kịch bản là "Not applicable", khác phiên bản thì vẫn chạy kèm cảnh báo), `publish` / `publishDate` / `createDate` / `lastModify` (ai xuất bản, khi nào; hiện ở bảng BIST), `data`, `settings` (bên dưới), `pre` / `after`: các **unit** chạy một lần trước / sau mọi `units` (`after` luôn chạy; một unit `pre` hỏng thì các bài là "Blocked"). |
| `BistSuite` | Các phần tử con hoạt động độc lập: một phần tử bị lỗi không làm dừng các phần tử còn lại. `pre` / `after` (các bước) được thực hiện trước / sau **mỗi** phần tử con. |
| `BistSequence` | Các phần tử con chạy tuần tự (dùng chung `{{now}}` và các biến). Khi một phần tử bị lỗi, các phần tử còn lại sẽ bị bỏ qua. Khi chạy riêng một phần tử con, các phần tử đứng trước nó cũng sẽ được chạy trước. `pre` / `after` chỉ chạy một lần. |
| `BistCase` | Một bài kiểm thử, bao gồm `steps` và các hành động `pre` / `after` riêng. |

Mọi node (`BistUnit` là class cơ sở của cả ba thành phần trên) đều hỗ trợ các thuộc tính:

| Thuộc tính | Ý nghĩa |
|---|---|
| `name` | Tên hiển thị. |
| `id` | Mã định danh duy nhất, chỉ sử dụng các ký tự `[A-Za-z0-9._-]`. Dùng cho `runTest` và `BIST_RUN_IDS`. |
| `data` | Giá trị cho `{{data.khoá}}`, gộp kịch bản → bộ → bài, nút gần nhất thắng. Không để bí mật ở đây – dùng `tc()`. (`minVersion` / `maxVersion` đã bỏ từ schema 5; trong tệp cũ bị bỏ qua kèm cảnh báo: kiểm điều kiện trong `pre`.) |
| `manual` | Lý do không thể tự động hóa kiểm thử. Kết quả hiển thị "Needs a tester", không được tính là lỗi. |
| `writes` | Đánh dấu kịch bản có tạo mới hoặc thay đổi dữ liệu. Các kịch bản này sẽ bị từ chối chạy trên máy chủ Production. |
| `locale` | Ngôn ngữ các bước được viết theo (`vi`, `en-US`): trước bước đầu (trước cả `pre` của bộ) ứng dụng được chuyển sang ngôn ngữ này bằng `BistProvider.switchLocale`, chạy xong thì chuyển lại. Node con kế thừa. Ứng dụng chưa cài `switchLocale` mà đang đúng ngôn ngữ thì vẫn chạy; khác ngôn ngữ thì node báo lỗi trước bước đầu, không chạy bước nào. |
| `tags` | Danh sách nhãn, ví dụ mã ca kiểm thử trong kho ca (`DN-001`) hoặc nhóm (`smoke`). Node con kế thừa nhãn của node cha. `--dart-define=BIST_RUN_TAGS=smoke` chạy mọi bài kiểm thử có một trong các nhãn đó. Nhãn được ghi vào `junit.xml`. Mỗi nhãn không chứa khoảng trắng hoặc dấu phẩy. |

Cài đặt lần chạy (`BistSetting`, trong `settings` của kịch bản): `{ id, label, type: 'text' | 'bool' | 'choice', default,
options (với choice), hint }` – hàm dựng `BistSetting.text(id, label, default)`, `BistSetting.toggle(id, label, default)`,
`BistSetting.choice(id, label, options, default)`. Bảng BIST hỏi trong hộp thoại hiện trước mỗi lần chạy; MCP `run` nhận
`settings: {"id": giá trị}`, CI `--dart-define=BIST_SETTINGS={"id":giá trị}`; còn lại dùng mặc định. Giá trị đưa vào
`data` với cùng khoá và thắng giá trị trong `data`.

## Tìm kiếm widget

Tất cả các lệnh tìm kiếm widget đều chấp nhận những thuộc tính dưới đây. Widget phải khớp với **tất cả** thuộc tính được cung cấp.

| Thuộc tính | Ý nghĩa |
|---|---|
| `text` | Văn bản hiển thị, nhãn / gợi ý của ô nhập liệu, tooltip, nhãn Semantics (bao gồm cả nội dung được trả về từ `BistProvider.textsOf`). |
| `match` | Cách so khớp `text` / `value`: `exact` (mặc định), `contains`, `regex`. Có `id` mà không có `text` thì so khớp Key, dùng cho Key chứa mã dữ liệu: `id: "lab-job-", match: "contains"` hoặc `id: "^lab-job-\\d+$", match: "regex"` (không tự cuộn). |
| `id` | `ValueKey` của widget. Đi cùng `text`: chữ nằm ở bất kỳ đâu bên trong phần tử mang Key đó, hoặc nhãn đã gộp như dòng snapshot (`id: "me-card", text: "Butta Review", match: "contains"`). |
| `type` | Loại widget: `button`, `input`, `text`, `image`, `checkbox` (bao gồm cả switch), `radio`, `dropdown`. |
| `icon` | Biểu tượng của các nút chỉ có icon: tên Material icon (`add`, `close`, `delete`, `edit`, `logout`, `menu`, `more_vert`, `search`, `send`, `settings`, …) hoặc tên file ảnh / SVG icon, không bao gồm thư mục, phần mở rộng và tiền tố `ic_`. Ví dụ: `assets/icons/ic_save.svg` → `save`. SVG cần được ứng dụng hỗ trợ thông qua provider: `BistProvider.iconOf`. |
| `route` | Chỉ tìm kiếm bên trong màn hình có route tương ứng. |
| `inside` | Chỉ tìm kiếm bên trong phần tử mang `Key` này (cả cây con), hoặc bên trong khối gần nhất bao quanh chính xác văn bản này: `Card`, `ListTile`, dòng trong danh sách, dialog / bottom sheet, hoặc nút chứa thêm nội dung khác (thẻ bấm được). Nút nằm ngoài khối đó (tiêu đề danh sách) không tính. |

Bộ thực thi sẽ chờ tối đa `timeout` (mặc định 5000 ms). Nếu widget của bước có `id` hoặc `text` khớp đúng không nằm trong vùng hiển thị, BIST sẽ tự động cuộn danh sách lớn nhất còn cuộn được; cả bước (chờ, cuộn, cuộn trả về) kết thúc trong khoảng `timeout` (+0,5 giây): trang dài (Key ở cuối trang, chưa được dựng) thì đặt `timeout` dài hơn. `contains` / `regex`, chỉ `type` hoặc chỉ `icon` thì không cuộn. Không thấy thì danh sách được cuộn về vị trí cũ trước khi báo lỗi. `type: button` khớp cả nút đang tắt, kể cả `InkWell` / `GestureDetector` không có `onTap`. Nếu bàn phím đang che khuất widget, BIST sẽ tự động đóng bàn phím.

**Các tùy chọn dùng chung cho mọi bước:**

| Tùy chọn | Ý nghĩa |
|---|---|
| `timeout` | Thời gian chờ tối đa (ms). |
| `note` | Ghi chú, hiển thị trong kết quả kiểm thử và log. |
| `shot` | Chụp ảnh màn hình ngay cả khi bước kiểm thử thành công. |
| `onError` | Các hành động thực hiện khi bước kiểm thử thất bại. Nếu các hành động này thành công, bước kiểm thử được tính là thành công. Chỉ hỗ trợ một cấp lồng nhau. `onError: []` coi như không có. |

Nên tìm bằng `id` (Key) thay vì `text`: chữ đổi theo ngôn ngữ của máy / ứng dụng. Bộ hoặc ca có bước chỉ tìm bằng `text` (không có `id`) mà không đặt `locale` sẽ bị cảnh báo (không chặn chạy) khi ứng dụng nạp kịch bản, trong `check_scripts` của MCP và từ `bin/bist.mjs` / trình soạn. Bước tìm theo chữ bị lỗi khi ứng dụng đang ở ngôn ngữ khác `locale` của kịch bản thì lỗi ghi rõ lý do.

## Chạm và nhập liệu

| Lệnh | Ý nghĩa |
|---|---|
| `tap(find)` | Chạm vào widget. |
| `tapLong(find)` | Nhấn giữ widget trong 700 ms. |
| `tapDouble(find)` | Nhấn đúp vào widget. |
| `hover(find)` | Đưa chuột lên widget (web, máy tính: tooltip, menu hiện khi rê chuột, đổi màu khi rê chuột). |
| `input(value, find)` | Thay thế nội dung của ô nhập liệu (`''` để xóa). `text` có thể là nhãn / gợi ý hoặc văn bản nằm ngay phía trên / trước ô nhập liệu. Nếu không cung cấp thuộc tính tìm kiếm, thao tác sẽ thực hiện trên ô nhập liệu đang được focus. Với dropdown, lệnh sẽ chọn phần tử có giá trị tương ứng với `value`. |
| `inputDate(value, find)` | Nhập ngày. Hỗ trợ định dạng `dd/MM/yyyy` hoặc `{{date:+1}}`. Widget đặc thù của ứng dụng cần triển khai `BistProvider.inputDate`; với ô nhập liệu văn bản thông thường, BIST sẽ nhập nội dung dưới dạng văn bản. |
| `inputDateRange(start, end, find)` | Nhập khoảng ngày bắt đầu và kết thúc. Hỗ trợ định dạng `dd/MM/yyyy` hoặc các placeholder ngày tương ứng. |
| `pickFile(url, {name})` | File / hình ảnh tiếp theo được mở từ trình chọn file sẽ trả về file này. Cần provider hỗ trợ. |

## Kiểm tra điều kiện

| Lệnh | Ý nghĩa |
|---|---|
| `expect(find, state)` | Chờ đến khi widget xuất hiện. Nếu chỉ cung cấp `route`, lệnh sẽ chờ đến khi màn hình tương ứng được mở (`match: contains` / `regex`: so một phần route, ví dụ `/sounds/`). |
| `notExpect(find, state)` | Chờ đến khi widget biến mất. Nếu có điều kiện trạng thái, widget vẫn tồn tại nhưng không thỏa mãn các điều kiện đó. |

**Các điều kiện trạng thái (`state`):**

| Thuộc tính | Ý nghĩa |
|---|---|
| `enabled: true` | Widget đang được kích hoạt (`enabled: false`: đang tắt). |
| `value` | Giá trị hiện tại của ô nhập liệu (sử dụng `match` để so khớp). |
| `focused` | Widget đang được focus. |
| `obscured` | Nội dung đang được ẩn (ví dụ: ô nhập mật khẩu). |
| `maxLength` | Độ dài tối đa của nội dung nhập. |
| `count` | Số lượng widget khớp đang hiển thị trên màn hình. |
| `checked` | Trạng thái được chọn của checkbox / switch / radio. |
| `selected` | Trạng thái được chọn của tab / chip / phần tử trong danh sách. |

## Điều hướng và chờ

| Lệnh | Ý nghĩa |
|---|---|
| `back()` | Đóng dialog hoặc màn hình trên cùng. |
| `swipe(direction, find?)` | Vuốt theo hướng chỉ định. `up` = xem nội dung phía dưới; `down` = kéo xuống. Nếu có widget được tìm thấy, thao tác vuốt thực hiện trong vùng cuộn chứa widget đó; nếu không, sử dụng vùng cuộn lớn nhất. |
| `wait(ms)` | Chờ trong khoảng thời gian chỉ định. Chỉ sử dụng khi không có điều kiện nào khác để chờ. |
| `runTest(id)` | Chạy một node kiểm thử khác (ví dụ: đăng nhập) ngay trong kịch bản hiện tại. Hỗ trợ tối đa 5 cấp lồng nhau (ví dụ: bài kiểm thử → mở trang cá nhân → đăng nhập → đăng xuất). Id có thể chứa `{{data.…}}`: `runTest('login.{{data.account}}')` chạy ca đăng nhập theo cài đặt lần chạy đã chọn ([Kịch bản, mục 3](scripts.md#3-dữ-liệu-và-cài-đặt-lần-chạy)). |
| `nav(path)` | Mở trực tiếp một route. Route mà ứng dụng chuyển hướng (`/m/12` → `/sounds/12`) vẫn đạt khi ứng dụng dừng ở route khác route cũ và không phải trang lỗi; log ghi `redirected to …`. |
| `server(name)` | Chuyển đổi máy chủ (provider). |
| `locale(code)` | Chuyển ngôn ngữ của ứng dụng (`vi`, `en-US`) bằng `BistProvider.switchLocale` và chờ màn hình dựng lại. Không tự chuyển lại (khác với `locale` của bộ / ca). |
| `toggle(id, on)` | Bật / tắt công tắc tính năng thử của ứng dụng (`BistProvider.toggles`, cũng bật được trong ⚙ Cài đặt của BIST): `{"cmd":"toggle","id":"new-checkout","on":true}`. Không tự trả lại. `id` không có thì bước lỗi và liệt kê các công tắc. |

## Vòng lặp, dữ liệu và biến

| Lệnh | Ý nghĩa |
|---|---|
| `loop(from, to, steps)` | Lặp các bước kiểm thử từ `from` đến `to`. Sử dụng `{{i}}` để lấy chỉ số vòng lặp. Tối đa 200 lần lặp. |
| `loopWhile(condition, steps, {max})` | Lặp trong khi điều kiện `expect(...)` / `notExpect(...)` được thỏa mãn. Số lần lặp tối đa mặc định là 20. |
| `randInt(name, min, max, {format})` | Tạo số nguyên ngẫu nhiên và lưu vào biến `{{name}}`. |
| `randText(name, minLength, maxLength, {chars, format})` | Tạo chuỗi ngẫu nhiên và lưu vào biến `{{name}}`. |
| `getText(name, find)` | Lấy văn bản của widget / ô nhập liệu và lưu vào biến `{{name}}`. |
| `getLog(name, tag, {path, level})` | Lấy giá trị từ log ứng dụng mới nhất và lưu vào biến `{{name}}`. |
| `getEnv(name, key, {value})` | Lấy giá trị từ biến môi trường và lưu vào biến `{{name}}`. Khi có `value`: bước thất bại (chạy `onError`) nếu giá trị khác `value`, không phân biệt hoa thường – ví dụ chỉ đăng nhập khi chưa đăng nhập đúng người dùng đó. |

Đối với `randInt` và `randText`, có thể sử dụng `format` để định dạng giá trị, ví dụ: `format: 'Order {value}'`.

**Các placeholder được hỗ trợ trong mọi chuỗi:**

| Placeholder | Ý nghĩa |
|---|---|
| `{{now}}` | Thời điểm bắt đầu chạy kịch bản, định dạng `HHmmss`. Có thể dùng để tạo nội dung duy nhất nhằm tìm kiếm dữ liệu được tạo trong lần chạy hiện tại. |
| `{{date}}` | Ngày hiện tại, định dạng `dd/MM/yyyy`. |
| `{{date:+1}}` | Ngày hiện tại cộng thêm 1 ngày. |
| `{{date:+days}}` | Cộng thêm số ngày được lưu trong biến `days`. |
| `{{i}}` | Chỉ số vòng lặp hiện tại. |
| `{{env:key}}` | Giá trị biến môi trường có khóa `key`. |
| `{{tc:group.field}}` | Dữ liệu kiểm thử thuộc nhóm `group`, trường `field`. |
| `{{data.key}}` | Giá trị `key` trong `data` (và cài đặt lần chạy); `{{data.user.name}}` đọc vào trong object. Hàm dựng `dataValue('key')`. |
| `{{name}}` | Giá trị của biến `name`. |

Chỗ thay được thay trước khi bước chạy, log ghi giá trị đã thay (`tap id "text-size-xlarge"`); giá trị từ `tc()` hiện là `••••`.

**Tùy chỉnh định dạng ngày:**

Có thể sử dụng ký tự `|` để chỉ định định dạng:

- `{{date:+1|d}}`: Lấy số ngày trong tháng.
- `{{date|dd-MM-yyyy}}`: Định dạng `dd-MM-yyyy`.

Các token định dạng được hỗ trợ: `yyyy`, `MM`, `M`, `dd`, `d`.

Có thể tạo ngày ngẫu nhiên khác nhau trong mỗi lần chạy bằng cách kết hợp biến:

```ts
randInt('days', 30, 300)
```

Sau đó sử dụng:

```text
{{date:+days}}
```

Cách này giúp các lần kiểm thử sử dụng ngày khác nhau, tránh lặp lại cùng một ngày trên các biểu mẫu.

**Bảo mật:** Các khóa và đường dẫn có dấu hiệu chứa thông tin nhạy cảm như `token`, `password`, `cookie`, `authorization`, … sẽ bị từ chối truy xuất.

## Ghi log, yêu cầu kiểm thử viên xác nhận và công cụ dành cho nhà phát triển

| Lệnh | Ý nghĩa |
|---|---|
| `log(message)` | Ghi thông điệp vào log của bước kiểm thử và dòng console `BIST|`. |
| `snapshot()` | Lưu danh sách phần tử trên màn (như tệp của MCP `snapshot`, giá trị ô mật khẩu được ẩn) vào `snapshot_<phase>_<step>.txt` trong thư mục kết quả của ca, cạnh ảnh chụp, để tester gửi kèm khi báo lỗi. |
| `toast(message)` | Hiển thị thông báo ngắn trên màn hình. |
| `confirm(message, {yes, no})` | Yêu cầu kiểm thử viên xác nhận. Nếu chọn "no", bước kiểm thử được đánh dấu thất bại. |
| `ask(name, message, {initial, hint})` | Yêu cầu kiểm thử viên nhập một giá trị (ví dụ: mã OTP), sau đó lưu vào biến `{{name}}`. |
| `expectLog(tag, {level, since})` | Chờ một log mới từ ứng dụng: tính từ lúc bước liền trước bắt đầu, hoặc theo `since`: `'case'` (từ đầu bài kiểm thử), `'run'` (từ đầu lần chạy), số bước (`3`: từ bước 3), dùng khi có bước tuỳ chọn (hộp thoại có thể hiện) nằm giữa thao tác và lệnh kiểm. |
| `mockApi(api, {status, body, delay, times, method, keep})` | Giả lập phản hồi cho các request có URL chứa chuỗi `api`. `body`: chuỗi JSON, hoặc Map / List (tự mã hoá JSON). |
| `offline({on, keep})` | Bật / tắt chế độ ngoại tuyến. Khi bật, mọi request đều thất bại như khi không có kết nối mạng; mỗi request bị chặn ghi một dòng log `BIST offline GET /đường-dẫn` (mức `warn`). |
| `resetApi()` | Xóa toàn bộ cấu hình giả lập API, kể cả cấu hình có `keep`. Cấu hình không có `keep` tự động bị xóa khi kết thúc lần chạy kịch bản; có `keep: true` thì giữ qua các lần chạy sau (nhiều lượt `run_steps` của MCP) tới khi `resetApi` / `offline({on: false})`, `app_info` liệt kê ở `network`. |
| `perf('start')` … `perf('stop', {budgetMs, maxSlowPercent, maxP90Ms})` | Đo khung hình của các bước nằm giữa hai lệnh (chạy được cả trong bản Release): số khung hình, thời gian dựng (build) và vẽ (raster) ở mức p50 / p90 / p99, số khung hình chậm, khung hình chậm nhất. Kết quả ghi vào log của bước và biến `{{perf}}`. Bước thất bại với lỗi "Too slow" khi vượt một trong các ngưỡng. Số đo trên máy ảo hoặc bản Debug chỉ nên dùng để so sánh trước và sau. |

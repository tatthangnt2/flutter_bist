# Danh sách lệnh

[English](../../references/commands.md) · *Tiếng Việt* &emsp;&emsp;&emsp;&emsp; [Tổng quan](../README.md) &emsp; [Kịch bản](scripts.md) &emsp; **Tập lệnh** &emsp; [Cài đặt](install.md) &emsp; [MCP](mcp.md)  

Trang này liệt kê mọi lệnh dùng được trong kịch bản, kèm các tùy chọn của từng lệnh. Muốn biết kịch bản gồm những gì và cách viết, hãy đọc trang [Kịch bản](scripts.md) trước.

Ứng dụng đọc kịch bản dạng JSON có `"bist": "1.0"` ở gốc: đó là phiên bản của định dạng BIST JSON ([ba loại phiên bản](scripts.md#versions)). Tệp cũ vẫn nạp được: `"schema": 5` là cùng định dạng, còn `"schema": 4` (gốc là `BistSuite`) thì ứng dụng hiện cảnh báo "old format".

Bạn cũng có thể viết kịch bản bằng code. Các hàm dựng (builder) có cùng tên với lệnh. Trong TypeScript, nạp bằng `import … from 'flutter_bist'` và truyền tùy chọn trong một object: `tap({ text: 'Send' })`. Trong Dart, nạp `package:flutter_bist/flutter_bist.dart` và truyền tham số có tên (named parameters): `tap(text: 'Send')`. Trong tệp kịch bản `.bist` (Dart rút gọn, [Kịch bản](scripts.md#41-bist-editor-không-cần-cài)) giá trị chính đứng trước, còn lại là tham số có tên: `tap('Send', type: WidgetType.button)`.

Trong Dart, mỗi lệnh là một class kế thừa `BistAction`, đặt tên theo mẫu `<Command>BistAction` (`TapBistAction`, `InputBistAction`, …). Tên lệnh chính là hàm khởi tạo của class đó: `final tap = TapBistAction.new;`, nên viết `tap(...)` hay `TapBistAction(...)` đều như nhau.

## Cấu trúc kịch bản

| Thành phần | Ý nghĩa |
|---|---|
| <a id="script"></a>`BistScript` | Gốc của mọi tệp kịch bản, `id` trùng với tên tệp. Bên trong có: `appIds` cho biết kịch bản viết cho ứng dụng và phiên bản nào, dạng `<nền tảng>:<package>` kèm số phiên bản (`{"android:com.example.app": "1.107.0"}`); gặp ứng dụng khác thì cả kịch bản được đánh dấu "Not applicable", gặp phiên bản khác của cùng ứng dụng thì vẫn chạy nhưng có cảnh báo. `publish` / `publishDate` / `createDate` / `lastModify` ghi ai xuất bản kịch bản và vào lúc nào, hiện ở bảng BIST. Ngoài ra còn `data`, `settings` (xem bên dưới), và `pre` / `after` là các **unit** chạy một lần trước và một lần sau toàn bộ `units`. Các unit `after` luôn được chạy. Nếu một unit `pre` hỏng, các bài kiểm thử bị đánh dấu "Blocked". |
| <a id="suite"></a>`BistSuite` | Nhóm các phần tử con chạy độc lập: một phần tử con lỗi không làm dừng các phần tử còn lại. `pre` / `after` của nhóm là các bước chạy trước và sau **từng** phần tử con. |
| <a id="sequence"></a>`BistSequence` | Nhóm các phần tử con chạy lần lượt theo thứ tự, dùng chung `{{now}}` và các biến. Khi một phần tử con lỗi, các phần tử phía sau bị bỏ qua. Khi bạn chạy riêng một phần tử con, các phần tử đứng trước nó sẽ được chạy trước. `pre` / `after` chỉ chạy một lần. |
| <a id="test"></a>`BistCase` | Một bài kiểm thử, gồm các bước `steps` và `pre` / `after` riêng của bài. |

Mọi node (`BistUnit` là class gốc chung của ba loại nhóm trên) đều có các thuộc tính sau:

| Thuộc tính | Ý nghĩa |
|---|---|
| `name` | Tên hiển thị. |
| `id` | Mã định danh không trùng lặp, chỉ gồm các ký tự `[A-Za-z0-9._-]`. `runTest` và `BIST_RUN_IDS` dùng mã này để gọi tới node. |
| `data` | Các giá trị mà bước đọc qua `{{data.khoá}}`. Giá trị được gộp từ kịch bản xuống bộ rồi tới bài, giá trị ở node gần nhất được ưu tiên. Không để thông tin bí mật ở đây, hãy dùng `tc()`. |
| `manual` | Lý do bài kiểm thử không tự động hóa được. Kết quả hiện "Needs a tester" và không bị tính là lỗi. |
| `writes` | Đánh dấu bài kiểm thử có tạo mới hoặc thay đổi dữ liệu. Những bài này bị từ chối chạy trên máy chủ Production. |
| `locale` | Ngôn ngữ mà các bước được viết theo, ví dụ `vi`, `en-US`. Trước bước đầu tiên (trước cả `pre` của bộ), ứng dụng được chuyển sang ngôn ngữ này bằng `BistProvider.switchLocale`, chạy xong node thì chuyển lại như cũ. Node con kế thừa thuộc tính này. Nếu ứng dụng chưa cài `switchLocale` nhưng đang ở đúng ngôn ngữ đó thì vẫn chạy bình thường; nếu đang ở ngôn ngữ khác thì node báo lỗi ngay trước bước đầu và không chạy bước nào. |
| `tags` | Danh sách nhãn, ví dụ mã ca kiểm thử mà bài này phủ trong kho ca (`DN-001`) hoặc tên nhóm (`smoke`). Node con kế thừa nhãn của node cha. `--dart-define=BIST_RUN_TAGS=smoke` chạy mọi bài kiểm thử có một trong các nhãn được nêu. Nhãn được ghi vào `junit.xml`. Mỗi nhãn không được chứa khoảng trắng hoặc dấu phẩy. |

`minVersion` / `maxVersion` đã bị bỏ sau schema 4. Trong tệp cũ, hai thuộc tính này bị bỏ qua kèm cảnh báo; muốn kiểm điều kiện phiên bản thì kiểm trong `pre`.

<a id="bistsetting"></a>**Cài đặt lần chạy** (`BistSetting`, khai báo trong `settings` của kịch bản) là các câu hỏi được hỏi trước khi chạy. Mỗi cài đặt viết dạng `{ id, label, type: 'text' | 'bool' | 'choice', default, options (với choice), hint }`, trong đó `options` chỉ cần cho loại `choice`. Hàm dựng tương ứng là `BistSetting.text(id, label, default)`, `BistSetting.toggle(id, label, default)` và `BistSetting.choice(id, label, options, default)`. Bảng BIST hỏi các cài đặt này trong hộp thoại hiện ra trước mỗi lần chạy. Qua MCP, lệnh `run` nhận `settings: {"id": giá trị}`; trên CI thì truyền `--dart-define=BIST_SETTINGS={"id":giá trị}`. Không truyền giá trị nào thì dùng giá trị mặc định. Giá trị được chọn sẽ đưa vào `data` với cùng khoá và được ưu tiên hơn giá trị đang có trong `data`.

## Tìm kiếm widget

Mọi lệnh cần tìm widget đều nhận các thuộc tính dưới đây. Widget phải khớp với **tất cả** thuộc tính bạn đưa vào.

| Thuộc tính | Ý nghĩa |
|---|---|
| `text` | Chữ hiển thị trên màn hình, nhãn hoặc gợi ý của ô nhập, tooltip, hoặc nhãn Semantics (kể cả nội dung mà `BistProvider.textsOf` trả về). |
| `match` | Cách so `text` và `value`: `exact` (mặc định), `contains` hoặc `regex`. Khi lệnh kiểm (`expect` / `notExpect`) chỉ có `route`, `match` quyết định cách so route. Khi có `id` mà không có `text`, `match` quyết định cách so Key, tiện cho các Key có chứa mã dữ liệu: `id: "lab-job-", match: "contains"` hoặc `id: "^lab-job-\\d+$", match: "regex"` (cách tìm này không tự cuộn). |
| `id` | `ValueKey` của widget. Khi đi cùng `text`, lệnh tìm chữ nằm ở bất kỳ đâu bên trong phần tử mang Key đó, hoặc nhãn đã gộp như trên dòng snapshot của phần tử (`id: "me-card", text: "Demo Review", match: "contains"`). |
| `type` | Loại widget: `button`, `input`, `text`, `image`, `checkbox` (tính cả switch), `radio` hoặc `dropdown`. |
| `icon` | Biểu tượng của nút không có chữ. Dùng tên Material icon (`add`, `close`, `delete`, `edit`, `logout`, `menu`, `more_vert`, `search`, `send`, `settings`, …) hoặc tên tệp ảnh / SVG của icon, bỏ thư mục, phần đuôi tệp và tiền tố `ic_`: `assets/icons/ic_save.svg` thành `save`. Icon SVG chỉ tìm được khi provider của ứng dụng hỗ trợ qua `BistProvider.iconOf`. |
| `route` | Chỉ tìm trong màn hình có route này. |
| `inside` | Chỉ tìm bên trong phần tử mang `Key` này (cả cây con của nó), hoặc bên trong khối gần nhất bao quanh đúng đoạn chữ này: một `Card`, một `ListTile`, một dòng trong danh sách, một dialog hoặc bottom sheet, hoặc một nút chứa thêm nội dung khác ngoài đoạn chữ đó (thẻ bấm được). Nút nằm ngoài khối đó, ví dụ tiêu đề danh sách, không được tính. |

BIST chờ widget tối đa `timeout` (không đặt thì là 5000 ms). Khi bước tìm bằng `id` hoặc bằng `text` khớp đúng mà widget chưa có trên màn hình, BIST tự cuộn danh sách lớn nhất còn cuộn được. Bước dùng `contains` hoặc `regex`, hoặc chỉ có `type`, hoặc chỉ có `icon` thì không tự cuộn. Nếu vẫn không thấy, danh sách được cuộn về vị trí cũ rồi mới báo lỗi. Cả bước, gồm chờ, cuộn và cuộn trả về, kết thúc trong khoảng `timeout` cộng 0,5 giây, vì BIST chỉ bắt đầu một lần vuốt khi còn đủ thời gian để vuốt xong. Vì vậy với phần tử ở cuối một trang dài (Key chưa được dựng), hãy đặt `timeout` dài hơn. Nếu bàn phím đang che widget, BIST tự đóng bàn phím. `type: button` khớp cả nút đang bị tắt, kể cả `InkWell` / `GestureDetector` không có `onTap`.

**Tùy chọn dùng được cho mọi bước:**

| Tùy chọn | Ý nghĩa |
|---|---|
| `timeout` | Thời gian chờ tối đa, tính bằng mili giây. |
| `note` | Ghi chú, hiện trong kết quả kiểm thử và trong log. |
| `shot` | Chụp ảnh màn hình ngay cả khi bước chạy đạt. |
| `onError` | Các hành động chạy khi bước thất bại. Nếu các hành động này chạy đạt, bước được tính là đạt. Chỉ cho phép một cấp (không lồng `onError` trong `onError`). `onError: []` nghĩa là không có hành động nào. |

Nên tìm bằng `id` (Key) thay vì `text`, vì chữ thay đổi theo ngôn ngữ của máy hoặc của ứng dụng. Bộ hoặc bài có bước chỉ tìm bằng `text` (không có `id`) mà không đặt `locale` sẽ nhận cảnh báo, không bị chặn chạy. Cảnh báo hiện khi ứng dụng nạp kịch bản, trong `check_scripts` của MCP, và từ `bin/bist.mjs` hoặc trình soạn kịch bản, ví dụ: `1 "Wrong code" step 2: finds by text but no locale is set – add id or locale`. Khi một bước tìm theo chữ bị lỗi trong lúc ứng dụng đang ở ngôn ngữ khác với `locale` của kịch bản, thông báo lỗi sẽ nói rõ điều đó.

## Chạm và nhập liệu

| Lệnh | Ý nghĩa |
|---|---|
| <a id="tap"></a>`tap(find)` | Chạm vào widget. |
| <a id="taplong"></a>`tapLong(find)` | Nhấn giữ widget trong 700 ms. |
| <a id="tapdouble"></a>`tapDouble(find)` | Chạm đúp vào widget. |
| <a id="hover"></a>`hover(find)` | Đưa chuột lên widget, dùng trên web và máy tính. Dùng để kiểm tooltip, menu hiện ra khi rê chuột, hoặc màu đổi khi rê chuột. |
| <a id="input"></a>`input(value, find)` | Thay nội dung của ô nhập bằng `value` (`''` để xóa trắng). Ở lệnh này, `text` có thể là nhãn hoặc gợi ý của ô, hoặc dòng chữ nằm ngay phía trên hay phía trước ô. Nếu không đưa thuộc tính tìm kiếm nào, lệnh nhập vào ô đang được focus. Với dropdown, lệnh chọn mục có giá trị là `value`. |
| <a id="inputdate"></a>`inputDate(value, find)` | Nhập ngày vào ô ngày, dạng `dd/MM/yyyy` hoặc chỗ thay như `{{date:+1}}`. Widget chọn ngày riêng của ứng dụng cần có `BistProvider.inputDate`; với ô nhập chữ thông thường, BIST gõ ngày vào như gõ chữ. |
| <a id="inputdaterange"></a>`inputDateRange(start, end, find)` | Nhập ngày bắt đầu và ngày kết thúc, cùng định dạng và cùng quy tắc như `inputDate`. |
| <a id="pickfile"></a>`pickFile(url, {name})` | Lần tới ứng dụng mở trình chọn tệp hoặc chọn ảnh, trình chọn sẽ trả về tệp này. Cần provider của ứng dụng hỗ trợ. |

## Kiểm tra điều kiện

| Lệnh | Ý nghĩa |
|---|---|
| <a id="expect"></a>`expect(find, state)` | Chờ đến khi widget hiện ra. Nếu chỉ đưa `route`, lệnh chờ đến khi màn hình đó được mở; với `match: contains` hoặc `regex` thì chỉ so một phần route, ví dụ `/sounds/`. |
| <a id="notexpect"></a>`notExpect(find, state)` | Chờ đến khi widget biến mất. Nếu có thêm điều kiện trạng thái, lệnh đạt khi widget vẫn còn nhưng không thỏa các điều kiện đó. |

**Các điều kiện trạng thái (`state`):**

| Điều kiện | Ý nghĩa |
|---|---|
| `enabled: true` | Widget đang bật, bấm được (`enabled: false`: đang bị tắt). |
| `value` | Giá trị hiện tại của ô nhập, so theo `match`. |
| `focused` | Widget đang được focus. |
| `obscured` | Nội dung đang bị che, như ô nhập mật khẩu. |
| `maxLength` | Độ dài tối đa ô nhập cho phép. |
| `count` | Số widget khớp đang có trên màn hình. |
| `checked` | Checkbox, switch hoặc radio đang được chọn. |
| `selected` | Tab, chip hoặc mục trong danh sách đang được chọn. |

## Điều hướng và chờ

| Lệnh | Ý nghĩa |
|---|---|
| <a id="back"></a>`back()` | Đóng dialog hoặc màn hình trên cùng. |
| <a id="swipe"></a>`swipe(direction, find?)` | Vuốt theo hướng đã chọn: `up` để xem phần nội dung bên dưới, `down` để kéo nội dung xuống. Nếu có đưa widget, BIST vuốt trong vùng cuộn chứa widget đó; nếu không, vuốt trong vùng cuộn lớn nhất. |
| <a id="wait"></a>`wait(ms)` | Chờ một khoảng thời gian cố định. Chỉ dùng khi không có gì để `expect` thay thế. |
| <a id="runtest"></a>`runTest(id)` | Chạy một node khác (ví dụ bài đăng nhập) ngay bên trong node hiện tại, lồng tối đa 5 cấp (ví dụ bài kiểm thử → mở trang cá nhân → đăng nhập → đăng xuất). `id` có thể chứa `{{data.…}}`: `runTest('login.{{data.account}}')` chạy bài đăng nhập ứng với cài đặt lần chạy đã chọn ([Kịch bản, mục 3](scripts.md#3-dữ-liệu-và-cài-đặt-lần-chạy)). `id` được tìm trong kịch bản đang chạy trước, rồi mới tới các kịch bản khác đã nạp. |
| <a id="nav"></a>`nav(path)` | Mở thẳng một route. Nếu ứng dụng chuyển hướng route đó (`/m/12` → `/sounds/12`), bước vẫn đạt khi ứng dụng dừng ở một route khác route trước đó và không phải trang lỗi; log ghi `redirected to …`. |
| <a id="server"></a>`server(name)` | Chuyển sang máy chủ khác (thông qua provider). |
| <a id="locale"></a>`locale(code)` | Chuyển ngôn ngữ của ứng dụng (`vi`, `en-US`) bằng `BistProvider.switchLocale` rồi chờ màn hình dựng lại. Khác với `locale` của bộ hoặc bài, lệnh này không tự chuyển lại sau khi chạy. |
| <a id="toggle"></a>`toggle(id, on)` | Bật hoặc tắt một công tắc tính năng thử của ứng dụng (`BistProvider.toggles`; kiểm thử viên cũng bật tắt được trong ⚙ Cài đặt của BIST): `{"cmd":"toggle","id":"new-checkout","on":true}`. Công tắc không tự trả về như cũ. Nếu `id` không tồn tại, bước báo lỗi và liệt kê các công tắc hiện có. |

## Vòng lặp, dữ liệu và biến

| Lệnh | Ý nghĩa |
|---|---|
| <a id="loop"></a>`loop(from, to, steps)` | Lặp các bước với `{{i}}` đếm từ `from` đến `to`, tối đa 200 lần. |
| <a id="loopwhile"></a>`loopWhile(condition, steps, {max})` | Lặp các bước khi điều kiện (một `expect(...)` hoặc `notExpect(...)`) còn đúng. Không đặt `max` thì dừng sau 20 lần. |
| <a id="randint"></a>`randInt(name, min, max, {format})` | Tạo một số nguyên ngẫu nhiên và lưu vào `{{name}}`. |
| <a id="randtext"></a>`randText(name, minLength, maxLength, {chars, format})` | Tạo một chuỗi chữ ngẫu nhiên và lưu vào `{{name}}`. |
| <a id="gettext"></a>`getText(name, find)` | Đọc chữ của một widget hoặc ô nhập và lưu vào `{{name}}`. |
| <a id="getlog"></a>`getLog(name, tag, {path, level})` | Đọc một giá trị từ log mới nhất của ứng dụng và lưu vào `{{name}}`. |
| <a id="getenv"></a>`getEnv(name, key, {value})` | Đọc một giá trị môi trường và lưu vào `{{name}}`. Khi có `value`, bước thất bại (và chạy `onError`) nếu giá trị đọc được khác `value`, không phân biệt chữ hoa chữ thường. Ví dụ dùng để chỉ đăng nhập khi ứng dụng chưa đăng nhập đúng người dùng đó. |

Với `randInt` và `randText`, `format` dùng để định dạng giá trị được lưu, ví dụ `format: 'Order {value}'`.

**Chỗ thay (placeholder) dùng được trong mọi chuỗi:**

| Chỗ thay | Ý nghĩa |
|---|---|
| `{{now}}` | Thời điểm bắt đầu lần chạy, dạng `HHmmss`. Dùng để tạo nội dung không trùng, nhờ đó tìm lại được dữ liệu mà lần chạy này đã tạo. |
| `{{date}}` | Ngày hôm nay, dạng `dd/MM/yyyy`. |
| `{{date:+1}}` | Ngày hôm nay cộng thêm 1 ngày. |
| `{{date:+days}}` | Ngày hôm nay cộng thêm số ngày đang lưu trong biến `days`. |
| `{{i}}` | Số đếm hiện tại của vòng lặp. |
| <a id="env"></a>`{{env:key}}` | Giá trị môi trường có khoá `key`. |
| <a id="tc"></a>`{{tc:group.field}}` | Dữ liệu kiểm thử: trường `field` của nhóm `group`. |
| <a id="datavalue"></a>`{{data.key}}` | Giá trị `key` trong `data` (và trong cài đặt lần chạy); `{{data.user.name}}` đọc giá trị nằm bên trong một object. Hàm dựng tương ứng là `dataValue('key')`. |
| `{{name}}` | Giá trị của biến `name`. |

Chỗ thay được thay bằng giá trị thật trước khi bước chạy, và log ghi giá trị đã thay (`tap id "text-size-xlarge"`); giá trị lấy từ `tc()` được hiện thành `••••`.

**Định dạng ngày:**

Thêm ký tự `|` và định dạng sau chỗ thay ngày:

- `{{date:+1|d}}`: chỉ lấy số ngày trong tháng.
- `{{date|dd-MM-yyyy}}`: ngày theo dạng `dd-MM-yyyy`.

Các ký hiệu định dạng được hỗ trợ: `yyyy`, `MM`, `M`, `dd`, `d`.

Để mỗi lần chạy dùng một ngày khác nhau, hãy kết hợp ngày với một biến. Trước tiên tạo số ngày ngẫu nhiên:

```ts
randInt('days', 30, 300)
```

Sau đó dùng:

```text
{{date:+days}}
```

Nhờ vậy các biểu mẫu không bị nhập lặp lại cùng một ngày qua mỗi lần kiểm thử.

**Bảo mật:** khoá và đường dẫn trông giống thông tin bí mật (`token`, `password`, `cookie`, `authorization`, …) sẽ bị từ chối.

## Ghi log, hỏi kiểm thử viên và công cụ cho lập trình viên

| Lệnh | Ý nghĩa |
|---|---|
| <a id="log"></a>`log(message)` | Ghi thông điệp vào log của bước và vào dòng console `BIST|`. |
| <a id="snapshot"></a>`snapshot()` | Lưu danh sách mọi phần tử trên màn hình, giống tệp mà lệnh `snapshot` của MCP ghi ra (`button "Save" #save disabled`, giá trị ô mật khẩu được ẩn), vào tệp `snapshot_<phase>_<step>.txt` trong thư mục kết quả của bài, cạnh các ảnh chụp, để kiểm thử viên gửi kèm khi báo lỗi. |
| <a id="toast"></a>`toast(message)` | Hiện một thông báo ngắn trên màn hình. |
| <a id="confirm"></a>`confirm(message, {yes, no})` | Hỏi kiểm thử viên xác nhận. Nếu kiểm thử viên chọn "no", bước thất bại. |
| <a id="ask"></a>`ask(name, message, {initial, hint})` | Hỏi kiểm thử viên nhập một giá trị (ví dụ mã OTP) rồi lưu vào `{{name}}`. |
| <a id="expectlog"></a>`expectLog(tag, {level, since})` | Chờ một log mới của ứng dụng. Mặc định "mới" nghĩa là từ lúc bước liền trước bắt đầu; `since` đổi mốc này thành `'case'` (từ đầu bài kiểm thử), `'run'` (từ đầu lần chạy) hoặc một số bước (`3`: từ bước 3). Dùng `since` khi giữa thao tác và lệnh kiểm có một bước không chắc xảy ra, ví dụ một hộp thoại lúc hiện lúc không. |
| <a id="mockapi"></a>`mockApi(api, {status, body, delay, times, method, keep})` | Trả về phản hồi giả cho các request có URL chứa chuỗi `api`. `body` có thể là chuỗi JSON, hoặc Map / List (tự chuyển thành JSON khi gửi). |
| <a id="offline"></a>`offline({on, keep})` | Bật hoặc tắt chế độ ngoại tuyến. Khi bật, mọi request đều thất bại như lúc mất mạng, và mỗi request bị chặn được ghi thành một dòng log `BIST offline GET /đường-dẫn` (mức `warn`; request đang được giả lập thì ghi `BIST mockApi 404 GET /đường-dẫn`). |
| <a id="resetapi"></a>`resetApi()` | Xóa mọi phản hồi giả và chế độ ngoại tuyến, kể cả những cái đặt với `keep`. Không có `keep`, chúng tự bị xóa khi lần chạy kết thúc; có `keep: true` thì được giữ cho các lần chạy sau (ví dụ nhiều lượt `run_steps` của MCP) cho tới khi gọi `resetApi` hoặc `offline({on: false})`. Lệnh `app_info` của MCP liệt kê chúng ở mục `network`. |
| <a id="perf"></a>`perf('start')` … `perf('stop', {budgetMs, maxSlowPercent, maxP90Ms})` | Đo thời gian khung hình của các bước nằm giữa hai lệnh, đo được cả trong bản Release. Kết quả gồm số khung hình, thời gian dựng (build) và vẽ (raster) ở mức p50 / p90 / p99, số khung hình chậm và khung hình chậm nhất, được ghi vào log của bước và vào biến `{{perf}}`. Bước thất bại với lỗi "Too slow" khi vượt một trong các ngưỡng. Số đo trên máy ảo hoặc bản Debug chỉ nên dùng để so sánh trước và sau khi sửa. |

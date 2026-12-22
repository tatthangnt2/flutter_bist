# Viết kịch bản

[English](../../references/scripts.md) · *Tiếng Việt* &emsp;&emsp;&emsp;&emsp; [Tổng quan](../README.md) &emsp; **Kịch bản** &emsp; [Cài đặt](install.md) &emsp; [MCP](mcp.md)  

Kịch bản BIST ghi lại, thành danh sách các bước, những việc kiểm thử viên làm trên ứng dụng: mở một màn hình, gõ chữ,
chạm, rồi kiểm tra điều hiện ra. Kịch bản là dữ liệu (JSON), không phải mã chương trình. Ứng dụng đọc kịch bản rồi tự
làm lần lượt từng bước trên màn hình của mình, giống như người dùng thật.

Trang này giải thích kịch bản gồm những gì, bước tìm widget ra sao, mọi lệnh kèm tùy chọn, và ba cách để viết
kịch bản.

## 1. Kịch bản gồm những gì

<a id="script"></a>Mỗi tệp kịch bản chứa một **`BistScript`**. Phần này cho biết kịch bản dành cho ứng dụng nào và chứa các bài kiểm thử.
Các trường gồm:

| Trường | Là gì |
|---|---|
| `name`, `id` | `name` là tên kiểm thử viên nhìn thấy. `id` trùng với tên tệp: tệp `login.ts` có `id: 'login'` |
| `appIds` | Các ứng dụng mà kịch bản được viết cho, ví dụ `{ 'android:com.example.app': '1.107.0', 'ios:com.example.app': '1.107.0' }`. Mỗi mục ghi theo dạng `<nền tảng>:<package hoặc bundle id>` (với bản web là tên ứng dụng tự đặt), kèm số phiên bản. Mở trên ứng dụng khác thì cả kịch bản hiện "Not applicable" (không dành cho ứng dụng này). Cùng ứng dụng nhưng khác phiên bản thì kịch bản vẫn chạy, kèm cảnh báo |
| `publish`, `publishDate` | Ai xuất bản bản kịch bản này và vào ngày nào. `createDate`, `lastModify` là ngày tạo và ngày lưu gần nhất. BIST Editor tự điền các trường này; bảng BIST hiện chúng dưới tên kịch bản để kiểm thử viên biết mình đang chạy bản nào |
| `data` | Các giá trị dùng trong bước, viết là `{{data.<khoá>}}`: tên khách hàng, sản phẩm, số tiền. Xem mục 3 |
| `settings` | Các lựa chọn hỏi kiểm thử viên trong hộp thoại trước khi chạy từ bảng BIST, như dùng tài khoản nào, ngôn ngữ nào. Xem mục 3 |
| `pre`, `after` | Các **unit** (thường là ca đăng nhập) chạy **một lần**: `pre` chạy trước mọi bài kiểm thử, `after` chạy sau. `after` luôn được chạy. Nếu một unit trong `pre` hỏng thì các bài kiểm thử không chạy nữa: chúng được báo là "Blocked" (bị chặn), không bị tính là hỏng từng bài |
| `units` | Chính các bài kiểm thử, xếp thành cây gồm ba loại nút dưới đây |

| Nút | Dùng cho |
|---|---|
| <a id="test"></a>**`BistCase`** | Một bài kiểm thử: một danh sách `steps` (các bước), kèm `pre` / `after` riêng của bài. Ví dụ "đăng nhập sai mật khẩu và thấy báo lỗi" |
| <a id="suite"></a>**`BistSuite`** | Một nhóm bài không phụ thuộc nhau: một bài hỏng thì các bài khác vẫn chạy. Các bước trong `pre` và `after` của nhóm chạy trước và sau **từng** bài con (ví dụ để mở màn hình đăng nhập mỗi lần) |
| <a id="sequence"></a>**`BistSequence`** | Các bài phụ thuộc nhau, phải chạy theo thứ tự, ví dụ đăng nhập, rồi thêm đơn, rồi xoá đơn. Một bài hỏng thì các bài sau bị bỏ qua. Các bài con dùng chung `{{now}}` và các biến; chạy riêng một bài con thì các bài đứng trước nó được chạy trước. `pre` / `after` chỉ chạy một lần |

Mọi nút (`BistUnit` là class gốc chung của ba loại trên) đều có các thuộc tính sau:

| Thuộc tính | Ý nghĩa |
|---|---|
| `name` | Tên hiển thị. |
| `id` | Mã định danh không trùng lặp, chỉ gồm các ký tự `[A-Za-z0-9._-]`. `runTest` và `BIST_RUN_IDS` dùng mã này để gọi tới node. |
| `data` | Các giá trị mà bước đọc qua `{{data.khoá}}`. Giá trị được gộp từ kịch bản xuống bộ rồi tới bài, giá trị ở node gần nhất được ưu tiên. Không để thông tin bí mật ở đây, hãy dùng `tc()`. |
| `manual` | Lý do bài kiểm thử không tự động hóa được. Kết quả hiện "Needs a tester" và không bị tính là lỗi. |
| `writes` | Đánh dấu bài kiểm thử có tạo mới hoặc thay đổi dữ liệu. Những bài này bị từ chối chạy trên máy chủ Production. |
| `locale` | Ngôn ngữ mà các bước được viết theo, ví dụ `vi`, `en-US`. Trước bước đầu tiên (trước cả `pre` của bộ), ứng dụng được chuyển sang ngôn ngữ này bằng `BistProvider.switchLocale`, chạy xong node thì chuyển lại như cũ. Node con kế thừa thuộc tính này. Nếu ứng dụng chưa cài `switchLocale` nhưng đang ở đúng ngôn ngữ đó thì vẫn chạy bình thường; nếu đang ở ngôn ngữ khác thì node báo lỗi ngay trước bước đầu và không chạy bước nào. |
| `tags` | Danh sách nhãn, ví dụ mã ca kiểm thử mà bài này phủ trong kho ca (`DN-001`) hoặc tên nhóm (`smoke`). Node con kế thừa nhãn của node cha. `--dart-define=BIST_RUN_TAGS=smoke` chạy mọi bài kiểm thử có một trong các nhãn được nêu. Nhãn được ghi vào `junit.xml`. Mỗi nhãn không được chứa khoảng trắng hoặc dấu phẩy. |
| `export: false` | Chỉ có trong tệp `.bist`, dùng được cho cả kịch bản: nút vẫn nằm trong tệp nhưng không có trong JSON của ứng dụng, kể cả mọi thứ bên trong nó. Dùng cho bài chưa viết xong. |

Nút không còn khoảng phiên bản nữa: `minVersion` / `maxVersion` đã bị bỏ sau schema 4, tệp cũ còn hai thuộc tính này
vẫn nạp được kèm cảnh báo. Bài nào cần điều kiện riêng, như máy chủ, tài khoản hay ngôn ngữ, thì kiểm ngay từ đầu
(trong `pre`) và sửa ở đó (xem mục 6).

```ts
import { BistScript, BistCase, BistSetting, WidgetType, dataValue, expect, input, tap, tc, printJson } from 'flutter_bist';

const login = (user: string, pass: string) => [
  input(user, { id: 'login-user' }),
  input(pass, { id: 'login-pass' }),
  tap({ id: 'login-submit' }),
];

printJson(BistScript({
  id: 'login', name: 'Login', locale: 'en',
  appIds: { 'android:com.example.app': '1.2.0', 'ios:com.example.app': '1.2.0' },
  data: { greeting: 'Welcome' },
  settings: [BistSetting.choice('role', 'Sign in as', ['Admin', 'Staff'], 'Admin')],
  units: [
    BistCase({ name: 'Missing fields', steps: [...login('', ''), expect({ text: 'Please enter your username and password.' })] }),
    BistCase({ id: 'login.main', name: 'Sign in', steps: [...login(tc('Admin', 'userName'), tc('Admin', 'password')), expect({ text: dataValue('greeting'), timeout: 15000 })] }),
  ],
}));
```

Nói cách khác, các bước trên làm như sau: gõ vào các ô nhập có Key này, chạm nút, rồi chờ tới khi lời chào hiện ra.
`tc('Admin', 'password')` lấy mật khẩu từ dữ liệu kiểm thử có sẵn trong ứng dụng, nên mật khẩu không bao giờ phải ghi
vào kịch bản. `dataValue('greeting')` có nghĩa giống `{{data.greeting}}`.

<a id="versions"></a>**Ba loại phiên bản, mỗi loại một số riêng:**

| Phiên bản | Xem ở đâu | Cho biết |
|---|---|---|
| `flutter_bist`, thư viện trong ứng dụng | `pubspec.yaml`, thanh tiêu đề của bảng BIST | ứng dụng chạy được những gì |
| BIST Editor | cạnh tên, góc trên bên trái | bạn đang dùng bản editor nào |
| Định dạng BIST JSON | `"bist": "1.0"` ở gốc tệp JSON | tệp được viết theo cách nào |

Định dạng chỉ đổi khi chính cách viết tệp thay đổi, nên thư viện hay editor ra bản mới thì thường vẫn giữ nguyên số này.
Ứng dụng đọc mọi bản `1.x`. Gặp tệp `1.x` mới hơn, ứng dụng cảnh báo, và trường hoặc lệnh nó chưa biết sẽ báo lỗi chứ không
lặng lẽ bỏ qua. Tệp khác số chính (`2.0`) bị từ chối với thông báo "needs a newer flutter_bist". BIST Editor xử lý giống
vậy và luôn ghi `1.0`. Tệp `.bist` không chứa phiên bản định dạng: editor thêm vào khi tạo JSON.

**Cập nhật ứng dụng trước, kịch bản sau:** `flutter_bist` bản cũ, từ trước khi có `"bist"`, chỉ biết `"schema": 5` nên từ
chối tệp JSON mà BIST Editor ghi ra từ nay. Ngược lại, tệp `"schema": 5` vẫn dùng được với thư viện mới, không có cảnh báo.

**Tệp theo định dạng cũ** (gốc là `BistSuite`, schema 4) vẫn nạp được, nhưng kèm cảnh báo "old format", và
`minVersion` / `maxVersion` trong đó bị bỏ qua. Nên chuyển các tệp này sang định dạng mới một lần, bằng một trong hai
cách:

- chạy `dart run flutter_bist:migrate assets/bist` trong thư mục ứng dụng, hoặc
- mở tệp bằng BIST Editor rồi lưu lại.

Nếu bộ gốc cũ có các bước `pre` / `after` (chạy quanh từng bài con) thì bộ đó trở thành unit duy nhất của kịch bản
mới, nên các bài bên trong được đánh số `1.x`. `id` của các bài giữ nguyên.

## 2. Tìm kiếm widget

Phần lớn các bước phải tìm một widget trên màn hình trước. Mọi lệnh cần tìm widget đều nhận các thuộc tính dưới đây,
và widget phải khớp với **tất cả** thuộc tính bạn đưa vào.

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

Nên tìm bằng `id` (Key) thay vì `text`, vì chữ thay đổi theo ngôn ngữ của máy hoặc của ứng dụng. Bộ hoặc bài có bước chỉ tìm bằng `text` (không có `id`) mà không đặt `locale` sẽ nhận cảnh báo, không bị chặn chạy. Cảnh báo hiện khi ứng dụng nạp kịch bản, trong `check_scripts` của MCP, và từ `bin/bist.mjs` hoặc trình soạn kịch bản, ví dụ: `1 "Wrong code" step 2: finds by text but no locale is set – add id or locale`. Khi một bước tìm theo chữ bị lỗi trong lúc ứng dụng đang ở ngôn ngữ khác với `locale` của kịch bản, thông báo lỗi sẽ nói rõ điều đó. Hãy nhờ lập trình viên thêm Key cho các nút và ô nhập bạn cần kiểm.

Chưa rõ màn hình có những gì? Hãy thêm bước `snapshot()`. Bước này lưu mọi phần tử đang có trên màn hình (loại, chữ,
Key, trạng thái) vào một tệp chữ trong thư mục kết quả. AI Agent lấy được cùng danh sách này qua công cụ MCP `snapshot`
([MCP](mcp.md)).

## 3. Dữ liệu và cài đặt lần chạy

**`data`** chứa các giá trị thông thường mà các bước dùng chung. Giá trị được truyền từ trên xuống: từ kịch bản xuống
bộ, rồi xuống bài. Cùng một khoá mà được đặt ở nhiều tầng thì giá trị ở tầng gần bước nhất được dùng
(`{...cha, ...con}`).

- Bước dùng giá trị bằng cách viết `{{data.<khoá>}}`. Trong TypeScript và Dart có thể viết `dataValue('khoá')`.
- `{{data.user.name}}` đọc một trường nằm bên trong object.
- `data` được lưu dạng chữ thường trong tệp kịch bản, nên **không bao giờ để mật khẩu, mã xác thực hay token trong
  đó**. Những giá trị này lấy từ ứng dụng bằng `tc('<nhóm>', '<trường>')`.

<a id="bistsetting"></a>**`settings`** là các lựa chọn kiểm thử viên đưa ra trước khi chạy. Mỗi cài đặt có `id`, `label` (nhãn), `default`
(giá trị mặc định) và một trong ba kiểu: `text` (chữ), `bool` (bật / tắt) hoặc `choice` (chọn một trong `options`):

```ts
settings: [
  BistSetting.choice('account', 'Account', ['test', 'review'], 'test'),
  BistSetting.toggle('slow', 'Wait for animations', false),
  BistSetting.text('customer', 'Customer name', 'BIST shop'),
]
```

Trong JSON, mỗi cài đặt viết dạng `{ id, label, type: 'text' | 'bool' | 'choice', default, options (với choice), hint }`;
hàm dựng tương ứng là `BistSetting.text(id, label, default)`, `BistSetting.toggle(id, label, default)` và
`BistSetting.choice(id, label, options, default)`.

Mọi lần chạy từ bảng BIST đều mở hộp thoại chạy có các ô này trước, dù bạn bấm ▶ trên một dòng, chạm vào một bài, giữ
lâu hay bấm ▶ Run all. Chỉ khi chạm **Run** thì lần chạy mới bắt đầu. Giá trị đã chọn được nhớ cho tới khi đóng ứng
dụng.

Giá trị được chọn được đưa vào `data` với cùng khoá và được ưu tiên hơn mọi giá trị `data` khác, nên các bước đọc nó
qua `{{data.account}}`. Khi không có hộp thoại thì dùng giá trị mặc định. Có hai trường hợp:

- AI Agent truyền `settings: {"account": "review"}` cho công cụ MCP `run`;
- bản build CI dùng `--dart-define=BIST_SETTINGS={"account":"review"}`.

**Chọn ca đăng nhập theo cài đặt.** Trước khi tìm nút, `runTest` thay `{{data.…}}` trong id bằng giá trị hiện tại. Nhờ
vậy chỉ một bước là gọi đúng ca mà kiểm thử viên đã chọn:

```ts
settings: [BistSetting.choice('account', 'Đăng nhập bằng', ['test', 'review'], 'test')],
units: [
  BistSuite({ name: 'Đăng nhập', units: [
    BistCase({ id: 'login.test', name: 'Bằng test@', steps: [/* … */] }),
    BistCase({ id: 'login.review', name: 'Bằng review@', steps: [/* … */] }),
  ] }),
  BistCase({ name: 'Đơn hàng', steps: [runTest('login.{{data.account}}'), /* … */] }),
]
```

Nếu sau khi thay không có nút nào mang id đó thì bước bị lỗi và báo rõ id, ví dụ
`No test: "login.prod" (from "login.{{data.account}}")`. Công cụ xuất TypeScript (`bin/bist.mjs`) kiểm trước mọi id
mà chỗ thay có thể tạo ra: các lựa chọn của cài đặt `choice`, `true` và `false` của cài đặt bật / tắt, và các giá trị
của khoá đó trong `data`. Những chỗ thay khác thì không kiểm được, và có cảnh báo cho biết.

Log (`step.log`, kết quả và MCP) ghi từng bước với giá trị thật đã thay: `tap id "text-size-xlarge"`, chứ không phải
`{{data.coChu}}`. Dữ liệu kiểm thử lấy từ `tc()` hiện là `••••`.

## 4. Ba cách viết kịch bản

Cả ba cách đều cho ra cùng một JSON (`"bist": "1.0"`) mà ứng dụng nạp được.

### 4.1. BIST Editor (không cần cài)

Kịch bản là tệp `<id>.bist` viết bằng **Dart rút gọn**: chỉ có lời gọi lệnh BIST, chữ, số, danh sách và chú thích.
Không có biến, vòng lặp hay `if`, nên kiểm thử viên đọc được, và editor kiểm từng lệnh, tên tham số, kiểu giá trị ngay khi
gõ. Ứng dụng vẫn nạp JSON: editor và lệnh dòng lệnh chuyển `.bist` thành `.json`.

```dart
// Màn hình đăng nhập
main() => script('Đăng nhập', id: 'login', locale: 'vi',
  appIds: {'android:com.example.app': '1.0.0'},
  units: [
    test('Bỏ trống ô', id: 'login.empty', steps: [
      nav('/login'),
      input('', id: 'login-user'),
      tap('ĐĂNG NHẬP', type: WidgetType.button),
      expect('Vui lòng nhập tên đăng nhập và mật khẩu.'),
    ]),
  ],
);
```

- Lệnh nhận giá trị chính trước (`tap('ĐĂNG NHẬP')`, `wait(500)`, `nav('/login')`), sau đó là tuỳ chọn có tên
  (`type:`, `id:`, `timeout:`…). Mọi lệnh và tùy chọn: [mục 5](#5-danh-sách-lệnh).
- Unit: `script(...)` là gốc; `suite(...)`, `sequence(...)`, `test(...)` đặt trong `units:`, `pre:`, `after:`. Cài đặt
  lần chạy: `BistSetting.choice(...)` / `BistSetting.toggle(...)`; dữ liệu: `dataValue('user')`; dữ liệu thử:
  `tc('account', 'pass')`.
- Chữ: `'...'`, `"..."` hoặc chuỗi thô `r'^Order \d+$'` (không dùng `$tên` trong chữ). Chú thích: `//` và `/* */`.
- Nhóm bước dùng nhiều lần thì viết thành hàm trợ giúp một dòng phía trên `main`, rồi gọi như một lệnh:
  `login(user, pass) => [input(user, id: 'u'), input(pass, id: 'p'), tap(id: 'ok')];`.
- Tệp không có `main()` chỉ chứa hàm trợ giúp: vẫn được đọc và kiểm lỗi, nhưng không có kịch bản để xuất JSON
  (`bin/bist.mjs` báo `No main() – a library of helper functions, nothing to export`). Tệp khác dùng lại bằng `import`
  ([Kịch bản gồm nhiều tệp](#44-kịch-bản-gồm-nhiều-tệp)).
- Cách xuống dòng giống Dart: có dấu phẩy sau phần tử cuối của danh sách hoặc tham số thì mỗi phần tử một dòng; không có
  thì **Format** (Ctrl+Alt+L, hoặc `bin/bist.mjs --format <tệp hoặc thư mục>`) giữ trên một dòng khi còn vừa.

Tải tệp [`bin/editor.html`](../../../bin/editor.html) về rồi bấm đúp để mở bằng Chrome hoặc Edge. Không cần cài gì, nhưng
máy cần có mạng, vì phần soạn mã được tải từ CDN (máy chủ thư viện công khai trên mạng).

**Cho kiểm thử viên không dùng git, không có mạng:** gửi họ tệp `bist-editor-<phiên bản>-<commit>.zip`. Trong tệp có:

- `bist-editor.html`, đã gói sẵn phần soạn mã (khoảng 0,5 MB, mở được cả khi không có mạng);
- `HUONG-DAN.txt`, hướng dẫn cách dùng;
- một kịch bản mẫu (`demo.bist`).

Để tạo tệp zip, chạy `npm run zip` trong `tools/editor`, sau khi đã chạy `npm run build`. Lần đầu cần có mạng để tải
thư viện. Tệp zip nằm ở `tools/editor/out/`. Hãy để tệp zip cạnh bản build ứng dụng gửi kiểm thử viên, để editor khớp
với phiên bản flutter_bist trong ứng dụng đó.

Những gì có trong editor:

- **Hai khung.** Bên trái là cây: kịch bản và các bài kiểm thử (**Tests**), các tệp (**Folder**), hoặc tìm và thay (**Search**). Ở giữa là mã: cả tệp `.bist` khi chọn kịch bản, hoặc
  chỉ mã của mục đang chọn (với bộ: `suite('Login', id: 'login', pre: [...], units: [ ... ])`, với bài kiểm thử: lời
  gọi `test(…)` của nó). Đó là đúng đoạn chữ của mục trong tệp, giữ chú thích, lời gọi hàm trợ giúp và cách xuống
  dòng; sửa đoạn đó chỉ thay đúng đoạn đó trong tệp, phần còn lại giữ nguyên từng byte.
  Mục do hàm trợ giúp sinh ra (`login(…)` trả về một `test(…)`) chỉ hiện lời gọi hàm, không sửa được ở đây: sửa ở chỗ
  định nghĩa hàm. Khi gõ, editor gợi ý lệnh, tên tuỳ chọn và giá trị (trong bộ: `test`, `suite`, `sequence`; trong bài
  kiểm thử: các bước), hiện tham số của lệnh bên dưới mã, gạch đỏ chỗ sai kèm dòng và cột. Tên, id và mọi
  tuỳ chọn khác cũng nằm trong mã này: **Rename** trong menu ⋯ của một mục bôi chọn sẵn tên để gõ lại.
- **Bản sao của một mục.** **Export to a file…** trong menu ⋯ ghi một bộ hoặc một bài ra tệp `.bist` riêng, kèm các hàm
  trợ giúp mà nó dùng: để sao lưu trước khi xoá, hoặc để đem sang kịch bản khác. **Import from a file…** đưa tệp đó trở lại
  (hàm hoặc id trùng thì được đặt tên mới).
- **Không đưa một mục vào ứng dụng.** Bỏ dấu chọn **Include in the app's JSON** trong menu ⋯: mục đó có thêm
  `export: false`, dòng của nó hiện chữ "not exported", còn **Save JSON for the app…** và `bin/bist.mjs` bỏ qua nó. Tắt một
  nhóm là tắt mọi bài bên trong. Mục đã tắt vẫn sửa được và vẫn xuất ra tệp riêng được. `runTest` gọi tới mục đã tắt thì
  bị báo lỗi; kịch bản không còn mục nào để xuất thì không ghi tệp JSON.
- **Các unit `pre` / `after` của kịch bản** (chạy một lần trước hoặc sau mọi unit) không nằm trong cây mà nằm trong mã
  của kịch bản (`pre: [test('Đăng nhập', steps: [...])]`). Muốn thêm một unit vào đó, chọn **Add pre unit** hoặc **Add
  after unit** trong menu ⋯ của kịch bản.
- **Tệp cũ.** Tệp `.json`, tệp `.bist` cũ chứa JSON (và tệp cũ có gốc là `BistSuite`) vẫn mở được; editor hiện thành mã
  và lưu thành mã.
- **Lưu và xuất bản.** **Save** ghi mã `.bist`, giữ kiểu xuống dòng sẵn có của tệp. **Save JSON for the app…** ghi tệp
  `<id>.json` cho ứng dụng nạp (JSON có xuống dòng, điền `createDate`, `lastModify`). **Publish…** hỏi tên bạn, điền
  `publish`, `publishDate` rồi lưu.
- Câu hỏi và xác nhận mở ngay trong trang (không dùng hộp thoại của trình duyệt), nên dùng được cả trong VS Code.
- **Nhiều tệp.** **Open folder…** trong menu (hoặc kéo thư mục thả vào trang) mở kịch bản cùng các tệp mà nó dùng:
  [Kịch bản gồm nhiều tệp](#44-kịch-bản-gồm-nhiều-tệp).
- **Search** (Ctrl/Cmd + Shift + F) tìm chữ trong mọi tệp `.bist` của thư mục: tên, id, bước, chú thích. `Cc` phân biệt chữ
  hoa chữ thường, `W` tìm nguyên từ, `.*` nhận biểu thức chính quy. Bấm vào một kết quả (hoặc nhấn Enter trong ô tìm để sang
  kết quả kế tiếp) để mở bài chứa nó. Gõ vào ô **Replace** để xem trước từng chỗ sẽ đổi, rồi thay một kết quả, một tệp hoặc
  tất cả (**Replace All**); `×` bỏ một kết quả ra, **Replace All** sẽ giữ nguyên chỗ đó. Khi bật `.*`, `$1` trong chữ mới là
  nhóm đầu tiên tìm được. Editor cảnh báo trước khi một thay đổi làm tệp không đọc được, ví dụ đổi tên hàm ở chỗ định
  nghĩa mà chưa đổi ở chỗ gọi. Undo lấy lại thay đổi ở mọi tệp; các tệp chỉ được ghi khi bấm **Save**.
- Tìm và thay trong đoạn mã đang mở (Ctrl/Cmd + F), hoàn tác và làm lại.
- Trợ lý AI (không bắt buộc) viết hoặc sửa bước giúp bạn. Trợ lý dùng được Gemini, OpenRouter, Claude, ChatGPT,
  Ollama, máy chủ bất kỳ tương thích OpenAI, hoặc WebLLM chạy ngay trong trình duyệt.
- **Menu** có **New project…**, **Open project…**, **Save**, **Save as…** và **Save JSON for the app…**. Đặt tệp JSON vào
  thư mục `assets/bist/` của ứng dụng, hoặc đưa lên một máy chủ web rồi gửi URL cho kiểm thử viên.
- **View JSON for the app** hiện JSON của kịch bản. Sao chép rồi dán vào ứng dụng ở ⚙ Cài đặt → Add
  ([Tổng quan, Bước 3](../README.md#bước-3-chạy-trên-ứng-dụng)) để thử kịch bản mà không cần build lại.

<img src="../../images/bist_editor_suite.png" alt="BIST Editor khi chọn bộ Login: khung giữa chỉ hiện mã của bộ đó, suite('Login', id: 'login', pre: [nav('/login')], units: [ … ])" width="800">

<img src="../../images/bist_editor_search.png" alt="BIST Editor ở kiểu xem Search: thay Username bằng Email, mỗi kết quả hiện chữ cũ và chữ mới, bài chứa kết quả đang chọn được mở và bôi chọn đúng chỗ" width="800">

<img src="../../images/bist_editor_errors.png" alt="BIST Editor: một bài kiểm thử có ba chỗ sai gạch đỏ, danh sách lỗi kèm dòng bên dưới, và danh sách gợi ý khi đang gõ tên lệnh" width="800">

**Trong VS Code.** Chạy `npm run vsix` trong `tools/editor` để đóng gói editor thành extension VS Code
(`tools/editor/out/bist-editor-vscode-<phiên bản>.vsix`; cài bằng **Extensions → ⋯ → Install from VSIX…**). Khi đó tệp
`.bist` mở bằng BIST Editor (cây và mã cạnh nhau, sáng hoặc tối theo VS Code); **Reopen Editor With… → Text Editor**
hiện chữ thuần, tô màu như Dart. Tệp JSON kịch bản trong thư mục `bist/` mở bằng BIST Editor qua **Open With… → BIST
Editor (JSON script)**. Mọi sửa đổi đi vào tài liệu của VS Code, nên hoàn tác, lưu và git vẫn như bình thường. Các tệp
mà kịch bản dùng được đọc từ thư mục của nó; mở một tệp trong số đó thì có thẻ riêng. Đổi tên
hoặc chuyển tệp `.bist`, thư mục trong Explorer của VS Code thì các dòng `import` trỏ tới nó được sửa theo.

<img src="../../images/bist_vscode.png" alt="VS Code mở demo.bist bằng BIST Editor, giao diện tối: cây và mã cạnh nhau" width="800">

**App máy tính (Windows, macOS).** `tools/editor/desktop` là BIST Editor thành một app riêng (Tauri 2; cùng trang
editor, không cần mạng). Mỗi kịch bản một cửa sổ (tệp mà nó dùng mở ngay trong cửa sổ đó, Save ghi cả các tệp ấy): **File → Open…**, **Open Folder…**, **Save**, **Save As…** và **Save JSON for the App…** dùng
hộp thoại chọn tệp của hệ điều hành và ghi thẳng vào tệp; tiêu đề cửa sổ có dấu ● khi còn thay đổi chưa lưu, đóng cửa
sổ hoặc thoát app sẽ hỏi trước. Bấm đúp tệp `.bist` là mở bằng app; mở tệp thứ hai thì vào app đang chạy (thêm một
cửa sổ); từ dòng lệnh, chạy chương trình kèm đường dẫn tệp (Windows: `"<thư mục cài>\BIST Editor.exe" a.bist`; macOS:
`open -a "BIST Editor" a.bist`); kéo tệp thả vào cửa sổ cũng mở được. Sáng hoặc tối theo hệ điều hành.

- **Cài.** Workflow GitHub Actions `desktop` build bộ cài Windows (`BIST Editor_<phiên bản>_x64-setup.exe`, thêm một
  tệp `.msi`) và tệp macOS (`BIST Editor_<phiên bản>_universal.dmg`, chạy được cả chip Apple lẫn Intel); tải về bằng
  `gh run download <số lần chạy> -R tatthangnt2/flutter_bist`. Tự build trên Mac: `npm run build` trong `tools/editor`,
  rồi `npm ci && npx tauri build --bundles app,dmg` trong `tools/editor/desktop` (cần Rust).
- **Chưa ký.** Windows hiện SmartScreen "Windows protected your PC": bấm **More info → Run anyway**. macOS báo không
  kiểm được phần mềm độc hại: lần đầu bấm chuột phải vào app → **Open** → **Open**, hoặc chạy
  `xattr -dr com.apple.quarantine "/Applications/BIST Editor.app"`.
- Phiên bản của app lấy theo extension VS Code (`tools/editor/vscode/package.json`).

<img src="../../images/bist_desktop.png" alt="App máy tính BIST Editor trên macOS mở demo.bist, đang chọn bộ Login" width="800">

Mã nguồn của editor là `tools/editor/editor.html` và `tools/editor/bist.ts` (bộ đọc `.bist`, bộ chuyển đổi và lệnh dòng
lệnh). `bin/editor.html` là bản đã build, có sẵn thư viện kịch bản bên trong; chạy `npm run build` trong `tools/editor`
sẽ tạo ra tệp này. `npm test` chạy các bài kiểm thử của bộ đọc và lệnh dòng lệnh.

### 4.2. Tệp kịch bản trên máy: `.bist`, TypeScript / JavaScript

Mỗi kịch bản là một tệp `<id>.bist` (hoặc `<id>.ts`), để chung trong một thư mục của dự án, rồi xuất tất cả cùng lúc:

```bash
node <flutter_bist>/bin/bist.mjs <thư mục kịch bản> <app>/assets/bist
```

`bin/bist.mjs` đọc và kiểm từng tệp rồi ghi ra `<id>.json` (JSON có xuống dòng). Kịch bản nào sai thì lệnh dừng lại và in
lỗi dạng `tệp:dòng:cột: nội dung`. Lệnh cũng in cảnh báo, ví dụ khi có bước tìm theo chữ mà chưa đặt `locale`. Lệnh
không xoá các tệp khác trong thư mục đích.

Chuyển các kịch bản JSON đang có sang `.bist`:

```bash
node <flutter_bist>/bin/bist.mjs --to-bist <tệp hoặc thư mục JSON> [thư mục đích] [--force]
```

Lệnh kiểm mỗi tệp `.bist` xuất lại đúng JSON cũ, và không ghi đè tệp `.bist` đã có nếu không thêm `--force`.

Sắp lại cách xuống dòng của tệp `.bist` như `dart format` (quy tắc ở mục 4.1; chú thích và JSON xuất ra giữ nguyên):

```bash
node <flutter_bist>/bin/bist.mjs --format <tệp hoặc thư mục> [tệp khác…]
```

Tệp `.ts` cần package typescript (một lần: `cd <flutter_bist>/tools/editor && npm install`). Với tệp `.ts`, lệnh còn tạo
`tsconfig.json` trỏ tới `bin/bist.d.ts`, nhờ đó VS Code gợi ý được lệnh khi bạn gõ. Ví dụ:
[`example/assets/bist/demo.bist`](../../../example/assets/bist/demo.bist),
[`example/scripts/demo.ts`](../../../example/scripts/demo.ts).

Ví dụ lớn hơn, gồm nhiều tệp, là [`example/bist/`](../../../example/bist/editor.bist): dùng BIST để kiểm chính BIST Editor.
Ứng dụng [`example/lib/bist_editor.dart`](../../../example/lib/bist_editor.dart) mở trình soạn thảo trong một trang web và đặt
một widget trong suốt lên từng nút, từng dòng, từng ô nhập, nhờ đó kịch bản tìm được chúng theo id. Trong `tools/editor`:

- `npm run example` chuẩn bị ví dụ; sau đó chạy `flutter run -d chrome -t lib/bist_editor.dart` trong `example`;
- `npm run test:ui` chạy mọi ca kiểm thử bằng Chrome không hiện cửa sổ rồi liệt kê ca bị lỗi (`--only <các id>`: chỉ chạy
  một số ca, `--shots <thư mục>`: lưu ảnh từng bước lỗi). Lệnh này cần Flutter, Chrome và mạng.

### 4.3. Dart trong ứng dụng

`import 'package:flutter_bist/flutter_bist.dart';` cho bạn cùng các hàm dựng, nhưng dùng tham số có tên (named
parameter, `tap(id: 'login-submit')`), cùng với `BistScript(...)` và `BistSetting.choice(...)`.

- Trong tệp test, thêm `hide expect`, vì tên này trùng với `expect` của flutter_test.
- `script.printJson()` in ra JSON.
- `Bist.instance.add(script)` nạp kịch bản thẳng vào ứng dụng. Một `BistSuite` thông thường vẫn dùng được ở đây: nó
  trở thành gốc của một kịch bản.

### 4.4. Kịch bản gồm nhiều tệp

Kịch bản dài thì nên tách mỗi tính năng một tệp cho dễ theo dõi. Tệp `.bist` dùng tệp khác bằng `import`:

```dart
// main.bist
import 'chung.bist';                // lấy các hàm trợ giúp: dangNhap(…)
import 'don_hang.bist' as donHang;  // như trên nhưng có tên đứng trước: donHang.moTab(…), và cả kịch bản: donHang.main()

main() => script('Toàn bộ ứng dụng', id: 'main', units: [
  test('Đăng nhập', id: 'login', steps: [dangNhap('a')]),
  donHang.main(),
]);
```

- `donHang.main()` đưa kịch bản trong `don_hang.bist` vào cây thành một bộ cùng tên, cùng id; `don_hang.bist` vẫn chạy
  riêng được. Cài đặt của nó gộp vào cài đặt chung; cùng một cài đặt mà hai tệp viết khác nhau thì báo lỗi.
- Đường dẫn tính từ thư mục của chính tệp đó: `'login/otp.bist'`, `'../chung.bist'`. Hai hàm trùng tên, các tệp dùng
  vòng lẫn nhau, hoặc thiếu tệp đều báo lỗi kèm tên tệp, dòng và cột.
- Tệp con có `appIds` thì kịch bản chung cũng phải ghi `appIds`.
- `runTest('login')` tìm trong kịch bản của chính nó trước, rồi mới tới các kịch bản khác đã nạp. Một id nằm ở hai kịch
  bản rời nhau thì có cảnh báo, vì ứng dụng chạy cái nạp trước.
- Khi bài trong `pre` của tệp con bị lỗi, các bài sau nó ghi là Skipped, không phải Blocked.

**Trong BIST Editor**, hãy mở cả thư mục (**Open folder…**; VS Code và app máy tính tự đọc thư mục). Cây hiện đủ cả kịch
bản; phần nằm ở tệp khác có chữ xám kèm tên tệp. Chọn phần đó để sửa ngay tại đây, thay đổi được ghi vào đúng tệp của
nó, hoặc bấm **Open …** phía trên mã để sang tệp đó. Giữ Cmd / Ctrl rồi bấm vào tên hàm, dòng `import` hoặc id trong
`runTest('…')` thì tới đúng chỗ viết ra nó. Trong menu ⋯ của một mục, **Move to its own file…** tách mục ra tệp riêng,
**Merge into the file that uses it** gộp trở lại. **Save** ghi mọi tệp đã đổi. Firefox và Safari không ghi được vào thư
mục nên sẽ tải các tệp về.

Nút **Folder** phía trên cây chuyển sang xem theo tệp: mỗi tệp có mấy bài, tệp nào chỉ chứa hàm, tệp nào chưa lưu. Bấm
vào tệp hoặc bài để mở; menu ⋯ của tệp, thư mục có tạo tệp mới, đổi tên, chuyển (kéo thả vào thư mục cũng được) và xoá.
Dòng `import` trỏ tới tệp vừa chuyển được sửa theo, id của kịch bản cũng vậy nếu đang trùng tên tệp; trước khi xoá, editor
báo tệp nào còn dùng nó. Chưa bấm **Save** thì trên đĩa chưa đổi gì và vẫn hoàn tác được; app máy tính chuyển tệp bị xoá
vào thùng rác. Trong VS Code thì dùng Explorer sẵn có.

<img src="../../images/bist_editor_folder.png" alt="BIST Editor ở kiểu xem Folder: thư mục login có reset.bist (1 test) và shared.bist (functions), demo.bist kèm các bài của nó, và mã của bài Missing fields" width="800">

Bằng dòng lệnh:

```bash
node <flutter_bist>/bin/bist.mjs <thư mục kịch bản> <app>/assets/bist --entry main.bist   # một JSON: main.json
node <flutter_bist>/bin/bist.mjs <thư mục kịch bản> <app>/assets/bist                     # mỗi tệp có main() một JSON
node <flutter_bist>/bin/bist.mjs --split main.bist login login.bist                       # mục `login` → tệp riêng
node <flutter_bist>/bin/bist.mjs --merge main.bist login.bist                             # gộp lại
```

Trong ứng dụng chỉ nạp kịch bản chung hoặc các tệp con, không nạp cả hai, vì các bài có cùng id.

## 5. Danh sách lệnh

Bạn cũng có thể viết kịch bản bằng code. Các hàm dựng (builder) có cùng tên với lệnh. Trong TypeScript, nạp bằng `import … from 'flutter_bist'` và truyền tùy chọn trong một object: `tap({ text: 'Send' })`. Trong Dart, nạp `package:flutter_bist/flutter_bist.dart` và truyền tham số có tên (named parameters): `tap(text: 'Send')`. Trong tệp kịch bản `.bist` (Dart rút gọn, [mục 4.1](#41-bist-editor-không-cần-cài)) giá trị chính đứng trước, còn lại là tham số có tên: `tap('Send', type: WidgetType.button)`.

Trong Dart, mỗi lệnh là một class kế thừa `BistAction`, đặt tên theo mẫu `<Command>BistAction` (`TapBistAction`, `InputBistAction`, …). Tên lệnh chính là hàm khởi tạo của class đó: `final tap = TapBistAction.new;`, nên viết `tap(...)` hay `TapBistAction(...)` đều như nhau.

**Tùy chọn dùng được cho mọi bước:**

| Tùy chọn | Ý nghĩa |
|---|---|
| `timeout` | Thời gian chờ tối đa, tính bằng mili giây. |
| `note` | Ghi chú, hiện trong kết quả kiểm thử và trong log. |
| `shot` | Chụp ảnh màn hình ngay cả khi bước chạy đạt. |
| `onError` | Các hành động chạy khi bước thất bại. Nếu các hành động này chạy đạt, bước được tính là đạt. Chỉ cho phép một cấp (không lồng `onError` trong `onError`). `onError: []` nghĩa là không có hành động nào. |

### 5.1. Chạm và nhập liệu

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

### 5.2. Kiểm tra điều kiện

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

### 5.3. Điều hướng và chờ

| Lệnh | Ý nghĩa |
|---|---|
| <a id="back"></a>`back()` | Đóng dialog hoặc màn hình trên cùng. |
| <a id="swipe"></a>`swipe(direction, find?)` | Vuốt theo hướng đã chọn: `up` để xem phần nội dung bên dưới, `down` để kéo nội dung xuống. Nếu có đưa widget, BIST vuốt trong vùng cuộn chứa widget đó; nếu không, vuốt trong vùng cuộn lớn nhất. |
| <a id="wait"></a>`wait(ms)` | Chờ một khoảng thời gian cố định. Chỉ dùng khi không có gì để `expect` thay thế. |
| <a id="runtest"></a>`runTest(id)` | Chạy một node khác (ví dụ bài đăng nhập) ngay bên trong node hiện tại, lồng tối đa 5 cấp (ví dụ bài kiểm thử → mở trang cá nhân → đăng nhập → đăng xuất). `id` có thể chứa `{{data.…}}`: `runTest('login.{{data.account}}')` chạy bài đăng nhập ứng với cài đặt lần chạy đã chọn ([mục 3](#3-dữ-liệu-và-cài-đặt-lần-chạy)). `id` được tìm trong kịch bản đang chạy trước, rồi mới tới các kịch bản khác đã nạp. |
| <a id="nav"></a>`nav(path)` | Mở thẳng một route. Nếu ứng dụng chuyển hướng route đó (`/m/12` → `/sounds/12`), bước vẫn đạt khi ứng dụng dừng ở một route khác route trước đó và không phải trang lỗi; log ghi `redirected to …`. |
| <a id="server"></a>`server(name)` | Chuyển sang máy chủ khác (thông qua provider). |
| <a id="locale"></a>`locale(code)` | Chuyển ngôn ngữ của ứng dụng (`vi`, `en-US`) bằng `BistProvider.switchLocale` rồi chờ màn hình dựng lại. Khác với `locale` của bộ hoặc bài, lệnh này không tự chuyển lại sau khi chạy. |
| <a id="toggle"></a>`toggle(id, on)` | Bật hoặc tắt một công tắc tính năng thử của ứng dụng (`BistProvider.toggles`; kiểm thử viên cũng bật tắt được trong ⚙ Cài đặt của BIST): `{"cmd":"toggle","id":"new-checkout","on":true}`. Công tắc không tự trả về như cũ. Nếu `id` không tồn tại, bước báo lỗi và liệt kê các công tắc hiện có. |

### 5.4. Vòng lặp, dữ liệu và biến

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

### 5.5. Ghi log, hỏi kiểm thử viên và công cụ cho lập trình viên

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

## 6. Thói quen tốt

Cách dựng kịch bản để kiểm thử viên chạy lại được nhiều lần:

- **Dựng cây theo luồng chính** của ứng dụng: mở ứng dụng, đăng nhập, làm việc chính, kiểm tra kết quả. Sau đó mới
  thêm các ca phụ, đặt cạnh bước mà ca đó bắt đầu.
- **Đặt `id` cho ca đăng nhập chính** (`login.main`), để các bài khác gọi lại bằng `runTest('login.main')` thay vì chép
  lại các bước. Nếu bài nào cũng cần đăng nhập, hãy đặt ca này vào `pre` của kịch bản.
- **Để ca đăng nhập sai và ca đăng xuất ở cuối** kịch bản. Các ca này làm mất phiên đăng nhập, và mỗi lần đăng nhập lại
  là một lần xin mã từ máy chủ. Máy chủ giới hạn số lần một tài khoản được xin mã trong vài phút.
- **Đầu mỗi bài, kiểm tra trạng thái trước** (trong `pre`): đúng tài khoản đang đăng nhập, đúng ngôn ngữ, đúng máy
  chủ. Kiểm trước, chỉ khi sai mới làm lại. Ví dụ: `expect` tên tài khoản với `onError: [runTest('login.main')]`.
- **Tìm widget theo Key** (`id`). Buộc phải tìm theo chữ thì đặt `locale`.
- **Giá trị thông thường để trong `data`, thông tin bí mật lấy bằng `tc()`.** Tên, sản phẩm, số tiền để trong `data`.
  Mật khẩu, mã xác thực, token lấy từ dữ liệu kiểm thử của ứng dụng.
- **Mỗi bài khoảng 3 đến 8 bước.** Một bài chỉ kiểm một điều và có tên mà kiểm thử viên hiểu được.
- Kiểm kết quả bằng `expect` (một dòng chữ, một route, hoặc một trạng thái như `enabled: false`), không dùng `wait`.
- Đánh dấu `writes: true` cho bài tạo hoặc sửa dữ liệu, để không ai lỡ tay chạy trên Production.
- Điền `appIds` với phiên bản mà bạn viết kịch bản cho, và xuất bản từ BIST Editor. Nhờ vậy kiểm thử viên biết mình
  đang chạy bản nào.
- Trước khi chạy kịch bản trên bản build mới, mở màn hình cần kiểm rồi chạm ☑ **Check scripts** trong bảng BIST. Danh
  sách hiện ra gồm các bước có phần tử không còn trên màn hình đó, và các kịch bản viết cho ứng dụng hoặc phiên bản
  khác.

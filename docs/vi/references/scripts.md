# Viết kịch bản

[English](../../references/scripts.md) · *Tiếng Việt* &emsp;&emsp;&emsp;&emsp; [Tổng quan](../README.md) &emsp; **Kịch bản** &emsp; [Tập lệnh](commands.md) &emsp; [Cài đặt](install.md) &emsp; [MCP](mcp.md)  

Kịch bản BIST ghi lại, thành danh sách các bước, những việc kiểm thử viên làm trên ứng dụng: mở một màn hình, gõ chữ,
chạm, rồi kiểm tra điều hiện ra. Kịch bản là dữ liệu (JSON), không phải mã chương trình. Ứng dụng đọc kịch bản rồi tự
làm lần lượt từng bước trên màn hình của mình, giống như người dùng thật.

Trang này giải thích kịch bản gồm những gì và ba cách để viết. Danh sách đầy đủ các lệnh và tùy chọn nằm ở trang
[Tập lệnh](commands.md).

## 1. Kịch bản gồm những gì

Mỗi tệp kịch bản chứa một **`BistScript`**. Phần này cho biết kịch bản dành cho ứng dụng nào và chứa các bài kiểm thử.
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
| **`BistCase`** | Một bài kiểm thử: một danh sách `steps` (các bước). Ví dụ "đăng nhập sai mật khẩu và thấy báo lỗi" |
| **`BistSuite`** | Một nhóm bài không phụ thuộc nhau: một bài hỏng thì các bài khác vẫn chạy. Các bước trong `pre` và `after` của nhóm chạy trước và sau **từng** bài con (ví dụ để mở màn hình đăng nhập mỗi lần) |
| **`BistSequence`** | Các bài phụ thuộc nhau, phải chạy theo thứ tự, ví dụ đăng nhập, rồi thêm đơn, rồi xoá đơn. Một bài hỏng thì các bài sau bị bỏ qua |

Nút nào cũng có thể có thêm:

- `name`: tên kiểm thử viên nhìn thấy;
- `id`: để chạy nút theo tên, hoặc để bài khác gọi lại bằng `runTest`;
- `data`: giá trị cho các bước bên trong;
- `locale`: ngôn ngữ của chữ dùng trong các bước;
- `writes`: đánh dấu nút có tạo hoặc sửa dữ liệu, nên sẽ bị từ chối khi chạy trên máy chủ Production;
- `manual`: đánh dấu bước kiểm thử viên phải tự làm bằng tay;
- `tags`;
- `export: false` (chỉ có trong tệp `.bist`, dùng được cho cả kịch bản): nút vẫn nằm trong tệp nhưng không có trong JSON
  của ứng dụng, kể cả mọi thứ bên trong nó. Dùng cho bài chưa viết xong.

Nút không còn khoảng phiên bản (`minVersion` / `maxVersion`) nữa. Bài nào cần điều kiện riêng, như máy chủ, tài khoản
hay ngôn ngữ, thì kiểm ngay từ đầu (trong `pre`) và sửa ở đó (xem mục 5).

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

## 2. Tìm phần tử trên màn hình

Phần lớn các bước phải tìm một widget trên màn hình trước. Widget phải khớp với **tất cả** các thuộc tính bạn ghi:

- `id`: `Key` của widget (`ValueKey('login-submit')`). Đây là cách nên dùng nhất, vì Key không đổi theo ngôn ngữ hay
  câu chữ. Hãy nhờ lập trình viên thêm Key cho các nút và ô nhập bạn cần kiểm.
- `text`: chữ trên widget, có thể là chữ hiển thị, nhãn hoặc gợi ý của ô nhập, hoặc tooltip. Chữ thay đổi theo ngôn ngữ
  của ứng dụng, nên bộ nào tìm theo chữ thì cần đặt `locale`. Khi đó BIST chuyển ứng dụng sang ngôn ngữ ấy trước, hoặc
  cảnh báo bạn.
- Các thuộc tính khác:
  - `type`: loại widget, gồm `button`, `input`, `text`, `image`, `checkbox`, `radio`, `dropdown`;
  - `icon`: tên biểu tượng, như `add`, `close`; biểu tượng lấy từ tệp ảnh thì dùng tên rút gọn (`ic_save.svg` thành
    `save`);
  - `route`: chỉ tìm trên màn hình đó;
  - `inside`: nằm bên trong thẻ hoặc dòng có chữ hoặc Key đó;
  - `match`: cách so chữ, gồm `exact` (khớp đúng), `contains` (có chứa), `regex` (biểu thức chính quy).

BIST chờ widget xuất hiện (tối đa bằng `timeout`, mặc định 5 giây). Nếu cần, BIST tự cuộn danh sách để tới widget, và
đóng bàn phím khi bàn phím che mất widget. Bảng đầy đủ ở [Lệnh – Tìm phần tử](commands.md#tìm-kiếm-widget).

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

**`settings`** là các lựa chọn kiểm thử viên đưa ra trước khi chạy. Mỗi cài đặt có `id`, `label` (nhãn), `default`
(giá trị mặc định) và một trong ba kiểu: `text` (chữ), `bool` (bật / tắt) hoặc `choice` (chọn một trong `options`):

```ts
settings: [
  BistSetting.choice('account', 'Account', ['test', 'review'], 'test'),
  BistSetting.toggle('slow', 'Wait for animations', false),
  BistSetting.text('customer', 'Customer name', 'BIST shop'),
]
```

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
  (`type:`, `id:`, `timeout:`…). Mọi lệnh và tuỳ chọn: [Lệnh](commands.md).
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

## 5. Thói quen tốt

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

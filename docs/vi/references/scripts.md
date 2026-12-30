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
| `publish`, `publishDate` | Ai xuất bản bản kịch bản này và vào ngày nào. `createDate`, `lastModify` là ngày tạo và ngày lưu gần nhất. BIST Editor tự điền các trường này; hộp Run của kịch bản trong bảng BIST hiện chúng để kiểm thử viên biết mình đang chạy bản nào |
| `data` | Các giá trị dùng trong bước, viết là `{{data.<khoá>}}`: tên khách hàng, sản phẩm, số tiền. Xem mục 3 |
| `settings` (`.bist`: `setting`) | Các lựa chọn hỏi kiểm thử viên trong hộp thoại trước khi chạy từ bảng BIST, như dùng tài khoản nào, ngôn ngữ nào. Xem mục 3 |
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
| `tags` | Danh sách nhãn, ví dụ mã ca kiểm thử mà bài này phủ trong kho ca (`DN-001`) hoặc tên nhóm (`smoke`). Node con kế thừa nhãn của node cha. `--dart-define=BIST_RUN_TAGS=smoke` chạy mọi bài kiểm thử có một trong các nhãn được nêu. Nhãn `main` (hoặc `chinh`) ghi ở chính node đó đánh dấu [kịch bản chính](#run-modes); node con không kế thừa ý nghĩa này. Nhãn được ghi vào `junit.xml`. Mỗi nhãn không được chứa khoảng trắng hoặc dấu phẩy. |
| `needs` | `id` của các bài hoặc nhóm phải **đạt trước đó trong cùng lần chạy**, ví dụ `needs: ['order.send']`. Nếu một trong số đó không đạt thì bài này không chạy và hiện "Blocked: needs …", nhờ vậy một lỗi thật không bị đếm thành nhiều lỗi. Chạy riêng bài này thì những gì nó cần được chạy trước. `id` phải thuộc một nút đứng trước nút này trong cùng kịch bản. Xem [Một luồng, nhiều tài khoản](#main-flow). |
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
    BistCase({ name: 'Missing fields', steps: [...login('', ''), expect({ label: 'Please enter your username and password.' })] }),
    BistCase({ id: 'login.main', name: 'Sign in', steps: [...login(tc('Admin', 'userName'), tc('Admin', 'password')), expect({ label: dataValue('greeting'), timeout: 15000 })] }),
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
| Định dạng BIST JSON | `"bist": "1.0"` (hoặc `"1.1"`) ở gốc tệp JSON | tệp được viết theo cách nào |

Định dạng chỉ đổi khi chính cách viết tệp thay đổi, nên thư viện hay editor ra bản mới thì thường vẫn giữ nguyên số này.
Ứng dụng đọc mọi bản `1.x`. Gặp tệp `1.x` mới hơn, ứng dụng cảnh báo, và trường hoặc lệnh nó chưa biết sẽ báo lỗi chứ không
lặng lẽ bỏ qua. Tệp khác số chính (`2.0`) bị từ chối với thông báo "needs a newer flutter_bist". BIST Editor xử lý giống
vậy. Editor ghi `1.0`, hoặc `1.1` khi kịch bản dùng phần có từ `1.1` (`needs`, điều kiện giao diện của `expect`, `if`, phép so sánh): ứng dụng
chưa biết các phần này sẽ từ chối kịch bản đó thay vì chạy mà bỏ qua. Tệp `.bist` không chứa phiên bản định dạng: editor thêm vào khi tạo JSON.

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
| `label` | Chữ hiển thị trên màn hình, nhãn hoặc gợi ý của ô nhập, tooltip, hoặc nhãn Semantics (kể cả nội dung mà `BistProvider.textsOf` trả về). |
| `match` | Cách so `label` và `value`: `exact` (mặc định), `contains` hoặc `regex`. Khi lệnh kiểm (`expect` / `notExpect`) chỉ có `route`, `match` quyết định cách so route. Khi có `id` mà không có `label`, `match` quyết định cách so Key, tiện cho các Key có chứa mã dữ liệu: `id: "lab-job-", match: "contains"` hoặc `id: "^lab-job-\\d+$", match: "regex"` (cách tìm này không tự cuộn). |
| `id` | `ValueKey` của widget. Khi đi cùng `label`, lệnh tìm chữ nằm ở bất kỳ đâu bên trong phần tử mang Key đó, hoặc nhãn đã gộp như trên dòng snapshot của phần tử (`id: "me-card", label: "Demo Review", match: "contains"`). |
| `type` | Loại widget: `button`, `input`, `text`, `image`, `checkbox` (tính cả switch), `radio` hoặc `dropdown`. |
| `icon` | Biểu tượng của nút không có chữ. Dùng tên Material icon (`add`, `close`, `delete`, `edit`, `logout`, `menu`, `more_vert`, `search`, `send`, `settings`, …) hoặc tên tệp ảnh / SVG của icon, bỏ thư mục, phần đuôi tệp và tiền tố `ic_` hoặc `icon_`: `assets/icons/ic_save.svg` thành `save`. Icon SVG chỉ tìm được khi provider của ứng dụng hỗ trợ qua `BistProvider.iconOf`. |
| `route` | Chỉ tìm trong màn hình có route này. |
| `inside` | Chỉ tìm bên trong phần tử mang `Key` này (cả cây con của nó), hoặc bên trong khối gần nhất bao quanh đúng đoạn chữ này: một `Card`, một `ListTile`, một dòng trong danh sách, một dialog hoặc bottom sheet, hoặc một nút chứa thêm nội dung khác ngoài đoạn chữ đó (thẻ bấm được). Nút nằm ngoài khối đó, ví dụ tiêu đề danh sách, không được tính. |

BIST chờ widget tối đa `timeout` (không đặt thì là 5000 ms). Khi bước tìm bằng `id` hoặc bằng `label` khớp đúng mà widget chưa có trên màn hình, BIST tự cuộn danh sách lớn nhất còn cuộn được. Bước dùng `contains` hoặc `regex`, hoặc chỉ có `type`, hoặc chỉ có `icon` thì không tự cuộn. Nếu vẫn không thấy, danh sách được cuộn về vị trí cũ rồi mới báo lỗi. Cả bước, gồm chờ, cuộn và cuộn trả về, kết thúc trong khoảng `timeout` cộng 0,5 giây, vì BIST chỉ bắt đầu một lần vuốt khi còn đủ thời gian để vuốt xong. Vì vậy với phần tử ở cuối một trang dài (Key chưa được dựng), hãy đặt `timeout` dài hơn. Nếu bàn phím đang che widget, BIST tự đóng bàn phím. `type: button` khớp cả nút đang bị tắt, kể cả `InkWell` / `GestureDetector` không có `onTap`.

Nên tìm bằng `id` (Key) thay vì `label`, vì chữ thay đổi theo ngôn ngữ của máy hoặc của ứng dụng; cần tìm theo chữ thì [`arb.<khoá>`](#arb) tự đổi theo ngôn ngữ. Bộ hoặc bài có bước chỉ tìm bằng `label` (không có `id`) mà không đặt `locale` sẽ nhận cảnh báo, không bị chặn chạy. Cảnh báo hiện khi ứng dụng nạp kịch bản, trong `check_scripts` của MCP, và từ `bin/bist.mjs` hoặc trình soạn kịch bản, ví dụ: `1 "Wrong code" step 2: finds by text but no locale is set – add id or locale`. Khi một bước tìm theo chữ bị lỗi trong lúc ứng dụng đang ở ngôn ngữ khác với `locale` của kịch bản, thông báo lỗi sẽ nói rõ điều đó. Hãy nhờ lập trình viên thêm Key cho các nút và ô nhập bạn cần kiểm.

Chưa rõ màn hình có những gì? Hãy thêm bước `snapshot()`. Bước này lưu mọi phần tử đang có trên màn hình (loại, chữ,
Key, trạng thái) vào một tệp chữ trong thư mục kết quả. AI Agent lấy được cùng danh sách này qua công cụ MCP `snapshot`
([MCP](mcp.md)).

## 3. Dữ liệu và cài đặt lần chạy

<a id="data"></a>**`data`** chứa các giá trị thông thường mà các bước dùng chung. Trong dự án, đó là một lời gọi trong tệp `data.bist`
([4.4](#44-kịch-bản-gồm-nhiều-tệp)):

```dart
data(
  customer: 'BIST shop',
  admin: {name: 'An', email: 'an@example.com'},
);
```

Bước đọc bằng dấu chấm: `input(data.customer, id: 'name')`, `expect(data.admin.name)`. Đặt vào giữa một câu thì viết
`'Xin chào {{data.admin.name}}'`.

- Kịch bản một tệp thì ghi trong `script(…)`: `data: {customer: 'BIST shop'}`; bộ hoặc bài cũng có thể có `data` riêng. Giá trị
  được truyền từ kịch bản xuống bộ, rồi xuống bài; cùng một tên ở nhiều tầng thì giá trị ở tầng gần bước nhất được dùng.
- <a id="names"></a>Tên chỉ gồm chữ không dấu, chữ số và `_`, không bắt đầu bằng chữ số: `tenKhach`, `ten_khach`. Mỗi tên chỉ khai báo ở
  `data` hoặc ở `setting`. Tên chưa khai báo thì báo lỗi.
- `data` được lưu dạng chữ thường trong tệp kịch bản, nên **không bao giờ để mật khẩu, mã xác thực hay token trong
  đó**. Những giá trị này lấy từ ứng dụng bằng `tc('<nhóm>', '<trường>')`.

<a id="setting"></a><a id="settings"></a><a id="bistsetting"></a>**`setting`** là các lựa chọn kiểm thử viên đưa ra trước khi chạy. Mỗi cài đặt có một tên, một nhãn, một giá trị
mặc định và một trong ba kiểu: `text` (chữ), `bool` (bật / tắt) hoặc `choice` (chọn một trong danh sách). Trong dự án, đó là
một lời gọi trong tệp `setting.bist`:

```dart
setting(
  account: choice('Account', ['test', 'review'], 'test'),
  slow: bool('Wait for animations', false),
  customer: text('Customer name', 'BIST shop'),
);
```

Bước đọc giống `data`: `tap(setting.account)`, `if (setting.slow) { … }`, `'account-{{setting.account}}'`. Kịch bản một tệp thì ghi
trong `script(…)`: `setting: {account: choice(…)}`.

Trong JSON, `script` có danh sách `settings`, mỗi cài đặt viết dạng
`{ id, label, type: 'text' | 'bool' | 'choice', default, options (với choice), hint }`; TypeScript và Dart viết
`BistSetting.text(id, label, default)`, `BistSetting.toggle(…)`, `BistSetting.choice(id, label, options, default)` và đọc bằng
`dataValue('id')`.

Mọi lần chạy từ bảng BIST đều mở hộp thoại chạy có các ô này trước, dù bạn bấm ▶ trên một dòng, chạm vào một bài, giữ
lâu hay bấm ▶ Run all. Chỉ khi chạm **Run** thì lần chạy mới bắt đầu. Giá trị đã chọn được nhớ cho tới khi đóng ứng
dụng.

Giá trị được chọn được dùng ở mọi chỗ đọc `setting.account`; trong JSON nó nằm trong `data` với cùng tên, viết là `{{data.account}}`. Khi không có hộp thoại thì dùng giá trị mặc định. Có hai trường hợp:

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
Các bước đặt được trong khối `if`, `switch`, `while`, `for` ([điều kiện](#conditions)). Không có biến hay phép tính, nên kiểm
thử viên đọc được, và editor kiểm từng lệnh, tên tham số, kiểu giá trị ngay khi gõ. Ứng dụng vẫn nạp JSON: editor và lệnh dòng lệnh chuyển `.bist` thành `.json`.

```dart
// Màn hình đăng nhập
script('Đăng nhập', id: 'login', locale: 'vi',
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
- Unit: `script(...)` là gốc; `suite(...)`, `sequence(...)`, `test(...)` đặt trong `units:`, `pre:`, `after:`. Giá trị
  khai báo sẵn: `data.user`, `setting.account`; của ứng dụng: `env.user.name`, chữ của ứng dụng: [`arb.close`](#arb); dữ liệu thử:
  `tc('account', 'pass')`.
- Chữ: `'...'`, `"..."` hoặc chuỗi thô `r'^Order \d+$'` (không dùng `$tên` trong chữ). Chú thích: `//` và `/* */`.
- Nhóm bước dùng nhiều lần thì viết thành hàm trợ giúp một dòng ở đầu tệp, rồi gọi như một lệnh:
  `login(user, pass) => [input(user, id: 'u'), input(pass, id: 'p'), tap(id: 'ok')];`.
- Mỗi tệp có nhiều nhất một mục: `script(...)`, hoặc trong dự án là `suite(...)`, `sequence(...)`, `test(...)`. Tệp chỉ có hàm
  trợ giúp vẫn được đọc và kiểm lỗi, nhưng không có gì để xuất. Tệp khác dùng lại bằng `import`
  ([Kịch bản gồm nhiều tệp](#44-kịch-bản-gồm-nhiều-tệp)).
- Cách xuống dòng giống Dart: có dấu phẩy sau phần tử cuối của danh sách hoặc tham số thì mỗi phần tử một dòng; không có
  thì **Format** (Ctrl+Alt+L, hoặc `bin/bist.mjs --format <tệp hoặc thư mục>`) giữ trên một dòng khi còn vừa.

Tải tệp [`bin/editor.html`](../../../bin/editor.html) về rồi bấm đúp để mở bằng Chrome hoặc Edge. Không cần cài gì, nhưng
máy cần có mạng, vì phần soạn mã được tải từ CDN (máy chủ thư viện công khai trên mạng).

**Cho kiểm thử viên không dùng git, không có mạng:** gửi họ tệp `bist-editor-<phiên bản>-<commit>.zip`. Trong tệp có:

- `bist-editor.html`, đã gói sẵn phần soạn mã (khoảng 0,5 MB, mở được cả khi không có mạng);
- `HUONG-DAN.txt`, hướng dẫn cách dùng;
- một dự án mẫu (`vi-du/demo`).

Để tạo tệp zip, chạy `npm run zip` trong `tools/editor`, sau khi đã chạy `npm run build`. Lần đầu cần có mạng để tải
thư viện. Tệp zip nằm ở `tools/editor/out/`. Hãy để tệp zip cạnh bản build ứng dụng gửi kiểm thử viên, để editor khớp
với phiên bản flutter_bist trong ứng dụng đó.

Những gì có trong editor:

- **Hai khung.** Bên trái là cây: kịch bản và các bài kiểm thử. Nút kính lúp cạnh Undo, Redo mở khung tìm và thay phía trên cây. Ở giữa là mã: cả tệp `.bist` khi chọn kịch bản, hoặc
  chỉ mã của mục đang chọn (với bộ: `suite('Login', id: 'login', pre: [...], units: [ ... ])`, với bài kiểm thử: lời
  gọi `test(…)` của nó). Đó là đúng đoạn chữ của mục trong tệp, giữ chú thích, lời gọi hàm trợ giúp và cách xuống
  dòng; sửa đoạn đó chỉ thay đúng đoạn đó trong tệp, phần còn lại giữ nguyên từng byte.
  Mục do hàm trợ giúp sinh ra (`login(…)` trả về một `test(…)`) chỉ hiện lời gọi hàm, không sửa được ở đây: sửa ở chỗ
  định nghĩa hàm. Khi gõ, editor gợi ý lệnh, tên tuỳ chọn và giá trị (trong bộ: `test`, `suite`, `sequence`; trong bài
  kiểm thử: các bước), hiện tham số của lệnh bên dưới mã, gạch đỏ chỗ sai kèm dòng và cột. Tên, id và mọi
  tuỳ chọn khác cũng nằm trong mã này: **Rename** trong menu ⋮ của một mục bôi chọn sẵn tên để gõ lại.
- **Bản sao của một mục.** **Export to a file…** trong menu ⋮ ghi một bộ hoặc một bài ra tệp `.bist` riêng, kèm các hàm
  trợ giúp mà nó dùng: để sao lưu trước khi xoá, hoặc để đem sang kịch bản khác. **Import from a file…** đưa tệp đó trở lại
  (hàm hoặc id trùng thì được đặt tên mới).
- **Không đưa một mục vào ứng dụng.** Bỏ dấu chọn **Include in the app's JSON** trong menu ⋮: mục đó có thêm
  `export: false`, dòng của nó hiện chữ "not exported", còn **Save JSON for the app…** và `bin/bist.mjs` bỏ qua nó. Tắt một
  nhóm là tắt mọi bài bên trong. Mục đã tắt vẫn sửa được và vẫn xuất ra tệp riêng được. `runTest` gọi tới mục đã tắt thì
  bị báo lỗi; kịch bản không còn mục nào để xuất thì không ghi tệp JSON.
- **Các unit `pre` / `after` của kịch bản** (chạy một lần trước hoặc sau mọi unit) không nằm trong cây mà nằm trong mã
  của kịch bản (`pre: [test('Đăng nhập', steps: [...])]`). Muốn thêm một unit vào đó, chọn **Add pre unit** hoặc **Add
  after unit** trong menu ⋮ của kịch bản.
- **Tệp cũ.** Tệp `.json`, tệp `.bist` cũ chứa JSON (và tệp cũ có gốc là `BistSuite`) vẫn mở được; editor hiện thành mã
  và lưu thành mã.
- **Lưu và xuất bản.** **Save** ghi mã `.bist`, giữ kiểu xuống dòng sẵn có của tệp. **Save JSON for the app…** ghi tệp
  `<id>.json` cho ứng dụng nạp (JSON có xuống dòng, điền `createDate`, `lastModify`). **Publish…** hỏi tên bạn, điền
  `publish`, `publishDate` rồi lưu.
- Câu hỏi và xác nhận mở ngay trong trang (không dùng hộp thoại của trình duyệt), nên dùng được cả trong VS Code.
- **Đường dẫn phía trên mã** đi từ dự án tới mục đang mở (`Shop › Screens › Login`); bấm vào cấp nào thì tới cấp đó.
- <a id="host"></a>**Nằm trong trang khác.** Một trang web có thể hiện `bin/editor.html` với dự án của chính nó: trang khai
  `acquireVsCodeApi()` trước mã của editor rồi trao đổi tin nhắn, giống extension VS Code. Tin `{type: 'can', …}` cho editor
  biết trang làm được gì; không gửi tin này thì editor giữ nguyên như trong VS Code.

  | Trong `can` | Trên editor | Trang nhận |
  |---|---|---|
  | `phone: true` | Cửa sổ hẹp chia thành hai màn: danh sách và mã | |
  | `run: true` | **▶** ở dự án, Screens, Workflows, suite và test | `{type: 'run', id, number, name, kind, file, tests}` |
  | `projectMenu: {project, script}` | Nhập, xuất cả dự án trong menu ⋮ của dự án; `false` khi chưa có gì để xuất | `{type: 'import', from: 'zip' hoặc 'folder'}`, `{type: 'export', what: 'project' hoặc 'script'}` |
  | `saveState: true` | Chấm báo chưa lưu và dòng lỗi lưu theo tin `{type: 'state', dirty, error}` của trang | |

  Trang gửi `{type: 'select', id, number, name}` để mở một mục, ví dụ bài bị lỗi trong kết quả chạy.
- **Nhiều tệp.** **Open folder…** trong menu (hoặc kéo thư mục thả vào trang) mở kịch bản cùng các tệp mà nó dùng:
  [Kịch bản gồm nhiều tệp](#44-kịch-bản-gồm-nhiều-tệp).
- **Search** (nút kính lúp cạnh Undo, Redo, hoặc Ctrl/Cmd + Shift + F; bấm lại hoặc Esc thì đóng) tìm chữ trong mọi tệp `.bist` của thư mục: tên, id, bước, chú thích. `Cc` phân biệt chữ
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

<img src="../../images/bist_editor_search.png" alt="BIST Editor khi mở khung tìm: thay Username bằng Email, mỗi kết quả hiện chữ cũ và chữ mới, bài chứa kết quả đang chọn được mở và bôi chọn đúng chỗ" width="800">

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
[`example/demo/`](../../../example/demo/project.bist),
[`example/scripts/demo.ts`](../../../example/scripts/demo.ts).

Ví dụ lớn hơn, gồm nhiều tệp, là [`example/bist/`](../../../example/bist/project.bist): dùng BIST để kiểm chính BIST Editor.
Ứng dụng [`example/lib/bist_editor.dart`](../../../example/lib/bist_editor.dart) mở trình soạn thảo trong một trang web và đặt
một widget trong suốt lên từng nút, từng dòng, từng ô nhập, nhờ đó kịch bản tìm được chúng theo id. Trong `tools/editor`:

- `npm run example` chuẩn bị ví dụ; sau đó chạy `flutter run -d chrome -t lib/bist_editor.dart` trong `example`;
- `npm run test:ui` chạy mọi ca kiểm thử bằng Chrome không hiện cửa sổ rồi liệt kê ca bị lỗi (`--only <các id>`: chỉ chạy
  một số ca, `--shots <thư mục>`: lưu ảnh từng bước lỗi). Lệnh này cần Flutter, Chrome và mạng.

### 4.3. Dart trong ứng dụng

`import 'package:flutter_bist/flutter_bist.dart';` cho bạn cùng các lệnh, kèm `BistScript(...)` và
`BistSetting.choice(...)`. Kịch bản thì viết trong tệp `.bist`; Dart dành cho mã dựng hoặc chạy các bước ngay trong ứng dụng.

Lệnh Dart nhận thành phần bằng `BistFinder`, có đủ tùy chọn ở mục [Tìm kiếm widget](#2-tìm-kiếm-widget):

| `.bist` | Dart |
|---|---|
| `tap('SIGN IN', type: WidgetType.button)` | `tap(BistFinder(label: 'SIGN IN', type: WidgetType.button))` |
| `expect(id: 'title', timeout: 3000)` | `expect(BistFinder(id: 'title'), timeout: 3000)` |
| `getText('code', id: 'order-code')` | `getText('code', BistFinder(id: 'order-code'))` |
| `input('abc', id: 'user')` | `input('abc', finder: BistFinder(id: 'user'))` |

`input`, `inputDate`, `inputDateRange`, `swipe` và `touchMove` chạy được cả khi không chỉ thành phần nào, nên ở đó dùng tham số có tên `finder:`.

- Trong tệp test, thêm `hide expect`, vì tên này trùng với `expect` của flutter_test.
- `script.printJson()` in ra JSON.
- `Bist.instance.add(script)` nạp kịch bản thẳng vào ứng dụng. Một `BistSuite` thông thường vẫn dùng được ở đây: nó
  trở thành gốc của một kịch bản.

<a id="test-cases"></a>**Ca kiểm thử viết sẵn.** `testcase` có một hàm cho mỗi ca trong
[kho ca kiểm thử](../testcase/README.md), tên hàm là mã ca; hàm trả về các bước. `components` ghép các ca của một loại
thành phần, nên mỗi thành phần trên màn chỉ cần một dòng:

```dart
script('Post', id: 'post', units: [
  components.text(id: 'post-title', label: 'Hello'),
  components.button(
    id: 'post-comment',
    shows: expect(id: 'comment-input'), // người dùng thấy gì sau khi hành động chạy
    skip: {'ITA-0201': 'cố ý nhỏ, nằm trong thanh công cụ dày'},
  ),
  test('Chia sẻ: kéo ra khỏi nút', id: 'post.slide', steps: testcase.ITA_0301(id: 'post-share', shows: expect(id: 'share-sheet'))),
]);
```

**Hai loại ca:**

- **BIST tự làm** (48 ca): hàm nhận thành phần, làm các bước rồi kiểm kết quả.
- **Người kiểm làm** (các ca còn lại): BIST chưa tự làm được, hoặc ca phụ thuộc vào app. BIST hiện việc cần làm, để app
  trống trong `seconds` giây (30), rồi hỏi kết quả có đúng không. Khi app của bạn tự động được ca đó, đưa `steps` vừa làm
  **vừa** kiểm: `testcase.ITA_0102(steps: [...])`. Không để dạng đầu trong lần chạy không có người: không ai trả lời thì
  ca không đạt; `Bist.instance.skipTester` bỏ qua các ca này.

**Tìm thành phần:** `label`, `id`, `type`, `icon`, `route`, `inside`, `match`, như trong một lệnh. Với `components.text`,
đưa cả `id` lẫn `label` thì `label` là chữ thành phần đó phải hiện. `shows`, `error`, `other`… nhận một `expect(…)` chỉ để tìm
thành phần (và `timeout`); `submit`, `clear`, `close` nhận bước thực hiện: `submit: tap(id: 'send')`.

**Thành phần:** `text`, `button`, `input`, `checkbox`, `toggle` (công tắc), `radio`, `select`, `slider`, `icon`, `image`,
`scrollView`, `list`, `dialog`, `progress`, `keyboard`: đủ 15 [danh sách kiểm theo thành phần](../testcase/components/README.md).

- Mỗi ca là một test riêng, đặt tên theo mã và gắn mã làm tag: `BIST_RUN_TAGS=ITA-0301` chạy ca đó trên mọi thành phần.
- Chỉ tạo các ca BIST tự làm. Ca cần giá trị, như màu thiết kế hay `maxLength`, chỉ được tạo khi bạn đưa giá trị đó; vì vậy
  chạy đạt không có nghĩa là đã kiểm hết danh sách.
- `steps: {'ITA-0102': [...]}` thêm các bước của riêng bạn cho một ca trong danh sách. `tester: true` thêm toàn bộ ca còn lại,
  dùng khi kiểm tay đầy đủ.
- Nút được bấm thật, có ca bấm hai lần liền. Đặt `writes: true` cho thành phần làm thay đổi dữ liệu, và bỏ ra ngoài các nút
  xóa, thanh toán hoặc gửi cho người khác.
- Trong tệp `.bist`, lúc xuất chúng được đổi thành các bước thường, nên JSON không có lệnh mới.
- Trong Dart, viết `Bist.testcase` và `Bist.components`, cùng các tùy chọn. Hai phần này cần Flutter nên không in kịch bản ra
  JSON bằng `dart run` được: nạp bằng `Bist.instance.add(post)`. Tệp TypeScript không có hai phần này.

### 4.4. Kịch bản gồm nhiều tệp

Một dự án gồm tệp `project.bist`, cạnh nó là bốn thư mục và hai tệp, đều bắt buộc:

| Thư mục, tệp | Chứa | Trong cây |
|---|---|---|
| `project.bist` | `script('Tên', id: 'project', …);`: tên, `locale`, [`locales`, `sizes`](#locales), `appIds`, `pre`, `after` | Gốc |
| `api/` | Hàm có `mockApi` | – |
| `components/` | Bài để bài khác gọi; component dùng chung; hàm nhiều tệp dùng chung, ở `common.bist` | Nhóm `<id dự án>.components` |
| `screens/` | Mỗi màn hình một tệp | Nhóm `<id dự án>.screens` |
| `workflows/` | Mỗi luồng nghiệp vụ một tệp | Nhóm `<id dự án>.workflows` |
| `localizations/` | Chỉ chứa tệp `.arb`, mỗi ngôn ngữ một tệp; không bắt buộc ([Chữ của ứng dụng](#arb)) | Các tệp của nó |
| `data.bist` | `data(ten: 'giá trị');` | – |
| `setting.bist` | `setting(ten: choice(…));` | – |

```dart
// project.bist
script('Demo app', id: 'project', locale: 'en', appIds: {'android:com.example.app': '1.0.0'});
```

```dart
// screens/login.bist
import '../components/common.bist'; // lấy các hàm: signIn(…)

suite('Đăng nhập', id: 'login', units: [
  test('Đăng nhập đúng', id: 'login.ok', steps: [signIn(setting.staff), expect('Hello')]),
]);
```

- Mỗi tệp trong `components`, `screens`, `workflows` chứa một `suite(…)`, `sequence(…)` hoặc `test(…)`, và tự có mặt trong cây,
  ở nhóm của thư mục. Tệp chỉ có hàm thì không. Không ghi `id` thì mục lấy tên tệp làm id.
- Không đặt gì khác cạnh `project.bist`: tệp, thư mục khác ở đó bị bỏ qua khi xuất, `import` chúng thì báo lỗi. Thư mục trống
  thì để tệp `.gitkeep`; `data.bist`, `setting.bist` để trống được.
- <a id="order"></a>**Thứ tự:** theo tên tệp. `order: ['workflows/dang_nhap', 'workflows/don_hang']` trong `script(…)` đưa các tệp này lên
  trước, theo đúng thứ tự đó (đường dẫn không ghi `.bist`); kéo thả trong BIST Editor thì tự ghi.
- <a id="group"></a>**Nhóm con:** các tệp cùng thư mục có cùng `group: 'Tài khoản'` nằm chung trong bộ **Tài khoản**, id là
  `<id dự án>.tai_khoan`, ở chỗ của tệp đầu tiên. Chỉ mục là cả tệp mới ghi được `group`.
- `data:` của một bộ hoặc bài bên trong tệp thì viết tại chỗ được; dữ liệu của cả tệp, cả dự án thì để ở `data.bist`.
- Chạy cả dự án là chạy Screens và Workflows. Nhóm Components và các nhóm bên trong không có **▶** trên bảng BIST; `runTest`,
  `needs`, chạy riêng một bài, gọi theo id qua MCP hoặc `BIST_RUN_IDS` vẫn như mọi bài khác.
- `node bin/bist.mjs <thư mục> <nơi ghi>` xuất thư mục có `project.bist` thành một tệp `<id dự án>.json`, và dừng khi dự án sai
  một trong các quy định trên.
- **New project…** của BIST Editor tạo sẵn tất cả; bộ mẫu ở [examples/project](../examples/project), cách chọn nhóm ở
  [Bài 2](../02_organizing_scripts.md). Để Quick test chạy đúng luồng chính, hãy đánh dấu `tags: ['main']` ở luồng đó
  ([6.2](#run-modes)).

Một tệp dùng hàm của tệp khác bằng `import`:

- `import 'common.bist';` lấy hàm theo đúng tên, `signIn(…)`; `import 'common.bist' as common;` thì có tên đứng trước,
  `common.signIn(…)`.
- Đường dẫn tính từ thư mục của chính tệp đó: `'login/otp.bist'`, `'../components/common.bist'`. Hai hàm trùng tên, các tệp dùng
  vòng lẫn nhau, hoặc thiếu tệp đều báo lỗi kèm tên tệp, dòng và cột.
- `runTest('login')` không cần import. Lệnh tìm trong dự án của chính nó trước, rồi mới tới các kịch bản khác đã nạp. Một id nằm
  ở hai kịch bản rời nhau thì có cảnh báo, vì ứng dụng chạy cái nạp trước.

**Trong BIST Editor**, hãy mở cả thư mục (**Open folder…**; VS Code và app máy tính tự đọc thư mục). Cây hiện đủ cả dự
án. Các thư mục luôn hiện, kể cả khi trống: chọn một thư mục rồi bấm **⋮** để thêm vào đó, vd.
**New screen…**, **Import from a file…**. Chọn một mục để sửa ngay tại đây, thay đổi được ghi vào đúng tệp của
nó, hoặc bấm **Open …** phía trên mã để sang tệp đó. Giữ Cmd / Ctrl rồi bấm vào tên hàm, dòng `import` hoặc id trong
`runTest('…')` thì tới đúng chỗ viết ra nó. Trong menu ⋮ của một mục, **Move to its own file…** tách mục ra tệp riêng.
**Save** ghi mọi tệp đã đổi. Firefox và Safari không ghi được vào thư
mục nên sẽ tải các tệp về.

Tệp chỉ chứa hàm cũng nằm trong cây, có chữ "functions". Menu ⋮ của thư mục tạo tệp mới; menu ⋮ của tệp, hoặc của mục chiếm
cả tệp, có đổi tên, chuyển (**Rename / move the file…**) và xoá.
Dòng `import` trỏ tới tệp vừa chuyển được sửa theo, id của mục cũng vậy nếu đang trùng tên tệp; trước khi xoá, editor
báo tệp nào còn dùng nó. Chưa bấm **Save** thì trên đĩa chưa đổi gì và vẫn hoàn tác được; app máy tính chuyển tệp bị xoá
vào thùng rác. Trong VS Code thì dùng Explorer sẵn có.

<img src="../../images/bist_editor_folder.png" alt="BIST Editor khi mở một dự án: cây của Demo app có Api, Components, Screens, Workflows, và mã của components/common.bist" width="800">

<a id="phone"></a>**Trên điện thoại**, BIST Editor mở bằng trình duyệt chia thành hai màn: danh sách và mã. Dòng nào cũng có menu **⋮**; phía
trên bàn phím có hàng ký hiệu hay dùng, **⚡** để hiện gợi ý. Sửa đến đâu tự lưu đến đó: ghi vào tệp nếu trình duyệt cho phép, không
thì giữ trong trình duyệt và mở lại bằng **Reopen** ở màn đầu. Chấm đen cạnh tên nghĩa là mã chưa lưu hoặc đang có lỗi.
**Share or download the project…** trong menu ⋮ phía trên để lấy các tệp ra.

Bằng dòng lệnh:

```bash
node <flutter_bist>/bin/bist.mjs <thư mục dự án> <app>/assets/bist                                       # một JSON: <id dự án>.json
node <flutter_bist>/bin/bist.mjs --split <thư mục dự án>/project.bist login.wrong screens/login_wrong.bist    # mục `login.wrong` → tệp riêng
```

<a id="pack"></a>**Mỗi lần build, đưa kiểm thử viên kịch bản đúng của bản build đó:**

```bash
node <flutter_bist>/bin/bist.mjs --pack <thư mục dự án> my_app-1.2.0-34.zip --build "1.2.0 (34) a1b2c3d"
```

- Tệp zip chỉ có các tệp của dự án kịch bản, kèm tệp `.arb` của ứng dụng trong `localizations`. Kịch bản có lỗi thì lệnh dừng, không
  tạo zip. Nội dung `--build` được ghi ở dòng đầu `project.bist`.
- Kiểm thử viên giải nén, mở thư mục bằng BIST Editor, sửa chỗ sai rồi gửi lại thư mục; trên điện thoại, **Share or download the
  project…** tạo sẵn tệp zip.
- Lập trình viên chép kịch bản đã sửa vào dự án. Chữ đã sửa thì đưa vào tệp `.arb` của ứng dụng, đừng tạo thư mục `localizations` trong
  dự án kịch bản: BIST sẽ đọc thư mục đó thay cho tệp của ứng dụng.
- Không viết mật khẩu, khoá trong kịch bản: đọc bằng `env.<tên>`. Bước nhập mật khẩu viết thẳng trong kịch bản sẽ bị cảnh báo. Để tệp zip cạnh bản build, không tải lên cửa hàng ứng dụng.

Thư mục không có `project.bist` thì chứa được các kịch bản rời, mỗi tệp là một `script(…)` đầy đủ: mỗi tệp ra một JSON riêng, và
`--entry <tệp>` chỉ xuất tệp đó.

### 4.5. Nhiều ngôn ngữ, nhiều khổ màn hình

Một kịch bản kiểm được mọi ngôn ngữ và mọi khổ màn hình: các bước giữ nguyên, chỉ ngôn ngữ và khổ màn thay đổi.

<a id="arb"></a>**Chữ của ứng dụng: `arb.<khoá>`.** Thay vì viết chữ, hãy viết khoá của chữ đó trong các tệp `.arb` của ứng dụng:

```dart
tap(arb.close);                                     // "Close", "Đóng"…
expect(arb.added(name: 'Tea'));                     // "Added {name}"
expect('{{arb.total}}: 3', match: TextMatch.contains);
```

- Bước đọc chữ theo ngôn ngữ ứng dụng đang hiển thị lúc đó. Số nhiều và `select` trong tệp `.arb` dùng được: `arb.items(count: 3)`.
  Chữ chưa dịch thì đọc đúng như ứng dụng hiển thị, tức chữ trong tệp mẫu, và có cảnh báo.
- **Tệp `.arb` của dự án kịch bản được dùng trước:** các tệp trong thư mục `localizations`, mỗi ngôn ngữ một tệp. Dùng khi kịch bản
  không nằm cạnh mã nguồn ứng dụng. Thêm trong BIST Editor: **Localizations** → **⋮** → **Add .arb files…**; ngôn ngữ đã có thì chỉ
  thay sau khi bạn đồng ý.
- **Không có thì đọc thẳng tệp `.arb` của ứng dụng.** BIST tìm theo `l10n.yaml` ở thư mục gần nhất phía trên có
  `l10n.yaml` hoặc `pubspec.yaml`. Ứng dụng để bản dịch ở chỗ khác thì ghi trong `project.bist`:
  `texts: '../assets/lang/app_{locale}.arb'` (tính từ thư mục chứa `project.bist`).
- Khoá mà ứng dụng không có thì báo lỗi khi xuất. JSON chỉ mang theo những chữ kịch bản dùng, nên đổi bản dịch thì xuất lại.
- `node <flutter_bist>/bin/bist.mjs --to-arb <tệp hoặc thư mục dự án>` đổi chữ viết trong các bước sang `arb.<khoá>` khi có đúng một
  khoá mang chữ đó, rồi liệt kê phần còn lại: chữ có nhiều khoá để chọn, hoặc chữ là dữ liệu.
- BIST Editor hiện chữ của từng khoá ngay bên cạnh, theo ngôn ngữ chọn ở nút quả địa cầu; gợi ý khoá theo tên **hoặc theo chữ** (gõ có
  dấu hay không dấu đều được); mục **Search** tìm được theo chữ ứng dụng hiển thị. Mở thư mục ứng dụng thì trình soạn tự đọc các
  tệp `.arb`; chỉ mở thư mục kịch bản thì chọn thư mục ứng dụng một lần bằng nút quả địa cầu. Tiện ích VS Code và bản cài trên máy
  tính tự tìm.

<a id="locales"></a><a id="sizes"></a>**Chạy trên những gì**, ghi trong `project.bist`:

```dart
script(
  'Demo app',
  id: 'project',
  locale: 'en',
  locales: ['en', 'vi'],
  sizes: ['phone', 'tablet', 'desktop'],
);
```

| Thuộc tính | Ý nghĩa |
|---|---|
| `locale` | Ngôn ngữ gốc |
| `locales` | Mọi ngôn ngữ cần chạy |
| `sizes` | Các khổ màn cần chạy: `phone` (390 × 844), `tablet` (820 × 1180), `desktop` (1280 × 800), hoặc khổ tự đặt: `'fold=344x882'` |

| Lượt | Ngôn ngữ | Khổ màn | Chạy |
|---|---|---|---|
| 1 | Gốc | Khổ đầu trong `sizes` | Tất cả |
| Tiếp theo | Gốc | Từng khổ còn lại | Screens |
| Tiếp theo | Từng ngôn ngữ còn lại | `phone` (không có thì khổ đầu) | Screens |

- Ba ngôn ngữ và ba khổ là năm lượt, không phải chín. Kịch bản không phải dự án thì lượt nào cũng chạy hết. Quick test chỉ chạy
  lượt đầu.
- Bảng BIST hỏi chạy ngôn ngữ, khổ nào trước mỗi lần chạy. Từ dòng lệnh và MCP: [`BIST_RUN_LOCALES`,
  `BIST_RUN_SIZES`](install.md#6-chạy-từ-dòng-lệnh-hoặc-ai-agent), [`locales`, `sizes`](mcp.md#4-công-cụ).
- **Bài chỉ dành cho vài khổ:** `test('Menu ở cạnh', id: 'home.side', sizes: ['desktop'], steps: […])`; bộ cũng ghi được.
- **Bước chỉ dành cho vài khổ:** `if (env.size == 'phone') { tap(id: 'menu'); }`. `env.locale` là ngôn ngữ.
  Kịch bản không đặt `sizes` thì `env.size` là loại màn ứng dụng đang chạy.
- Từ lượt thứ hai, mỗi bài còn soi màn hình lúc kết thúc: chữ bị cắt, chữ còn sót ở ngôn ngữ gốc, bố cục bị tràn. Những bài đó nhận
  **Needs review** kèm ảnh, vì chỉ người xem mới biết có phải lỗi hay không.
- Bước tìm bằng chữ viết thẳng sẽ lỗi ở ngôn ngữ khác: hãy dùng `arb.<khoá>` hoặc `id`. Mỗi chỗ như vậy có một cảnh báo.

Ứng dụng được dựng đúng khổ đã chọn ngay trong cửa sổ, thu nhỏ khi không đủ chỗ, nên một thiết bị chạy được mọi khổ. Trên điện thoại
thật, khổ `phone` chính là màn của máy. Phần này cần `BistView.overlay` ([cài đặt](install.md)). Ứng dụng đọc khổ màn qua `MediaQuery` và
`LayoutBuilder`; mã tự đọc `View.of(context).physicalSize` vẫn thấy màn thật.

## 5. Danh sách lệnh

Bạn cũng có thể viết kịch bản bằng code. Các hàm dựng (builder) có cùng tên với lệnh. Trong TypeScript, nạp bằng `import … from 'flutter_bist'` và truyền tùy chọn trong một object: `tap({ label: 'Send' })`. Trong Dart, nạp `package:flutter_bist/flutter_bist.dart` và truyền thành phần bằng `BistFinder`: `tap(BistFinder(label: 'Send'))` ([mục 4.3](#43-dart-trong-ứng-dụng)). Trong tệp kịch bản `.bist` (Dart rút gọn, [mục 4.1](#41-bist-editor-không-cần-cài)) giá trị chính đứng trước, còn lại là tham số có tên: `tap('Send', type: WidgetType.button)`.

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
| <a id="touchdown"></a>`touchDown(find)` | Đặt ngón tay lên widget và giữ nguyên. Ba lệnh `touch…` làm từng bước những gì `tap` làm một lần, để kiểm được chuyện xảy ra ở giữa. |
| <a id="touchmove"></a>`touchMove(find)`, `touchMove(dx, dy)` | Di chuyển ngón tay đó. Có widget: kéo ra ngay ngoài widget. Có `dx` / `dy`: kéo đi chừng ấy pixel logic (số âm: sang trái / lên trên), ví dụ `touchMove(dy: -120)` để cuộn. |
| <a id="touchup"></a>`touchUp()` | Nhấc ngón tay. Nếu test kết thúc khi ngón tay còn đặt, BIST tự bỏ ngón tay ra mà không tính là chạm. |
| <a id="input"></a>`input(value, find)` | Thay nội dung của ô nhập bằng `value` (`''` để xóa trắng). Ở lệnh này, `label` có thể là nhãn hoặc gợi ý của ô, hoặc dòng chữ nằm ngay phía trên hay phía trước ô. Nếu không đưa thuộc tính tìm kiếm nào, lệnh nhập vào ô đang được focus. Với dropdown, lệnh chọn mục có giá trị là `value`. |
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

<a id="look"></a>**Các điều kiện giao diện**, cũng dùng trong `expect` và `notExpect`, đi kèm điều kiện trạng thái cũng được:

| Điều kiện | Ý nghĩa |
|---|---|
| `color: '#1D1D1F'` | Màu của chữ hoặc biểu tượng, dạng `#RRGGBB` hoặc `#AARRGGBB`. |
| `background` | Màu thật sự nhìn thấy phía sau, hoặc màu nền của nút. |
| `contrast: 4.5` | Độ tương phản giữa hai màu trên ít nhất bằng số này (WCAG: 4.5 với chữ, 3 với chữ lớn và biểu tượng). |
| `font` | Tên phông chữ. `Be Vietnam Pro` khớp cả `BeVietnamPro_700`, tên do `google_fonts` đặt. |
| `fontSize`, `fontWeight` | Cỡ chữ viết trong ứng dụng, chưa tính cỡ chữ của điện thoại; độ đậm từ 100 đến 900. |
| `width`, `height` | Kích thước trên màn hình, tính bằng điểm ảnh logic, lệch tối đa 0.5. |
| `minWidth`, `minHeight` | Kích thước ít nhất, ví dụ 48 với thứ để chạm vào. |
| `minGap: 12, gapTo: 'pin'` | Cách widget có id `pin` ít nhất chừng này. Nếu cái này nằm trong cái kia thì tính khoảng đệm nhỏ nhất. |
| `clipped: false` | Không chữ nào trong widget bị cắt giữa chừng, do khung quá thấp, quá hẹp hoặc do mép màn hình. Lệnh so kích thước khung nên không thấy dấu hoặc chân chữ bị mất do vẽ ra ngoài dòng: thêm `shot: true` rồi xem ảnh. |
| `ellipsis: false` | Không chữ nào trong widget bị rút gọn bằng "…". Dùng ở chỗ người dùng phải đọc được hết, ví dụ số tiền. |
| `keyboard: true` | Bàn phím ảo đang mở (`false`: đang đóng). |
| `aboveKeyboard: true` | Bàn phím đang mở và cả widget nằm trên bàn phím. |

```dart
script('settings', id: 'settings', data: {brand: '#8A3324'}, units: [
  test('Nút Lưu đúng thiết kế', steps: [
    expect(id: 'save', enabled: true, background: data.brand, contrast: 4.5, minHeight: 48),
    expect(id: 'save', minGap: 12, gapTo: 'change-pin'),
  ]),
]);
```

- **Lấy giá trị mong đợi từ thiết kế, không lấy từ mã của ứng dụng.** Giá trị chép từ mã chỉ cho biết mã đã đổi: nếu mã
  quên khoảng cách thì bài kiểm cũng mong đợi không có khoảng cách. Nên đặt màu và phông của thiết kế trong `data` để
  chỉ phải sửa một chỗ.
- Khi không đạt, thông báo lỗi có giá trị thật: `color #1D1D1F (expected #8A3324)`.
- Ảnh, dải màu và shader không có một màu duy nhất. Khi đó BIST báo `can not be read` và `expect` không đạt; hãy xem ảnh
  chụp màn hình cho các trường hợp này.
- Widget có nhiều dòng chữ thì chỉ kiểm dòng đầu tiên. Muốn kiểm dòng khác thì tìm thẳng tới dòng đó. Riêng `clipped`
  và `ellipsis` kiểm mọi dòng.
- Có `keyboard` hoặc `aboveKeyboard` thì BIST xem màn đúng như đang hiện. Các bước khác tự đóng bàn phím hoặc cuộn khi bàn
  phím che widget, nên `tap` đạt không có nghĩa là người dùng nhìn thấy nút.
- Máy ảo dùng bàn phím của máy tính thì không bao giờ mở bàn phím ảo. Với iOS Simulator, hãy tắt
  **I/O > Keyboard > Connect Hardware Keyboard** trước.

### 5.3. Điều hướng và chờ

| Lệnh | Ý nghĩa |
|---|---|
| <a id="back"></a>`back()` | Đóng dialog hoặc màn hình trên cùng. |
| <a id="swipe"></a>`swipe(direction, find?)` | Vuốt theo hướng đã chọn: `up` để xem phần nội dung bên dưới, `down` để kéo nội dung xuống. Nếu có đưa widget, BIST vuốt trong vùng cuộn chứa widget đó; nếu không, vuốt trong vùng cuộn lớn nhất. |
| <a id="wait"></a>`wait(ms)` | Chờ một khoảng thời gian cố định. Chỉ dùng khi không có gì để `expect` thay thế. |
| <a id="tobackground"></a>`toBackground(ms)` | Cho ứng dụng xuống nền trong `ms` mili giây rồi quay lại, giống như người dùng bấm nút Home rồi mở lại. Ứng dụng nhận đúng các trạng thái vòng đời (`inactive`, `hidden`, `paused`, rồi `resumed`). Hệ điều hành không thực sự dừng ứng dụng: bộ đếm giờ và kết nối vẫn chạy, nên hãy kiểm những phần đó, và việc tắt hẳn ứng dụng, trên thiết bị. |
| <a id="runtest"></a>`runTest(id)` | Chạy một node khác (ví dụ bài đăng nhập) ngay bên trong node hiện tại, lồng tối đa 5 cấp (ví dụ bài kiểm thử → mở trang cá nhân → đăng nhập → đăng xuất). `id` có thể chứa `{{data.…}}`: `runTest('login.{{data.account}}')` chạy bài đăng nhập ứng với cài đặt lần chạy đã chọn ([mục 3](#3-dữ-liệu-và-cài-đặt-lần-chạy)). `id` được tìm trong kịch bản đang chạy trước, rồi mới tới các kịch bản khác đã nạp. |
| <a id="nav"></a>`nav(path)` | Mở thẳng một route. Nếu ứng dụng chuyển hướng route đó (`/m/12` → `/sounds/12`), bước vẫn đạt khi ứng dụng dừng ở một route khác route trước đó và không phải trang lỗi; log ghi `redirected to …`. |
| <a id="server"></a>`server(name)` | Chuyển sang máy chủ khác (thông qua provider). |
| <a id="locale"></a>`locale(code)` | Chuyển ngôn ngữ của ứng dụng (`vi`, `en-US`) bằng `BistProvider.switchLocale` rồi chờ màn hình dựng lại. Khác với `locale` của bộ hoặc bài, lệnh này không tự chuyển lại sau khi chạy, trừ khi bài bị lỗi. |
| <a id="toggle"></a>`toggle(id, on)` | Bật hoặc tắt một công tắc tính năng thử của ứng dụng (`BistProvider.toggles`; kiểm thử viên cũng bật tắt được trong ⚙ Cài đặt của BIST): `{"cmd":"toggle","id":"new-checkout","on":true}`. Công tắc không tự trả về như cũ. Nếu `id` không tồn tại, bước báo lỗi và liệt kê các công tắc hiện có. |

### 5.4. Điều kiện, vòng lặp, dữ liệu và biến

| Lệnh | Ý nghĩa |
|---|---|
| <a id="if"></a>`if (điều kiện) { … } else { … }` | Chạy các bước đầu khi điều kiện đúng, các bước sau `else` khi điều kiện sai. Có thể bỏ `else`: khi đó bước vẫn đạt mà không làm gì. Trong Dart và TypeScript: `ifThen(condition, steps)`. Xem [điều kiện](#conditions). |
| <a id="compare"></a>`compare(left, op, right)` | Dạng viết của `left == right` trong Dart, TypeScript và JSON: `compare(env('userName'), '==', '')`. Khi đứng riêng thành một bước, lệnh thất bại nếu phép so sánh sai. |
| <a id="and"></a>`and(conditions)` | Dạng viết của `a && b`: mọi điều kiện đều đúng. |
| <a id="or"></a>`or(conditions)` | Dạng viết của `a \|\| b`: ít nhất một điều kiện đúng. |
| <a id="not"></a>`not(condition)` | Dạng viết của `!a`: điều kiện không đúng. |
| <a id="loop"></a>`for (var i = 1; i <= 3; i++) { … }` | Lặp các bước với `{{i}}` đếm từ số đầu đến số cuối, tối đa 200 lần. Trong Dart và TypeScript: `loop(from, to, steps)`. |
| <a id="loopwhile"></a>`while (điều kiện, {max}) { … }` | Lặp các bước khi [điều kiện](#conditions) còn đúng. Trong Dart và TypeScript: `loopWhile(condition, steps)`. Không đặt `max` thì dừng sau 20 lần. |
| <a id="randint"></a>`randInt(name, min, max, {format})` | Tạo một số nguyên ngẫu nhiên và lưu vào `{{name}}`. |
| <a id="randtext"></a>`randText(name, minLength, maxLength, {chars, format})` | Tạo một chuỗi chữ ngẫu nhiên và lưu vào `{{name}}`. |
| <a id="gettext"></a>`getText(name, find)` | Đọc chữ của một widget hoặc ô nhập và lưu vào `{{name}}`. |
| <a id="getlog"></a>`getLog(name, tag, {path, level})` | Đọc một giá trị từ log mới nhất của ứng dụng và lưu vào `{{name}}`. |
| <a id="getenv"></a>`getEnv(name, key, {value})` | Đọc một giá trị môi trường và lưu vào `{{name}}`. Khi có `value`, bước thất bại (và chạy `onError`) nếu giá trị đọc được khác `value`, không phân biệt chữ hoa chữ thường. Ví dụ dùng để chỉ đăng nhập khi ứng dụng chưa đăng nhập đúng người dùng đó. |

<a id="conditions"></a>**Điều kiện và khối lệnh trong tệp `.bist`:**

```dart
if (env.userName != '' && (env.userRole == 'admin' || env.userRole == 'member')) {
  tap('Approve'),
} else {
  runTest('login'),
}

switch (setting.account) {
  case 'admin':
    expect('Approve'),
  case 'member':
    notExpect('Approve'),
  default:
    back(),
}

while (expect('Load more', timeout: 500), max: 5) {
  tap('Load more'),
}

for (var i = 1; i <= 3; i++) {
  input('Line {{i}}', id: 'note'),
}
```

- Điều kiện là một phép so sánh với `==`, `!=`, `>`, `>=`, `<` hoặc `<=`, hoặc một lệnh kiểm màn hình: `expect(…)` hay
  `notExpect(…)`. Nên đặt `timeout` ngắn cho lệnh kiểm, nếu không BIST chờ 5 giây rồi mới kết luận là sai.
- Mỗi vế của phép so sánh là một chuỗi, một số, `true` / `false`, hoặc `data.…`, `setting.…`, `env.…`, `tc('…', '…')`. Giá trị
  được lưu trong lúc chạy thì viết `'{{name}}'`.
- `==` và `!=` so hai chuỗi đúng từng ký tự, có phân biệt chữ hoa chữ thường. Khi một vế là số (`3`, không phải `'3'`) thì so
  theo số. `>`, `>=`, `<`, `<=` luôn so theo số, và bước thất bại nếu có vế không phải số.
- `env.…` mà ứng dụng không có giá trị được coi là chuỗi rỗng, nên `env.userName == ''` nghĩa là "chưa đăng nhập". Chỗ thay
  khác không có giá trị làm bước thất bại, vì nhiều khả năng là gõ sai tên.
- Ghép điều kiện bằng `&&` và `||`, nhóm lại bằng `( )`. `&&` được xét trước `||`. BIST dừng kiểm ngay khi đã biết kết quả.
- Giá trị `true` hoặc `false` tự nó là một điều kiện, và `!` đảo ngược điều kiện: `if (!env.isLogged) { … }`,
  `!expect('Đăng nhập', timeout: 500)`, `!(a == b)`. Giá trị rỗng, hoặc `env` mà ứng dụng không có, được coi là không đúng. Chữ khác,
  ví dụ một cái tên, làm bước thất bại: hãy so sánh, `env.userName != ''`.
- `switch` chỉ chạy đúng nhánh khớp nên không cần `break`. Đây là cách viết ngắn của `if … else if …`.
- `while` dừng sau 20 vòng, hoặc sau `max` vòng, và khi đó bước thất bại. `for` đếm lên (`i++`) hoặc đếm xuống (`i--`), tối đa 200
  lần; biến đếm luôn là `i`, đọc bằng `'{{i}}'`. JSON gọi hai lệnh này là `loopWhile` và `loop`; tệp `.bist` chỉ viết bằng khối.

Với `randInt` và `randText`, `format` dùng để định dạng giá trị được lưu, ví dụ `format: 'Order {value}'`.

**Chỗ thay (placeholder) dùng được trong mọi chuỗi:**

| Chỗ thay | Ý nghĩa |
|---|---|
| `{{now}}` | Thời điểm bắt đầu lần chạy, dạng `HHmmss`. Dùng để tạo nội dung không trùng, nhờ đó tìm lại được dữ liệu mà lần chạy này đã tạo. |
| `{{date}}` | Ngày hôm nay, dạng `dd/MM/yyyy`. |
| `{{date:+1}}` | Ngày hôm nay cộng thêm 1 ngày. |
| `{{date:+days}}` | Ngày hôm nay cộng thêm số ngày đang lưu trong biến `days`. |
| `{{i}}` | Số đếm hiện tại của vòng lặp. |
| <a id="env"></a>`{{env:key}}` | Giá trị môi trường có khoá `key`. Khi cả giá trị là nó thì tệp `.bist` viết `env.key`: `expect(env.user.name)`; TypeScript, Dart viết `env('key')`. |
| <a id="tc"></a>`{{tc:group.field}}` | Dữ liệu kiểm thử: trường `field` của nhóm `group`. |
| <a id="datavalue"></a>`{{data.key}}` | Giá trị `key` trong `data` (và trong cài đặt lần chạy); `{{data.user.name}}` đọc giá trị nằm bên trong một object. Tệp `.bist` viết `data.key` khi cả giá trị là nó, và `{{setting.key}}` với cài đặt; TypeScript, Dart viết `dataValue('key')`. |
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
| <a id="mockapi"></a>`mockApi(api, {status, body, delay, times, method, keep, enable})` | Trả về phản hồi giả cho các request có URL chứa chuỗi `api`. `body` có thể là chuỗi JSON, hoặc Map / List (tự chuyển thành JSON khi gửi). `enable: false` (mặc định `true`) thì không giả gì, request gọi API thật ([bật tắt một chỗ cho mọi bài](../02_organizing_scripts.md#61-giả-phản-hồi-api-thư-mục-api)). |
| <a id="offline"></a>`offline({on, keep})` | Bật hoặc tắt chế độ ngoại tuyến. Khi bật, mọi request đều thất bại như lúc mất mạng, và mỗi request bị chặn được ghi thành một dòng log `BIST offline GET /đường-dẫn` (mức `warn`; request đang được giả lập thì ghi `BIST mockApi 404 GET /đường-dẫn`). |
| <a id="resetapi"></a>`resetApi()` | Xóa mọi phản hồi giả và chế độ ngoại tuyến, kể cả những cái đặt với `keep`. Không có `keep`, chúng tự bị xóa khi lần chạy kết thúc; có `keep: true` thì được giữ cho các lần chạy sau (ví dụ nhiều lượt `run_steps` của MCP) cho tới khi gọi `resetApi` hoặc `offline({on: false})`. Lệnh `app_info` của MCP liệt kê chúng ở mục `network`. |
| <a id="perf"></a>`perf('start')` … `perf('stop', {budgetMs, maxSlowPercent, maxP90Ms})` | Đo thời gian khung hình của các bước nằm giữa hai lệnh, đo được cả trong bản Release. Kết quả gồm số khung hình, thời gian dựng (build) và vẽ (raster) ở mức p50 / p90 / p99, số khung hình chậm và khung hình chậm nhất, được ghi vào log của bước và vào biến `{{perf}}`. Bước thất bại với lỗi "Too slow" khi vượt một trong các ngưỡng. Số đo trên máy ảo hoặc bản Debug chỉ nên dùng để so sánh trước và sau khi sửa. |

## 6. Thói quen tốt

Cách dựng kịch bản để kiểm thử viên chạy lại được nhiều lần:

- **Thứ dùng lại là component.** Đăng nhập, mở một màn, dọn dữ liệu thì viết một lần trong `components/` rồi gọi như một bước. Không lặp
  lại thành một bài riêng trong từng nhóm, vd. "Đúng tài khoản đang đăng nhập".
- **Không để nhóm chỉ có một mục.** Chỉ có một mục thì bỏ `suite` hoặc `sequence`, viết thẳng mục đó: tệp có một bài thì viết
  thẳng `test(…)`. Riêng `components.input(…)` vẫn phải nằm trong một suite.
- **Dựng cây theo luồng chính** của ứng dụng: mở ứng dụng, đăng nhập, làm việc chính, kiểm tra kết quả. Sau đó mới
  thêm các ca phụ, đặt cạnh bước mà ca đó bắt đầu.
- **Đặt luồng chính lên đầu, chạy trọn từ đầu đến cuối**, khi một việc đi qua nhiều tài khoản. Xem
  [Một luồng, nhiều tài khoản](#main-flow).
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
- Trước khi chạy kịch bản trên bản build mới, mở màn hình cần kiểm rồi chạm **Check scripts** trong hộp thoại chạy. Danh
  sách hiện ra gồm các bước có phần tử không còn trên màn hình đó, và các kịch bản viết cho ứng dụng hoặc phiên bản
  khác.

<a id="main-flow"></a>
### 6.1. Một luồng, nhiều tài khoản

Nhiều việc được chuyển từ người này sang người khác: thành viên gửi yêu cầu, quản lý duyệt, kế toán hoàn tất. Kịch bản
loại này nên xếp như sau:

1. **Luồng chính đứng đầu**, là một `BistSequence`: một yêu cầu đi từ bước đầu đến bước cuối, mỗi bước là một bài. Chỉ sau
   vài bài là biết cả luồng có thông hay không.
2. **Tiếp theo là các nhánh phụ, mỗi tài khoản một nhóm** (`BistSuite`): mọi việc của thành viên, rồi mọi việc của quản
   lý. Nhờ vậy mỗi tài khoản chỉ đăng nhập thêm một lần, không phải mỗi nhánh một lần. Mỗi nhánh phụ dùng yêu cầu riêng,
   không dùng yêu cầu của luồng chính.
3. **Nối các bài bằng `needs`** thay vì dồn hết vào một chuỗi dài. Trong một chuỗi dài, lỗi đầu tiên làm mọi bài sau bị
   bỏ qua. Dùng `needs` thì chỉ những bài thật sự phụ thuộc vào bài hỏng mới bị chặn.
4. **Kiểm cả những thao tác không được phép**, mỗi bài một thao tác: thành viên mở yêu cầu đã gửi và không thấy nút
   **Approve**.
5. **Kiểm trạng thái, không chỉ kiểm câu thông báo.** Sau khi bấm **Approve**, xem trạng thái trong danh sách, rồi xem
   lại bằng tài khoản của người kế tiếp.

```ts
units: [
  BistSequence({ id: 'main_flow', name: 'Gửi rồi duyệt', writes: true, units: [
    BistCase({ id: 'send', name: 'Thành viên gửi', pre: [runTest('login.member')], steps: [/* … */] }),
    BistCase({ id: 'approve', name: 'Quản lý duyệt', pre: [runTest('login.manager')], steps: [/* … */] }),
  ]}),
  BistSuite({ name: 'Thành viên', pre: [runTest('login.member')], units: [
    BistCase({ id: 'send.second', name: 'Gửi yêu cầu để từ chối', writes: true, steps: [/* … */] }),
    BistCase({ name: 'Thành viên không duyệt được', needs: ['send.second'], steps: [/* … */] }),
  ]}),
  BistSuite({ name: 'Quản lý', pre: [runTest('login.manager')], units: [
    BistCase({ name: 'Từ chối', needs: ['send.second'], writes: true, steps: [/* … */] }),
  ]}),
]
```

`login.member` và `login.manager` là hai bài đăng nhập viết ở chỗ khác trong bộ kịch bản. Hai bài này xem ai đang đăng
nhập, chỉ đăng nhập lại khi đang là người khác. Nếu **Gửi yêu cầu để từ chối** hỏng thì **Từ chối** bị chặn, không bị
tính là hỏng vì một lỗi không phải của nó. Chạy riêng **Từ chối** thì yêu cầu đó được gửi trước.

Khi đăng nhập rất chậm, có thể đặt từng bước của luồng chính lên đầu nhóm của tài khoản tương ứng, thay vì để thành một
chuỗi riêng. Số lần đăng nhập giảm thêm, nhưng gần cuối lần chạy mới biết luồng chính có thông hay không.

Bỏ trống ô, giá trị biên và sai định dạng không nên nằm trong kịch bản này: hãy kiểm bằng widget test hoặc unit test,
nhanh hơn nhiều.

<a id="run-modes"></a>
### 6.2. Quick test, Full test và Deep test

Hộp thoại chạy (**▶**) có ba lựa chọn (giao diện tiếng Việt ghi **Chạy nhanh**, **Chạy đủ**, **Chạy sâu**):

| Lựa chọn | Chạy gì | Khi nào dùng |
|---|---|---|
| **Quick test** | Chỉ các kịch bản chính, kèm những gì chúng cần (`pre`, `needs`) | Vừa có bản build mới: luồng chính còn thông không? |
| **Full test** | Mọi bài trong các kịch bản | Trước khi giao bản cho kiểm thử viên hoặc khách hàng |
| **Deep test** | Full test, rồi thêm các bài BIST tự sinh từ những biểu mẫu có trong kịch bản | Tìm trường hợp chưa ai viết |

**Bài nào là kịch bản chính.** Kịch bản, nhóm (`BistSuite`) và chuỗi (`BistSequence`) là những điểm rẽ. Đi từ kịch bản
xuống, ở mỗi điểm Quick test chỉ lấy nhánh chính:

- **Có một hoặc nhiều nhánh được đánh dấu**: chỉ chạy các nhánh đó. Chúng cũng được chạy trước và xếp lên đầu danh sách.
  Các bài trong một chuỗi vẫn giữ nguyên thứ tự vì chúng phụ thuộc nhau; bài có `needs` cũng vậy.
- **Không nhánh nào được đánh dấu, nhưng bên trong một nhánh có dấu**: BIST đi vào nhánh đó.
- **Không có dấu nào**: lấy nhánh đầu, kèm cảnh báo trong hộp thoại chạy và trong kết quả, vì nhánh đầu có thể là "Huỷ".
  Nhóm chỉ có một nhánh thì không cảnh báo. Bài phải làm tay (`manual`) được bỏ qua.

Các nhánh còn lại không chạy, kể cả khi bên trong có bài được đánh dấu: dấu đó chỉ có tác dụng khi chạy riêng nhóm ấy.
Dấu sao cho biết Quick test của kịch bản sẽ chạy những gì. Mỗi điểm rẽ đánh dấu một nhánh thì Quick test đúng bằng luồng
chính.

Đánh dấu ngay trong kịch bản bằng `tags: ['main']`, hoặc chạm **▶** trên dòng của bài rồi tích **Kịch bản chính**. Dấu tích
chỉ được nhớ trên máy đó, không sửa kịch bản.

Với chuỗi chưa đánh dấu, Quick test chỉ chạy bài đầu tiên. Khi cả luồng là kịch bản chính, hãy đánh dấu chính chuỗi đó:

```ts
BistSequence({ id: 'main_flow', name: 'Gửi rồi duyệt', tags: ['main'], units: [/* … */] })
```

**Deep test thêm những gì.** Biểu mẫu là một hoặc nhiều bước `input`, theo sau là bước `tap` để gửi, nằm trong một bài đã
đạt. BIST điền lại biểu mẫu và mỗi lần chỉ đổi một thứ:

- từng ô: bỏ trống, toàn khoảng trắng, 1.000 ký tự, ký tự đặc biệt; ô số thì thử chữ, `0`, số âm và 30 chữ số; ô email
  thì bỏ dấu `@`;
- bỏ trống mọi ô; chạm nút gửi hai lần;
- tổ hợp các ô tích, nút chọn và ô không bắt buộc, sao cho mọi cặp giá trị đều được thử ít nhất một lần.

Trường hợp đã có trong kịch bản thì không sinh lại. BIST không biết quy định nghiệp vụ của ứng dụng, nên chỉ kết luận
những gì nhìn thấy được:

| Kết quả | Khi nào |
|---|---|
| **Failed** (không đạt) | Ứng dụng ghi lỗi, hoặc màn hình tải quá 10 giây |
| **Needs review** (cần xem) | Ứng dụng nhận một giá trị lạ, hoặc gửi xong không hiện gì. Hãy đọc ghi chú rồi tự quyết định |
| **Passed** (đạt) | Ứng dụng từ chối và có thông báo, hoặc nút gửi bị tắt |
| **Blocked** (bị chặn) | BIST không quay lại được biểu mẫu |

Deep test tạo dữ liệu, nên không bao giờ chạy trên máy chủ Production. Chế độ này không xét biểu mẫu nằm trong `pre` hay
`runTest`, và không thấy được dữ liệu bị lưu trùng trên máy chủ. Mỗi lần chạy tối đa 40 bài tự sinh; kết quả ghi rõ còn bao
nhiêu bài bị bỏ lại (đổi giới hạn bằng `BIST_DEEP_MAX`). Bài tự sinh nào tìm ra lỗi thật thì hãy viết nó vào kịch bản.

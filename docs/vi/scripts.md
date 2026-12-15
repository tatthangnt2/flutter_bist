# Viết kịch bản

[English](../scripts.md) · *Tiếng Việt* &emsp;&emsp;&emsp;&emsp; [Tổng quan](../../README.vi.md) &emsp; **Kịch bản** &emsp; [Tập lệnh](commands.md) &emsp; [Cài đặt](install.md) &emsp; [MCP](mcp.md)  

Một kịch bản BIST mô tả những gì kiểm thử viên làm trên ứng dụng – mở một màn, gõ chữ, chạm, kiểm tra điều hiện ra –
thành danh sách các bước. Kịch bản là dữ liệu (JSON), không phải mã: ứng dụng đọc nó rồi tự thực hiện các bước trên màn
hình của mình. Trang này giải thích kịch bản gồm những gì và ba cách viết. Mọi lệnh và tùy chọn: [Tập lệnh](commands.md).

## 1. Kịch bản gồm những gì

Mỗi tệp kịch bản là một **`BistScript`**: nói kịch bản viết cho ứng dụng nào và chứa các bài kiểm thử.

| Trường | Là gì |
|---|---|
| `name`, `id` | Tên kiểm thử viên thấy; `id` trùng tên tệp (`login.ts` → `id: 'login'`) |
| `appIds` | Các ứng dụng kịch bản viết cho: `{ 'android:vn.butta.app': '1.107.0', 'ios:vn.butta.app': '1.107.0' }` – `<nền tảng>:<package hoặc bundle id>` (web: tên ứng dụng tự đặt) → số phiên bản. Trên ứng dụng khác, cả kịch bản là "Not applicable" (không dành cho app này); khác phiên bản thì vẫn chạy, kèm cảnh báo |
| `publish`, `publishDate` | Ai xuất bản bản này, ngày nào; `createDate`, `lastModify`: ngày tạo / lưu gần nhất. BIST Editor tự điền; bảng BIST hiện dưới tên kịch bản để kiểm thử viên biết đang chạy bản nào |
| `data` | Giá trị các bước dùng qua `{{data.<khoá>}}` (tên khách, sản phẩm, số tiền) – xem mục 3 |
| `settings` | Lựa chọn hỏi trong hộp thoại trước khi chạy từ bảng BIST (tài khoản nào, ngôn ngữ nào…) – xem mục 3 |
| `pre`, `after` | Các **unit** (thường là ca đăng nhập) chạy **một lần** trước / sau tất cả bài kiểm thử. `after` luôn chạy. Một unit `pre` hỏng thì các bài không chạy: báo "Blocked", không tính là hỏng từng bài |
| `units` | Các bài kiểm thử, là cây gồm ba loại nút bên dưới |

| Nút | Dùng cho |
|---|---|
| **`BistCase`** | Một bài kiểm thử: danh sách `steps`, ví dụ "đăng nhập sai mật khẩu và thấy báo lỗi" |
| **`BistSuite`** | Nhóm các bài độc lập: một bài lỗi không làm dừng các bài khác. `pre` / `after` (các bước) chạy trước / sau **mỗi** bài con (vd. mở màn đăng nhập) |
| **`BistSequence`** | Các bài phụ thuộc nhau, chạy lần lượt (đăng nhập → thêm đơn → xoá đơn): một bài lỗi thì bỏ qua các bài sau |

Mỗi nút có thể có `name` (tên kiểm thử viên thấy), `id` (để chạy theo tên hoặc gọi bằng `runTest`), `data`, `locale`
(ngôn ngữ của chữ trong các bước), `writes` (có tạo / sửa dữ liệu, nên bị từ chối trên máy chủ Production), `manual`
(bước kiểm thử viên phải tự làm) và `tags`. Nút không còn khoảng phiên bản (`minVersion` / `maxVersion`): bài cần điều
kiện (máy chủ, tài khoản, ngôn ngữ) thì kiểm ngay đầu – trong `pre` – và sửa ở đó (mục 5).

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

Các bước trên nghĩa là: gõ vào các ô nhập có Key này, chạm nút, rồi chờ tới khi lời chào hiện ra.
`tc('Admin', 'password')` lấy mật khẩu từ dữ liệu kiểm thử của ứng dụng thay vì ghi thẳng vào kịch bản;
`dataValue('greeting')` là `{{data.greeting}}`.

Tệp định dạng cũ (gốc là `BistSuite`, schema 4) vẫn nạp được, kèm cảnh báo "old format"; `minVersion` / `maxVersion`
trong đó bị bỏ qua. Nên chuyển một lần: chạy `dart run flutter_bist:migrate assets/bist` trong ứng dụng, hoặc mở tệp
bằng BIST Editor rồi lưu. Bộ gốc cũ có bước `pre` / `after` (chạy quanh mỗi bài con) trở thành unit duy nhất của kịch
bản, nên các bài được đánh số `1.x`; `id` giữ nguyên.

## 2. Tìm phần tử trên màn hình

Phần lớn các bước phải tìm một widget trước. Widget phải khớp **tất cả** thuộc tính được ghi:

- `id` – `Key` của widget (`ValueKey('login-submit')`). Nên dùng nhất: không đổi theo ngôn ngữ hay câu chữ. Nhờ lập trình
  viên thêm Key cho các nút và ô nhập cần kiểm.
- `text` – chữ trên widget: chữ hiển thị, nhãn hoặc gợi ý của ô nhập, tooltip. Chữ đổi theo ngôn ngữ ứng dụng, nên bộ tìm
  theo chữ cần đặt `locale` (BIST chuyển ứng dụng sang ngôn ngữ đó trước, hoặc cảnh báo).
- `type` (`button`, `input`, `text`, `image`, `checkbox`, `radio`, `dropdown`), `icon` (`add`, `close`, `ic_save.svg` →
  `save`), `route` (chỉ trên màn đó), `inside` (bên trong thẻ hoặc dòng có chữ / Key đó), `match` (`exact`, `contains`,
  `regex`).

BIST chờ widget xuất hiện (tối đa `timeout`, mặc định 5 giây), cuộn danh sách để tìm và đóng bàn phím khi bàn phím che
widget. Bảng đầy đủ: [Lệnh – Tìm phần tử](commands.md#tìm-kiếm-widget).

Chưa rõ màn hình có gì? Thêm bước `snapshot()`: bước này lưu mọi phần tử trên màn (loại, chữ, Key, trạng thái) vào một tệp
chữ trong thư mục kết quả. AI Agent lấy cùng danh sách này qua công cụ MCP `snapshot` ([MCP](mcp.md)).

## 3. Dữ liệu và cài đặt lần chạy

`data` chứa các giá trị thường mà các bước dùng chung. Dữ liệu gộp từ kịch bản xuống: kịch bản → bộ → bài, nút gần nhất
thắng (`{...cha, ...con}`). Bước dùng giá trị qua `{{data.<khoá>}}` (`dataValue('khoá')` trong TypeScript và Dart);
`{{data.user.name}}` đọc vào trong một object. `data` là chữ thường trong tệp kịch bản: **không bao giờ để mật khẩu, mã,
token trong đó** – những giá trị này lấy từ ứng dụng bằng `tc('<nhóm>', '<trường>')`.

`settings` là lựa chọn của kiểm thử viên trước khi chạy. Mỗi cài đặt có `id`, `label`, kiểu – `text`, `bool` (bật / tắt)
hoặc `choice` (chọn một trong `options`) – và `default` (giá trị mặc định):

```ts
settings: [
  BistSetting.choice('account', 'Account', ['test', 'review'], 'test'),
  BistSetting.toggle('slow', 'Wait for animations', false),
  BistSetting.text('customer', 'Customer name', 'BIST shop'),
]
```

Mọi lần chạy từ bảng BIST (▶ trên một dòng, chạm một bài, giữ lâu, ▶ Run all) đều mở hộp thoại chạy có các ô này trước;
chạm **Run** mới chạy. Giá trị đã chọn được nhớ tới khi đóng ứng dụng. Giá trị chọn được đưa vào `data` với cùng khoá và thắng mọi `data`, nên các bước
đọc `{{data.account}}`. Không có hộp thoại thì dùng mặc định: AI Agent truyền `settings: {"account": "review"}` cho công
cụ MCP `run`, CI build với `--dart-define=BIST_SETTINGS={"account":"review"}`.

**Chọn ca đăng nhập theo cài đặt.** `runTest` thay `{{data.…}}` trong id trước khi tìm nút, nên một bước gọi đúng ca
kiểm thử viên đã chọn:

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

Không có nút nào mang id sau khi thay thì bước lỗi, báo id đó (`No test: "login.prod" (from "login.{{data.account}}")`).
Bộ xuất TypeScript (`bin/bist.mjs`) kiểm mọi id có thể có: các lựa chọn của cài đặt `choice`, `true` / `false` của
cài đặt bật / tắt, các giá trị của khoá đó trong `data`; chỗ thay khác không kiểm được (có cảnh báo).

Log (`step.log`, kết quả, MCP) ghi bước với giá trị đã thay: `tap id "text-size-xlarge"`, không phải `{{data.coChu}}`.
Dữ liệu thử từ `tc()` hiện là `••••`.

## 4. Ba cách viết kịch bản

Cả ba cách đều cho ra cùng một JSON (`schema: 5`) mà ứng dụng nạp được.

### 4.1. BIST Editor (không cần cài)

Mở [`bin/editor.html`](../../bin/editor.html) bằng Chrome hoặc Edge: tải tệp về rồi bấm đúp. Không cần cài gì, nhưng cần
có mạng (phần soạn mã được tải từ CDN).

**Cho tester (không cần git, không cần mạng):** gửi tệp `bist-editor-<phiên bản>-<commit>.zip`. Trong đó có
`bist-editor.html` đã gói sẵn phần soạn mã và TypeScript (khoảng 9 MB, mở được khi mất mạng), `HUONG-DAN.txt` (cách
dùng) và một kịch bản mẫu. Tạo bằng `npm run zip` trong `tools/editor` (sau `npm run build`; cần mạng một lần để tải thư
viện), tệp nằm ở `tools/editor/out/`. Để zip cạnh bản build app gửi tester, để editor khớp phiên bản flutter_bist của app.

- Bên trái: cây – kịch bản và các bài kiểm thử. Ở giữa: mã của nút đang chọn, có gợi ý, chữ ký lệnh và báo lỗi. Bên phải: thuộc tính của nút đang chọn – với kịch bản: tên, id, ứng dụng
  (`nền tảng:package = phiên bản`, mỗi dòng một), người / ngày xuất bản, data và settings (JSON).
- Các unit `pre` / `after` của kịch bản (chạy một lần trước / sau mọi unit) nằm trong mã của kịch bản, không nằm trong
  cây: `export default { pre: [BistCase({ name: 'Đăng nhập', steps: [...] })], after: [...] }`. **Add pre unit** /
  **Add after unit** trong menu ⋯ của kịch bản thêm một unit vào đó.
- Mở tệp cũ (gốc `BistSuite`) thì editor tự chuyển thành kịch bản; **Save** ghi định dạng mới và điền `createDate` /
  `lastModify`; **Publish…** hỏi tên bạn, điền `publish` / `publishDate` rồi lưu.
- Tìm / thay, tìm trong dự án, hoàn tác / làm lại.
- Trợ lý AI tùy chọn (Gemini, OpenRouter, Claude, ChatGPT, Ollama, máy chủ tương thích OpenAI, hoặc WebLLM chạy trong
  trình duyệt) viết hoặc sửa bước giúp.
- Menu có **New project…**, **Open project…**, **Save** và **Save as…**; lưu ra tệp `.bist` (JSON thu gọn). Đặt tệp vào
  `assets/bist/` của ứng dụng, hoặc đưa lên một máy chủ web rồi gửi URL cho kiểm thử viên.
- **View JSON for the app** hiện JSON của kịch bản: sao chép rồi dán vào ⚙ Cài đặt → Add của ứng dụng
  ([Tổng quan, Bước 3](../../README.vi.md#bước-3-chạy-trên-ứng-dụng)) để thử kịch bản mà không cần build lại.

Mã nguồn của editor là `tools/editor/editor.html`; `bin/editor.html` là bản đã build, có sẵn thư viện kịch bản bên trong
(`npm run build` trong `tools/editor` tạo ra tệp này).

### 4.2. Tệp TypeScript / JavaScript

Mỗi kịch bản một tệp `<id>.ts` trong một thư mục của dự án, rồi xuất tất cả:

```bash
cd <flutter_bist>/tools/editor && npm install   # một lần, cài package typescript
node <flutter_bist>/bin/bist.mjs <thư mục kịch bản> <app>/assets/bist
```

`bin/bist.mjs` kiểm kiểu từng tệp, chạy và ghi `<id>.json`; kịch bản sai thì dừng và in lỗi, có cảnh báo (vd. bước tìm theo
chữ thiếu `locale`) thì in ra. Lệnh cũng tạo `tsconfig.json` trỏ tới `bin/bist.d.ts`, nên VS Code gợi ý được lệnh. Ví dụ:
[`example/scripts/demo.ts`](../../example/scripts/demo.ts).

### 4.3. Dart

`import 'package:flutter_bist/flutter_bist.dart';` có cùng các hàm dựng, dùng named parameter (`tap(id: 'login-submit')`)
và `BistScript(...)`, `BistSetting.choice(...)`. Trong tệp test thêm `hide expect` (trùng tên với flutter_test).
`script.printJson()` in JSON; `Bist.instance.add(script)` nạp thẳng vào ứng dụng (một `BistSuite` thường vẫn dùng được:
nó thành gốc của một kịch bản).

## 5. Thói quen tốt

Cách dựng kịch bản để kiểm thử viên chạy lại nhiều lần:

- **Dựng cây theo luồng chính** của ứng dụng (mở → đăng nhập → làm việc chính → kiểm tra), rồi thêm các ca phụ cạnh bước
  mà ca đó bắt đầu.
- **Đặt `id` cho ca đăng nhập chính** (`login.main`) để các bài khác gọi lại bằng `runTest('login.main')` thay vì chép các
  bước. Bài nào cũng cần đăng nhập thì đặt ca này vào `pre` của kịch bản.
- **Để ca đăng nhập sai và ca đăng xuất ở cuối** kịch bản: các ca này làm mất phiên đăng nhập, và mỗi lần đăng nhập lại là
  một lần xin mã từ máy chủ (máy chủ giới hạn số lần xin mã của một tài khoản trong vài phút).
- **Đầu mỗi bài kiểm trạng thái** (trong `pre`): đúng tài khoản đang đăng nhập, đúng ngôn ngữ, đúng máy chủ. Kiểm trước,
  sai mới làm – vd. `expect` tên tài khoản với `onError: [runTest('login.main')]`.
- **Tìm theo Key** (`id`); buộc dùng chữ thì đặt `locale`.
- **Giá trị thường để trong `data`, bí mật dùng `tc()`**: tên, sản phẩm, số tiền để trong `data`; mật khẩu, mã, token lấy
  từ dữ liệu kiểm thử của ứng dụng.
- **Mỗi bài khoảng 3–8 bước**: một bài kiểm một điều, có tên kiểm thử viên hiểu được.
- Kiểm kết quả bằng `expect` (một dòng chữ, một route, một trạng thái như `enabled: false`), không dùng `wait`.
- Đánh dấu `writes: true` cho bài tạo hoặc sửa dữ liệu, để không ai lỡ chạy trên Production.
- Điền `appIds` với phiên bản bạn viết kịch bản cho, và xuất bản từ BIST Editor: kiểm thử viên biết đang chạy bản nào.
- Trước khi chạy kịch bản trên bản build mới, mở màn cần kiểm rồi chạm ☑ **Check scripts** trong bảng BIST: danh sách
  hiện các bước mà phần tử không còn trên màn đó, và các kịch bản viết cho ứng dụng hoặc phiên bản khác.

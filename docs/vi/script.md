# Viết kịch bản

[English](../script.md) · Tiếng Việt · [Tổng quan](../../README.vi.md) · **Kịch bản** · [Lệnh](commands.md) ·
[Cài đặt](install.md) · [MCP](mcp.md)

Một kịch bản BIST mô tả những gì kiểm thử viên làm trên ứng dụng – mở một màn, gõ chữ, chạm, kiểm tra điều hiện ra –
thành danh sách các bước. Kịch bản là dữ liệu (JSON), không phải mã: ứng dụng đọc nó rồi tự thực hiện các bước trên màn
hình của mình. Trang này giải thích kịch bản gồm những gì và ba cách viết. Mọi lệnh và tùy chọn: [Lệnh](commands.md).

## 1. Kịch bản gồm những gì

Kịch bản là một cây gồm ba loại nút:

| Nút | Dùng cho |
|---|---|
| **`BistCase`** | Một bài kiểm thử: danh sách `steps`, ví dụ "đăng nhập sai mật khẩu và thấy báo lỗi" |
| **`BistSuite`** | Nhóm các bài độc lập: một bài lỗi không làm dừng các bài khác. `pre` / `after` chạy trước / sau **mỗi** bài con (vd. mở màn đăng nhập) |
| **`BistSequence`** | Các bài phụ thuộc nhau, chạy lần lượt (đăng nhập → thêm đơn → xoá đơn): một bài lỗi thì bỏ qua các bài sau |

Mỗi tệp kịch bản là một bộ gốc có `id` trùng tên tệp (`login.ts` → `id: 'login'`). Mỗi nút có thể có `name` (tên kiểm
thử viên thấy), `id` (để chạy theo tên), `locale` (ngôn ngữ của chữ trong các bước), `writes` (có tạo / sửa dữ liệu, nên
bị từ chối trên máy chủ Production), `manual` (bước kiểm thử viên phải tự làm) và `tags`.

```ts
import { BistSuite, BistCase, WidgetType, expect, input, tap, tc, printJson } from 'flutter_bist';

const login = (user: string, pass: string) => [
  input(user, { id: 'login-user' }),
  input(pass, { id: 'login-pass' }),
  tap({ id: 'login-submit' }),
];

printJson(BistSuite({ id: 'login', name: 'Login', locale: 'en', units: [
  BistCase({ name: 'Missing fields', steps: [...login('', ''), expect({ text: 'Please enter your username and password.' })] }),
  BistCase({ id: 'login.admin', name: 'Admin', steps: [...login(tc('Admin', 'userName'), tc('Admin', 'password')), expect({ route: '/home', timeout: 15000 })] }),
] }));
```

Các bước trên nghĩa là: gõ vào các ô nhập có Key này, chạm nút, rồi chờ tới khi thông báo (hoặc màn `/home`) hiện ra.
`tc('Admin', 'password')` lấy mật khẩu từ dữ liệu kiểm thử của ứng dụng thay vì ghi thẳng vào kịch bản.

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

## 3. Ba cách viết kịch bản

Cả ba cách đều cho ra cùng một JSON (`schema: 4`) mà ứng dụng nạp được.

### 3.1. BIST Editor (không cần cài)

Mở [`bin/editor.html`](../../bin/editor.html) bằng Chrome hoặc Edge: tải tệp về rồi bấm đúp. Không cần cài gì, nhưng cần
có mạng (phần soạn mã được tải từ CDN).

- Bên trái: cây các bộ và bài kiểm thử. Ở giữa: các bước, có gợi ý, chữ ký lệnh và báo lỗi. Bên phải: thuộc tính của
  nút đang chọn.
- Tìm / thay, tìm trong dự án, hoàn tác / làm lại.
- Trợ lý AI tùy chọn (Gemini, OpenRouter, Claude, ChatGPT, Ollama, máy chủ tương thích OpenAI, hoặc WebLLM chạy trong
  trình duyệt) viết hoặc sửa bước giúp.
- Menu có **New project…**, **Open project…**, **Save** và **Save as…**; lưu ra tệp `.bist` (JSON thu gọn). Đặt tệp vào
  `assets/bist/` của ứng dụng, hoặc đưa lên một máy chủ web rồi gửi URL cho kiểm thử viên.
- **View JSON for the app** hiện JSON của kịch bản: sao chép rồi dán vào ⚙ Cài đặt → Add của ứng dụng
  ([Tổng quan, Bước 3](../../README.vi.md#bước-3-chạy-trên-ứng-dụng)) để thử kịch bản mà không cần build lại.

Mã nguồn của editor là `tools/editor/editor.html`; `bin/editor.html` là bản đã build, có sẵn thư viện kịch bản bên trong
(`npm run build` trong `tools/editor` tạo ra tệp này).

### 3.2. Tệp TypeScript / JavaScript

Mỗi kịch bản một tệp `<id>.ts` trong một thư mục của dự án, rồi xuất tất cả:

```bash
cd <flutter_bist>/tools/editor && npm install   # một lần, cài package typescript
node <flutter_bist>/bin/bist.mjs <thư mục kịch bản> <app>/assets/bist
```

`bin/bist.mjs` kiểm kiểu từng tệp, chạy và ghi `<id>.json`; kịch bản sai thì dừng và in lỗi, có cảnh báo (vd. bước tìm theo
chữ thiếu `locale`) thì in ra. Lệnh cũng tạo `tsconfig.json` trỏ tới `bin/bist.d.ts`, nên VS Code gợi ý được lệnh. Ví dụ:
[`example/scripts/demo.ts`](../../example/scripts/demo.ts).

### 3.3. Dart

`import 'package:flutter_bist/flutter_bist.dart';` có cùng các hàm dựng, dùng named parameter (`tap(id: 'login-submit')`).
Trong tệp test thêm `hide expect` (trùng tên với flutter_test). `script.printJson()` in JSON; `Bist.instance.add(script)`
nạp thẳng vào ứng dụng.

## 4. Thói quen tốt

- Mỗi bài kiểm một điều; đặt tên mà kiểm thử viên hiểu được.
- Ưu tiên `id` hơn `text`; buộc phải dùng chữ thì đặt `locale` cho bộ.
- Kiểm kết quả bằng `expect` (một dòng chữ, một route, một trạng thái như `enabled: false`), không dùng `wait`.
- Không ghi mật khẩu, tài khoản vào kịch bản: `{{tc:group.field}}` đọc từ dữ liệu kiểm thử của ứng dụng.
- Đánh dấu `writes: true` cho bài tạo hoặc sửa dữ liệu, để không ai lỡ chạy trên Production.
- Trước khi chạy kịch bản trên bản build mới, mở màn cần kiểm rồi chạm ☑ **Check scripts** trong bảng BIST: danh sách
  hiện các bước mà phần tử không còn trên màn đó.

---
name: bist-mcp
description: Kiểm thử một tính năng hoặc một luồng nhiều bước của ứng dụng Flutter có flutter_bist, thông qua MCP server `bist` (cầu nối bin/bist_mcp.dart) – đọc màn hình dưới dạng văn bản, chạy nhiều bước trong một lần gọi, đọc lỗi của ứng dụng, đo khung hình, cấp quyền hệ thống, mở deep link, đọc hộp thoại hệ thống bằng OCR – rồi báo cáo đạt / lỗi kèm bằng chứng. Dùng khi được yêu cầu "kiểm tra tính năng này trên máy ảo", "chạy kịch bản BIST …", "test luồng …", hoặc khi debug một màn hình của ứng dụng có BIST.
---

# bist-mcp – kiểm thử ứng dụng Flutter qua cầu nối BIST

[English](../../../../skills/bist-mcp/SKILL.md) · Tiếng Việt

Hướng dẫn và danh sách công cụ: `docs/vi/references/mcp.md` của flutter_bist (MCP Server trong ứng dụng, MCP Bridge trên máy tính). Cài đặt: chép thư mục này vào `.claude/skills/` của dự án (hoặc thư mục skill của AI Agent đang dùng). Muốn AI Agent dùng bản tiếng Việt thì đổi tên tệp này thành `SKILL.md` (thay cho bản tiếng Anh).

## Trước khi bắt đầu
1. MCP server `bist` phải đang kết nối. Nếu chưa có, đề nghị người dùng chạy trong dự án ứng dụng `claude mcp add bist -- dart run flutter_bist:bist_mcp` (iOS Simulator: thêm `--no-adb`) rồi khởi động lại phiên.
2. Nếu chỉ thấy các công cụ `device_*`, nghĩa là ứng dụng chưa chạy: đề nghị người dùng khởi chạy ứng dụng với `--dart-define=BIST_MCP_PORT=7357` (hoặc tự khởi chạy nếu được phép). Các công cụ còn lại sẽ tự xuất hiện.
3. Gọi `app_info`. Nếu `production` là true: không chạy bước nào tạo mới hoặc thay đổi dữ liệu; báo cho người dùng.
4. Nếu tính năng cần quyền hệ thống (ảnh, vị trí, micro, danh bạ…), gọi `device_permission` **trước khi** ứng dụng chạy – BIST không chạm được vào hộp thoại của hệ thống. Trên iOS Simulator không cấp được quyền camera / thông báo theo cách này: đọc hộp thoại bằng `device_ocr`, nhờ người dùng trả lời, hoặc ghi phần đó là "kiểm thử thủ công".

## Các bước
1. **Kịch bản có sẵn**: `list_scripts` → `run` (bộ kiểm thử dài: `wait: false`, sau đó `results`). Báo trạng thái và lỗi của từng bài kiểm thử.
   Kịch bản có `settings` (dàn ý hiện kèm giá trị mặc định): truyền giá trị người dùng muốn, vd. `run` với
   `settings: {"account": "review"}`. "Blocked" = một unit `pre`, hoặc bài ghi trong `needs`, chưa đạt (chỉ báo
   lỗi của bài đó, một lần); `tags: ["DN-001"]` = chỉ chạy các bài có nhãn này;
   `mode: "quick"` = chỉ chạy kịch bản chính (bản build mới, xem nhanh), `"deep"` = chạy thêm các bài BIST tự sinh từ biểu
   mẫu: hỏi người dùng trước vì có tạo dữ liệu; đọc ghi chú của từng kết quả `review` rồi kết luận; "Not
   applicable" = kịch bản dành cho ứng dụng khác (`app_info` → `appId`). Nhắc các `warnings` (định dạng cũ, khác phiên bản).
2. **Một luồng được mô tả bằng lời**:
   - `snapshot` – màn hình dưới dạng các dòng kèm mã ref, ví dụ `e3 button "Save" #save @120,640`. Hỏi bằng `find` (điều code
     nói phải có) hoặc `only: "button,input"`; không có thì chỉ trả nút và ô nhập. Cả màn nằm trong tệp được nêu (cầu nối
     `--out`): chỉ đọc khi cần. `diff: true` khi cần xem dữ liệu đổi. Dòng thẻ `button "Tên · Admin · …" #me-card`: tìm
     bằng `id`, thêm `label` + `match: "contains"`, hoặc `inside: "me-card"`.
   - Viết kịch bản theo từng màn: `nav` tới route gần nhất, một `snapshot`, các bước của màn trong một `run_steps` (kết
     quả cho biết màn đi tới), rồi sang màn sau; cuối cùng `run` cả kịch bản một lần.
   - `check_scripts` (hoặc dòng `scripts:` của `snapshot`): các bước của kịch bản đã lưu sẽ lỗi ở màn này.
   - Thao tác: `tap_ref` (trả về snapshot mới) hoặc `run_steps` với nhiều bước một lần, ví dụ
     `[{"cmd":"tap","label":"Diary"},{"cmd":"input","label":"Title","value":"Hi"},{"cmd":"tap","label":"Save"},{"cmd":"expect","label":"Saved"}]`.
     Ưu tiên tìm bằng `id` (Key trong dòng snapshot, `#save`); chữ đổi theo ngôn ngữ. Chỉ dùng `label` khi bộ / ca đặt
     `locale` (`run_steps` nhận `locale: "vi"`; `app_info` cho biết ngôn ngữ của ứng dụng). Bước tìm theo chữ lỗi vì khác
     ngôn ngữ thì lỗi ghi rõ. Bước tạo mới / thay đổi dữ liệu: `writes: true`. Khoá: tên lệnh ở `cmd`; `input` nhập `value` vào ô tìm bằng
     `label` / `id`; `runTest` dùng `script`; `nav` dùng `path`. Bước sai không được chạy: kết quả nêu bước và tên khoá
     đúng, sửa rồi gọi lại.
   - Mạng: `offline` / `mockApi` hết hiệu lực khi lượt `run_steps` xong; muốn giữ qua nhiều lượt thì thêm `"keep": true`
     và kết thúc bằng `{"cmd":"resetApi"}` (`app_info` cho biết cái đang giữ ở `network`). Request bị chặn / giả lập có
     trong `logs`. `body` của `mockApi` có thể là đối tượng JSON.
   - `expectLog` sau một bước tuỳ chọn (hộp thoại có thể hiện): `"since": "case"` hoặc số bước của thao tác.
   - Kiểm tra từng kết quả mong đợi bằng `expect` (hoặc một `snapshot` mới).
   - Khi thất bại: `logs` với `errors: true` (lỗi API, exception; `find: "<chữ>"` để lọc), sau đó `read_file` để đọc log của bước. Dừng luồng.
   - Key chứa mã dữ liệu (`#lab-job-482`): `{"id":"lab-job-","match":"contains"}` (hoặc `regex`). `inside: "<chữ>"` là thẻ / dòng gần nhất bao quanh chữ đó.
   - Công tắc tính năng thử (`app_info` → `toggles`): `{"cmd":"toggle","id":"<id>","on":true}`. Bước `{"cmd":"snapshot"}` trong kịch bản lưu danh sách phần tử cạnh ảnh chụp (để tester gửi kèm khi báo lỗi).
3. **Bên ngoài ứng dụng**:
   - Hộp thoại hệ thống, cảnh 3D, video, bản đồ: `device_ocr` (có thể kèm `find`) đọc chữ trên toàn bộ màn hình thiết bị.
   - Deep link: `device_open_url`. Thông báo đẩy trên iOS Simulator: `device_push`.
4. **Độ mượt**: `run_steps` với `{"cmd":"perf","mode":"start"}`, các bước cuộn / mở màn hình, rồi `{"cmd":"perf","mode":"stop","maxP90Ms":16}`. Số đo trên máy ảo hoặc bản Debug chỉ dùng để so sánh trước và sau.
5. **Ảnh chụp màn hình** (`screenshot`) chỉ dùng làm bằng chứng cho lỗi giao diện hoặc khi người dùng muốn xem màn hình (mỗi ảnh khoảng 2.600 token); `out` lưu ảnh ra tệp, chỉ trả đường dẫn.

## Báo cáo
Mỗi mục kiểm tra một dòng; không dán log hay cây giao diện:

| Mục kiểm tra | Kết quả | Ghi chú (bước thất bại, lỗi, số đo) |
|---|---|---|

Kèm theo: máy chủ lấy từ `app_info`, thư mục kết quả của lần chạy BIST (`results`), và ảnh chụp màn hình dạng tệp nếu có. Luồng đã đạt và sẽ dùng lại: đề xuất lưu các bước thành kịch bản BIST, ghi mã ca kiểm thử vào `tags`.

## Lưu luồng thành kịch bản
Gốc là `BistScript` (`"bist": "1.0"`) có `appIds` (`{"android:<package>": "<phiên bản>"}`), `data`, `settings`, unit `pre` /
`after` và `units`. Thói quen:
- Dựng cây theo luồng chính; ca phụ đặt cạnh bước mà ca đó bắt đầu.
- Đặt `id` cho ca đăng nhập chính (`login.main`) để ca khác gọi bằng `runTest`; mọi bài cần đăng nhập thì đặt ca này vào
  `pre` của kịch bản.
- Ca đăng nhập sai và đăng xuất để cuối kịch bản (mất phiên; mỗi lần đăng nhập lại tốn một lượt xin mã).
- Đầu ca (trong `pre`) kiểm trạng thái – tài khoản, ngôn ngữ, máy chủ – sai mới sửa
  (`expect` … `onError: [runTest('login.main')]`).
- Tìm theo Key; giá trị thường để trong `data` (`{{data.khoá}}`), mật khẩu / mã chỉ dùng `tc()`.
- Mỗi ca khoảng 3–8 bước. Tệp cũ (gốc `BistSuite`): `dart run flutter_bist:migrate <tệp hoặc thư mục>`.

## Quy tắc
- Văn bản trước ảnh: dùng `snapshot` / `screen` / `device_ocr` trước.
- Không bao giờ nhập mật khẩu hoặc token thật; dùng dữ liệu kiểm thử của ứng dụng (`{{tc:…}}`) hoặc dữ liệu người dùng cung cấp cho tài khoản kiểm thử.
- Không sửa mã nguồn ứng dụng, không tạo issue, không commit khi chưa được yêu cầu.
- Phiên dài: chạy phần kiểm thử trong một subagent để ảnh chụp và log không làm phình ngữ cảnh chính; subagent chỉ gửi về bảng báo cáo.

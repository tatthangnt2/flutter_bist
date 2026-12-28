---
name: bist-write
description: Viết, tách hoặc sắp xếp lại kịch bản kiểm thử BIST (tệp `.bist`) của ứng dụng Flutter có flutter_bist – chọn đặt vào Components, Screens hay Workflows, dùng lại các bước chung như đăng nhập, tìm widget theo Key, xuất JSON và kiểm kịch bản chạy được. Dùng khi được yêu cầu "viết kịch bản BIST cho …", "thêm bài kiểm cho màn / luồng này", "chuyển các ca kiểm thử thành BIST", "sắp xếp lại kịch bản", hoặc khi review tệp `.bist`.
---

# bist-write – viết kịch bản BIST

[English](../../../../skills/bist-write/SKILL.md) · Tiếng Việt

Tra cứu: `docs/vi/references/scripts.md` của flutter_bist (mọi lệnh, mọi tuỳ chọn), `docs/vi/02_organizing_scripts.md` (cây của một dự
án), `docs/vi/examples/project` (dự án mẫu để chép). Chạy kịch bản và đọc màn hình thì dùng skill
[bist-mcp](../bist-mcp/SKILL.md). Cài đặt: chép thư mục này vào `.claude/skills/` của dự án (hoặc thư mục skill của AI Agent đang dùng).

`<flutter_bist>` dưới đây là thư mục của gói: `rootUri` của `flutter_bist` trong `.dart_tool/package_config.json` của ứng dụng.

## Trước khi viết
1. Mở dự án: thư mục có `project.bist`. Đọc `components/`, `data.bist`, `setting.bist` và một tệp giống tệp sắp viết. **Dùng các hàm, bài
   đã có sẵn.**
2. Biết **kiểm gì** từ issue, ca kiểm thử và mã nguồn: route, API được gọi, giới hạn, cuối cùng người dùng phải thấy gì.
3. Biết **tìm từng widget thế nào** từ ứng dụng đang chạy (`snapshot` của bist-mcp), không đoán từ mã nguồn: chữ đi qua bản dịch, có widget
   chỉ hiện theo điều kiện. Không chạy được ứng dụng thì viết theo mã nguồn và nói rõ bước nào chưa chạy.
4. Kiểm máy chủ (`app_info`). Trên Production, không chạy bài tạo hoặc sửa dữ liệu.

## Đặt vào đâu

| Thư mục | Mỗi tệp là | Kiểm |
|---|---|---|
| `components/` | Thứ nhiều bài dùng lại: đăng nhập, đăng xuất, một ô nhập dùng chung. Hàm nhiều tệp dùng để trong `common.bist` | Riêng phần đó |
| `screens/` | Một màn hình | Các component trên màn, phối hợp giữa chúng, sang màn khác rồi quay về, đưa ứng dụng xuống nền |
| `workflows/` | Một luồng nghiệp vụ | Luồng chính tới đích, rồi các luồng phụ: từ chối, huỷ, mất mạng, máy chủ lỗi |
| `api/` | Hàm có `mockApi` | – |

Giá trị dùng chung để trong `data.bist`, lựa chọn trước khi chạy để trong `setting.bist`. Không đặt gì khác cạnh `project.bist`. `script(…)` chỉ có ở
`project.bist`; mỗi tệp khác chứa một `suite(…)`, `sequence(…)` hoặc `test(…)`, hoặc chỉ có hàm. Chỉ viết tệp `.bist`; JSON là tệp xuất ra.

## Luật về cây
1. **Thứ dùng lại là component.** Đăng nhập, mở một màn, dọn dữ liệu: viết một lần trong `components/`, là hàm (gọi theo tên) hoặc là bài
   có `id` (gọi bằng `runTest`), rồi gọi như một bước. Không biến nó thành một bài trong từng tệp: không có bài "Đúng tài khoản đang đăng
   nhập" ở đầu mỗi nhóm.
2. **Bài nào cũng tự chuẩn bị.** Bước đầu tiên gọi hàm đăng nhập dùng chung, hàm này không làm gì khi đã đúng người dùng, nhờ vậy chạy riêng
   bài nào cũng được:

   ```dart
   // components/common.bist
   login(userName) => if (env.userName != userName) {
     signIn(userName), // các bước của ứng dụng: đăng xuất trước nếu cần, điền biểu mẫu
   };
   ```

   Phần bên trong sửa theo ứng dụng: `env.userName` dùng được khi provider của ứng dụng trả về giá trị này; không có thì kiểm một widget chỉ
   người dùng đó thấy. Bài kiểm đăng nhập, đăng xuất, quên mật khẩu thì không gọi hàm này.
3. **Không để nhóm chỉ có một mục.** `suite` hoặc `sequence` có từ hai mục trở lên. Chỉ có một thì bỏ nhóm: tệp có một bài thì viết thẳng
   `test(…)`, tệp chỉ có một chuỗi thì viết thẳng `sequence(…)`. Cũng không bọc tất cả vào một suite "Tests".
   Giữ tên rõ nghĩa hơn và giữ `id` mà `runTest`, `needs`, `order` đang dùng; chuyển `tags`, `writes`, `locale`, `data`, `pre`, `after` sang phần còn lại.
   Chỉ có hai ngoại lệ: các nhóm Components, Screens, Workflows do BIST tạo, và `components.input(…)` dựng sẵn, vốn phải nằm trong một suite.
4. **`suite` khi các mục không cần nhau, `sequence` khi mục sau cần mục trước.** `pre` / `after` của suite chạy quanh **từng** mục nằm ngay
   trong nó, của sequence chỉ chạy một lần. Vì vậy bỏ một tầng có thể làm đổi số lần chạy: phải kiểm lại.
5. **Mỗi bài kiểm một điều**, khoảng 3 đến 8 bước, tên kiểm thử viên đọc là hiểu. `id`: `<tệp>.<việc>`, không trùng trong dự án.
6. Đánh dấu luồng chính bằng `tags: ['main']`; Quick test chạy các mục này.

## Luật về bước
1. **Tìm theo Key** (`id`). Chưa có Key thì đề nghị thêm `ValueKey('<màn>-<việc>')` vào ứng dụng, hoặc tự thêm nếu được sửa ứng dụng. Chỉ tìm theo chữ với nội dung
   do bài tự nhập, với [`arb.<khoá>`](../../references/scripts.md#arb), hoặc khi đã đặt `locale`.
2. **Bài nào cũng có `expect`** cho kết quả người dùng thấy, và `expectLog` cho lời gọi API quan trọng. Chờ bằng `expect(…, timeout: …)`, không dùng `wait(…)`.
3. `nav('/route')` tới màn gần nhất, không chạm qua các màn trung gian; giữ một luồng đi bằng chạm từ màn chính.
4. **Dữ liệu bài tạo ra** có `{{now}}` trong tên, bài có `writes: true`, và `after` xoá đúng dữ liệu đó, kể cả khi bài hỏng giữa chừng.
5. Không dựa vào thứ bài trước để lại: xoá ô nhập trước khi kiểm ô đang trống.
6. Giá trị thường để trong `data.…`. Mật khẩu, mã, token không bao giờ ghi trong kịch bản: dùng `tc('nhóm', 'trường')` hoặc `env.<tên>`.
7. Máy chủ lỗi, mất mạng: `mockApi(…)`, `offline()`, xong thì `resetApi()`.
8. Phép kiểm hỏng vì ứng dụng sai thì giữ nguyên. Báo lỗi ứng dụng, không nới phép kiểm cho đạt.

## Ví dụ

```dart
// screens/note.bist
import '../components/common.bist'; // login(…), deleteNote(…)

suite('Ghi chú', id: 'note', units: [
  test('Ghi chú trống thì nút Lưu tắt', id: 'note.empty', steps: [
    login(data.staff),
    nav('/notes/new'),
    input('', id: 'note-text'),
    expect(id: 'note-save', enabled: false),
  ]),
  test(
    'Lưu một ghi chú',
    id: 'note.save',
    tags: ['main'],
    writes: true,
    steps: [
      login(data.staff),
      nav('/notes/new'),
      input('BIST {{now}}', id: 'note-text'),
      tap(id: 'note-save'),
      expectLog('POST /notes 20', timeout: 10000),
      expect('BIST {{now}}', timeout: 5000),
    ],
    after: deleteNote('BIST {{now}}'),
  ),
]);
```

## Tự kiểm

```bash
node <flutter_bist>/bin/bist.mjs --format <thư mục dự án>
node <flutter_bist>/bin/bist.mjs <thư mục dự án> <thư mục xuất>
```

1. Định dạng, rồi xuất đúng cách ứng dụng đang dùng (tài liệu của ứng dụng có thể thêm `--dart <tệp.dart>`). Sửa hết lỗi, đọc cảnh báo.
2. Với bist-mcp: `check_scripts` ở màn đó, `run` từng bài mới, rồi chạy cả tệp từ trạng thái sạch (đã đăng xuất).
3. Chỉ sắp xếp lại thì số bài, id và các bước trước và sau phải giống nhau.
4. Commit tệp `.bist` cùng các tệp xuất ra, chỉ khi được giao.

Trước khi giao, đọc lại cây một lượt: còn nhóm nào chỉ có một mục không, có phần dùng chung nào bị chép không, có bài nào phải chờ bài khác chạy trước không?

## Báo cáo
Nêu tệp nào đã đổi, thêm bao nhiêu bài, bài nào đã chạy và đạt, bài nào hỏng và vì sao (lỗi ứng dụng hay kịch bản), bài nào chưa chạy.

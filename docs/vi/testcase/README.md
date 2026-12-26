# Kho ca kiểm thử

[English](../../testcase/README.md) · *Tiếng Việt*

Tổng quát các tình huống cần kiểm của web, app (iOS, Android) theo 3 mức:

- **[Khía cạnh (Catalog)](catalog/README.md)**: toàn bộ ca, chia theo 8 khía cạnh → nhóm nhỏ → ca.
- **[Thành phần (Components)](components/README.md)**: các ca cần chạy cho một thành phần giao diện (15 thành phần: nút bấm, ô nhập, danh sách, hộp thoại, bàn phím…).
- **[Luồng (Workflows)](workflows/README.md)**: các ca cần chạy cho một luồng đi qua nhiều màn, vd. đăng nhập.
- **Hồ sơ lỗi (Known issues)**: cơ chế, cách soát code, cách sửa của loại lỗi hay lặp lại, vd. [bàn phím](known-issues/keyboard.md).

Bộ kiểm thành phần và luồng chỉ dẫn mã ca trong kho, không chép lại nội dung ca.

## Cách dùng

| Bạn cần | Làm |
|---|---|
| Kiểm một tính năng, một màn | Mở [catalog](catalog/README.md), chọn nhóm nhỏ liên quan, lấy ca P0, P1 trước |
| Kiểm một thành phần | Mở tệp của thành phần đó ở [components](components/README.md), ghi phần "Thiết kế cần ghi trước khi kiểm", rồi chạy các ca được dẫn |
| Tìm nguyên nhân, cách sửa một loại lỗi hay lặp lại | Mở hồ sơ lỗi ở `known-issues/`, vd. [bàn phím](known-issues/keyboard.md) |
| Tìm ca theo mã, vd. `IKB-0201` | 3 chữ đầu là mã nhóm nhỏ: tra ở [catalog](catalog/README.md) ra tệp, rồi tìm mã trong tệp |
| Gắn ca vào kịch bản BIST | Ghi mã ca vào `tags` của kịch bản, vd. `"tags": ["IKB-0201"]` |
| Xem ca nào đã có kịch bản BIST | Chạy `bist-coverage.py`, xem [scripts](scripts/README.md) |
| Thêm ca | Thêm dòng vào đúng tệp nhóm nhỏ, lấy số kế tiếp trong cụm, rồi chạy `update-catalog.py`, `check-cases.py` và, ở thư mục gốc, `tools/update_testcase.py` (các hàm của `testcase`), rồi `npm run build` trong `tools/editor` |
| Thêm nhóm nhỏ hoặc thành phần | Chép mẫu ở [templates](templates/README.md) |

Không cần chạy hết kho. Mỗi dự án chọn danh sách ca hợp với tính năng của mình và ghi lại mã đã chọn.

## Cấu trúc

```text
testcase/
├── README.md        # tệp này
├── catalog/         # các ca, mỗi khía cạnh một thư mục; README.md là danh mục
├── components/      # bộ kiểm từng thành phần
├── workflows/       # bộ kiểm từng luồng
├── known-issues/    # hồ sơ lỗi: cơ chế, soát code, cách sửa
├── templates/       # mẫu tệp ca, mẫu tệp thành phần
└── scripts/         # kiểm mã ca, đếm số ca, đối chiếu kịch bản BIST
```

## Quy ước

- **Mã ca** cấp một lần, không đổi, không dùng lại. Cụm có thể thiếu số ở giữa vì ca trùng đã được bỏ; không điền lại các số đó.
- **Ưu tiên:** P0 chặn phát hành, P1 quan trọng, P2 nên có, P3 hiếm gặp.
- **Cách kiểm:** Tay, Tay-máy thật (bắt buộc máy thật), Widget (widget test), BIST, Công cụ (cần công cụ đo), Cần chuyên gia.
- **"Đúng với thiết kế"** ở cột Kết quả mong đợi nghĩa là hành vi do từng sản phẩm chọn; đối chiếu với thiết kế của sản phẩm đó. Dự án chưa ghi lựa chọn thì kết quả là "chưa kiểm", không tính là đạt. Các lựa chọn hay gặp liệt kê ở phần "Thiết kế cần ghi trước khi kiểm" của từng thành phần và ở cuối trang [components](components/README.md).
- **Nội dung ca** viết tổng quát, không nhắc tên màn hay tên dự án. Dùng dữ liệu thử, không dùng dữ liệu người dùng thật.
- **Hồ sơ lỗi** chỉ nói theo framework, nền tảng (iOS, Swift, Android, Flutter…), không nhắc tên dự án; dẫn ca bằng mã trong kho.
- **Hai ngôn ngữ:** kho có bản tiếng Anh (`docs/testcase/`) và tiếng Việt (`docs/vi/testcase/`), cùng tệp, cùng mã ca. Sửa ca nào thì sửa cả hai bản cùng lúc.

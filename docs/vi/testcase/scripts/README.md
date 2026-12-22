# Script

[English](../../../testcase/scripts/README.md) · *Tiếng Việt*

Cần Python 3.8 trở lên, không cần cài thêm gói. Chạy ở thư mục `testcase/`.

| Script | Dùng để làm gì | Cách chạy |
|---|---|---|
| `check-cases.py` | Kiểm kho sau khi thêm, sửa ca: mã trùng, sai cụm, thiếu cột, dẫn tới mã không có, số ca ở danh mục không khớp. Có lỗi thì thoát mã 1 | `python3 -X utf8 scripts/check-cases.py` |
| `update-catalog.py` | Đếm lại số ca và ghi vào `catalog/README.md`; báo tệp ca chưa có trong danh mục. Chạy trước `check-cases.py` khi thêm hoặc xoá ca | `python3 -X utf8 scripts/update-catalog.py` |
| `bist-coverage.py` | Đối chiếu kịch bản BIST với kho: ca nào đã có kịch bản, ca ghi "BIST" mà chưa có, mã trong `tags` không có trong kho. Đọc kịch bản `.bist`, `.ts`, `.json`. Thêm `--all` để in hết danh sách thiếu | `python3 -X utf8 scripts/bist-coverage.py . <thư mục kịch bản>` |

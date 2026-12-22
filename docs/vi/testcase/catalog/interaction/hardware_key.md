# Nút cứng, bàn phím rời (Hardware key)

[English](../../../../testcase/catalog/interaction/hardware_key.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: IHW · Liên quan: INV (Back), IFC (focus), IKB-1005 (bàn phím rời), RAU (âm thanh), RLC (khoá máy), CPH (ngoại vi)
Kiểm nút vật lý và bàn phím rời: Back cứng của Android, nút âm lượng, nút nguồn, phím Tab / Enter / Esc / mũi tên / phím tắt.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Nút Back cứng (Android) |
| 02 | Nút âm lượng, nút nguồn |
| 03 | Bàn phím rời |

## 01. Nút Back cứng (Android)

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IHW-0102 | Back khi đang phát toàn màn | Video toàn màn | 1. Nhấn Back | Thoát toàn màn trước, không thoát màn | P2 | Android | Tay | |
| IHW-0103 | Back khi đang có tác vụ | Đang tải lên / ghi âm | 1. Nhấn Back | Hỏi / tiếp tục ở nền / huỷ, đúng thiết kế; không mất dữ liệu lặng lẽ | P1 | Android | Tay | Liên quan RCN |

## 02. Nút âm lượng, nút nguồn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IHW-0201 | Nút âm lượng chỉnh đúng luồng | Đang phát âm thanh / video / cuộc gọi | 1. Bấm tăng / giảm | Chỉnh âm lượng của luồng đang phát (media / cuộc gọi) | P2 | Android, iOS | Tay-máy thật | Liên quan RAU |
| IHW-0202 | Nút âm lượng chụp ảnh (nếu thiết kế) | Màn camera của app | 1. Bấm nút âm lượng | Chụp ảnh, đúng thiết kế | P3 | Android, iOS | Tay-máy thật | |
| IHW-0203 | Nút nguồn khi đang thao tác | Đang nhập, đang phát, đang gọi | 1. Bấm nút nguồn khoá máy 2. Mở khoá | Như RLC (vòng đời); cuộc gọi không bị ngắt | P2 | Android, iOS | Tay-máy thật | Liên quan RLC |

## 03. Bàn phím rời

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IHW-0302 | Enter / Space kích hoạt | Phần tử đang focus | 1. Nhấn Enter / Space | Kích hoạt như chạm | P1 | Mọi | Tay | WCAG 2.1.1 |
| IHW-0304 | Phím mũi tên trong danh sách, ô chọn, thanh trượt | Thành phần đang focus | 1. Nhấn mũi tên | Di chuyển / đổi giá trị đúng | P2 | Mọi | Tay | |
| IHW-0305 | Phím tắt | App có phím tắt (Ctrl+Enter gửi, / tìm kiếm) | 1. Dùng phím tắt | Chạy đúng; không xung đột phím tắt của trình duyệt / hệ điều hành | P3 | Web | Tay | |
| IHW-0306 | Gõ bằng bàn phím rời trên máy tính bảng | iPad / Android nối bàn phím | 1. Gõ, xoá, Enter | Gõ đúng; Enter đúng thiết kế (gửi / xuống dòng) | P2 | Android, iOS | Tay-máy thật | Liên quan IKB-1005 |

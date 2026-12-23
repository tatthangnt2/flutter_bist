# Vuốt trên một mục (Swipe)

[English](../../../../testcase/catalog/interaction/swipe.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: ISW · Liên quan: ISC (cuộn), ISG (cử chỉ hệ thống), FDL (xoá), UAC (khả năng tiếp cận)
Kiểm cử chỉ vuốt trên một mục hoặc vùng: vuốt mục để lộ nút / chạy hành động, vuốt chuyển trang (tab, ảnh), xung đột với cuộn và cử chỉ hệ thống.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Vuốt mục để lộ hành động |
| 02 | Vuốt chuyển trang, chuyển ảnh |
| 03 | Xung đột với cuộn, cử chỉ khác |
| 04 | Cách thay thế |

## 01. Vuốt mục để lộ hành động

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ISW-0101 | Vuốt ngang lộ nút hành động | Mục danh sách có hành động vuốt | 1. Vuốt ngang mục | Lộ các nút đúng thiết kế (xoá, đánh dấu đã đọc…), đúng chiều | P1 | Mọi | Tay | |
| ISW-0102 | Vuốt chưa đủ xa thì bật về | Mục danh sách có hành động vuốt | 1. Vuốt một đoạn ngắn 2. Thả | Mục trượt về chỗ cũ, không chạy hành động | P2 | Mọi | Tay | |
| ISW-0103 | Vuốt hết cỡ chạy hành động chính | Mục có hành động vuốt hết cỡ | 1. Vuốt hết cỡ | Chạy hành động chính một lần; hành động là xoá thì hỏi xác nhận trước, hoặc có Hoàn tác sau khi xoá | P1 | Mọi | Tay | Liên quan FDL |
| ISW-0104 | Mở mục khác thì mục cũ đóng | Một mục đang lộ nút | 1. Vuốt mục khác | Mục cũ đóng lại | P2 | Mọi | Tay | |
| ISW-0105 | Chạm ra ngoài đóng nút đã lộ | Một mục đang lộ nút | 1. Chạm chỗ khác / cuộn | Mục đóng; không chạy hành động ở chỗ chạm ngoài ý muốn | P2 | Mọi | Tay | |

## 02. Vuốt chuyển trang, chuyển ảnh

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ISW-0201 | Vuốt chuyển tab / trang | Vùng có nhiều trang vuốt được | 1. Vuốt trái / phải | Chuyển đúng trang kế; chỉ báo trang (chấm, tab) cập nhật | P1 | Mọi | Tay | |
| ISW-0202 | Trang đầu, trang cuối | Đang ở trang đầu / cuối của dải không lặp vòng | 1. Vuốt ra ngoài | Không vượt; có hiệu ứng cạnh | P2 | Mọi | Tay | |
| ISW-0203 | Vuốt để quay lại / đóng màn xem | Màn xem ảnh, video có vuốt để đóng / quay lại | 1. Vuốt xuống / sang phải | Đóng / quay lại đúng thiết kế | P1 | Mọi | Tay | |
| ISW-0204 | Vuốt nhanh nhiều trang | Nhiều trang | 1. Vuốt liên tục thật nhanh | Mỗi lần vuốt sang một trang, không bỏ qua trang lạ, không kẹt giữa hai trang | P3 | Mọi | Tay | |
| ISW-0205 | Dải lặp vòng: qua trang đầu, trang cuối | Dải trang / ảnh lặp vòng | 1. Ở trang cuối, vuốt sang trang kế 2. Ở trang đầu, vuốt về trang trước | Từ trang cuối sang trang đầu, từ trang đầu về trang cuối; chỉ báo trang cập nhật đúng | P2 | Mọi | Tay | Liên quan ISW-0202 |

## 03. Xung đột với cuộn, cử chỉ khác

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ISW-0301 | Cuộn dọc không kích hoạt vuốt ngang | Danh sách dọc có mục vuốt ngang | 1. Cuộn dọc hơi xéo | Danh sách cuộn; mục không bị lộ nút | P1 | Mọi | Tay | Liên quan ISC-0301 |
| ISW-0302 | Vuốt ngang không làm danh sách cuộn lệch | Danh sách dọc có mục vuốt ngang | 1. Vuốt ngang mục | Danh sách không cuộn dọc theo | P2 | Mọi | Tay | |
| ISW-0303 | Vuốt từ cạnh màn không bị app giành | Màn có vùng vuốt ngang sát mép | 1. Vuốt từ cạnh trái (iOS) / cử chỉ Back (Android) | Cử chỉ hệ thống chạy (quay lại), trừ màn chủ ý chặn | P1 | Android, iOS | Tay-máy thật | Liên quan ISG |
| ISW-0304 | Hướng vuốt điều khiển đúng | Cảnh 3D, bản đồ điều khiển bằng vuốt | 1. Vuốt các hướng | Hướng di chuyển đúng thiết kế, không ngược | P2 | Mọi | Tay | |

## 04. Cách thay thế

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ISW-0401 | Hành động vuốt có nút thay thế | Hành động làm bằng vuốt | 1. Tìm cách khác (nhấn giữ, nút ⋯, vào chi tiết) | Có cách làm bằng chạm | P2 | Mọi | Tay | WCAG 2.5.1 |
| ISW-0402 | Trình đọc màn hình có hành động vuốt | Bật VoiceOver / TalkBack | 1. Mở danh sách hành động của mục | Có các hành động tương ứng | P2 | Android, iOS | Tay-máy thật | Liên quan UAC |
| ISW-0403 | Web: chuột kéo hoặc nút mũi tên chuyển trang | Web, vùng vuốt chuyển trang | 1. Kéo bằng chuột / bấm mũi tên | Chuyển trang được | P2 | Web | Tay | Liên quan IPT |

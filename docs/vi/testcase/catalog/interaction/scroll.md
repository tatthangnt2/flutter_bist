# Cuộn (Scroll)

[English](../../../../testcase/catalog/interaction/scroll.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: ISC · Liên quan: IPT (con trỏ, con lăn), IKB (bàn phím), FPG (tải thêm), PSM (mượt), RRS (khôi phục trạng thái), ULY (bố cục)
Kiểm cuộn nội dung: tới hết nội dung, cuộn quán tính, cuộn lồng nhau, giữ vị trí, làm mới, tải thêm, thanh cuộn.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Cuộn tới hết nội dung |
| 02 | Cuộn nhanh, quán tính, cạnh |
| 03 | Cuộn lồng nhau |
| 04 | Giữ vị trí cuộn |
| 05 | Làm mới, tải thêm |
| 06 | Thanh cuộn, đầu trang ghim, nút về đầu |
| 07 | Cuộn theo cỡ màn, hướng màn |
| 08 | Dữ liệu đổi khi đang đọc: giữ chỗ hay cuộn theo |

## 01. Cuộn tới hết nội dung

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ISC-0101 | Cuộn tới cuối thấy hết nội dung | Nội dung dài hơn màn | 1. Cuộn tới cuối | Thấy hết phần tử cuối; không bị thanh dưới, nút nổi, home bar, bàn phím che | P0 | Mọi | Tay | Liên quan ULY |
| ISC-0102 | Nội dung ngắn hơn màn không cuộn lạ | Nội dung ngắn hơn màn | 1. Kéo lên / xuống | Không cuộn, hoặc chỉ nảy nhẹ theo chuẩn hệ điều hành; không lộ khoảng trống lạ | P3 | Mọi | Tay | |
| ISC-0103 | Cuộn ngang tới hết | Danh sách ngang (thẻ, ảnh, bộ lọc) | 1. Vuốt ngang tới cuối | Thấy hết mục cuối; mục không bị cắt ở mép | P1 | Mọi | Tay | |
| ISC-0104 | Nội dung trong dialog, sheet cuộn được | Dialog / sheet có nội dung dài | 1. Cuộn trong dialog | Cuộn tới hết; nút hành động luôn bấm được | P1 | Mọi | Tay | Liên quan UDG |
| ISC-0105 | Danh sách chọn trong ô chọn cuộn được | Ô chọn có danh sách dài (ngày, tháng, năm) | 1. Mở ô chọn 2. Cuộn | Cuộn được bằng vuốt, con lăn, bàn phím | P1 | Mọi | Tay | |

## 02. Cuộn nhanh, quán tính, cạnh

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ISC-0201 | Vuốt nhanh cuộn quán tính rồi dừng đúng | Danh sách dài | 1. Vuốt nhanh 2. Quan sát | Danh sách trôi rồi chậm dần, dừng tự nhiên; không giật | P2 | Mọi | Tay-máy thật | Liên quan PSM |
| ISC-0202 | Chạm để dừng cuộn quán tính | Danh sách đang trôi | 1. Chạm vào danh sách | Danh sách dừng ngay; không mở mục được chạm | P2 | Android, iOS | Tay | Liên quan ITA-0503 |
| ISC-0203 | Hiệu ứng tới cạnh | Cuộn tới đầu / cuối | 1. Kéo tiếp khi đã tới cạnh | Nảy (iOS) hoặc hiệu ứng kéo giãn / phát sáng (Android) đúng chuẩn; không lộ nền lạ | P3 | Android, iOS | Tay | |
| ISC-0204 | Chạm thanh trạng thái về đầu | iOS, danh sách đã cuộn xa | 1. Chạm thanh trạng thái | Danh sách cuộn về đầu (đúng với thiết kế) | P3 | iOS | Tay-máy thật | Apple HIG |
| ISC-0205 | Cuộn theo trang (lướt từng mục) | Danh sách / ảnh lướt từng trang | 1. Vuốt một lần | Dừng đúng ở trang kế, không dừng giữa hai trang | P2 | Mọi | Tay | |

## 03. Cuộn lồng nhau

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ISC-0301 | Cuộn ngang trong vùng cuộn dọc | Hàng cuộn ngang nằm trong trang cuộn dọc | 1. Vuốt ngang trên hàng 2. Vuốt dọc trên hàng | Vuốt ngang chỉ cuộn hàng; vuốt dọc cuộn trang | P1 | Mọi | Tay | |
| ISC-0302 | Danh sách con hết chỗ cuộn | Danh sách con nằm trong trang cuộn, đã tới cuối | 1. Cuộn tiếp trên danh sách con | Đúng với thiết kế: trang cha cuộn tiếp, hoặc không; dự án chưa ghi lựa chọn thì kết quả là "chưa kiểm" | P2 | Mọi | Tay | |
| ISC-0303 | Trang có đầu co giãn và danh sách | Đầu trang co lại khi cuộn, bên dưới là danh sách / tab | 1. Cuộn lên xuống nhiều lần | Đầu co giãn mượt; danh sách không nhảy vị trí | P2 | Mọi | Tay | |
| ISC-0304 | Bản đồ, ảnh phóng được trong trang cuộn | Thành phần có cử chỉ riêng nằm trong trang cuộn | 1. Kéo trên thành phần 2. Kéo ngoài thành phần | Kéo trên thành phần điều khiển thành phần (đúng thiết kế); kéo ngoài cuộn trang | P2 | Mọi | Tay | Liên quan IPN |
| ISC-0305 | Cuộn đúng vùng khi có hai vùng cuộn cạnh nhau | Màn rộng có hai cột cuộn riêng | 1. Cuộn ở cột trái 2. Cuộn ở cột phải | Chỉ cột đang được thao tác cuộn | P1 | Web, iOS | Tay | Liên quan IPT |

## 04. Giữ vị trí cuộn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ISC-0401 | Quay lại từ chi tiết giữ vị trí | Đã cuộn xa trong danh sách | 1. Mở chi tiết một mục 2. Quay lại | Danh sách ở đúng vị trí cũ | P1 | Mọi | Tay | |
| ISC-0402 | Đổi tab rồi quay lại giữ vị trí | Đã cuộn trong tab A | 1. Sang tab B 2. Về tab A | Tab A giữ vị trí (đúng với thiết kế) | P2 | Mọi | Tay | |
| ISC-0403 | Chạm lại tab đang chọn về đầu | Đã cuộn trong tab đang chọn | 1. Chạm lại tab đó | Cuộn về đầu (đúng với thiết kế) | P3 | Mọi | Tay | |
| ISC-0404 | Dữ liệu cập nhật không làm nhảy vị trí | Đang xem giữa danh sách | 1. Có mục mới thêm vào đầu (làm mới ngầm, thời gian thực) | Mục đang xem đứng yên; có dấu hiệu "có mục mới" | P2 | Mọi | Tay | Liên quan DIT |
| ISC-0405 | Xuống nền, xoay màn giữ vị trí | Đã cuộn xa | 1. Đưa app xuống nền rồi mở lại 2. Xoay màn, rồi xoay về | Cả hai lần đều giữ vị trí (đúng với thiết kế) | P2 | Android, iOS | Tay | Liên quan RRS |

## 05. Làm mới, tải thêm

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ISC-0501 | Kéo xuống để làm mới | Đang ở đầu danh sách | 1. Kéo xuống rồi thả | Có dấu hiệu đang làm mới; dữ liệu mới hiện; dấu hiệu tắt khi xong | P1 | Mọi | Tay | |
| ISC-0502 | Kéo làm mới khi mất mạng | Mất mạng | 1. Kéo làm mới | Báo lỗi rõ, dữ liệu cũ vẫn còn, dấu hiệu tải tắt | P1 | Mọi | Tay | Liên quan RNW |
| ISC-0503 | Tải thêm khi cuộn tới cuối | Danh sách nhiều trang | 1. Cuộn tới cuối | Tự tải thêm, có dấu hiệu tải ở cuối; mục mới nối tiếp, không trùng | P1 | Mọi | Tay | Liên quan FPG |
| ISC-0504 | Cuộn nhanh tới cuối nhiều lần | Danh sách nhiều trang | 1. Vuốt nhanh tới cuối liên tục | Không gọi tải trùng, không trùng mục | P2 | Mọi | Tay | Liên quan IRP |

## 06. Thanh cuộn, đầu trang ghim, nút về đầu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ISC-0601 | Thanh cuộn đúng vị trí, chiều dài | Danh sách dài | 1. Cuộn và quan sát thanh cuộn | Thanh cuộn hiện khi cuộn, vị trí và chiều dài tỉ lệ đúng, nằm sát mép (không lơ lửng) | P3 | Mọi | Tay | |
| ISC-0602 | Kéo thanh cuộn | Web / máy tính, danh sách dài | 1. Kéo thanh cuộn | Danh sách cuộn theo | P2 | Web | Tay | |
| ISC-0603 | Đầu trang ghim khi cuộn | Màn có đầu trang / tab ghim | 1. Cuộn xuống | Đầu ghim ở trên, không che nội dung đầu tiên khi về đầu; đổi nền khi có nội dung bên dưới (đúng thiết kế) | P2 | Mọi | Tay | |
| ISC-0604 | Nút về đầu trang | Màn có nút "về đầu" khi cuộn xa | 1. Cuộn xa 2. Bấm nút | Nút hiện khi cuộn xa, bấm thì về đầu, nút ẩn khi ở đầu | P3 | Mọi | Tay | |

## 07. Cuộn theo cỡ màn, hướng màn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ISC-0701 | Màn nhỏ vẫn cuộn tới mọi nút | Màn nhỏ nhất hỗ trợ / cửa sổ web thu nhỏ | 1. Mở màn 2. Cuộn | Mọi nút, tab bấm được; vùng không cuộn được không chứa nội dung bị khuất | P1 | Mọi | Tay | Liên quan CSZ |
| ISC-0702 | Xoay ngang vẫn cuộn được | Điện thoại xoay ngang | 1. Xoay ngang 2. Cuộn | Cuộn tới mọi nút | P1 | Android, iOS | Tay | Liên quan COR |
| ISC-0703 | Chữ hệ thống phóng to vẫn cuộn tới hết | Cỡ chữ hệ thống lớn nhất | 1. Mở màn 2. Cuộn | Nội dung dài ra vẫn cuộn tới hết, không bị cắt | P1 | Mọi | Tay | Liên quan UAC, CSY |

## 08. Dữ liệu đổi khi đang đọc: giữ chỗ hay cuộn theo

**Quy tắc chung:** dữ liệu tự đổi (mục mới, ảnh tải xong, mục bị xoá) thì chỗ đang đọc đứng yên.

**Ngoại lệ, có cuộn:** màn chat đang ở cuối; người dùng tự gửi tin; người dùng tự đổi bộ lọc, sắp xếp, từ khoá.

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ISC-0801 | Chat đang ở cuối thì cuộn theo tin mới | Màn chat, đang ở tin cuối | 1. Nhận 3 tin liên tiếp | Danh sách tự cuộn, luôn thấy tin mới nhất | P1 | Mọi | Tay, Widget | Ngoại lệ; liên quan IKB-1206 |
| ISC-0802 | Chat đang đọc tin cũ thì không cuộn theo tin mới | Màn chat, đã kéo lên đọc tin cũ | 1. Nhận tin mới | Chỗ đang đọc đứng yên; có dấu hiệu tin mới, chạm vào thì tới tin mới | P1 | Mọi | Tay, Widget | Giáp ngoại lệ; liên quan ISC-0404 |
| ISC-0803 | Tự gửi tin khi đang đọc tin cũ | Màn chat, đã kéo lên đọc tin cũ | 1. Gõ và gửi một tin | Cuộn tới tin vừa gửi | P1 | Mọi | Tay, Widget | Ngoại lệ |
| ISC-0804 | Tải thêm ở phía trên giữ chỗ đang đọc | Danh sách tải thêm khi kéo lên đầu (tin cũ) | 1. Kéo lên đầu, chờ tải thêm | Mục đang xem đứng yên, mục cũ nối vào phía trên | P1 | Mọi | Tay, Widget | Quy tắc chung |
| ISC-0805 | Ảnh phía trên tải xong không đẩy chỗ đang đọc | Danh sách có ảnh, mạng chậm | 1. Cuộn qua vùng ảnh chưa tải xong 2. Chờ ảnh tải xong | Mục đang xem đứng yên | P2 | Mọi | Tay | Quy tắc chung; liên quan ULY-0104 |
| ISC-0806 | Xoá, ẩn một mục giữ chỗ đang đọc | Đang ở giữa danh sách dài | 1. Xoá hoặc ẩn một mục | Mục đó mất; danh sách không nhảy về đầu | P1 | Mọi | Tay | Quy tắc chung; liên quan FDL-0103 |
| ISC-0807 | Đổi bộ lọc, sắp xếp, từ khoá thì về đầu danh sách | Đã cuộn sâu | 1. Đổi bộ lọc, cách sắp xếp hoặc từ khoá | Danh sách mới hiện từ mục đầu | P2 | Mọi | Tay, Widget | Ngoại lệ; liên quan FPG-0303 |

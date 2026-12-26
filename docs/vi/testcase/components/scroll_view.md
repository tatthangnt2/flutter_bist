# Scroll view: vùng nội dung cuộn được

[English](../../../testcase/components/scroll_view.md) · *Tiếng Việt*

Dùng khi: màn có nội dung dài hơn màn hình (chi tiết, biểu mẫu, điều khoản); bản đổi cấu trúc cuộn, thêm đầu trang co giãn, thêm vùng cuộn lồng nhau. Danh sách nhiều mục thì chạy [List](list.md).

Nền tảng: Android, iOS, Web · Cần máy thật: các ca ghi "Tay-máy thật" (cuộn quán tính, chạm thanh trạng thái, home bar, cuộn trên máy yếu, trình đọc màn hình)

Tương ứng: Flutter `SingleChildScrollView`, `CustomScrollView`, `NestedScrollView`; web vùng có `overflow: auto`. Dự án dùng bộ này thì ghi thêm `Lớp:` và `Tệp code:` của vùng cuộn dùng chung trong dự án.

Bộ này chỉ gồm ca chung cho mọi vùng cuộn dọc. Mỗi dòng dẫn tới cụm chứa ca trong kho; lấy đúng dòng ca theo mã, không chép nội dung ca sang đây.

## Thiết kế cần ghi trước khi kiểm

Ghi các điểm dưới đây trước khi kiểm; ca ghi "đúng với thiết kế" thì đối chiếu với các điểm này.

- Hướng cuộn: <dọc | ngang | cả hai>
- Phần cố định khi cuộn: <đầu trang | thanh dưới | nút nổi | không>
- Hiệu ứng ở cạnh: <nảy | kéo giãn | không>
- Kéo để làm mới: <có | không>
- Vùng cuộn con hết chỗ cuộn: <trang cha cuộn tiếp | dừng> (ISC-0302, IPT-0105)

## 1. Cuộn tới hết nội dung

- [ISC-0101. Cuộn tới cuối thấy hết nội dung](../catalog/interaction/scroll.md#01-cuộn-tới-hết-nội-dung): P0, chạy cho mọi màn cuộn được
- [ISC-0102. Nội dung ngắn hơn màn không cuộn lạ](../catalog/interaction/scroll.md#01-cuộn-tới-hết-nội-dung): nội dung có lúc ngắn
- [ISC-0701. Màn nhỏ vẫn cuộn tới mọi nút](../catalog/interaction/scroll.md#07-cuộn-theo-cỡ-màn-hướng-màn): theo "Phần cố định khi cuộn" ở trên
- [ISC-0702. Xoay ngang vẫn cuộn được](../catalog/interaction/scroll.md#07-cuộn-theo-cỡ-màn-hướng-màn)
- [ISC-0703. Chữ hệ thống phóng to vẫn cuộn tới hết](../catalog/interaction/scroll.md#07-cuộn-theo-cỡ-màn-hướng-màn)
- [ULY-0202. Không bị home bar, thanh điều hướng che](../catalog/ui/layout.md#02-vùng-an-toàn-thanh-hệ-thống)
- [ULY-0302. Nút nổi không che thông tin](../catalog/ui/layout.md#03-chồng-lấp-che-khuất-tràn): màn có nút nổi

## 2. Cảm giác cuộn

- [ISC-0201. Vuốt nhanh cuộn quán tính rồi dừng đúng](../catalog/interaction/scroll.md#02-cuộn-nhanh-quán-tính-cạnh)
- [ISC-0202. Chạm để dừng cuộn quán tính](../catalog/interaction/scroll.md#02-cuộn-nhanh-quán-tính-cạnh)
- [ISC-0203. Hiệu ứng tới cạnh](../catalog/interaction/scroll.md#02-cuộn-nhanh-quán-tính-cạnh): theo "Hiệu ứng ở cạnh" ở trên
- [ISC-0204. Chạm thanh trạng thái về đầu](../catalog/interaction/scroll.md#02-cuộn-nhanh-quán-tính-cạnh)
- [ITA-0303. Chạm rồi cuộn thì không kích hoạt](../catalog/interaction/tap.md#03-huỷ-chạm): đặt tay lên nút rồi cuộn
- [PSM-0102. Cuộn trên máy yếu](../catalog/performance/smoothness.md#01-cuộn): Android

## 3. Vùng cuộn lồng nhau, phần ghim

- [ISC-0301. Cuộn ngang trong vùng cuộn dọc](../catalog/interaction/scroll.md#03-cuộn-lồng-nhau): trang có hàng cuộn ngang
- [ISC-0302. Danh sách con hết chỗ cuộn](../catalog/interaction/scroll.md#03-cuộn-lồng-nhau): trang có danh sách con cuộn riêng; theo "Vùng cuộn con hết chỗ cuộn" ở trên
- [ISC-0304. Bản đồ, ảnh phóng được trong trang cuộn](../catalog/interaction/scroll.md#03-cuộn-lồng-nhau): trang có bản đồ, ảnh phóng được
- [ISC-0603. Đầu trang ghim khi cuộn](../catalog/interaction/scroll.md#06-thanh-cuộn-đầu-trang-ghim-nút-về-đầu): trang có phần ghim

## 4. Giữ vị trí

- [ISC-0401. Quay lại từ chi tiết giữ vị trí](../catalog/interaction/scroll.md#04-giữ-vị-trí-cuộn)
- [ISC-0405. Xuống nền, xoay màn giữ vị trí](../catalog/interaction/scroll.md#04-giữ-vị-trí-cuộn)
- [ULY-0104. Bố cục không nhảy khi tải xong](../catalog/ui/layout.md#01-đúng-thiết-kế-thẳng-hàng): ảnh, dữ liệu tải xong không đẩy chỗ đang đọc

## 5. Khi đang gõ

- [IKB-0401. Ô đang gõ không bị bàn phím che](../catalog/interaction/keyboard.md#04-cuộn-khi-đang-gõ): P0, vùng cuộn có ô nhập
- [IKB-0402. Kéo danh sách khi đang gõ](../catalog/interaction/keyboard.md#04-cuộn-khi-đang-gõ)
- [IKB-0403. Cuộn tới nút cuối khi bàn phím mở](../catalog/interaction/keyboard.md#04-cuộn-khi-đang-gõ): vùng cuộn có ô nhập

## 6. Chuột, bàn phím, trình đọc màn hình

- [IPT-0101. Con lăn cuộn đúng vùng dưới con trỏ](../catalog/interaction/pointer.md#01-con-lăn-bàn-di-cuộn): web
- [IPT-0102. Cuộn đúng khi màn phóng to](../catalog/interaction/pointer.md#01-con-lăn-bàn-di-cuộn): web
- [IPT-0105. Lăn chuột khi danh sách con đã hết chỗ cuộn](../catalog/interaction/pointer.md#01-con-lăn-bàn-di-cuộn): web; theo "Vùng cuộn con hết chỗ cuộn" ở trên
- [ISC-0601. Thanh cuộn đúng vị trí, chiều dài](../catalog/interaction/scroll.md#06-thanh-cuộn-đầu-trang-ghim-nút-về-đầu)
- [ISC-0602. Kéo thanh cuộn](../catalog/interaction/scroll.md#06-thanh-cuộn-đầu-trang-ghim-nút-về-đầu): web
- [UAC-0201. Thứ tự đọc hợp lý](../catalog/ui/accessibility.md#02-trình-đọc-màn-hình-thứ-tự-thông-báo-thao-tác): đọc được cả phần chưa cuộn tới

## Ca riêng

Chưa có. Mọi ca cần đều đã có trong kho; ca thiếu thì thêm vào tệp nhóm nhỏ trong `catalog/` trước (cấp mã mới) rồi dẫn link ở trên.

## Không áp dụng

- Tải thêm, phân trang, mục trùng (ISC-0503, ISC-0504, FPG, DDU): thuộc về [List](list.md).
- Nút, ô nhập nằm trong vùng cuộn: chạy bộ của thành phần đó.
- Chức năng (F), Dữ liệu (D), Bảo mật (S): vùng cuộn không có hành vi riêng.
- Ổn định và phục hồi (R): vào nền, xoay màn đã có ở ISC-0405.
- Tương thích (C): không có ca riêng; chạy lại theo mục "Chạy lại trên ma trận máy" của các tệp Tương thích.

## Ghi chú cho biến thể

Ca chỉ đúng với một biến thể. Chưa tạo tệp biến thể; khi tạo thì biến thể kế thừa bộ này rồi thêm hoặc bỏ ca.

- Cuộn ngang (dải thẻ, bộ lọc): thêm ISC-0103, IPT-0103 (web), IPT-0201 (web), ISW-0303.
- Lướt từng trang (`PageView`): thêm ISC-0205, ISW-0201, ISW-0202, ISW-0204, ISW-0403 (web); dải lặp vòng thì thay ISW-0202 bằng ISW-0205.
- Đầu trang co giãn (`SliverAppBar`, `NestedScrollView`): thêm ISC-0303; có ô nhập thì thêm IKB-0409.
- Kéo để làm mới: thêm ISC-0501, ISC-0502.
- Vùng cuộn trong dialog, sheet: thêm ISC-0104, UDG-0403.
- Hai vùng cuộn cạnh nhau (màn rộng): thêm ISC-0305.
- Nút về đầu trang: thêm ISC-0604.

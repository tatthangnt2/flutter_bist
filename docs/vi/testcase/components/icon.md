# Icon: biểu tượng trên màn

[English](../../../testcase/components/icon.md) · *Tiếng Việt*

Dùng khi: màn có biểu tượng (trên nút, cạnh chữ, trạng thái, thanh tab); bản đổi bộ biểu tượng, đổi màu, thêm chế độ tối.

Nền tảng: Android, iOS, Web · Cần máy thật: các ca ghi "Tay-máy thật" (trình đọc màn hình)

Tương ứng: Flutter `Icon`, `ImageIcon`; web `<svg>`, phông biểu tượng. Dự án dùng bộ này thì ghi thêm `Lớp:` và `Tệp code:` của biểu tượng dùng chung trong dự án.

Bộ này chỉ gồm ca chung cho mọi biểu tượng. Mỗi dòng dẫn tới cụm chứa ca trong kho; lấy đúng dòng ca theo mã, không chép nội dung ca sang đây.

## Thiết kế cần ghi trước khi kiểm

Ghi các điểm dưới đây trước khi kiểm; ca ghi "đúng với thiết kế" thì đối chiếu với các điểm này.

- Bộ biểu tượng: <Material Symbols | SF Symbols | bộ riêng của dự án>
- Kiểu, độ đậm: <nét | đặc | …>; khi được chọn: <đổi sang đặc | đổi màu>
- Cỡ: <16 | 20 | 24 | …>
- Ý nghĩa: <mang thông tin, cần đọc | trang trí>
- Có huy hiệu: <số | chấm | không>

## 1. Hiển thị đúng

- [UIC-0401. Biểu tượng đúng thiết kế](../catalog/ui/image_icon.md#04-biểu-tượng): theo "Cỡ", "Kiểu, độ đậm" ở trên
- [UIC-0402. Biểu tượng nhất quán](../catalog/ui/image_icon.md#04-biểu-tượng): so với các màn khác dùng cùng biểu tượng
- [UIC-0403. Biểu tượng không bị che, không chồng](../catalog/ui/image_icon.md#04-biểu-tượng): biểu tượng nằm trên ảnh hoặc cạnh chữ dài
- [ULY-0102. Thành phần cùng hàng thẳng hàng](../catalog/ui/layout.md#01-đúng-thiết-kế-thẳng-hàng): biểu tượng đứng cùng hàng với chữ
- [USZ-0204. Khoảng cách chữ với biểu tượng, chữ với viền](../catalog/ui/size_spacing.md#02-khoảng-cách-lề): biểu tượng đứng cạnh chữ

## 2. Màu, chế độ màn

- [UCO-0102. Màu đúng vai trò](../catalog/ui/color.md#01-màu-đúng-thiết-kế-đúng-vai-trò): biểu tượng cảnh báo, thành công, nguy hiểm
- [UIC-0501. Ảnh, biểu tượng ở chế độ tối](../catalog/ui/image_icon.md#05-theo-chế-độ-hiển-thị-và-khả-năng-tiếp-cận)
- [UIC-0504. Biểu tượng đủ tương phản](../catalog/ui/image_icon.md#05-theo-chế-độ-hiển-thị-và-khả-năng-tiếp-cận): biểu tượng mang thông tin
- [UAC-0403. Không chỉ dùng màu để báo](../catalog/ui/accessibility.md#04-màu-tương-phản): biểu tượng chỉ khác nhau ở màu

## 3. Trình đọc màn hình

- [UIC-0503. Ảnh có chữ thay thế, ảnh trang trí bị bỏ qua](../catalog/ui/image_icon.md#05-theo-chế-độ-hiển-thị-và-khả-năng-tiếp-cận): theo "Ý nghĩa" ở trên: mang thông tin thì có mô tả, trang trí thì bị bỏ qua
- [UMN-0204. Thông tin quan trọng không chỉ nằm trong tooltip](../catalog/ui/menu_tooltip.md#02-tooltip): nghĩa của biểu tượng chỉ giải thích trong tooltip

## 4. Cỡ chữ, mật độ màn

- [USZ-0302. Kích thước theo cỡ chữ hệ thống](../catalog/ui/size_spacing.md#03-kích-thước-khi-nội-dung-đổi): biểu tượng nằm trong dòng chữ
- [CDP-0101. Màn mật độ thấp](../catalog/compatibility/density.md#01-mật-độ-điểm-ảnh): nhất là biểu tượng dạng ảnh, không phải dạng nét vẽ

## Ca riêng

Chưa có. Mọi ca cần đều đã có trong kho; ca thiếu thì thêm vào tệp nhóm nhỏ trong `catalog/` trước (cấp mã mới) rồi dẫn link ở trên.

## Không áp dụng

- Chạm, vùng chạm, nhãn của nút chỉ có biểu tượng (ITA, UIC-0502): thuộc về [Button](button.md).
- Đang tải, lỗi tải (ULD, UIC-02): biểu tượng có sẵn trong app; biểu tượng tải từ mạng thì chạy thêm [Image](image.md).
- Chức năng (F), Dữ liệu (D), Hiệu năng (P), Bảo mật (S), Ổn định và phục hồi (R): biểu tượng không có hành vi riêng.
- Tương thích (C): ngoài CDP-0101, chạy lại theo mục "Chạy lại trên ma trận máy" của các tệp Tương thích.

## Ghi chú cho biến thể

Ca chỉ đúng với một biến thể. Chưa tạo tệp biến thể; khi tạo thì biến thể kế thừa bộ này rồi thêm hoặc bỏ ca.

- Biểu tượng có huy hiệu số, chấm: thêm UIC-0405, DIT-0102.
- Biểu tượng có hướng (mũi tên, quay lại) ở app viết từ phải sang trái: thêm UIC-0404.
- Biểu tượng đổi theo trạng thái (tim, dấu trang, tab đang chọn): thêm UST-0301, UST-0303, UAC-0103.
- Biểu tượng có tooltip: thêm UMN-0201, UMN-0202, UMN-0203; web thêm IPT-0303.
- Biểu tượng chuyển động: thêm UAN-0202, UAC-0601, UAC-0602.

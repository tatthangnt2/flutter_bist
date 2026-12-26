# Slider: thanh trượt chọn giá trị trong khoảng

[English](../../../testcase/components/slider.md) · *Tiếng Việt*

Dùng khi: màn có thanh trượt (âm lượng, độ sáng, khoảng giá, tiến trình phát); bản đổi thanh trượt dùng chung.

Nền tảng: Android, iOS, Web · Cần máy thật: các ca ghi "Tay-máy thật" (núm đi theo tay, cử chỉ quay lại của hệ thống, trình đọc màn hình)

Tương ứng: Flutter `Slider`, `RangeSlider`, `CupertinoSlider`; web `<input type="range">`. Dự án dùng bộ này thì ghi thêm `Lớp:` và `Tệp code:` của thanh trượt dùng chung trong dự án.

Bộ này chỉ gồm ca chung cho mọi thanh trượt một núm. Mỗi dòng dẫn tới cụm chứa ca trong kho; lấy đúng dòng ca theo mã, không chép nội dung ca sang đây.

## Thiết kế cần ghi trước khi kiểm

Ghi các điểm dưới đây trước khi kiểm; ca ghi "đúng với thiết kế" thì đối chiếu với các điểm này.

- Khoảng giá trị: <min … max>
- Bước: <… | liên tục>
- Giá trị mặc định: <…>
- Chạm vào thanh: <nhảy tới chỗ chạm | không>
- Hiện giá trị: <nhãn trên núm | chữ bên cạnh | không>
- Lúc áp dụng: <khi đang kéo | khi thả tay | khi bấm Lưu>

## 1. Kéo, chạm

- [IIP-0604. Kéo thanh trượt](../catalog/interaction/input.md#06-công-tắc-ô-đánh-dấu-nút-chọn-thanh-trượt): chạy cho mọi thanh trượt; theo "Bước", "Chạm vào thanh", "Hiện giá trị" ở trên
- [IIP-0605. Thanh trượt ở hai đầu](../catalog/interaction/input.md#06-công-tắc-ô-đánh-dấu-nút-chọn-thanh-trượt): theo "Khoảng giá trị" ở trên
- [ITA-0201. Vùng chạm đủ lớn](../catalog/interaction/tap.md#02-vùng-chạm): núm kéo
- [ISC-0304. Bản đồ, ảnh phóng được trong trang cuộn](../catalog/interaction/scroll.md#03-cuộn-lồng-nhau): thanh trượt trong trang cuộn
- [ISW-0303. Vuốt từ cạnh màn không bị app giành](../catalog/interaction/swipe.md#03-xung-đột-với-cuộn-cử-chỉ-khác): thanh kéo dài tới sát cạnh màn
- [PRS-0103. Phát / dừng, bật / tắt phản hồi ngay](../catalog/performance/response.md#01-độ-trễ-thao-tác): núm đi theo tay, không trễ

## 2. Giá trị

- [FIN-0201. Giá trị mặc định đúng](../catalog/function/init.md#02-giá-trị-mặc-định-lần-đầu): theo "Giá trị mặc định" ở trên
- [DBV-0201. Đúng min, max](../catalog/data/boundary.md#02-số)
- [DCV-0103. Làm tròn nhất quán](../catalog/data/conversion.md#01-đơn-vị-tiền-làm-tròn): giá trị có số thập phân
- [UST-0403. Giữ trạng thái khi quay lại màn](../catalog/ui/state.md#04-đổi-và-giữ-trạng-thái): theo "Lúc áp dụng" ở trên

## 3. Trạng thái hiển thị

- [UST-0101. Trạng thái thường đúng thiết kế](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị)
- [UST-0201. Vô hiệu nhìn rõ là vô hiệu](../catalog/ui/state.md#02-vô-hiệu): thanh có lúc bị vô hiệu
- [ITA-0501. Chạm phần tử vô hiệu](../catalog/interaction/tap.md#05-chạm-khi-phần-tử-không-sẵn-sàng): thanh có lúc bị vô hiệu
- [UAC-0402. Tương phản thành phần không phải chữ](../catalog/ui/accessibility.md#04-màu-tương-phản): núm, phần đã kéo, phần chưa kéo
- [UST-0501. Mọi trạng thái ở chế độ tối](../catalog/ui/state.md#05-trạng-thái-theo-chế-độ-hiển-thị)
- [UAC-0301. Cỡ chữ hệ thống lớn nhất](../catalog/ui/accessibility.md#03-cỡ-chữ-phóng-to-dàn-lại-nội-dung): nhãn giá trị không bị cắt

## 4. Cách thay thế, trình đọc màn hình, bàn phím

- [UAC-0502. Cử chỉ phức tạp có cách thay thế](../catalog/ui/accessibility.md#05-vùng-chạm-cử-chỉ-bàn-phím): có nút + / − hoặc ô nhập số
- [UAC-0101. Mọi phần tử bấm được có tên đọc được](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái): đọc tên của thanh
- [IIP-0606. Đổi giá trị bằng trình đọc màn hình, bàn phím](../catalog/interaction/input.md#06-công-tắc-ô-đánh-dấu-nút-chọn-thanh-trượt): đọc giá trị mới sau mỗi lần đổi
- [IFC-0102. Focus nhìn thấy được khi dùng bàn phím](../catalog/interaction/focus.md#01-nhận-focus-dấu-hiệu-focus)
- [IHW-0304. Phím mũi tên trong danh sách, ô chọn, thanh trượt](../catalog/interaction/hardware_key.md#03-bàn-phím-rời)
- [UST-0103. Trạng thái hover](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị)

## Ca riêng

Chưa có. Mọi ca cần đều đã có trong kho; ca thiếu thì thêm vào tệp nhóm nhỏ trong `catalog/` trước (cấp mã mới) rồi dẫn link ở trên.

## Không áp dụng

- Nhấn giữ, chạm hai lần (ILP, IDB): thanh trượt chỉ nhận kéo và chạm.
- Chọn một trong vài mức có tên (Nhỏ, Vừa, Lớn): dùng [Radio](radio.md) nếu hiện thành nút.
- Chức năng (F): ngoài giá trị mặc định, kết quả lọc hoặc áp dụng giá trị kiểm ở workflow.
- Ổn định và phục hồi (R), Bảo mật (S): không có ca riêng cho thanh trượt.
- Tương thích (C): không có ca riêng; chạy lại theo mục "Chạy lại trên ma trận máy" của các tệp Tương thích.

## Ghi chú cho biến thể

Ca chỉ đúng với một biến thể. Chưa tạo tệp biến thể; khi tạo thì biến thể kế thừa bộ này rồi thêm hoặc bỏ ca.

- Thanh hai núm (khoảng giá, khoảng tuổi): thêm IDR-0201, IDR-0202, FFL-0105.
- Tiến trình phát nhạc, video: thêm IDR-0204, RAU-0303.
- Âm lượng: thêm IHW-0201, RAU-0301.
- Cài đặt lưu lại (cỡ chữ, độ sáng): thêm FST-0101 (áp dụng ngay) hoặc FST-0105 (có nút Lưu), FST-0201.

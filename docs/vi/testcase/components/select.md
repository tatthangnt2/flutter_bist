# Select: ô chọn giá trị từ danh sách thả xuống

[English](../../../testcase/components/select.md) · *Tiếng Việt*

Dùng khi: màn có ô chọn (tỉnh thành, danh mục, trạng thái, người phụ trách); bản đổi ô chọn dùng chung hoặc đổi nguồn danh sách.

Nền tảng: Android, iOS, Web · Cần máy thật: các ca ghi "Tay-máy thật" (trình đọc màn hình)

Tương ứng: Flutter `DropdownButton`, `DropdownMenu`, `PopupMenuButton`; web `<select>`, `role="combobox"`. Dự án dùng bộ này thì ghi thêm `Lớp:` và `Tệp code:` của ô chọn dùng chung trong dự án.

Bộ này chỉ gồm ca chung cho mọi ô chọn một giá trị. Mỗi dòng dẫn tới cụm chứa ca trong kho; lấy đúng dòng ca theo mã, không chép nội dung ca sang đây.

## Thiết kế cần ghi trước khi kiểm

Ghi các điểm dưới đây trước khi kiểm; ca ghi "đúng với thiết kế" thì đối chiếu với các điểm này.

- Danh sách mở ở: <ngay dưới ô | bottom sheet | màn riêng>
- Nguồn danh sách: <cố định | tải từ máy chủ>
- Giá trị khi chưa chọn: <chữ gợi ý … | "Tất cả" | mục đầu>
- Có ô tìm: <có, có / không phân biệt dấu | không>
- Bỏ chọn được: <có | không>
- Bắt buộc chọn: <có, báo lỗi ở … | không>
- Mục đã ngừng dùng: <ẩn | hiện mờ | vẫn hiện nếu đang được chọn>

## 1. Mở, đóng danh sách

- [ITA-0101. Chạm một lần kích hoạt đúng hành động](../catalog/interaction/tap.md#01-kích-hoạt-và-phản-hồi): P0, chạm bất kỳ chỗ nào trên ô
- [IIP-0502. Danh sách mở đúng chỗ, không tràn màn](../catalog/interaction/input.md#05-danh-sách-chọn-chọn-nhiều): ô ở gần đáy, gần mép màn
- [IRP-0403. Mở / đóng menu, sheet liên tục](../catalog/interaction/rapid_repeat.md#04-bật--tắt-nhanh)
- [UMN-0105. Đóng menu không chạy gì](../catalog/ui/menu_tooltip.md#01-menu): đóng danh sách thì giá trị cũ còn nguyên
- [IKB-0205. Chạm vào nút, ảnh ngoài ô](../catalog/interaction/keyboard.md#02-đóng-bằng-thao-tác-cơ-bản): chạm ô chọn khi đang gõ ở ô khác
- [IFC-0303. Esc đóng dialog, menu](../catalog/interaction/focus.md#03-mở-đóng-lớp): web

## 2. Chọn giá trị

- [IIP-0501. Chọn một giá trị trong danh sách](../catalog/interaction/input.md#05-danh-sách-chọn-chọn-nhiều): chạy cho mọi ô chọn trên màn
- [IIP-0506. Danh sách chọn dài cuộn được](../catalog/interaction/input.md#05-danh-sách-chọn-chọn-nhiều)
- [IPT-0104. Con lăn trong danh sách chọn, bảng nhỏ](../catalog/interaction/pointer.md#01-con-lăn-bàn-di-cuộn): web
- [IIP-0503. Tìm trong danh sách chọn](../catalog/interaction/input.md#05-danh-sách-chọn-chọn-nhiều): ô có ô tìm
- [DLG-0103. Danh sách chọn rất nhiều giá trị](../catalog/data/large_data.md#01-danh-sách-rất-dài): danh sách dài
- [IIP-0505. Bỏ chọn về trống (nếu cho phép)](../catalog/interaction/input.md#05-danh-sách-chọn-chọn-nhiều): theo "Bỏ chọn được" ở trên
- [UST-0302. Chỉ một mục chọn khi chọn một](../catalog/ui/state.md#03-chọn-bật--tắt)

## 3. Giá trị

- [FIN-0201. Giá trị mặc định đúng](../catalog/function/init.md#02-giá-trị-mặc-định-lần-đầu): theo "Giá trị khi chưa chọn" ở trên
- [DNL-0101. Trường bắt buộc để trống](../catalog/data/empty_null.md#01-ô-nhập-rỗng-chỉ-khoảng-trắng): P0, ô bắt buộc chọn
- [DNL-0301. Danh sách rỗng](../catalog/data/empty_null.md#03-danh-sách-đối-tượng-rỗng): danh sách không có mục nào
- [UST-0303. Trạng thái bật / tắt khớp dữ liệu](../catalog/ui/state.md#03-chọn-bật--tắt)

## 4. Trạng thái hiển thị

- [UST-0101. Trạng thái thường đúng thiết kế](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị)
- [UTX-0201. Chữ dài xuống dòng hoặc cắt "…"](../catalog/ui/text_content.md#02-chữ-dài-xuống-dòng-cắt-tràn): tên mục dài, cả trong ô và trong danh sách
- [UST-0301. Trạng thái chọn khác rõ chưa chọn](../catalog/ui/state.md#03-chọn-bật--tắt): mục đang chọn khi mở lại danh sách
- [IIP-0802. Ô vô hiệu không tương tác](../catalog/interaction/input.md#08-ô-ở-trạng-thái-đặc-biệt): ô có lúc bị vô hiệu
- [UST-0105. Trạng thái lỗi](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị)
- [UMN-0103. Mục vô hiệu nhìn rõ](../catalog/ui/menu_tooltip.md#01-menu): danh sách có mục vô hiệu; theo "Mục đã ngừng dùng" ở trên
- [UAC-0402. Tương phản thành phần không phải chữ](../catalog/ui/accessibility.md#04-màu-tương-phản): viền ô, mũi tên
- [UST-0501. Mọi trạng thái ở chế độ tối](../catalog/ui/state.md#05-trạng-thái-theo-chế-độ-hiển-thị): cả ô và danh sách
- [UAC-0301. Cỡ chữ hệ thống lớn nhất](../catalog/ui/accessibility.md#03-cỡ-chữ-phóng-to-dàn-lại-nội-dung)

## 5. Trình đọc màn hình

- [UAC-0101. Mọi phần tử bấm được có tên đọc được](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái): đọc nhãn ô và giá trị đang chọn
- [UAC-0102. Đọc đúng vai trò](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái)
- [UAC-0103. Đọc trạng thái](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái): mục đang chọn trong danh sách
- [UAC-0202. Không đọc phần tử bị che / ẩn](../catalog/ui/accessibility.md#02-trình-đọc-màn-hình-thứ-tự-thông-báo-thao-tác): khi danh sách đang mở

## 6. Bàn phím rời, chuột (web, máy tính bảng)

- [IFC-0102. Focus nhìn thấy được khi dùng bàn phím](../catalog/interaction/focus.md#01-nhận-focus-dấu-hiệu-focus)
- [IFC-0205. Mọi phần tử bấm được đều tới được bằng bàn phím](../catalog/interaction/focus.md#02-thứ-tự-chuyển-focus)
- [IHW-0302. Enter / Space kích hoạt](../catalog/interaction/hardware_key.md#03-bàn-phím-rời): mở danh sách, chọn mục
- [IHW-0304. Phím mũi tên trong danh sách, ô chọn, thanh trượt](../catalog/interaction/hardware_key.md#03-bàn-phím-rời)
- [UST-0103. Trạng thái hover](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị)

## Ca riêng

Chưa có. Mọi ca cần đều đã có trong kho; ca thiếu thì thêm vào tệp nhóm nhỏ trong `catalog/` trước (cấp mã mới) rồi dẫn link ở trên.

## Không áp dụng

- Chữ gõ tự do: thuộc về [Input](input.md); ô vừa gõ vừa chọn ghi ở biến thể.
- Menu hành động (Sửa, Xoá): không phải chọn giá trị, dùng các ca UMN-01 trực tiếp.
- Chức năng (F): kết quả lọc, lưu theo giá trị đã chọn (FFL, FCR) kiểm ở workflow.
- Ổn định và phục hồi (R), Bảo mật (S): không có ca riêng cho ô chọn; danh sách theo quyền (SAZ-0102) kiểm ở workflow.
- Tương thích (C): không có ca riêng; chạy lại theo mục "Chạy lại trên ma trận máy" của các tệp Tương thích.

## Ghi chú cho biến thể

Ca chỉ đúng với một biến thể. Chưa tạo tệp biến thể; khi tạo thì biến thể kế thừa bộ này rồi thêm hoặc bỏ ca.

- Có lối "Thêm mới": thêm FCR-0108.
- Danh sách tải từ máy chủ: thêm ULD-0101, ULD-0401, UER-0203, RNW-0101.
- Chọn nhiều giá trị: thêm IIP-0504, IIP-0507, DBV-0301, DBV-0302; bỏ UST-0302.
- Ô phụ thuộc nhau (tỉnh rồi tới xã): thêm DVL-0404.
- Vừa gõ vừa chọn: thêm IIP-0704, IRP-0303, DVL-0205 và chạy [Keyboard](keyboard.md).
- Danh sách mở trong bottom sheet: chạy thêm [Dialog](dialog.md), nhất là UDG-0403.
- Chọn ngày giờ bằng bánh xe: thêm ISC-0105, IIP-0402.

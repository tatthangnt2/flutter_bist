# Dialog: hộp thoại và bottom sheet hiện đè lên màn

[English](../../../testcase/components/dialog.md) · *Tiếng Việt*

Dùng khi: màn có hộp xác nhận, hộp thông báo, hộp có ô nhập hoặc bottom sheet; bản đổi dialog dùng chung, đổi cách mở và đóng.

Nền tảng: Android, iOS, Web · Cần máy thật: các ca ghi "Tay-máy thật" (trình đọc màn hình; home bar ở biến thể bottom sheet)

Tương ứng: Flutter `AlertDialog`, `SimpleDialog`, `showModalBottomSheet`, `CupertinoAlertDialog`; web `<dialog>`, `role="dialog"`. Dự án dùng bộ này thì ghi thêm `Lớp:` và `Tệp code:` của dialog dùng chung trong dự án.

Bộ này chỉ gồm ca chung cho mọi hộp thoại chặn màn phía sau. Mỗi dòng dẫn tới cụm chứa ca trong kho; lấy đúng dòng ca theo mã, không chép nội dung ca sang đây.

## Thiết kế cần ghi trước khi kiểm

Ghi các điểm dưới đây trước khi kiểm; ca ghi "đúng với thiết kế" thì đối chiếu với các điểm này.

- Loại: <thông báo | xác nhận | có ô nhập | danh sách chọn | bottom sheet>
- Chạm ra ngoài: <đóng | không đóng>
- Nút Back, phím Esc: <đóng | không đóng>
- Thứ tự nút, nút chính: <Huỷ trước | Huỷ sau>; nút nguy hiểm: <màu …>
- Đang xử lý sau khi bấm nút: <vòng quay trong nút | khoá nút>; dialog giữ nguyên tới khi có kết quả (UDG-0704)
- Xử lý lỗi: báo trong dialog, dialog còn mở (UDG-0705); chỗ báo: <dưới ô nhập | đầu dialog>
- Đóng khi đã nhập dở: luôn hỏi trước (UDG-0703); lựa chọn: <Bỏ, Ở lại | Bỏ, Lưu nháp, Ở lại>

## 1. Mở

- [UDG-0101. Mở đúng lớp, đúng nội dung](../catalog/ui/dialog_popup.md#01-mở)
- [UDG-0102. Không mở chồng hai lớp giống nhau](../catalog/ui/dialog_popup.md#01-mở)
- [UDG-0104. Phần phía sau không bấm được khi lớp đang mở](../catalog/ui/dialog_popup.md#01-mở)
- [IFC-0301. Mở dialog thì focus vào dialog](../catalog/interaction/focus.md#03-mở-đóng-lớp)
- [IKB-0501. Mở dialog không có ô nhập khi đang gõ](../catalog/interaction/keyboard.md#05-dialog-bottom-sheet-menu): mở khi màn phía sau đang gõ
- [PSM-0201. Chuyển màn, mở dialog mượt](../catalog/performance/smoothness.md#02-hiệu-ứng-màn-đồ-hoạ)

## 2. Đóng

- [UDG-0201. Đóng bằng nút đóng / huỷ](../catalog/ui/dialog_popup.md#02-đóng)
- [UDG-0202. Đóng bằng chạm nền](../catalog/ui/dialog_popup.md#02-đóng): theo "Chạm ra ngoài" ở trên
- [UDG-0203. Back đóng lớp trên cùng](../catalog/ui/dialog_popup.md#02-đóng): theo "Nút Back, phím Esc" ở trên
- [UDG-0205. Không còn lớp phủ sau khi đóng](../catalog/ui/dialog_popup.md#02-đóng)
- [UDG-0702. Đóng không qua nút nào thì tính là Huỷ](../catalog/ui/dialog_popup.md#07-chạm-nền-back-vuốt-đóng-hay-giữ)
- [UDG-0706. Chạm chỗ trống bên trong lớp không đóng](../catalog/ui/dialog_popup.md#07-chạm-nền-back-vuốt-đóng-hay-giữ)
- [UDG-0708. Hai lớp chồng nhau thì chạm nền chỉ đóng lớp trên](../catalog/ui/dialog_popup.md#07-chạm-nền-back-vuốt-đóng-hay-giữ)
- [UDG-0709. Bấm nhanh hai lần vào nút mở thì lớp không tự đóng](../catalog/ui/dialog_popup.md#07-chạm-nền-back-vuốt-đóng-hay-giữ)
- [IFC-0302. Đóng dialog thì focus trở về chỗ cũ](../catalog/interaction/focus.md#03-mở-đóng-lớp)
- [IFC-0303. Esc đóng dialog, menu](../catalog/interaction/focus.md#03-mở-đóng-lớp): web
- [RRP-0102. Mở / đóng dialog, sheet 20 lần](../catalog/reliability/repeat.md#01-mở-đóng-lặp-lại)

## 3. Nội dung, nút

- [UDG-0302. Tiêu đề, nội dung, nút rõ nghĩa](../catalog/ui/dialog_popup.md#03-nội-dung-nút-hành-động)
- [UDG-0303. Thứ tự nút theo chuẩn nền tảng](../catalog/ui/dialog_popup.md#03-nội-dung-nút-hành-động): theo "Thứ tự nút, nút chính" ở trên
- [UDG-0301. Nội dung dài cuộn được](../catalog/ui/dialog_popup.md#03-nội-dung-nút-hành-động): nội dung dài
- [UDG-0304. Không có nội dung che mất](../catalog/ui/dialog_popup.md#03-nội-dung-nút-hành-động)
- [UDG-0204. Đóng sau khi chọn hành động](../catalog/ui/dialog_popup.md#02-đóng)
- [IRP-0101. Bấm Lưu / Gửi nhiều lần nhanh](../catalog/interaction/rapid_repeat.md#01-bấm-một-nút-nhiều-lần-nhanh): P0, nút gọi máy chủ; theo "Đang xử lý sau khi bấm nút" ở trên
- [RER-0202. Lớp phủ chặn chạm được gỡ khi lỗi](../catalog/reliability/error_exception.md#02-không-treo-ở-trạng-thái-đang-xử-lý): theo "Xử lý lỗi" ở trên

## 4. Cỡ màn, xoay, vòng đời

- [UDG-0602. Dialog trên màn nhỏ](../catalog/ui/dialog_popup.md#06-cỡ-màn-xoay-vòng-đời)
- [UDG-0601. Dialog trên màn rộng](../catalog/ui/dialog_popup.md#06-cỡ-màn-xoay-vòng-đời): máy tính bảng, web
- [UDG-0603. Xoay màn khi dialog mở](../catalog/ui/dialog_popup.md#06-cỡ-màn-xoay-vòng-đời)
- [UDG-0604. Xuống nền khi dialog mở](../catalog/ui/dialog_popup.md#06-cỡ-màn-xoay-vòng-đời)
- [UDG-0605. Rời màn khi dialog còn mở](../catalog/ui/dialog_popup.md#06-cỡ-màn-xoay-vòng-đời)

## 5. Chế độ màn, trình đọc màn hình

- [UCO-0201. Chế độ tối không còn màu cứng](../catalog/ui/color.md#02-chế-độ-sáng-tối)
- [UAC-0401. Tương phản chữ đủ](../catalog/ui/accessibility.md#04-màu-tương-phản)
- [UAC-0202. Không đọc phần tử bị che / ẩn](../catalog/ui/accessibility.md#02-trình-đọc-màn-hình-thứ-tự-thông-báo-thao-tác)
- [UAC-0205. Tiêu đề màn được đọc khi mở màn](../catalog/ui/accessibility.md#02-trình-đọc-màn-hình-thứ-tự-thông-báo-thao-tác): mở dialog thì đọc tiêu đề dialog
- [IFC-0203. Không kẹt focus](../catalog/interaction/focus.md#02-thứ-tự-chuyển-focus): web; phím Tab đi vòng trong dialog là đúng, không được đứng yên ở một nút
- [UAC-0601. Tôn trọng giảm chuyển động](../catalog/ui/accessibility.md#06-chuyển-động-thời-gian)

## Ca riêng

Chưa có. Mọi ca cần đều đã có trong kho; ca thiếu thì thêm vào tệp nhóm nhỏ trong `catalog/` trước (cấp mã mới) rồi dẫn link ở trên.

## Không áp dụng

- Từng nút, ô nhập, ô chọn bên trong: chạy bộ của thành phần đó ([Button](button.md), [Input](input.md)…).
- Thông báo ngắn tự ẩn (UFB): không chặn màn, không phải dialog.
- Hộp hỏi quyền của hệ điều hành (SOP, INU): app không vẽ, kiểm ở workflow.
- Chức năng (F), Dữ liệu (D): kết quả sau khi xác nhận (xoá, lưu) kiểm ở workflow.
- Bảo mật (S): không có ca riêng cho dialog.
- Tương thích (C): không có ca riêng; chạy lại theo mục "Chạy lại trên ma trận máy" của các tệp Tương thích.

## Ghi chú cho biến thể

Ca chỉ đúng với một biến thể. Chưa tạo tệp biến thể; khi tạo thì biến thể kế thừa bộ này rồi thêm hoặc bỏ ca.

- Nút trong hộp gọi máy chủ: thêm UDG-0704, UDG-0705.
- Hộp xác nhận xoá, thao tác không lấy lại được: thêm FDL-0101, FDL-0102.
- Dialog có ô nhập: thêm UDG-0501, UDG-0502, UDG-0503, UDG-0703, UDG-0705, UDG-0707 (web), IKB-0502, IKB-0507 và chạy [Keyboard](keyboard.md).
- Bottom sheet: thêm UDG-0401, UDG-0402, UDG-0403, UDG-0404, ISC-0104; có ô nhập thì thêm IKB-0504, IKB-0506, IKB-0509.
- Dialog tự mở (đánh giá, cập nhật): thêm UDG-0103, CAV-0201, CAV-0202.
- Dialog bắt buộc chọn: thêm UDG-0701; bỏ UDG-0201, UDG-0202, UDG-0203.

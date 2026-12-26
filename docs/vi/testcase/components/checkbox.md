# Checkbox: ô đánh dấu để chọn hoặc bỏ chọn

[English](../../../testcase/components/checkbox.md) · *Tiếng Việt*

Dùng khi: màn có ô đánh dấu (đồng ý điều khoản, chọn nhiều mục, bật một tuỳ chọn trong biểu mẫu); bản đổi ô đánh dấu dùng chung.

Nền tảng: Android, iOS, Web · Cần máy thật: các ca ghi "Tay-máy thật" (trình đọc màn hình)

Tương ứng: Flutter `Checkbox`, `CheckboxListTile`; web `<input type="checkbox">`. Dự án dùng bộ này thì ghi thêm `Lớp:` và `Tệp code:` của ô đánh dấu dùng chung trong dự án.

Bộ này chỉ gồm ca chung cho mọi ô đánh dấu. Mỗi dòng dẫn tới cụm chứa ca trong kho; lấy đúng dòng ca theo mã, không chép nội dung ca sang đây.

## Thiết kế cần ghi trước khi kiểm

Ghi các điểm dưới đây trước khi kiểm; ca ghi "đúng với thiết kế" thì đối chiếu với các điểm này.

- Giá trị mặc định: <chưa chọn | đã chọn>
- Chạm vào nhãn: <cũng đổi ô | không>
- Có trạng thái nửa chọn: <có | không>
- Bắt buộc chọn: <có, báo lỗi ở … | không>
- Số mục chọn tối thiểu, tối đa (nhóm ô): <… | không giới hạn>
- Lúc lưu: <ngay khi chạm | khi bấm Lưu>

## 1. Chạm và phản hồi

- [IIP-0601. Bật / tắt công tắc, ô đánh dấu](../catalog/interaction/input.md#06-công-tắc-ô-đánh-dấu-nút-chọn-thanh-trượt): chạy cho mọi ô trên màn; theo "Chạm vào nhãn" ở trên
- [ITA-0102. Có phản hồi thị giác khi nhấn](../catalog/interaction/tap.md#01-kích-hoạt-và-phản-hồi)
- [ITA-0201. Vùng chạm đủ lớn](../catalog/interaction/tap.md#02-vùng-chạm): ô nhỏ, tính cả phần nhãn bấm được
- [ITA-0202. Hai phần tử gần nhau không chạm nhầm](../catalog/interaction/tap.md#02-vùng-chạm): các ô xếp sát nhau
- [ITA-0303. Chạm rồi cuộn thì không kích hoạt](../catalog/interaction/tap.md#03-huỷ-chạm): ô trong danh sách cuộn
- [IRP-0401. Bật / tắt công tắc liên tục](../catalog/interaction/rapid_repeat.md#04-bật--tắt-nhanh): ô lưu ngay khi chạm
- [UST-0405. Trạng thái nhấn không bị kẹt](../catalog/ui/state.md#04-đổi-và-giữ-trạng-thái)

## 2. Giá trị

- [FIN-0201. Giá trị mặc định đúng](../catalog/function/init.md#02-giá-trị-mặc-định-lần-đầu): theo "Giá trị mặc định" ở trên
- [FIN-0202. Mặc định an toàn với quyền riêng tư](../catalog/function/init.md#02-giá-trị-mặc-định-lần-đầu): ô đồng ý, ô chia sẻ dữ liệu
- [UST-0303. Trạng thái bật / tắt khớp dữ liệu](../catalog/ui/state.md#03-chọn-bật--tắt)
- [UST-0403. Giữ trạng thái khi quay lại màn](../catalog/ui/state.md#04-đổi-và-giữ-trạng-thái): theo "Lúc lưu" ở trên
- [DCV-0203. Đúng / sai, có / không chuyển đúng](../catalog/data/conversion.md#02-kiểu-dữ-liệu): ô lưu thành có / không
- [DNL-0101. Trường bắt buộc để trống](../catalog/data/empty_null.md#01-ô-nhập-rỗng-chỉ-khoảng-trắng): P0, ô bắt buộc chọn

## 3. Trạng thái hiển thị

- [UST-0101. Trạng thái thường đúng thiết kế](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị)
- [UST-0301. Trạng thái chọn khác rõ chưa chọn](../catalog/ui/state.md#03-chọn-bật--tắt)
- [UST-0201. Vô hiệu nhìn rõ là vô hiệu](../catalog/ui/state.md#02-vô-hiệu): ô có lúc bị vô hiệu
- [ITA-0501. Chạm phần tử vô hiệu](../catalog/interaction/tap.md#05-chạm-khi-phần-tử-không-sẵn-sàng): ô có lúc bị vô hiệu
- [UST-0105. Trạng thái lỗi](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị): ô bắt buộc chọn
- [UTX-0201. Chữ dài xuống dòng hoặc cắt "…"](../catalog/ui/text_content.md#02-chữ-dài-xuống-dòng-cắt-tràn): nhãn dài, vd. câu đồng ý điều khoản
- [UAC-0402. Tương phản thành phần không phải chữ](../catalog/ui/accessibility.md#04-màu-tương-phản): viền ô lúc chưa chọn
- [UST-0501. Mọi trạng thái ở chế độ tối](../catalog/ui/state.md#05-trạng-thái-theo-chế-độ-hiển-thị)
- [UAC-0301. Cỡ chữ hệ thống lớn nhất](../catalog/ui/accessibility.md#03-cỡ-chữ-phóng-to-dàn-lại-nội-dung): nhãn dài lên, ô không bị đẩy mất

## 4. Trình đọc màn hình

- [UAC-0101. Mọi phần tử bấm được có tên đọc được](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái): đọc cả nhãn của ô
- [UAC-0102. Đọc đúng vai trò](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái): đọc là "ô đánh dấu"
- [UAC-0103. Đọc trạng thái](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái): đọc đã chọn / chưa chọn
- [UST-0204. Trình đọc màn hình đọc là vô hiệu](../catalog/ui/state.md#02-vô-hiệu)

## 5. Bàn phím rời, chuột (web, máy tính bảng)

- [IFC-0102. Focus nhìn thấy được khi dùng bàn phím](../catalog/interaction/focus.md#01-nhận-focus-dấu-hiệu-focus)
- [IFC-0205. Mọi phần tử bấm được đều tới được bằng bàn phím](../catalog/interaction/focus.md#02-thứ-tự-chuyển-focus)
- [IHW-0302. Enter / Space kích hoạt](../catalog/interaction/hardware_key.md#03-bàn-phím-rời): phím Space đổi ô
- [UST-0103. Trạng thái hover](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị)

## Ca riêng

Chưa có. Mọi ca cần đều đã có trong kho; ca thiếu thì thêm vào tệp nhóm nhỏ trong `catalog/` trước (cấp mã mới) rồi dẫn link ở trên.

## Không áp dụng

- Kéo, vuốt, nhấn giữ (IDR, ISW, ILP): ô đánh dấu chỉ nhận chạm.
- Chọn một trong nhiều (IIP-0602, UST-0302): thuộc về [Radio](radio.md).
- Chức năng (F): ngoài giá trị mặc định, việc xảy ra sau khi chọn (lọc, xoá hàng loạt) kiểm ở workflow.
- Hiệu năng (P), Ổn định và phục hồi (R), Bảo mật (S): không có ca riêng cho ô đánh dấu.
- Tương thích (C): không có ca riêng; chạy lại theo mục "Chạy lại trên ma trận máy" của các tệp Tương thích.

## Ghi chú cho biến thể

Ca chỉ đúng với một biến thể. Chưa tạo tệp biến thể; khi tạo thì biến thể kế thừa bộ này rồi thêm hoặc bỏ ca.

- Nhóm ô đánh dấu có giới hạn số mục: thêm DBV-0301, DBV-0302.
- Ô "Chọn tất cả": thêm UST-0304.
- Ô trong danh sách chọn nhiều: thêm UST-0402, ILP-0103, FDL-0201 (xoá nhiều mục).
- Ô có link trong nhãn (điều khoản): thêm ITA-0403, SPV-0104.
- Ô lưu ngay khi chạm: thêm UST-0401.
- Ô làm hiện thêm ô nhập: thêm IFC-0401, DVL-0403.

# Input: ô nhập chữ, số, mật khẩu

[English](../../../testcase/components/input.md) · *Tiếng Việt*

Dùng khi: màn có ô nhập (biểu mẫu, ô tìm kiếm, ô soạn nội dung, ô mật khẩu); bản đổi ô nhập dùng chung, đổi quy tắc kiểm dữ liệu. Có bàn phím ảo thì chạy kèm [Keyboard](keyboard.md).

Nền tảng: Android, iOS, Web · Cần máy thật: các ca ghi "Tay-máy thật" (gõ có bị trễ không, xuống nền rồi quay lại, trình đọc màn hình; tự điền ở biến thể)

Tương ứng: Flutter `TextField`, `TextFormField`; web `<input>`, `<textarea>`. Dự án dùng bộ này thì ghi thêm `Lớp:` và `Tệp code:` của ô nhập dùng chung trong dự án.

Bộ này chỉ gồm ca chung cho mọi ô gõ chữ. Mỗi dòng dẫn tới cụm chứa ca trong kho; lấy đúng dòng ca theo mã, không chép nội dung ca sang đây.

## Thiết kế cần ghi trước khi kiểm

Ghi các điểm dưới đây trước khi kiểm; ca ghi "đúng với thiết kế" thì đối chiếu với các điểm này.

- Loại dữ liệu: <chữ | số | email | số điện thoại | mật khẩu | …>
- Bắt buộc: <có | không | theo điều kiện …>
- Độ dài tối thiểu, tối đa: <… | không giới hạn>; quá tối đa thì chặn gõ, dán thì cắt và báo (IIP-0201, IIP-0202)
- Ký tự không cho phép: <… | không có>; gặp thì: <chặn, không cho vào ô (IIP-0204) | báo lỗi (DVL-0204)>
- Lúc báo lỗi: <khi rời ô | khi gửi>; không báo khi đang gõ (DVL-0301), lỗi mất ngay khi giá trị đúng (DVL-0303)
- Khoảng trắng đầu, cuối: <tự cắt | giữ>
- Có nút xoá nhanh: <có | không>; ô có độ dài tối đa thì phải có bộ đếm ký tự (IIP-0201)

## 1. Nhận focus, gõ, sửa

- [IFC-0101. Chạm ô thì ô nhận focus](../catalog/interaction/focus.md#01-nhận-focus-dấu-hiệu-focus): P0, chạy cho mọi ô trên màn
- [IIP-0101. Gõ chữ hiện đúng trong ô](../catalog/interaction/input.md#01-gõ-sửa-xoá-chữ): P0
- [IIP-0102. Sửa giữa chuỗi](../catalog/interaction/input.md#01-gõ-sửa-xoá-chữ)
- [IIP-0103. Xoá hết bằng nút xoá trong ô](../catalog/interaction/input.md#01-gõ-sửa-xoá-chữ): ô có nút xoá nhanh
- [IKB-1001. Gõ tiếng Việt có dấu](../catalog/interaction/keyboard.md#10-bộ-gõ-ngôn-ngữ-bàn-phím-rời): P0, ô nhận chữ tiếng Việt
- [DUC-0201. Emoji đơn và ghép](../catalog/data/text_unicode.md#02-emoji): ô nhận emoji
- [PRS-0102. Gõ trong ô có nội dung dài, định dạng, gợi ý không trễ](../catalog/performance/response.md#01-độ-trễ-thao-tác): ô có gợi ý, định dạng khi gõ

## 2. Giới hạn độ dài, ký tự

- [IIP-0201. Gõ tới giới hạn độ dài](../catalog/interaction/input.md#02-giới-hạn-độ-dài-ký-tự): theo "Độ dài tối thiểu, tối đa" ở trên
- [IIP-0202. Dán chuỗi dài hơn giới hạn](../catalog/interaction/input.md#02-giới-hạn-độ-dài-ký-tự)
- [IIP-0203. Bộ đếm ký tự cập nhật](../catalog/interaction/input.md#02-giới-hạn-độ-dài-ký-tự): ô có bộ đếm
- [IIP-0204. Ô chặn ký tự không cho phép](../catalog/interaction/input.md#02-giới-hạn-độ-dài-ký-tự): ô chặn ký tự; theo "Ký tự không cho phép" ở trên
- [DBV-0101. Đúng độ dài tối đa](../catalog/data/boundary.md#01-độ-dài-chuỗi)
- [DBV-0103. Đúng và dưới độ dài tối thiểu](../catalog/data/boundary.md#01-độ-dài-chuỗi): ô có độ dài tối thiểu
- [DBV-0104. Độ dài tính theo ký tự người thấy](../catalog/data/boundary.md#01-độ-dài-chuỗi)
- [DBV-0105. Máy chủ cùng giới hạn với app](../catalog/data/boundary.md#01-độ-dài-chuỗi)

## 3. Để trống, sai dữ liệu

- [DNL-0101. Trường bắt buộc để trống](../catalog/data/empty_null.md#01-ô-nhập-rỗng-chỉ-khoảng-trắng): P0, ô bắt buộc
- [DNL-0102. Trường bắt buộc chỉ có khoảng trắng](../catalog/data/empty_null.md#01-ô-nhập-rỗng-chỉ-khoảng-trắng): ô bắt buộc
- [DNL-0104. Trường không bắt buộc để trống](../catalog/data/empty_null.md#01-ô-nhập-rỗng-chỉ-khoảng-trắng): ô không bắt buộc
- [DVL-0101. Giá trị hợp lệ điển hình được chấp nhận](../catalog/data/validation.md#01-giá-trị-hợp-lệ): P0
- [DVL-0104. Khoảng trắng đầu cuối được cắt](../catalog/data/validation.md#01-giá-trị-hợp-lệ): theo "Khoảng trắng đầu, cuối" ở trên
- [DVL-0202. Sai dạng](../catalog/data/validation.md#02-giá-trị-không-hợp-lệ): ô có định dạng (email, số điện thoại, mã)
- [DVL-0204. Ký tự đặc biệt](../catalog/data/validation.md#02-giá-trị-không-hợp-lệ): theo "Ký tự không cho phép" ở trên
- [DVL-0301. Không báo lỗi ngay ký tự đầu](../catalog/data/validation.md#03-thời-điểm-và-cách-báo-lỗi): theo "Lúc báo lỗi" ở trên
- [DVL-0302. Lỗi hiện cạnh trường, nói cách sửa](../catalog/data/validation.md#03-thời-điểm-và-cách-báo-lỗi)
- [DVL-0303. Lỗi mất khi sửa đúng](../catalog/data/validation.md#03-thời-điểm-và-cách-báo-lỗi)
- [DVL-0305. Dữ liệu đã nhập không mất khi có lỗi](../catalog/data/validation.md#03-thời-điểm-và-cách-báo-lỗi)
- [UER-0102. Lỗi không bị bàn phím, nút che](../catalog/ui/error_state.md#01-lỗi-ô-nhập)
- [UER-0103. Chữ lỗi dài không vỡ bố cục](../catalog/ui/error_state.md#01-lỗi-ô-nhập)

## 4. Chọn chữ, sao chép, dán

- [ICP-0101. Chọn chữ trong ô nhập](../catalog/interaction/select_copy.md#01-chọn-chữ)
- [ICP-0104. Menu chọn chữ không bị che, đúng chỗ](../catalog/interaction/select_copy.md#01-chọn-chữ)
- [ICP-0201. Sao chép rồi dán](../catalog/interaction/select_copy.md#02-sao-chép-cắt-dán)
- [ICP-0203. Dán thay vùng đang chọn](../catalog/interaction/select_copy.md#02-sao-chép-cắt-dán)
- [ICP-0303. Dán nhiều dòng vào ô một dòng](../catalog/interaction/select_copy.md#03-dán-nội-dung-đặc-biệt): ô một dòng
- [ICP-0306. Dán chữ có định dạng vào ô chữ thường](../catalog/interaction/select_copy.md#03-dán-nội-dung-đặc-biệt): ô chữ thường

## 5. Giữ nội dung đang nhập

- [IIP-0106. Giá trị gõ được giữ khi chưa lưu](../catalog/interaction/input.md#01-gõ-sửa-xoá-chữ)
- [IFC-0503. Xuống nền rồi quay lại khi đang gõ](../catalog/interaction/focus.md#05-mất-focus-bỏ-focus)
- [RRS-0201. Xoay màn khi đang nhập / có dialog](../catalog/reliability/state_restore.md#02-đổi-cấu-hình)

## 6. Trạng thái hiển thị, chế độ màn

- [UST-0101. Trạng thái thường đúng thiết kế](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị): theo thiết kế của ô lúc thường, lúc đang focus
- [UST-0105. Trạng thái lỗi](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị)
- [IIP-0802. Ô vô hiệu không tương tác](../catalog/interaction/input.md#08-ô-ở-trạng-thái-đặc-biệt): ô có lúc bị vô hiệu
- [IIP-0804. Ô có giá trị mặc định, ô có chữ gợi ý](../catalog/interaction/input.md#08-ô-ở-trạng-thái-đặc-biệt): ô có chữ gợi ý hoặc giá trị mặc định
- [UTX-0302. Chữ giữ chỗ (placeholder) đúng](../catalog/ui/text_content.md#03-chữ-rỗng-chữ-chưa-có)
- [IIP-0805. Ô đang gửi bị khoá](../catalog/interaction/input.md#08-ô-ở-trạng-thái-đặc-biệt)
- [UAC-0402. Tương phản thành phần không phải chữ](../catalog/ui/accessibility.md#04-màu-tương-phản): viền ô
- [UST-0501. Mọi trạng thái ở chế độ tối](../catalog/ui/state.md#05-trạng-thái-theo-chế-độ-hiển-thị)
- [UAC-0301. Cỡ chữ hệ thống lớn nhất](../catalog/ui/accessibility.md#03-cỡ-chữ-phóng-to-dàn-lại-nội-dung): chữ trong ô không bị cắt

## 7. Trình đọc màn hình, bàn phím rời

- [UAC-0104. Ô nhập có nhãn, lỗi được đọc](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái)
- [IFC-0102. Focus nhìn thấy được khi dùng bàn phím](../catalog/interaction/focus.md#01-nhận-focus-dấu-hiệu-focus)
- [IFC-0201. Thứ tự Tab / Tiếp hợp lý](../catalog/interaction/focus.md#02-thứ-tự-chuyển-focus): màn có nhiều ô
- [IFC-0202. Shift+Tab đi ngược](../catalog/interaction/focus.md#02-thứ-tự-chuyển-focus): web
- [IFC-0203. Không kẹt focus](../catalog/interaction/focus.md#02-thứ-tự-chuyển-focus): web

## Ca riêng

Chưa có. Mọi ca cần đều đã có trong kho; ca thiếu thì thêm vào tệp nhóm nhỏ trong `catalog/` trước (cấp mã mới) rồi dẫn link ở trên.

## Không áp dụng

- Bàn phím ảo mở, đóng, che ô, kẹt: thuộc về [Keyboard](keyboard.md). Ở đây chỉ giữ IKB-1001 vì kiểm chữ vào ô.
- Nút Lưu / Gửi của biểu mẫu: thuộc về [Button](button.md).
- Lưu đúng, tạo, sửa (FCR, FUP), nhiều trường sai cùng lúc (DVL-0304), trường phụ thuộc nhau (DVL-0402, DVL-0403, DVL-0404): kiểm ở workflow của biểu mẫu.
- Bảo mật (S): chèn lệnh qua ô nhập (SIV-0101, SIV-0102) phụ thuộc chỗ hiện và máy chủ, kiểm ở workflow.
- Tương thích (C): không có ca riêng; chạy lại theo mục "Chạy lại trên ma trận máy" của các tệp Tương thích.

## Ghi chú cho biến thể

Ca chỉ đúng với một biến thể. Chưa tạo tệp biến thể; khi tạo thì biến thể kế thừa bộ này rồi thêm hoặc bỏ ca.

- Ô số, số lượng: thêm DVL-0201, DBV-0201, DBV-0202, DBV-0203, DBV-0204, DBV-0205, IIP-0205.
- Ô tiền: như ô số, thêm DFM-0402.
- Ô email: thêm DFM-0101, DFM-0102, DFM-0103, DFM-0104.
- Ô số điện thoại: thêm DFM-0201, DFM-0202, DFM-0203.
- Ô mật khẩu: thêm IIP-0803, IIP-0701, IIP-0702, ICP-0401, DFM-0301, DFM-0302, DFM-0303; có ô nhập lại thì thêm DVL-0401.
- Ô OTP: thêm IIP-0703, ICP-0305, DFM-0503.
- Ô ngày giờ: thêm IIP-0401, IIP-0402, IIP-0403, IIP-0405, IIP-0406, DTZ-0101, DTZ-0102; chọn khoảng ngày thì thêm IIP-0404, DVL-0402.
- Ô nhiều dòng: thêm IIP-0301, IIP-0302, DNL-0103; web thêm IIP-0303; bỏ ICP-0303.
- Ô tìm kiếm: thêm IRP-0303, FSE-0303, FSE-0305; bỏ các ca bắt buộc (DNL-0101, DNL-0102).
- Ô có gợi ý: thêm IIP-0704.
- Ô chỉ đọc: thêm IIP-0801; bỏ nhóm 2 và nhóm 3.
- Ô soạn nội dung có định dạng: thêm ICP-0301, ICP-0304, DUC-0204, DUC-0304.

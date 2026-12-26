# Radio: nút chọn một trong nhóm

[English](../../../testcase/components/radio.md) · *Tiếng Việt*

Dùng khi: màn có nhóm nút chọn (giới tính, cách thanh toán, lý do báo cáo, ngôn ngữ); bản đổi nút chọn dùng chung.

Nền tảng: Android, iOS, Web · Cần máy thật: các ca ghi "Tay-máy thật" (trình đọc màn hình)

Tương ứng: Flutter `Radio`, `RadioListTile`, `SegmentedButton` chọn một; web `<input type="radio">`. Dự án dùng bộ này thì ghi thêm `Lớp:` và `Tệp code:` của nhóm nút chọn dùng chung trong dự án.

Bộ này chỉ gồm ca chung cho mọi nhóm nút chọn. Mỗi dòng dẫn tới cụm chứa ca trong kho; lấy đúng dòng ca theo mã, không chép nội dung ca sang đây.

## Thiết kế cần ghi trước khi kiểm

Ghi các điểm dưới đây trước khi kiểm; ca ghi "đúng với thiết kế" thì đối chiếu với các điểm này.

- Giá trị mặc định: <mục … | chưa chọn>
- Chạm vào nhãn: <cũng chọn | không>
- Bỏ chọn được: <không | có, bằng …>
- Bắt buộc chọn: <có, báo lỗi ở … | không>
- Lúc lưu: <ngay khi chạm | khi bấm Lưu>

## 1. Chọn

- [IIP-0602. Nút chọn chỉ một trong nhóm](../catalog/interaction/input.md#06-công-tắc-ô-đánh-dấu-nút-chọn-thanh-trượt): chạy cho mọi nhóm trên màn
- [UST-0302. Chỉ một mục chọn khi chọn một](../catalog/ui/state.md#03-chọn-bật--tắt)
- [ITA-0102. Có phản hồi thị giác khi nhấn](../catalog/interaction/tap.md#01-kích-hoạt-và-phản-hồi)
- [ITA-0201. Vùng chạm đủ lớn](../catalog/interaction/tap.md#02-vùng-chạm): nút nhỏ, tính cả phần nhãn bấm được
- [ITA-0202. Hai phần tử gần nhau không chạm nhầm](../catalog/interaction/tap.md#02-vùng-chạm): các nút xếp sát nhau
- [ITA-0303. Chạm rồi cuộn thì không kích hoạt](../catalog/interaction/tap.md#03-huỷ-chạm): nhóm nằm trong trang cuộn
- [UST-0405. Trạng thái nhấn không bị kẹt](../catalog/ui/state.md#04-đổi-và-giữ-trạng-thái)

## 2. Giá trị

- [FIN-0201. Giá trị mặc định đúng](../catalog/function/init.md#02-giá-trị-mặc-định-lần-đầu): theo "Giá trị mặc định" ở trên
- [UST-0303. Trạng thái bật / tắt khớp dữ liệu](../catalog/ui/state.md#03-chọn-bật--tắt)
- [UST-0403. Giữ trạng thái khi quay lại màn](../catalog/ui/state.md#04-đổi-và-giữ-trạng-thái): theo "Lúc lưu" ở trên
- [DNL-0101. Trường bắt buộc để trống](../catalog/data/empty_null.md#01-ô-nhập-rỗng-chỉ-khoảng-trắng): P0, nhóm bắt buộc chọn
- [DVL-0404. Đổi trường phụ thuộc làm trường khác hết hợp lệ](../catalog/data/validation.md#04-ràng-buộc-giữa-nhiều-trường): lựa chọn làm đổi trường khác

## 3. Trạng thái hiển thị

- [UST-0101. Trạng thái thường đúng thiết kế](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị)
- [UST-0301. Trạng thái chọn khác rõ chưa chọn](../catalog/ui/state.md#03-chọn-bật--tắt): mục đang chọn khác rõ, không chỉ nhờ màu
- [UST-0201. Vô hiệu nhìn rõ là vô hiệu](../catalog/ui/state.md#02-vô-hiệu): có mục bị vô hiệu
- [ITA-0501. Chạm phần tử vô hiệu](../catalog/interaction/tap.md#05-chạm-khi-phần-tử-không-sẵn-sàng): có mục bị vô hiệu
- [UST-0105. Trạng thái lỗi](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị): nhóm bắt buộc chọn
- [UTX-0201. Chữ dài xuống dòng hoặc cắt "…"](../catalog/ui/text_content.md#02-chữ-dài-xuống-dòng-cắt-tràn): nhãn dài
- [UAC-0402. Tương phản thành phần không phải chữ](../catalog/ui/accessibility.md#04-màu-tương-phản): viền nút lúc chưa chọn
- [UST-0501. Mọi trạng thái ở chế độ tối](../catalog/ui/state.md#05-trạng-thái-theo-chế-độ-hiển-thị)
- [UAC-0301. Cỡ chữ hệ thống lớn nhất](../catalog/ui/accessibility.md#03-cỡ-chữ-phóng-to-dàn-lại-nội-dung)

## 4. Trình đọc màn hình

- [UAC-0101. Mọi phần tử bấm được có tên đọc được](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái): đọc cả nhãn của nút
- [UAC-0102. Đọc đúng vai trò](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái): đọc là "nút chọn"
- [UAC-0103. Đọc trạng thái](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái): đọc đã chọn / chưa chọn
- [UAC-0201. Thứ tự đọc hợp lý](../catalog/ui/accessibility.md#02-trình-đọc-màn-hình-thứ-tự-thông-báo-thao-tác): đọc tên nhóm trước các mục
- [UST-0204. Trình đọc màn hình đọc là vô hiệu](../catalog/ui/state.md#02-vô-hiệu)

## 5. Bàn phím rời, chuột (web, máy tính bảng)

- [IFC-0102. Focus nhìn thấy được khi dùng bàn phím](../catalog/interaction/focus.md#01-nhận-focus-dấu-hiệu-focus)
- [IFC-0205. Mọi phần tử bấm được đều tới được bằng bàn phím](../catalog/interaction/focus.md#02-thứ-tự-chuyển-focus)
- [IHW-0302. Enter / Space kích hoạt](../catalog/interaction/hardware_key.md#03-bàn-phím-rời): phím Space chọn mục
- [IHW-0304. Phím mũi tên trong danh sách, ô chọn, thanh trượt](../catalog/interaction/hardware_key.md#03-bàn-phím-rời): phím mũi tên chuyển giữa các mục trong nhóm
- [UST-0103. Trạng thái hover](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị)

## Ca riêng

Chưa có. Mọi ca cần đều đã có trong kho; ca thiếu thì thêm vào tệp nhóm nhỏ trong `catalog/` trước (cấp mã mới) rồi dẫn link ở trên.

## Không áp dụng

- Chọn nhiều mục (IIP-0504, UST-0304): thuộc về [Checkbox](checkbox.md), [Select](select.md).
- Kéo, vuốt, nhấn giữ (IDR, ISW, ILP): nút chọn chỉ nhận chạm.
- Chức năng (F): ngoài giá trị mặc định, việc xảy ra sau khi chọn kiểm ở workflow.
- Hiệu năng (P), Ổn định và phục hồi (R), Bảo mật (S): không có ca riêng cho nút chọn.
- Tương thích (C): không có ca riêng; chạy lại theo mục "Chạy lại trên ma trận máy" của các tệp Tương thích.

## Ghi chú cho biến thể

Ca chỉ đúng với một biến thể. Chưa tạo tệp biến thể; khi tạo thì biến thể kế thừa bộ này rồi thêm hoặc bỏ ca.

- Nhóm cho bỏ chọn: thêm IIP-0505.
- Nút chọn dạng thanh chia ô (`SegmentedButton`), thẻ lọc chọn một: thêm ISC-0103 (cuộn ngang tới hết), UTX-0403.
- Lưu ngay khi chạm: thêm UST-0401.
- Mục "Khác" kèm ô nhập: thêm DVL-0403, IFC-0401.
- Chọn ngôn ngữ, chế độ sáng / tối: thêm FST-0101 (lưu ngay khi chạm) hoặc FST-0105 (có nút Lưu), FST-0201.

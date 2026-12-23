# Button: nút bấm để chạy một hành động

[English](../../../testcase/components/button.md) · *Tiếng Việt*

Dùng khi: màn có nút (nút chính, nút phụ, nút chữ, nút chỉ có biểu tượng, nút nổi); bản đổi giao diện nút, đổi thành phần nút dùng chung, hoặc thêm nút gọi máy chủ.

Nền tảng: Android, iOS, Web · Cần máy thật: các ca ghi "Tay-máy thật" (rung, cử chỉ hệ thống)

Tương ứng: Flutter `ElevatedButton`, `FilledButton`, `OutlinedButton`, `TextButton`, `IconButton`, `FloatingActionButton`; web `<button>`, `role="button"`. Dự án dùng bộ này thì ghi thêm `Lớp:` và `Tệp code:` của nút dùng chung trong dự án.

Bộ này chỉ gồm ca chung cho mọi nút. Mỗi dòng dẫn tới cụm chứa ca trong kho; lấy đúng dòng ca theo mã, không chép nội dung ca sang đây.

## Thiết kế cần ghi trước khi kiểm

Ghi các điểm dưới đây trước khi kiểm; ca ghi "đúng với thiết kế" thì đối chiếu với các điểm này.

- Kiểu nút: <chính | phụ | chữ | chỉ có biểu tượng | nổi>
- Hiệu ứng khi nhấn: <gợn sóng | đổi nền | mờ | không có>
- Rung khi chạm: <có | không>
- Chưa đủ điều kiện (biểu mẫu chưa hợp lệ): <vô hiệu | bấm được rồi báo thiếu | ẩn>
- Đang xử lý (gọi máy chủ): <vòng quay trong nút | đổi chữ | vô hiệu | không đổi>
- Bấm thêm khi đang xử lý: <bỏ qua | xếp hàng>
- Cỡ tối thiểu, khoảng cách giữa hai nút: <theo mức hệ điều hành | số đo của thiết kế>

## 1. Chạm và phản hồi

- [ITA-0101. Chạm một lần kích hoạt đúng hành động](../catalog/interaction/tap.md#01-kích-hoạt-và-phản-hồi): P0, chạy cho mọi nút trên màn
- [ITA-0102. Có phản hồi thị giác khi nhấn](../catalog/interaction/tap.md#01-kích-hoạt-và-phản-hồi): theo "Hiệu ứng khi nhấn" ở trên
- [ITA-0103. Phản hồi chạm nhanh](../catalog/interaction/tap.md#01-kích-hoạt-và-phản-hồi)
- [ITA-0104. Phản hồi rung khi chạm (nếu thiết kế có)](../catalog/interaction/tap.md#01-kích-hoạt-và-phản-hồi): chỉ khi thiết kế có rung
- [ITA-0301. Kéo ra ngoài trước khi nhấc tay thì không kích hoạt](../catalog/interaction/tap.md#03-huỷ-chạm)
- [ITA-0302. Hành động chạy khi nhấc tay, không khi chạm xuống](../catalog/interaction/tap.md#03-huỷ-chạm)
- [UST-0405. Trạng thái nhấn không bị kẹt](../catalog/ui/state.md#04-đổi-và-giữ-trạng-thái): nhấn rồi mở màn khác, quay lại xem nút

## 2. Vùng chạm, vị trí

- [ITA-0201. Vùng chạm đủ lớn](../catalog/interaction/tap.md#02-vùng-chạm): nhất là nút chỉ có biểu tượng
- [ITA-0202. Hai phần tử gần nhau không chạm nhầm](../catalog/interaction/tap.md#02-vùng-chạm): hai nút đứng cạnh nhau (Huỷ / Lưu)
- [ITA-0204. Toàn bộ vùng thấy được đều bấm được](../catalog/interaction/tap.md#02-vùng-chạm): nút có phần đệm lớn, nút cả dòng
- [ITA-0401. Nút nằm trên lớp có cử chỉ thì chỉ nút nhận](../catalog/interaction/tap.md#04-chồng-lớp-chạm-trúng-đúng-phần-tử)
- [ITA-0403. Phần tử con trong phần tử bấm được](../catalog/interaction/tap.md#04-chồng-lớp-chạm-trúng-đúng-phần-tử): nút nằm trong thẻ, dòng danh sách bấm được
- [ISC-0701. Màn nhỏ vẫn cuộn tới mọi nút](../catalog/interaction/scroll.md#07-cuộn-theo-cỡ-màn-hướng-màn): nút ở cuối màn dài
- [IKB-0403. Cuộn tới nút cuối khi bàn phím mở](../catalog/interaction/keyboard.md#04-cuộn-khi-đang-gõ): nút Lưu / Gửi dưới biểu mẫu
- [ISG-0203. Thanh dưới của app không chồng home bar](../catalog/interaction/system_gesture.md#02-vuốt-từ-đáy-chuyển-app): nút sát đáy màn, nút nổi
- [UFB-0103. Không che nút cần bấm](../catalog/ui/feedback_message.md#01-vị-trí-thời-gian-hiện): nút nằm ở chỗ thông báo ngắn hiện

## 3. Bấm nhiều lần, đang xử lý

- [IDB-0301. Chạm hai lần vào nút thường](../catalog/interaction/double_tap.md#03-chạm-hai-lần-vào-phần-tử-không-có-hành-động-riêng)
- [IRP-0101. Bấm Lưu / Gửi nhiều lần nhanh](../catalog/interaction/rapid_repeat.md#01-bấm-một-nút-nhiều-lần-nhanh): nút Lưu, Gửi, Tạo
- [IRP-0102. Bấm nút mở màn hai lần](../catalog/interaction/rapid_repeat.md#01-bấm-một-nút-nhiều-lần-nhanh): nút mở màn
- [IRP-0103. Bấm nút mở dialog hai lần](../catalog/interaction/rapid_repeat.md#01-bấm-một-nút-nhiều-lần-nhanh): nút mở dialog, bottom sheet
- [IRP-0301. Nút bị chặn khi đang xử lý](../catalog/interaction/rapid_repeat.md#03-thao-tác-khi-việc-trước-chưa-xong): theo "Đang xử lý" ở trên
- [IRP-0107. Nút dùng lại được sau khi lỗi](../catalog/interaction/rapid_repeat.md#01-bấm-một-nút-nhiều-lần-nhanh): nút gọi máy chủ
- [UST-0106. Trạng thái đang xử lý](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị)
- [ITA-0502. Chạm khi đang tải](../catalog/interaction/tap.md#05-chạm-khi-phần-tử-không-sẵn-sàng)

## 4. Vô hiệu

- [UST-0201. Vô hiệu nhìn rõ là vô hiệu](../catalog/ui/state.md#02-vô-hiệu)
- [ITA-0501. Chạm phần tử vô hiệu](../catalog/interaction/tap.md#05-chạm-khi-phần-tử-không-sẵn-sàng)
- [UST-0203. Hết vô hiệu khi đủ điều kiện](../catalog/ui/state.md#02-vô-hiệu): khi "Chưa đủ điều kiện" ở trên là "vô hiệu"
- [DNL-0106. Nút gửi khi biểu mẫu trống](../catalog/data/empty_null.md#01-ô-nhập-rỗng-chỉ-khoảng-trắng): khi "Chưa đủ điều kiện" ở trên là "bấm được rồi báo thiếu"
- [IFC-0403. Phần tử đang focus bị vô hiệu](../catalog/interaction/focus.md#04-phần-tử-đang-focus-thay-đổi): nút bị vô hiệu ngay sau khi bấm

## 5. Nhãn, chữ, biểu tượng

- [UTX-0104. Nhãn nút nói rõ việc](../catalog/ui/text_content.md#01-đúng-nội-dung-chính-tả-nhất-quán)
- [UTX-0203. Nhãn nút dài](../catalog/ui/text_content.md#02-chữ-dài-xuống-dòng-cắt-tràn)
- [UIC-0502. Nút chỉ có biểu tượng có nhãn](../catalog/ui/image_icon.md#05-theo-chế-độ-hiển-thị-và-khả-năng-tiếp-cận): nút chỉ có biểu tượng
- [UAC-0301. Cỡ chữ hệ thống lớn nhất](../catalog/ui/accessibility.md#03-cỡ-chữ-phóng-to-dàn-lại-nội-dung): nhãn nút không bị cắt, nút không mất

## 6. Trạng thái hiển thị, chế độ màn

- [UST-0101. Trạng thái thường đúng thiết kế](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị): theo "Kiểu nút" ở trên
- [UCO-0102. Màu đúng vai trò](../catalog/ui/color.md#01-màu-đúng-thiết-kế-đúng-vai-trò): nút chính, nút phụ, nút nguy hiểm
- [UAC-0401. Tương phản chữ đủ](../catalog/ui/accessibility.md#04-màu-tương-phản): chữ trên nền nút ở mọi trạng thái
- [UAC-0402. Tương phản thành phần không phải chữ](../catalog/ui/accessibility.md#04-màu-tương-phản): viền nút phụ, biểu tượng của nút chỉ có biểu tượng
- [UST-0501. Mọi trạng thái ở chế độ tối](../catalog/ui/state.md#05-trạng-thái-theo-chế-độ-hiển-thị)
- [UST-0502. Trạng thái khi tăng tương phản](../catalog/ui/state.md#05-trạng-thái-theo-chế-độ-hiển-thị)

## 7. Trình đọc màn hình

- [UAC-0101. Mọi phần tử bấm được có tên đọc được](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái)
- [UAC-0102. Đọc đúng vai trò](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái): đọc là "nút"
- [UST-0204. Trình đọc màn hình đọc là vô hiệu](../catalog/ui/state.md#02-vô-hiệu)

## 8. Bàn phím rời, chuột (web, máy tính bảng)

- [IFC-0102. Focus nhìn thấy được khi dùng bàn phím](../catalog/interaction/focus.md#01-nhận-focus-dấu-hiệu-focus)
- [IFC-0205. Mọi phần tử bấm được đều tới được bằng bàn phím](../catalog/interaction/focus.md#02-thứ-tự-chuyển-focus)
- [IHW-0302. Enter / Space kích hoạt](../catalog/interaction/hardware_key.md#03-bàn-phím-rời)
- [UST-0103. Trạng thái hover](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị)
- [IPT-0302. Con trỏ bàn tay trên phần tử bấm được](../catalog/interaction/pointer.md#03-hover-con-trỏ-chuột-phải)
- [IPT-0303. Tooltip khi hover](../catalog/interaction/pointer.md#03-hover-con-trỏ-chuột-phải): nút chỉ có biểu tượng

## Ca riêng

Chưa có. Mọi ca nút cần đều đã có trong kho; ca thiếu thì thêm vào tệp nhóm nhỏ trong `catalog/` trước (cấp mã mới) rồi dẫn link ở trên.

## Không áp dụng

- Chức năng (F), Dữ liệu (D): kết quả của hành động (lưu đúng, thông báo kết quả, dữ liệu biên) thuộc về màn và luồng nghiệp vụ, kiểm ở workflow, không kiểm ở nút.
- Hiệu năng (P): ngoài phản hồi chạm (ITA-0103), thời gian xử lý của hành động thuộc về workflow.
- Bảo mật (S): ẩn / vô hiệu nút theo quyền (FRU-0103, SAZ-0101) kiểm ở workflow, vì phụ thuộc vai trò và dữ liệu.
- Tương thích (C): không có ca riêng cho nút; nút được chạy lại theo mục "Chạy lại trên ma trận máy" của các tệp Tương thích.
- Ổn định và phục hồi (R): mất mạng khi gửi (RNW-0102), xuống nền khi đang gửi (RLC-0301) thuộc về hành động, ghi ở biến thể "nút gọi máy chủ" và ở workflow.
- Nhấn giữ, vuốt, kéo (ILP, ISW, IDR): nút thường chỉ nhận chạm; nút có nhấn giữ ghi ở biến thể.

## Ghi chú cho biến thể

Ca chỉ đúng với một biến thể. Chưa tạo tệp biến thể; khi tạo thì biến thể kế thừa bộ này rồi thêm hoặc bỏ ca.

- Nút chỉ có biểu tượng (`IconButton`): ITA-0201, UIC-0502, IPT-0303 thành bắt buộc (P1).
- Nút gọi máy chủ (Lưu, Gửi, Thanh toán): thêm IRP-0105 (thao tác tốn tiền), IRP-0202 (bấm Lưu rồi Back), RNW-0102 (mất mạng khi gửi), RLC-0301 (xuống nền khi đang gửi).
- Nút bật / tắt (Thích, Theo dõi): thêm IRP-0104, UAC-0103 (đọc trạng thái bật / tắt).
- Nút cần bấm lặp (+ / −, tua, xoá lùi): thêm IRP-0106; có giữ để lặp thì thêm ILP-0205.
- Nút nguy hiểm (Xoá): thêm xác nhận trước khi xoá (FDL-0101, FDL-0102).
- Nút trong dialog: thêm UDG-0302, UDG-0303 (nhãn rõ nghĩa, thứ tự nút theo chuẩn nền tảng).
- Nút nổi (`FloatingActionButton`): ISG-0203, UFB-0103 thành bắt buộc; thêm kiểm nút không che mục cuối danh sách khi cuộn (ISC-0101).

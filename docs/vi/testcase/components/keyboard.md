# Keyboard: bàn phím ảo khi gõ vào ô nhập

[English](../../../testcase/components/keyboard.md) · *Tiếng Việt*

Dùng khi: màn có ô nhập; bản đụng tới ô nhập, dialog, bottom sheet, trình chọn ảnh, camera; bản nâng framework hoặc có phiên bản iOS, Android mới.

Nền tảng: Android, iOS, Web trên điện thoại · Cần máy thật: các ca ghi "Tay-máy thật" (vòng đời app, giao diện gốc của iOS, bàn phím kẹt); máy ảo không thay được

Tương ứng: bàn phím của hệ điều hành; Flutter điều khiển qua `FocusNode`, `TextInputType`, `TextInputAction`; web thuộc tính `inputmode`, `enterkeyhint`. Dự án dùng bộ này thì ghi thêm `Lớp:` và `Tệp code:` của ô nhập dùng chung trong dự án.

Bộ này chỉ gồm ca chung cho mọi màn có ô nhập. Mỗi dòng dẫn tới cụm chứa ca trong kho; lấy đúng dòng ca theo mã, không chép nội dung ca sang đây.

## Thiết kế cần ghi trước khi kiểm

Ghi các điểm dưới đây trước khi kiểm; ca ghi "đúng với thiết kế" thì đối chiếu với các điểm này.

- Vào màn: <màn một việc chính, ô chính tự focus (IKB-0102) | màn biểu mẫu, không ô nào tự focus (IKB-0110)>
- Chạm, kéo ngoài ô: mặc định ẩn bàn phím; ghi các nút, vùng là ngoại lệ phải giữ: <nút Gửi của chat | nút định dạng | …>
- Phím Return: <xuống dòng | sang ô kế | Xong | Tìm | Gửi>
- Loại bàn phím từng ô: <chữ | số | email | số điện thoại | …>
- Cách hạ bàn phím trên iOS ở ô số, ô nhiều dòng: <nút trên bàn phím | chạm ra ngoài | kéo>

## 1. Mở bàn phím, loại bàn phím

- [IKB-0101. Chạm ô thì bàn phím mở ngay lần đầu](../catalog/interaction/keyboard.md#01-mở-bàn-phím-loại-bàn-phím): P0, chạy cho mọi ô trên màn
- [IKB-0102. Ô tự focus khi mở màn](../catalog/interaction/keyboard.md#01-mở-bàn-phím-loại-bàn-phím): màn một việc chính; theo "Vào màn" ở trên
- [IKB-0103. Bàn phím số cho ô số](../catalog/interaction/keyboard.md#01-mở-bàn-phím-loại-bàn-phím): ô số, OTP, PIN
- [IKB-0104. Bàn phím đúng loại cho email, URL, số điện thoại](../catalog/interaction/keyboard.md#01-mở-bàn-phím-loại-bàn-phím): theo "Loại bàn phím từng ô" ở trên
- [IKB-0107. Nhãn phím Return đúng việc](../catalog/interaction/keyboard.md#01-mở-bàn-phím-loại-bàn-phím): theo "Phím Return" ở trên
- [IKB-0109. Ô chỉ đọc không mở bàn phím](../catalog/interaction/keyboard.md#01-mở-bàn-phím-loại-bàn-phím): màn có ô chỉ đọc
- [IKB-0110. Màn biểu mẫu không tự mở bàn phím](../catalog/interaction/keyboard.md#01-mở-bàn-phím-loại-bàn-phím): màn biểu mẫu; theo "Vào màn" ở trên

## 2. Đóng bàn phím

- [IKB-0201. Đóng bằng nút Back](../catalog/interaction/keyboard.md#02-đóng-bằng-thao-tác-cơ-bản): P0, Android
- [IKB-0202. Đóng bằng nút Xong](../catalog/interaction/keyboard.md#02-đóng-bằng-thao-tác-cơ-bản)
- [IKB-0203. Chạm vùng trống ngoài ô](../catalog/interaction/keyboard.md#02-đóng-bằng-thao-tác-cơ-bản): theo "Chạm, kéo ngoài ô" ở trên
- [IKB-0204. Nhấn Back hai lần liền](../catalog/interaction/keyboard.md#02-đóng-bằng-thao-tác-cơ-bản): Android
- [IKB-0205. Chạm vào nút, ảnh ngoài ô](../catalog/interaction/keyboard.md#02-đóng-bằng-thao-tác-cơ-bản)
- [IKB-0206. Có ít nhất một cách hạ bàn phím hiển nhiên](../catalog/interaction/keyboard.md#02-đóng-bằng-thao-tác-cơ-bản): iOS
- [IKB-0208. Đóng bằng nút hạ bàn phím của hệ điều hành](../catalog/interaction/keyboard.md#02-đóng-bằng-thao-tác-cơ-bản): P0
- [IKB-0807. Còn khoảng trống sau khi bàn phím đóng](../catalog/interaction/keyboard.md#08-trạng-thái-bất-thường): P0
- [IKB-0808. Bấm đóng liên tục khi bàn phím đang hiện / ẩn](../catalog/interaction/keyboard.md#08-trạng-thái-bất-thường)

Quy tắc chung: thao tác ngoài ô thì bàn phím ẩn. Các ca dưới kiểm ngoại lệ và chỗ giáp ngoại lệ: [Thao tác ngoài ô](../catalog/interaction/keyboard.md#12-thao-tác-ngoài-ô-ẩn-hay-giữ-bàn-phím).

- [IKB-0909. Gửi tin nhắn khi đang gõ](../catalog/interaction/keyboard.md#09-giao-diện-gốc-của-hệ-điều-hành-và-tình-huống-khác): màn chat, giữ bàn phím
- [IKB-1201. Gửi nhiều tin liên tiếp](../catalog/interaction/keyboard.md#12-thao-tác-ngoài-ô-ẩn-hay-giữ-bàn-phím): màn chat
- [IKB-1202. Gửi bằng phím Gửi trên bàn phím](../catalog/interaction/keyboard.md#12-thao-tác-ngoài-ô-ẩn-hay-giữ-bàn-phím): màn chat
- [IKB-1203. Gửi khi mạng chậm hoặc gửi lỗi](../catalog/interaction/keyboard.md#12-thao-tác-ngoài-ô-ẩn-hay-giữ-bàn-phím): màn chat
- [IKB-1204. Mọi dạng của nút Gửi đều giữ bàn phím](../catalog/interaction/keyboard.md#12-thao-tác-ngoài-ô-ẩn-hay-giữ-bàn-phím): màn chat có nhiều loại hội thoại
- [IKB-1205. Nút phục vụ ô đang gõ giữ bàn phím](../catalog/interaction/keyboard.md#12-thao-tác-ngoài-ô-ẩn-hay-giữ-bàn-phím): ô có nút đi kèm
- [IKB-1206. Danh sách tự cuộn không ẩn bàn phím](../catalog/interaction/keyboard.md#12-thao-tác-ngoài-ô-ẩn-hay-giữ-bàn-phím): màn chat
- [IKB-1207. Màn chat: chạm, kéo ngoài khung soạn thì ẩn](../catalog/interaction/keyboard.md#12-thao-tác-ngoài-ô-ẩn-hay-giữ-bàn-phím): màn chat
- [IKB-1208. Gửi khi bàn phím đang ẩn](../catalog/interaction/keyboard.md#12-thao-tác-ngoài-ô-ẩn-hay-giữ-bàn-phím): màn chat
- [IKB-1209. Gửi bình luận xong vẫn giữ bàn phím](../catalog/interaction/keyboard.md#12-thao-tác-ngoài-ô-ẩn-hay-giữ-bàn-phím): khung bình luận, trả lời

## 3. Ô không bị che, cuộn khi đang gõ

- [IKB-0401. Ô đang gõ không bị bàn phím che](../catalog/interaction/keyboard.md#04-cuộn-khi-đang-gõ): P0, ô ở nửa dưới màn
- [IKB-0402. Kéo danh sách khi đang gõ](../catalog/interaction/keyboard.md#04-cuộn-khi-đang-gõ): theo "Chạm, kéo ngoài ô" ở trên
- [IKB-0403. Cuộn tới nút cuối khi bàn phím mở](../catalog/interaction/keyboard.md#04-cuộn-khi-đang-gõ)
- [IKB-0406. Đổi chiều cao bàn phím](../catalog/interaction/keyboard.md#04-cuộn-khi-đang-gõ)
- [IKB-0407. Cuộn nhanh nhiều lần khi đang gõ](../catalog/interaction/keyboard.md#04-cuộn-khi-đang-gõ)
- [IKB-0408. Cuộn danh sách có nhiều ô nhập](../catalog/interaction/keyboard.md#04-cuộn-khi-đang-gõ): màn có nhiều ô
- [UER-0102. Lỗi không bị bàn phím, nút che](../catalog/ui/error_state.md#01-lỗi-ô-nhập)
- [UFB-0102. Không bị bàn phím, thanh dưới che](../catalog/ui/feedback_message.md#01-vị-trí-thời-gian-hiện)

## 4. Chuyển ô

- [IKB-0601. Chuyển ô bằng phím Tiếp](../catalog/interaction/keyboard.md#06-nhiều-ô-nhập-chuyển-ô): màn có nhiều ô
- [IKB-0602. Ô cuối nhấn Xong](../catalog/interaction/keyboard.md#06-nhiều-ô-nhập-chuyển-ô): biểu mẫu dài
- [IKB-0610. Biểu mẫu ngắn: nhấn Gửi ở ô cuối thì gửi](../catalog/interaction/keyboard.md#06-nhiều-ô-nhập-chuyển-ô): biểu mẫu một hai ô
- [IKB-0603. Chạm từ ô này sang ô khác](../catalog/interaction/keyboard.md#06-nhiều-ô-nhập-chuyển-ô): màn có nhiều ô
- [IKB-0604. Chuyển giữa ô chữ và ô số](../catalog/interaction/keyboard.md#06-nhiều-ô-nhập-chuyển-ô): màn có ô chữ và ô số
- [IKB-0605. Ô bị ẩn / xoá khi đang focus](../catalog/interaction/keyboard.md#06-nhiều-ô-nhập-chuyển-ô): ô ẩn theo điều kiện
- [IKB-0606. Xoá hết chữ khi đang gõ](../catalog/interaction/keyboard.md#06-nhiều-ô-nhập-chuyển-ô)
- [IKB-0608. App tự chuyển hoặc bỏ focus](../catalog/interaction/keyboard.md#06-nhiều-ô-nhập-chuyển-ô)
- [IKB-0609. Bấm Gửi form khi đang gõ](../catalog/interaction/keyboard.md#06-nhiều-ô-nhập-chuyển-ô)

## 5. Mở màn khác, lớp khác

- [IKB-0301. Mở màn mới khi đang gõ](../catalog/interaction/keyboard.md#03-điều-hướng-khi-đang-gõ): P0
- [IKB-0302. Quay lại màn trước khi đang gõ](../catalog/interaction/keyboard.md#03-điều-hướng-khi-đang-gõ): P0
- [IKB-0303. Mở màn mới rồi quay lại](../catalog/interaction/keyboard.md#03-điều-hướng-khi-đang-gõ)
- [IKB-0305. Vuốt cạnh để quay lại khi đang gõ](../catalog/interaction/keyboard.md#03-điều-hướng-khi-đang-gõ)
- [IKB-0307. Mở deep link, thông báo khi đang gõ](../catalog/interaction/keyboard.md#03-điều-hướng-khi-đang-gõ)
- [IKB-0501. Mở dialog không có ô nhập khi đang gõ](../catalog/interaction/keyboard.md#05-dialog-bottom-sheet-menu)
- [IKB-0508. Mở bottom sheet không có ô nhập khi đang gõ](../catalog/interaction/keyboard.md#05-dialog-bottom-sheet-menu)
- [IKB-0505. Mở menu khi đang gõ](../catalog/interaction/keyboard.md#05-dialog-bottom-sheet-menu)
- [IKB-0910. Hiện thông báo lỗi / thông báo ngắn khi đang gõ](../catalog/interaction/keyboard.md#09-giao-diện-gốc-của-hệ-điều-hành-và-tình-huống-khác)

## 6. Vòng đời app

- [IKB-0701. Xuống nền rồi quay lại ngay](../catalog/interaction/keyboard.md#07-vòng-đời-app): P0
- [IKB-0702. Để app ở nền lâu](../catalog/interaction/keyboard.md#07-vòng-đời-app)
- [IKB-0703. Khoá máy khi đang gõ](../catalog/interaction/keyboard.md#07-vòng-đời-app)
- [IKB-0704. Chuyển app nhanh nhiều lần](../catalog/interaction/keyboard.md#07-vòng-đời-app): iOS
- [IKB-0705. Xoay màn khi đang gõ](../catalog/interaction/keyboard.md#07-vòng-đời-app): app cho xoay màn
- [IKB-0706. Cuộc gọi đến khi đang gõ](../catalog/interaction/keyboard.md#07-vòng-đời-app)
- [IKB-0911. Nhận thông báo đẩy khi đang gõ](../catalog/interaction/keyboard.md#09-giao-diện-gốc-của-hệ-điều-hành-và-tình-huống-khác)

## 7. Rời màn, rời app rồi quay về

Làm lại từ đầu cho từng ca: rời màn, quay về, thao tác tiếp, xem bàn phím có bị kẹt không.

- [IKB-1101. Mở màn khác trong app, quay về, nhấn Back](../catalog/interaction/keyboard.md#11-rời-màn-rời-app-rồi-quay-về-thao-tác-tiếp)
- [IKB-1102. Mở màn khác trong app, quay về, cuộn và chạm](../catalog/interaction/keyboard.md#11-rời-màn-rời-app-rồi-quay-về-thao-tác-tiếp)
- [IKB-1103. Mở màn hệ thống, quay về, nhấn Back](../catalog/interaction/keyboard.md#11-rời-màn-rời-app-rồi-quay-về-thao-tác-tiếp): P0
- [IKB-1104. Mở màn hệ thống, quay về, cuộn và chạm](../catalog/interaction/keyboard.md#11-rời-màn-rời-app-rồi-quay-về-thao-tác-tiếp): P0
- [IKB-1105. Mở ứng dụng khác, quay về, nhấn Back](../catalog/interaction/keyboard.md#11-rời-màn-rời-app-rồi-quay-về-thao-tác-tiếp)
- [IKB-1106. Mở ứng dụng khác, quay về, cuộn và chạm](../catalog/interaction/keyboard.md#11-rời-màn-rời-app-rồi-quay-về-thao-tác-tiếp)
- [IKB-1107. Đưa app xuống nền, quay về, nhấn Back](../catalog/interaction/keyboard.md#11-rời-màn-rời-app-rồi-quay-về-thao-tác-tiếp): P0
- [IKB-1108. Đưa app xuống nền, quay về, cuộn và chạm](../catalog/interaction/keyboard.md#11-rời-màn-rời-app-rồi-quay-về-thao-tác-tiếp): P0
- [IKB-1109. Quay về rồi chạm lại ô để gõ tiếp](../catalog/interaction/keyboard.md#11-rời-màn-rời-app-rồi-quay-về-thao-tác-tiếp)
- [IKB-1110. Quay về rồi đi tiếp sang màn hoặc tab khác](../catalog/interaction/keyboard.md#11-rời-màn-rời-app-rồi-quay-về-thao-tác-tiếp)

## 8. Bàn phím kẹt, nhấp nháy

Cơ chế, cách soát code và cách sửa: [Hồ sơ lỗi: bàn phím](../known-issues/keyboard.md).

- [IKB-0801. Không có bàn phím khi không ô nào focus](../catalog/interaction/keyboard.md#08-trạng-thái-bất-thường): P0, quan sát suốt buổi kiểm
- [IKB-0802. Bàn phím không tự bật lại](../catalog/interaction/keyboard.md#08-trạng-thái-bất-thường): P0
- [IKB-0803. Bàn phím không nhấp nháy](../catalog/interaction/keyboard.md#08-trạng-thái-bất-thường)
- [IKB-0804. Lưới an toàn khi bàn phím mồ côi](../catalog/interaction/keyboard.md#08-trạng-thái-bất-thường): iOS
- [IKB-0805. Rời màn mà bàn phím không theo sang màn khác](../catalog/interaction/keyboard.md#08-trạng-thái-bất-thường): P0
- [IKB-0806. Bàn phím đóng mà ô còn focus](../catalog/interaction/keyboard.md#08-trạng-thái-bất-thường): P0
- [IKB-0809. Mở, đóng bàn phím 20 lần](../catalog/interaction/keyboard.md#08-trạng-thái-bất-thường)

## 9. Bộ gõ, bàn phím khác

- [IKB-1001. Gõ tiếng Việt có dấu](../catalog/interaction/keyboard.md#10-bộ-gõ-ngôn-ngữ-bàn-phím-rời): P0
- [IKB-1002. Đổi bộ gõ giữa chừng](../catalog/interaction/keyboard.md#10-bộ-gõ-ngôn-ngữ-bàn-phím-rời)
- [IKB-1003. Gợi ý từ, tự sửa](../catalog/interaction/keyboard.md#10-bộ-gõ-ngôn-ngữ-bàn-phím-rời)
- [CSY-0205. Bàn phím bên thứ ba mặc định](../catalog/compatibility/system_settings.md#02-hệ-thống-khác)
- [IKB-1005. Bàn phím rời không bật bàn phím ảo](../catalog/interaction/keyboard.md#10-bộ-gõ-ngôn-ngữ-bàn-phím-rời): máy tính bảng
- [IKB-1006. Bàn phím nổi, tách đôi trên iPad](../catalog/interaction/keyboard.md#10-bộ-gõ-ngôn-ngữ-bàn-phím-rời): iPad
- [IKB-0913. Chọn chữ, dùng menu Sao chép / Dán khi đang gõ](../catalog/interaction/keyboard.md#09-giao-diện-gốc-của-hệ-điều-hành-và-tình-huống-khác)

## 10. Web trên điện thoại

- [IKB-1007. Bàn phím trên web di động](../catalog/interaction/keyboard.md#10-bộ-gõ-ngôn-ngữ-bàn-phím-rời)
- [CBR-0303. Chạm ô nhập không phóng trang](../catalog/compatibility/browser.md#03-trình-duyệt-nhúng-web-trên-điện-thoại)

## Ca riêng

Chưa có. Mọi ca cần đều đã có trong kho; ca thiếu thì thêm vào tệp nhóm nhỏ trong `catalog/` trước (cấp mã mới) rồi dẫn link ở trên.

## Không áp dụng

- Chữ gõ vào ô, giới hạn, báo lỗi (IIP, DVL, DBV): thuộc về [Input](input.md).
- Web trên máy tính: không có bàn phím ảo; chạy nhóm "Trình đọc màn hình, bàn phím rời" của [Input](input.md).
- Chức năng (F), Dữ liệu (D), Hiệu năng (P), Bảo mật (S): không có ca riêng cho bàn phím; gõ bị trễ (PRS-0102) ở [Input](input.md).
- Tương thích (C): ngoài CSY-0205, CBR-0303, chạy lại theo mục "Chạy lại trên ma trận máy" của các tệp Tương thích, nhất là COV-0204 (iOS 26 trở lên).

## Ghi chú cho biến thể

Ca chỉ đúng với một biến thể. Chưa tạo tệp biến thể; khi tạo thì biến thể kế thừa bộ này rồi thêm hoặc bỏ ca.

- Ô số, OTP, PIN trên iOS: IKB-0207 bắt buộc (P1), theo "Cách hạ bàn phím trên iOS" ở trên.
- Ô nhiều dòng, màn soạn nội dung: thêm IKB-0404, IKB-0405, IKB-0306, IKB-0108.
- Ô ngày: thêm IKB-0105.
- Ô mật khẩu: thêm IKB-0106.
- Ô có nút xoá nhanh: thêm IKB-0607.
- Ô trong dialog, bottom sheet: thêm IKB-0503, IKB-0504, IKB-0506, IKB-0509, IKB-0502, IKB-0507.
- Màn có tab: thêm IKB-0304.
- Màn có đầu trang co giãn: thêm IKB-0409.
- Màn mở trình chọn ảnh, camera, tệp, chia sẻ, Cài đặt khi đang gõ: thêm IKB-0901, IKB-0902, IKB-0903, IKB-0904, IKB-0905, IKB-0906, IKB-0907, IKB-0908.
- Màn chat: IKB-0909, IKB-1201–IKB-1204, IKB-1206–IKB-1208 bắt buộc; thêm IKB-0405.
- Màn có chế độ chọn nhiều mục: thêm IKB-0912.
- Bàn phím tiếng Nhật, Trung, Hàn: thêm IKB-1004; web có Enter để gửi thì thêm IKB-1008.

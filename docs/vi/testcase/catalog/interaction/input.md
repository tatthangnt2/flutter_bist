# Nhập liệu, chọn giá trị (Input)

[English](../../../../testcase/catalog/interaction/input.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: IIP · Liên quan: IKB (bàn phím), IFC (focus), ICP (sao chép, dán), DVL (hợp lệ), DBV (biên), DFM (định dạng), DTZ (ngày giờ)
Kiểm thao tác nhập và chọn giá trị: gõ, sửa, xoá, dán, giới hạn độ dài, bộ chọn ngày giờ, danh sách chọn, công tắc, thanh trượt, tự điền. Phần dữ liệu đúng / sai để ở khía cạnh Dữ liệu.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Gõ, sửa, xoá chữ |
| 02 | Giới hạn độ dài, ký tự |
| 03 | Ô nhiều dòng |
| 04 | Bộ chọn ngày giờ |
| 05 | Danh sách chọn, chọn nhiều |
| 06 | Công tắc, ô đánh dấu, nút chọn, thanh trượt |
| 07 | Tự điền, gợi ý |
| 08 | Ô ở trạng thái đặc biệt |

## 01. Gõ, sửa, xoá chữ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IIP-0101 | Gõ chữ hiện đúng trong ô | Ô nhập đang focus | 1. Gõ một chuỗi | Chữ hiện đúng thứ tự, đúng ký tự, không trễ rõ | P0 | Mọi | Tay, Widget, BIST | Liên quan PRS |
| IIP-0102 | Sửa giữa chuỗi | Ô có sẵn chữ | 1. Đặt con trỏ giữa chuỗi 2. Gõ thêm, xoá | Chữ chèn / xoá đúng chỗ con trỏ; con trỏ không nhảy về cuối | P1 | Mọi | Tay | |
| IIP-0103 | Xoá hết bằng nút xoá trong ô | Ô có nút ✕ xoá nhanh | 1. Bấm ✕ | Ô trống; ô vẫn focus (đúng thiết kế); danh sách lọc / tìm theo ô cập nhật | P2 | Mọi | Tay, Widget | |
| IIP-0104 | Giữ phím xoá xoá liên tục | Ô có chữ dài | 1. Giữ phím xoá | Xoá liên tục, tăng tốc theo chuẩn bàn phím; không treo | P3 | Mọi | Tay | |
| IIP-0105 | Hoàn tác, làm lại | Đã gõ / xoá chữ | 1. Hoàn tác: lắc máy (iOS) / Ctrl+Z (web, bàn phím rời) 2. Làm lại: lắc máy lần nữa, chọn làm lại (iOS) / Ctrl+Shift+Z (web, bàn phím rời) | Hoàn tác, làm lại đúng chuẩn hệ điều hành | P3 | Mọi | Tay | |
| IIP-0106 | Giá trị gõ được giữ khi chưa lưu | Đã gõ trong ô | 1. Cuộn ô ra khỏi màn 2. Cuộn lại | Chữ vẫn còn | P1 | Mọi | Tay | Liên quan ISC |

## 02. Giới hạn độ dài, ký tự

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IIP-0201 | Gõ tới giới hạn độ dài | Ô có độ dài tối đa | 1. Gõ tới đúng giới hạn 2. Gõ thêm | Dừng nhận ký tự ở đúng giới hạn; có số đếm ký tự | P1 | Mọi | Tay, Widget, BIST | Liên quan DBV |
| IIP-0202 | Dán chuỗi dài hơn giới hạn | Ô có độ dài tối đa | 1. Dán chuỗi dài hơn giới hạn | Cắt ở đúng giới hạn và báo đã cắt; không lỗi | P1 | Mọi | Tay | Liên quan ICP |
| IIP-0203 | Bộ đếm ký tự cập nhật | Ô có bộ đếm | 1. Gõ, xoá, dán | Bộ đếm đúng sau mỗi thao tác, kể cả emoji, chữ có dấu | P2 | Mọi | Tay | Liên quan DUC |
| IIP-0204 | Ô chặn ký tự không cho phép | Ô chỉ nhận số / chữ không dấu; thiết kế chặn ký tự không cho phép | 1. Gõ ký tự không cho phép 2. Dán chuỗi có ký tự không cho phép | Ký tự không cho phép không vào ô; chữ hợp lệ còn lại không mất | P1 | Mọi | Tay, Widget | |
| IIP-0205 | Ô tự định dạng khi gõ | Ô tiền, số điện thoại, thẻ tự thêm dấu phân cách | 1. Gõ 2. Sửa giữa chuỗi | Dấu phân cách đúng; con trỏ không nhảy sai khi sửa giữa | P2 | Mọi | Tay | Liên quan DFM |

## 03. Ô nhiều dòng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IIP-0301 | Xuống dòng trong ô nhiều dòng | Ô nhiều dòng | 1. Gõ 2. Nhấn Return | Xuống dòng (không gửi), đúng với thiết kế | P1 | Mọi | Tay | |
| IIP-0302 | Ô tự cao lên theo nội dung | Ô nhiều dòng có chiều cao tự giãn | 1. Gõ nhiều dòng | Ô cao dần tới giới hạn rồi cuộn trong ô | P2 | Mọi | Tay | Liên quan IKB-0404 |
| IIP-0303 | Web: Enter gửi, Shift+Enter xuống dòng | Ô soạn tin trên web | 1. Nhấn Enter 2. Nhấn Shift+Enter | Đúng với thiết kế | P2 | Web | Tay | Liên quan IHW |

## 04. Bộ chọn ngày giờ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IIP-0401 | Chọn ngày bằng bộ chọn | Ô ngày | 1. Mở bộ chọn 2. Chọn ngày 3. Xác nhận | Ô hiện đúng ngày đã chọn, đúng định dạng | P1 | Mọi | Tay, BIST | Liên quan DTZ |
| IIP-0402 | Huỷ bộ chọn giữ giá trị cũ | Ô ngày đã có giá trị | 1. Mở bộ chọn 2. Đổi 3. Huỷ | Giá trị cũ giữ nguyên | P2 | Mọi | Tay | |
| IIP-0403 | Ngày không cho chọn bị khoá | Bộ chọn có khoảng cho phép (vd. không chọn ngày quá khứ) | 1. Mở bộ chọn 2. Thử chọn ngày ngoài khoảng | Ngày ngoài khoảng không chọn được, nhìn rõ là khoá | P1 | Mọi | Tay | |
| IIP-0404 | Chọn khoảng từ ngày đến ngày | Ô khoảng ngày | 1. Chọn ngày bắt đầu 2. Thử chọn ngày kết thúc trước ngày bắt đầu 3. Chọn ngày kết thúc sau ngày bắt đầu | Không chọn được ngày kết thúc trước ngày bắt đầu; khoảng hợp lệ được nhận | P1 | Mọi | Tay | |
| IIP-0405 | Chọn giờ | Ô giờ | 1. Chọn giờ, phút 2. Xác nhận | Hiện đúng giờ, đúng kiểu 12 / 24 giờ theo cài đặt | P2 | Mọi | Tay | Liên quan CLC |
| IIP-0406 | Gõ tay ngày (nếu cho phép) | Ô ngày cho gõ tay | 1. Gõ ngày đúng định dạng 2. Gõ sai định dạng | Đúng định dạng thì nhận; sai thì báo | P2 | Mọi | Tay | Liên quan DFM |

## 05. Danh sách chọn, chọn nhiều

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IIP-0501 | Chọn một giá trị trong danh sách | Ô chọn (dropdown) | 1. Mở 2. Chọn một giá trị | Danh sách đóng, ô hiện giá trị đã chọn | P1 | Mọi | Tay, BIST | |
| IIP-0502 | Danh sách mở đúng chỗ, không tràn màn | Ô chọn gần đáy / mép màn | 1. Mở danh sách | Danh sách hiện trọn trong màn, cuộn được nếu dài | P2 | Mọi | Tay | Liên quan UMN |
| IIP-0503 | Tìm trong danh sách chọn | Danh sách chọn có ô tìm | 1. Gõ từ khoá | Danh sách lọc đúng; có / không dấu đúng với thiết kế | P2 | Mọi | Tay | Liên quan FSE |
| IIP-0504 | Chọn nhiều giá trị | Ô cho chọn nhiều | 1. Chọn vài giá trị 2. Bỏ chọn một | Ô hiện đúng các giá trị đang chọn; bỏ chọn đúng | P2 | Mọi | Tay | |
| IIP-0505 | Bỏ chọn về trống (nếu cho phép) | Ô chọn không bắt buộc đã có giá trị | 1. Bỏ chọn | Ô về trống / "Tất cả" đúng với thiết kế | P3 | Mọi | Tay | |
| IIP-0506 | Danh sách chọn dài cuộn được | Danh sách nhiều giá trị | 1. Mở 2. Cuộn bằng vuốt, con lăn, phím mũi tên | Cuộn được tới mọi giá trị | P1 | Mọi | Tay | Liên quan ISC-0105 |
| IIP-0507 | Danh sách chọn nhiều không đóng sau mỗi lần chọn | Ô cho chọn nhiều | 1. Mở 2. Chọn liền 3 giá trị | Danh sách vẫn mở, giữ chỗ cuộn; cả 3 giá trị được chọn | P1 | Mọi | Tay, Widget | Ngoại lệ; liên quan IIP-0501, IIP-0504 |

## 06. Công tắc, ô đánh dấu, nút chọn, thanh trượt

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IIP-0601 | Bật / tắt công tắc, ô đánh dấu | Công tắc / ô đánh dấu | 1. Chạm 2. Chạm lại | Trạng thái đổi ngay mỗi lần chạm; nhãn đi kèm cũng chạm được (đúng thiết kế) | P1 | Mọi | Tay, Widget | |
| IIP-0602 | Nút chọn chỉ một trong nhóm | Nhóm nút chọn (radio) | 1. Chọn A 2. Chọn B | Chỉ B được chọn | P1 | Mọi | Tay, Widget | |
| IIP-0603 | Kéo công tắc | Công tắc hỗ trợ kéo | 1. Kéo núm sang bên kia | Trạng thái đổi khi thả, đúng chuẩn hệ điều hành | P3 | Android, iOS | Tay | |
| IIP-0604 | Kéo thanh trượt | Thanh trượt | 1. Kéo núm 2. Chạm vào một điểm trên thanh | Giá trị đổi đúng theo vị trí; dừng ở bước (nếu có); hiện giá trị (đúng thiết kế) | P2 | Mọi | Tay | |
| IIP-0605 | Thanh trượt ở hai đầu | Thanh trượt | 1. Kéo tới min 2. Kéo tới max | Đạt đúng min, max; không vượt | P2 | Mọi | Tay | Liên quan DBV |
| IIP-0606 | Đổi giá trị bằng trình đọc màn hình, bàn phím | Bật VoiceOver / TalkBack, hoặc web | 1. Đổi công tắc, thanh trượt bằng cử chỉ trình đọc / phím mũi tên | Đổi được; trình đọc đọc giá trị mới | P2 | Mọi | Tay-máy thật | WCAG 2.5.7; liên quan UAC |

## 07. Tự điền, gợi ý

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IIP-0701 | Tự điền tài khoản, mật khẩu | Trình quản lý mật khẩu của hệ điều hành / trình duyệt có tài khoản đã lưu | 1. Chạm ô tài khoản 2. Chọn gợi ý tự điền | Điền đúng cả hai ô; đăng nhập được | P1 | Mọi | Tay-máy thật | |
| IIP-0702 | Lưu mật khẩu sau khi đăng nhập | Đăng nhập lần đầu bằng tài khoản mới | 1. Đăng nhập | Hệ điều hành / trình duyệt hỏi lưu mật khẩu (đúng với thiết kế) | P3 | Mọi | Tay | |
| IIP-0703 | Tự điền mã OTP | Nhận OTP qua SMS / email | 1. Mở ô OTP | Gợi ý / tự điền mã đúng kênh, đúng lúc; không tự điền vào ô khác | P2 | Android, iOS | Tay-máy thật | |
| IIP-0704 | Gợi ý khi gõ (autocomplete) | Ô có gợi ý (địa chỉ, tên, thẻ) | 1. Gõ vài chữ 2. Chọn gợi ý | Gợi ý đúng từ khoá; chọn thì điền đúng; gõ nhanh không hiện gợi ý cũ | P2 | Mọi | Tay | Liên quan FSE |

## 08. Ô ở trạng thái đặc biệt

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IIP-0801 | Ô chỉ đọc không sửa được | Ô chỉ đọc | 1. Chạm, thử gõ, thử dán | Không sửa được; chọn / sao chép được nếu thiết kế cho phép | P1 | Mọi | Tay, Widget | |
| IIP-0802 | Ô vô hiệu không tương tác | Ô vô hiệu | 1. Chạm | Không focus, không bàn phím; nhìn rõ là vô hiệu | P1 | Mọi | Tay, Widget | Liên quan UST |
| IIP-0803 | Ô mật khẩu ẩn / hiện | Ô mật khẩu có nút con mắt | 1. Gõ 2. Bấm hiện 3. Bấm ẩn | Ký tự ẩn mặc định; hiện / ẩn đúng; con trỏ không mất | P1 | Mọi | Tay, Widget | |
| IIP-0804 | Ô có giá trị mặc định, ô có chữ gợi ý | Một ô có giá trị mặc định, một ô trống có chữ gợi ý (placeholder) | 1. Mở màn, xem ô có giá trị mặc định 2. Gõ vào ô trống 3. Xoá hết | Giá trị mặc định đúng và sửa được; chữ gợi ý mất khi gõ, hiện lại khi xoá hết | P2 | Mọi | Tay | |
| IIP-0805 | Ô đang gửi bị khoá | Biểu mẫu đang gửi | 1. Bấm gửi 2. Thử gõ trong lúc gửi | Ô khoá trong lúc gửi; dữ liệu đã gửi đúng như lúc bấm | P2 | Mọi | Tay | Liên quan IRP |

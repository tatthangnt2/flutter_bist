# Bàn phím (Keyboard)

[English](../../../../testcase/catalog/interaction/keyboard.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: IKB · Liên quan: IFC (focus), IIP (nhập liệu), INU (giao diện gốc), ISC (cuộn), RLC (vòng đời), UDG (dialog)
Kiểm bàn phím ảo: mở, đóng, loại bàn phím, che nội dung, tự bật lại, kẹt, bộ gõ.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản (vd. iOS 26+).
Cột "Cách kiểm": Tay (tester trên app), Tay-máy thật (bắt buộc máy thật), Widget (widget test), BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Mở bàn phím, loại bàn phím |
| 02 | Đóng bằng thao tác cơ bản |
| 03 | Điều hướng khi đang gõ |
| 04 | Cuộn khi đang gõ |
| 05 | Dialog, bottom sheet, menu |
| 06 | Nhiều ô nhập, chuyển ô |
| 07 | Vòng đời app |
| 08 | Trạng thái bất thường |
| 09 | Giao diện gốc của hệ điều hành và tình huống khác |
| 10 | Bộ gõ, ngôn ngữ, bàn phím rời |
| 11 | Rời màn, rời app rồi quay về thao tác tiếp |
| 12 | Thao tác ngoài ô: ẩn hay giữ bàn phím |

## 01. Mở bàn phím, loại bàn phím

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IKB-0101 | Chạm ô thì bàn phím mở ngay lần đầu | Màn có ô nhập, bàn phím đang đóng | 1. Chạm vào ô nhập một lần | Ô nhận focus, bàn phím mở ngay ở lần chạm đầu tiên | P0 | Mọi | Tay, Widget | |
| IKB-0102 | Ô tự focus khi mở màn | Màn chỉ có một việc chính (tìm kiếm, soạn tin) | 1. Mở màn | Ô chính focus và bàn phím mở ngay khi mở màn | P2 | Mọi | Tay, Widget | |
| IKB-0103 | Bàn phím số cho ô số | Ô chỉ nhận số (số lượng, OTP, PIN) | 1. Chạm ô | Mở bàn phím số; không gõ được chữ | P1 | Android, iOS | Tay | |
| IKB-0104 | Bàn phím đúng loại cho email, URL, số điện thoại | Ô email / URL / số điện thoại | 1. Chạm từng ô | Bàn phím có @ cho email, / cho URL, bàn phím số điện thoại cho số điện thoại | P2 | Android, iOS | Tay | |
| IKB-0105 | Chạm ô ngày thì mở bộ chọn ngày | Ô ngày có bộ chọn ngày | 1. Chạm ô ngày | Mở bộ chọn ngày; bàn phím không mở | P1 | Mọi | Tay | |
| IKB-0106 | Ô mật khẩu tắt gợi ý và tự sửa | Ô mật khẩu | 1. Chạm ô, gõ vài ký tự | Ký tự bị ẩn; không có gợi ý từ, không tự sửa chữ | P1 | Mọi | Tay | Liên quan SSD |
| IKB-0107 | Nhãn phím Return đúng việc | Ô có phím Return (Tìm, Gửi, Tiếp, Xong) | 1. Chạm ô 2. Xem phím Return | Nhãn phím đúng với hành động của ô | P2 | Android, iOS | Tay | |
| IKB-0108 | Bàn phím emoji | Ô cho phép emoji | 1. Mở bàn phím emoji 2. Chọn vài emoji | Emoji vào ô đúng chỗ con trỏ; ô không giới hạn emoji thì không bị chặn | P2 | Android, iOS | Tay | Liên quan DUC |
| IKB-0109 | Ô chỉ đọc không mở bàn phím | Ô ở trạng thái chỉ đọc / vô hiệu | 1. Chạm ô | Bàn phím không mở; chọn chữ được nếu thiết kế cho phép | P2 | Mọi | Tay, Widget | |
| IKB-0110 | Màn biểu mẫu không tự mở bàn phím | Màn biểu mẫu có nhiều ô | 1. Mở màn | Không ô nào tự focus; bàn phím không mở | P2 | Mọi | Tay, Widget | Liên quan IKB-0102, IFC-0104 |

## 02. Đóng bằng thao tác cơ bản

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IKB-0201 | Đóng bằng nút Back | Ô đang focus, bàn phím đang mở | 1. Nhấn Back (nút hoặc cử chỉ) | Bàn phím đóng; màn không bị đóng | P0 | Android | Tay | |
| IKB-0202 | Đóng bằng nút Xong | Ô một dòng đang focus | 1. Nhấn Xong trên bàn phím | Bàn phím đóng nếu ô là ô cuối, đúng với thiết kế | P1 | Mọi | Tay | |
| IKB-0203 | Chạm vùng trống ngoài ô | Bàn phím đang mở | 1. Chạm vùng trống không có nút | Ô mất focus, bàn phím ẩn; chữ đã gõ còn | P1 | Mọi | Tay, Widget | Quy tắc và ngoại lệ ở cụm 12 |
| IKB-0204 | Nhấn Back hai lần liền | Bàn phím đang mở | 1. Nhấn Back 2. Nhấn Back ngay | Lần 1 đóng bàn phím, lần 2 về màn trước; bàn phím không bật lại | P1 | Android | Tay | |
| IKB-0205 | Chạm vào nút, ảnh ngoài ô | Bàn phím đang mở | 1. Chạm một nút, ảnh, công tắc hoặc hàng danh sách ngoài ô | Hành động chạy ngay ở lần chạm đó; ô mất focus, bàn phím ẩn | P1 | Mọi | Tay, Widget | Quy tắc và ngoại lệ ở cụm 12 |
| IKB-0206 | Có ít nhất một cách hạ bàn phím hiển nhiên | Ô nhiều dòng (Return xuống dòng), màn có nhiều thành phần | 1. Tìm cách hạ bàn phím không dùng phím đặc biệt | Có ít nhất một cách: kéo danh sách, chạm chỗ trống, hoặc nút ẩn bàn phím | P1 | iOS | Tay | |
| IKB-0207 | Ô số trên iOS hạ được bàn phím | Ô số / OTP / PIN đang focus trên iOS | 1. Chạm ra ngoài hoặc tìm nút Xong | Hạ được bàn phím (bàn phím số iOS không có phím Return) | P1 | iOS | Tay | |
| IKB-0208 | Đóng bằng nút hạ bàn phím của hệ điều hành | Bàn phím có nút hạ (Gboard, iPad) đang mở | 1. Bấm nút hạ bàn phím 2. Chạm lại ô | Bàn phím đóng; chạm lại ô thì bàn phím mở ngay, trạng thái focus khớp với bàn phím | P0 | Android, iOS | Tay-máy thật | Flutter issue #123523 |

## 03. Điều hướng khi đang gõ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IKB-0301 | Mở màn mới khi đang gõ | Bàn phím đang mở | 1. Bấm nút mở màn khác | Bàn phím đóng trước hoặc cùng lúc chuyển màn; màn mới không có bàn phím (trừ khi màn mới tự focus) | P0 | Mọi | Tay, Widget | |
| IKB-0302 | Quay lại màn trước khi đang gõ | Bàn phím đang mở | 1. Bấm nút quay lại trên màn | Về màn trước, bàn phím đóng | P0 | Mọi | Tay | |
| IKB-0303 | Mở màn mới rồi quay lại | Đang gõ dở trong ô | 1. Mở màn khác 2. Quay lại | Chữ đã gõ còn; bàn phím đóng, chỉ mở lại khi chạm vào ô | P1 | Mọi | Tay | |
| IKB-0304 | Đổi tab khi đang gõ | Bàn phím đang mở ở một tab | 1. Chạm tab khác | Bàn phím đóng; quay lại tab cũ không tự bật bàn phím (đúng với thiết kế) | P1 | Mọi | Tay | |
| IKB-0305 | Vuốt cạnh để quay lại khi đang gõ | Bàn phím đang mở | 1. Vuốt từ cạnh trái (iOS) / cử chỉ Back (Android) | Về màn trước; bàn phím không còn | P1 | Android, iOS | Tay-máy thật | Liên quan ISG |
| IKB-0306 | Quay lại có thay đổi chưa lưu | Đang gõ dở ở màn soạn | 1. Bấm quay lại 2. Chọn "Bỏ" / "Lưu nháp" 3. Lần khác chọn "Tiếp tục" | Bỏ / Lưu: về màn trước, bàn phím đóng. Tiếp tục: con trỏ về ô, gõ tiếp được | P1 | Mọi | Tay | |
| IKB-0307 | Mở deep link, thông báo khi đang gõ | Bàn phím đang mở | 1. Chạm thông báo / link mở màn khác | Tới màn đích, bàn phím không còn | P2 | Android, iOS | Tay | Liên quan INV, FPU |

## 04. Cuộn khi đang gõ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IKB-0401 | Ô đang gõ không bị bàn phím che | Ô nằm ở nửa dưới màn | 1. Chạm ô | Nội dung tự cuộn để ô (và lỗi dưới ô) nằm trên bàn phím | P0 | Mọi | Tay | |
| IKB-0402 | Kéo danh sách khi đang gõ | Ô nằm trong danh sách cuộn, bàn phím mở | 1. Kéo danh sách | Danh sách cuộn được, bàn phím ẩn, chữ đã gõ còn | P1 | Android, iOS | Tay, Widget | Quy tắc và ngoại lệ ở cụm 12 |
| IKB-0403 | Cuộn tới nút cuối khi bàn phím mở | Màn dài, bàn phím mở | 1. Cuộn xuống cuối | Thấy và bấm được nút cuối cùng (vd. Lưu) | P1 | Mọi | Tay | Liên quan ISC |
| IKB-0404 | Gõ nhiều dòng thì con trỏ luôn thấy | Ô nhiều dòng | 1. Gõ tới khi ô cao hơn phần màn còn lại | Dòng đang gõ luôn nằm trên bàn phím | P1 | Mọi | Tay | |
| IKB-0405 | Thanh công cụ trên bàn phím | Màn có thanh công cụ bám trên bàn phím | 1. Mở bàn phím 2. Đóng bàn phím | Thanh công cụ dịch theo bàn phím, không bị che, không lơ lửng khi bàn phím đóng | P2 | Mọi | Tay | |
| IKB-0406 | Đổi chiều cao bàn phím | Bàn phím đang mở | 1. Đổi sang bàn phím emoji / bộ gõ có thanh gợi ý | Nội dung dịch theo chiều cao mới, ô không bị che | P2 | Android, iOS | Tay | |
| IKB-0407 | Cuộn nhanh nhiều lần khi đang gõ | Bàn phím mở, danh sách dài | 1. Vuốt cuộn nhanh lên xuống nhiều lần | Bàn phím không tự mở lại sau khi đã đóng; danh sách không giật | P1 | Mọi | Tay | |
| IKB-0408 | Cuộn danh sách có nhiều ô nhập | Form / danh sách dài nhiều ô, một ô đang focus | 1. Cuộn qua các ô khác | Focus không tự nhảy sang ô khác; ô đang gõ cuộn khuất vẫn giữ chữ | P1 | Mọi | Tay, Widget | Flutter issue #160331 |
| IKB-0409 | Cuộn màn có tiêu đề co giãn khi đang gõ | Màn có thanh tiêu đề co giãn (NestedScrollView) và ô nhập | 1. Focus ô 2. Cuộn để tiêu đề co / giãn | Bàn phím ẩn một lần khi kéo, không bật lại; chạm lại ô thì ô không bị che | P1 | Mọi | Tay | |

## 05. Dialog, bottom sheet, menu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IKB-0501 | Mở dialog không có ô nhập khi đang gõ | Bàn phím đang mở | 1. Mở dialog / hộp xác nhận | Đúng với thiết kế: bàn phím đóng; dialog không bị bàn phím che | P1 | Mọi | Tay | |
| IKB-0502 | Đóng dialog quay về ô | Đã mở dialog khi đang gõ | 1. Đóng dialog | Về màn cũ, chữ đã gõ còn; bàn phím đóng, chỉ mở lại khi chạm vào ô | P1 | Mọi | Tay | |
| IKB-0503 | Dialog có ô nhập | Dialog / bottom sheet có ô nhập | 1. Chạm ô trong dialog | Bàn phím mở, dialog / sheet dịch lên, nút hành động không bị che | P0 | Mọi | Tay | Liên quan UDG |
| IKB-0504 | Đóng bottom sheet có ô đang gõ | Bottom sheet có ô đang focus | 1. Vuốt xuống / chạm nền để đóng sheet | Sheet và bàn phím cùng đóng; không còn bàn phím trên màn dưới | P0 | Mọi | Tay | |
| IKB-0505 | Mở menu khi đang gõ | Bàn phím đang mở | 1. Mở menu ⋯ / menu thả xuống | Menu hiện đúng chỗ, không bị bàn phím che | P2 | Mọi | Tay | |
| IKB-0506 | Bottom sheet ở nền khi bàn phím mở | Sheet có ô đang focus | 1. Đưa app xuống nền 2. Quay lại | Sheet và bàn phím ở trạng thái đúng, không lệch vị trí | P1 | iOS | Tay-máy thật | Flutter issue #189263; liên quan RLC |
| IKB-0507 | Đóng dialog bằng chạm ra ngoài | Đã mở dialog khi đang gõ | 1. Chạm vùng ngoài dialog | Dialog đóng; bàn phím không tự bật, chỉ mở lại khi chạm vào ô | P1 | Mọi | Tay | Flutter issue #152001 |
| IKB-0508 | Mở bottom sheet không có ô nhập khi đang gõ | Bàn phím đang mở | 1. Mở bottom sheet chỉ có lựa chọn | Bàn phím đóng; sheet hiện đủ, không bị bàn phím che | P1 | Mọi | Tay | |
| IKB-0509 | Bottom sheet có ô nhập | Bottom sheet có ô nhập | 1. Mở sheet 2. Chạm ô | Sheet đẩy lên trên bàn phím; ô và nút xác nhận của sheet không bị che | P1 | Mọi | Tay | Liên quan IKB-0401 |

## 06. Nhiều ô nhập, chuyển ô

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IKB-0601 | Chuyển ô bằng phím Tiếp | Biểu mẫu nhiều ô | 1. Gõ ô đầu 2. Nhấn Tiếp | Focus sang ô kế theo thứ tự hợp lý; bàn phím đổi loại theo ô mới | P1 | Mọi | Tay | Liên quan IFC |
| IKB-0602 | Ô cuối nhấn Xong | Biểu mẫu dài (từ 3 ô), đang ở ô cuối | 1. Nhấn Xong | Bàn phím đóng; biểu mẫu chưa gửi | P1 | Mọi | Tay | |
| IKB-0603 | Chạm từ ô này sang ô khác | Bàn phím đang mở ở ô A | 1. Chạm ô B | Focus sang B; bàn phím không đóng rồi mở lại (không nhấp nháy) | P1 | Mọi | Tay | |
| IKB-0604 | Chuyển giữa ô chữ và ô số | Ô A chữ, ô B số | 1. Chạm A 2. Chạm B | Bàn phím đổi loại ngay, không đóng mở | P2 | Android, iOS | Tay | |
| IKB-0605 | Ô bị ẩn / xoá khi đang focus | Ô đang focus sẽ ẩn theo điều kiện | 1. Làm điều kiện khiến ô ẩn | Bàn phím đóng; không kẹt | P1 | Mọi | Tay, Widget | Liên quan IFC |
| IKB-0606 | Xoá hết chữ khi đang gõ | Ô đang focus có chữ | 1. Xoá từng ký tự đến hết | Bàn phím vẫn mở, ô giữ focus, gõ tiếp được | P1 | Mọi | Tay | |
| IKB-0607 | Bấm nút xoá nhanh trong ô | Ô có nút xoá (×), đang gõ | 1. Bấm × | Chữ xoá hết; ô giữ focus, bàn phím vẫn mở, gõ tiếp được | P1 | Mọi | Tay | Ngoại lệ của cụm 12 |
| IKB-0608 | App tự chuyển hoặc bỏ focus | Màn có chỗ app tự chuyển focus (sau khi quét mã, sau khi chọn mục) | 1. Làm thao tác gây chuyển focus | Bàn phím theo đúng ô mới; bỏ focus thì bàn phím đóng | P1 | Mọi | Widget, Tay | |
| IKB-0609 | Bấm Gửi form khi đang gõ | Form có ô đang gõ | 1. Bấm Gửi với dữ liệu hợp lệ 2. Bấm Gửi với dữ liệu lỗi | Bàn phím đóng; khi báo lỗi không tự mở lại, trừ khi thiết kế đưa focus tới ô lỗi | P1 | Mọi | Tay | Liên quan IFC |
| IKB-0610 | Biểu mẫu ngắn: nhấn Gửi ở ô cuối thì gửi | Biểu mẫu một hai ô (đăng nhập, tìm kiếm), đang ở ô cuối | 1. Nhấn Gửi / Tìm trên bàn phím | Biểu mẫu được gửi như bấm nút chính; bàn phím đóng | P1 | Mọi | Tay | Liên quan IKB-0602, IKB-0107 |

## 07. Vòng đời app

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IKB-0701 | Xuống nền rồi quay lại ngay | Bàn phím đang mở | 1. Vuốt về màn chính / chuyển app 2. Quay lại ngay | Chữ còn; bàn phím ở trạng thái đúng (mở lại cùng ô hoặc đóng), không kẹt | P0 | Android, iOS | Tay-máy thật | Liên quan RLC |
| IKB-0702 | Để app ở nền lâu | Bàn phím đang mở | 1. Đưa app xuống nền 1 phút trở lên 2. Quay lại | Chữ đã gõ còn; bàn phím mở lại cùng ô hoặc đã đóng, không kẹt | P1 | Android, iOS | Tay-máy thật | |
| IKB-0703 | Khoá máy khi đang gõ | Bàn phím đang mở | 1. Khoá máy 2. Mở khoá | Mở khoá về đúng màn, chữ đã gõ còn; bàn phím mở lại cùng ô hoặc đã đóng, không kẹt | P1 | Android, iOS | Tay-máy thật | |
| IKB-0704 | Chuyển app nhanh nhiều lần | Bàn phím đang mở | 1. Chuyển qua lại giữa app và app khác 5 lần liền | Bàn phím không kẹt, không nhấp nháy | P2 | iOS | Tay-máy thật | Flutter issue #189051 |
| IKB-0705 | Xoay màn khi đang gõ | Bàn phím đang mở | 1. Xoay máy | Bàn phím đổi theo hướng mới, ô vẫn focus, không bị che | P2 | Android, iOS | Tay | Liên quan COR |
| IKB-0706 | Cuộc gọi đến khi đang gõ | Bàn phím đang mở | 1. Nhận cuộc gọi 2. Kết thúc, quay lại app | Chữ còn; bàn phím ở trạng thái đúng | P2 | Android, iOS | Tay-máy thật | Liên quan RIR |

## 08. Trạng thái bất thường

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IKB-0801 | Không có bàn phím khi không ô nào focus | Bất kỳ màn nào | 1. Quan sát sau mọi thao tác trong các cụm trên | Không bao giờ thấy bàn phím khi không ô nào focus (không con trỏ, không viền) | P0 | Mọi | Tay | |
| IKB-0802 | Bàn phím không tự bật lại | Ô đang focus, bàn phím mở | 1. Đóng bàn phím 2. Thao tác khác (cuộn, chạm nút) | Bàn phím không tự mở lại khi không chạm ô | P0 | Mọi | Tay | |
| IKB-0803 | Bàn phím không nhấp nháy | Đang thao tác chuyển ô, mở dialog | 1. Quan sát khi chuyển ô, mở / đóng lớp | Bàn phím không đóng mở liên tục | P1 | Mọi | Tay | |
| IKB-0804 | Lưới an toàn khi bàn phím mồ côi | Đã gặp bàn phím mà không ô nào focus | 1. Chạm chỗ trống 2. Kéo danh sách 3. Quay về màn trước | Bàn phím tự hạ trong khoảng 1 giây (nếu app có lưới an toàn); không phải tắt app | P1 | iOS | Tay-máy thật | |
| IKB-0805 | Rời màn mà bàn phím không theo sang màn khác | Bàn phím đang mở | 1. Rời màn bằng mọi cách (nút, cử chỉ, thông báo) | Màn mới không còn bàn phím của màn cũ | P0 | Mọi | Tay | |
| IKB-0806 | Bàn phím đóng mà ô còn focus | Bàn phím đang mở | 1. Hạ bàn phím bằng nút hệ thống / Back 2. Chạm lại ô | Chạm lại ô thì bàn phím mở ngay | P0 | Android, iOS | Tay-máy thật | Flutter issue #181474 |
| IKB-0807 | Còn khoảng trống sau khi bàn phím đóng | Màn có nội dung sát đáy | 1. Đóng bàn phím bằng các cách (Back, Xong, chạm ngoài) | Bố cục về như cũ, không còn khoảng trống ở chỗ bàn phím | P0 | Mọi | Tay, Widget | |
| IKB-0808 | Bấm đóng liên tục khi bàn phím đang hiện / ẩn | Bàn phím đang chạy hiệu ứng mở hoặc đóng | 1. Bấm đóng nhiều lần thật nhanh | Không treo, màn vẫn nhận chạm | P1 | Android, iOS | Tay-máy thật | |
| IKB-0809 | Mở, đóng bàn phím 20 lần | Màn có ô nhập | 1. Lặp chạm ô rồi đóng 20 lần | Không lỗi focus, không kẹt bàn phím, giao diện không lệch | P1 | Mọi | Tay | |

## 09. Giao diện gốc của hệ điều hành và tình huống khác

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IKB-0901 | Mở trình chọn ảnh khi đang gõ | Ô đang focus, bàn phím mở | 1. Gõ vài chữ 2. Bấm nút chọn ảnh 3. Chọn ảnh, xác nhận | Về màn cũ: bàn phím đã đóng, hoặc ô vẫn focus và hạ được; không kẹt | P0 | iOS 26+ | Tay-máy thật | Liên quan INU |
| IKB-0902 | Huỷ trình chọn ảnh khi đang gõ | Ô đang focus, bàn phím mở | 1. Bấm nút chọn ảnh 2. Bấm Huỷ / ✕ | Về màn cũ không có ảnh mới; bàn phím đã đóng, hoặc ô vẫn focus và hạ được; không kẹt | P0 | iOS 26+ | Tay-máy thật | |
| IKB-0903 | Mở camera khi đang gõ | Ô đang focus, bàn phím mở | 1. Bấm nút camera 2. Chụp, xác nhận; lần khác huỷ | Về màn cũ có ảnh vừa chụp (hoặc không, khi huỷ); bàn phím đã đóng hoặc ô vẫn focus; không kẹt | P1 | iOS 26+ | Tay-máy thật | |
| IKB-0904 | Mở trình chọn tệp khi đang gõ | Ô đang focus, bàn phím mở | 1. Bấm đính kèm tệp 2. Chọn hoặc huỷ | Về màn cũ có tệp đã chọn (hoặc không, khi huỷ); bàn phím đã đóng hoặc ô vẫn focus; không kẹt | P1 | iOS 26+ | Tay-máy thật | |
| IKB-0905 | Mở bảng chia sẻ, trình duyệt trong app khi đang gõ | Ô đang focus, bàn phím mở | 1. Mở bảng chia sẻ / link trong app 2. Đóng | Đóng bảng chia sẻ / trình duyệt về màn cũ; bàn phím đã đóng hoặc ô vẫn focus; không kẹt | P1 | iOS 26+ | Tay-máy thật | |
| IKB-0906 | Mở Cài đặt hệ thống khi đang gõ | Ô đang focus, bàn phím mở | 1. Bấm nút mở Cài đặt (vd. cấp quyền) 2. Quay lại app | Quay lại app về màn cũ, chữ còn; bàn phím đã đóng hoặc ô vẫn focus; không kẹt | P2 | iOS 26+ | Tay-máy thật | |
| IKB-0907 | Thêm ảnh, xuống nền, thoát bỏ | Đang soạn, bàn phím mở | 1. Gõ vài từ 2. Chọn thêm ảnh 3. Đưa app ra nền 4. Mở lại 5. Thoát, chọn "Bỏ" | Về màn trước, không còn bàn phím | P0 | iOS 26+ | Tay-máy thật | |
| IKB-0908 | Hộp hỏi quyền khi đang gõ | Tính năng xin quyền lần đầu khi ô đang focus | 1. Kích hoạt tính năng 2. Cho phép / từ chối | Về màn cũ, bàn phím không kẹt | P2 | Android, iOS | Tay-máy thật | Liên quan SOP |
| IKB-0909 | Gửi tin nhắn khi đang gõ | Màn chat, đang gõ | 1. Bấm Gửi | Tin gửi đi, ô trống; ô giữ focus, bàn phím vẫn mở để gõ tiếp ngay | P1 | Mọi | Tay, Widget | Ngoại lệ của cụm 12 |
| IKB-0910 | Hiện thông báo lỗi / thông báo ngắn khi đang gõ | Đang gõ | 1. Gây lỗi kiểm tra hoặc thông báo ngắn | Ô giữ focus, bàn phím không đóng mở; thông báo không bị bàn phím che | P1 | Mọi | Tay | Liên quan UFB |
| IKB-0911 | Nhận thông báo đẩy khi đang gõ | Đang gõ | 1. Nhận thông báo, không chạm vào | Bàn phím và ô giữ nguyên, gõ tiếp được | P2 | Android, iOS | Tay-máy thật | Liên quan FPU |
| IKB-0912 | Bật chế độ chọn mục khi đang gõ | Màn có chế độ chọn nhiều mục | 1. Bật chế độ chọn | Bàn phím đóng, ô không còn focus | P2 | Mọi | Tay | |
| IKB-0913 | Chọn chữ, dùng menu Sao chép / Dán khi đang gõ | Ô có chữ, đang gõ | 1. Chọn chữ 2. Sao chép, dán | Menu hiện đúng chỗ, không bị bàn phím che; sau khi dán bàn phím vẫn mở | P2 | Mọi | Tay | Liên quan ICP |

## 10. Bộ gõ, ngôn ngữ, bàn phím rời

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IKB-1001 | Gõ tiếng Việt có dấu | Bộ gõ tiếng Việt (Telex, VNI, bàn phím hệ thống) | 1. Gõ câu có dấu 2. Sửa giữa câu | Chữ đúng dấu, không lặp ký tự, không mất chữ khi sửa giữa câu | P0 | Mọi | Tay | Liên quan DUC |
| IKB-1002 | Đổi bộ gõ giữa chừng | Đang gõ | 1. Đổi sang bàn phím ngôn ngữ khác 2. Gõ tiếp | Gõ đúng ngôn ngữ mới; chữ đã gõ còn nguyên | P2 | Android, iOS | Tay | |
| IKB-1003 | Gợi ý từ, tự sửa | Ô thường, bàn phím có gợi ý | 1. Gõ một từ, chọn gợi ý | Từ được thay đúng, không chèn ký tự lạ | P2 | Android, iOS | Tay | |
| IKB-1004 | Bộ gõ ghép chữ (CJK) | Bàn phím tiếng Nhật / Trung / Hàn | 1. Gõ, chọn chữ trong khung ghép | Chữ chỉ vào ô sau khi chọn xong; giới hạn độ dài không cắt giữa lúc ghép | P3 | Android, iOS | Tay | |
| IKB-1005 | Bàn phím rời không bật bàn phím ảo | Máy tính bảng / điện thoại nối bàn phím rời | 1. Chạm ô 2. Gõ bằng bàn phím rời | Gõ được; bàn phím ảo không che màn (đúng với hệ điều hành) | P2 | Android, iOS | Tay-máy thật | Liên quan IHW, CPH |
| IKB-1006 | Bàn phím nổi, tách đôi trên iPad | iPad, bàn phím nổi / tách | 1. Đổi bàn phím sang nổi / tách 2. Gõ | Nội dung không bị dịch sai, ô không bị che | P3 | iOS | Tay-máy thật | |
| IKB-1007 | Bàn phím trên web di động | Trình duyệt trên điện thoại | 1. Chạm ô 2. Gõ 3. Đóng bàn phím | Ô không bị che; trang không bị phóng to lệch khi chạm ô; đóng bàn phím bố cục trở lại | P1 | Web | Tay | Liên quan CBR |
| IKB-1008 | Enter khi bộ gõ đang ghép chữ thì không gửi | Ô có Enter để gửi, bộ gõ đang ghép chữ (Nhật, Trung, Hàn) | 1. Gõ dở một từ 2. Nhấn Enter để chốt từ | Từ được chốt vào ô, tin chưa gửi; Enter lần nữa mới gửi | P1 | Web | Tay | Ngoại lệ; liên quan IIP-0303, IKB-1004 |

## 11. Rời màn, rời app rồi quay về thao tác tiếp

Mỗi cách rời màn làm lại từ đầu với từng thao tác, vì thao tác trước có thể đã gỡ bàn phím kẹt.

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IKB-1101 | Mở màn khác trong app, quay về, nhấn Back | Ô đang focus, bàn phím mở | 1. Bấm nút mở màn khác trong app 2. Quay về màn đang gõ 3. Nhấn Back (nút trên màn, cử chỉ, nút hệ thống) | Bàn phím không kẹt: không còn bàn phím mà không ô nào focus; Back về đúng màn trước và màn đó không có bàn phím (Android: lần Back đầu có thể chỉ đóng bàn phím) | P1 | Android, iOS | Tay-máy thật | Liên quan IKB-0303 |
| IKB-1102 | Mở màn khác trong app, quay về, cuộn và chạm | Ô đang focus, bàn phím mở | 1. Bấm nút mở màn khác trong app 2. Quay về màn đang gõ 3. Cuộn nội dung 4. Chạm chỗ trống, chạm một nút | Bàn phím không kẹt: không còn bàn phím mà không ô nào focus; danh sách cuộn được, cuộn hoặc chạm ra ngoài thì bàn phím ẩn, nút có tác dụng | P1 | Android, iOS | Tay-máy thật | Liên quan IKB-0303 |
| IKB-1103 | Mở màn hệ thống, quay về, nhấn Back | Ô đang focus, bàn phím mở | 1. Mở màn hệ thống từ app (chọn ảnh, camera, chọn tệp, chia sẻ, Cài đặt), mỗi loại một lượt 2. Quay về màn đang gõ 3. Nhấn Back (nút trên màn, cử chỉ, nút hệ thống) | Bàn phím không kẹt: không còn bàn phím mà không ô nào focus; Back về đúng màn trước và màn đó không có bàn phím (Android: lần Back đầu có thể chỉ đóng bàn phím) | P0 | Android, iOS | Tay-máy thật | Liên quan IKB-0901–IKB-0906, INU |
| IKB-1104 | Mở màn hệ thống, quay về, cuộn và chạm | Ô đang focus, bàn phím mở | 1. Mở màn hệ thống từ app (chọn ảnh, camera, chọn tệp, chia sẻ, Cài đặt), mỗi loại một lượt 2. Quay về màn đang gõ 3. Cuộn nội dung 4. Chạm chỗ trống, chạm một nút | Bàn phím không kẹt: không còn bàn phím mà không ô nào focus; danh sách cuộn được, cuộn hoặc chạm ra ngoài thì bàn phím ẩn, nút có tác dụng | P0 | Android, iOS | Tay-máy thật | Liên quan IKB-0901–IKB-0906, INU |
| IKB-1105 | Mở ứng dụng khác, quay về, nhấn Back | Ô đang focus, bàn phím mở | 1. Từ app mở ứng dụng khác (link mở trình duyệt, bản đồ, gọi điện, gửi thư) 2. Quay về màn đang gõ 3. Nhấn Back (nút trên màn, cử chỉ, nút hệ thống) | Bàn phím không kẹt: không còn bàn phím mà không ô nào focus; Back về đúng màn trước và màn đó không có bàn phím (Android: lần Back đầu có thể chỉ đóng bàn phím) | P1 | Android, iOS | Tay-máy thật | Liên quan IKB-0905 |
| IKB-1106 | Mở ứng dụng khác, quay về, cuộn và chạm | Ô đang focus, bàn phím mở | 1. Từ app mở ứng dụng khác (link mở trình duyệt, bản đồ, gọi điện, gửi thư) 2. Quay về màn đang gõ 3. Cuộn nội dung 4. Chạm chỗ trống, chạm một nút | Bàn phím không kẹt: không còn bàn phím mà không ô nào focus; danh sách cuộn được, cuộn hoặc chạm ra ngoài thì bàn phím ẩn, nút có tác dụng | P1 | Android, iOS | Tay-máy thật | Liên quan IKB-0905 |
| IKB-1107 | Đưa app xuống nền, quay về, nhấn Back | Ô đang focus, bàn phím mở | 1. Đưa app xuống nền (về màn chính, chuyển sang app khác); lượt khác để ở nền 1 phút 2. Mở lại app 3. Nhấn Back (nút trên màn, cử chỉ, nút hệ thống) | Bàn phím không kẹt: không còn bàn phím mà không ô nào focus; Back về đúng màn trước và màn đó không có bàn phím (Android: lần Back đầu có thể chỉ đóng bàn phím) | P0 | Android, iOS | Tay-máy thật | Liên quan IKB-0701, IKB-0702, RLC |
| IKB-1108 | Đưa app xuống nền, quay về, cuộn và chạm | Ô đang focus, bàn phím mở | 1. Đưa app xuống nền (về màn chính, chuyển sang app khác); lượt khác để ở nền 1 phút 2. Mở lại app 3. Cuộn nội dung 4. Chạm chỗ trống, chạm một nút | Bàn phím không kẹt: không còn bàn phím mà không ô nào focus; danh sách cuộn được, cuộn hoặc chạm ra ngoài thì bàn phím ẩn, nút có tác dụng | P0 | Android, iOS | Tay-máy thật | Liên quan IKB-0701, IKB-0702, RLC |
| IKB-1109 | Quay về rồi chạm lại ô để gõ tiếp | Ô đang focus, bàn phím mở | 1. Rời màn bằng từng cách ở IKB-1101, IKB-1103, IKB-1105, IKB-1107 2. Quay về 3. Chạm lại ô, gõ 4. Hạ bàn phím | Bàn phím mở ngay ở lần chạm đầu, chữ vào đúng ô, chữ cũ còn; hạ bàn phím được | P1 | Android, iOS | Tay-máy thật | Liên quan IKB-0806 |
| IKB-1110 | Quay về rồi đi tiếp sang màn hoặc tab khác | Ô đang focus, bàn phím mở | 1. Rời màn bằng từng cách ở IKB-1101, IKB-1103, IKB-1105, IKB-1107 2. Quay về 3. Mở màn khác hoặc đổi tab | Màn mới không còn bàn phím của màn cũ, thao tác bình thường | P1 | Android, iOS | Tay-máy thật | Liên quan IKB-0805 |

## 12. Thao tác ngoài ô: ẩn hay giữ bàn phím

**Quy tắc chung:** ô đang focus mà người dùng chạm hoặc kéo ở ngoài ô (chỗ trống, nút, ảnh, hàng danh sách, cuộn) thì ô mất focus và bàn phím ẩn; hành động của nút vẫn chạy ngay ở lần chạm đó.

**Ngoại lệ, giữ bàn phím:** nút Gửi của khung nhắn tin; nút phục vụ chính ô đang gõ (xoá nhanh, hiện mật khẩu, định dạng chữ, gợi ý nhắc tên); chạm sang ô nhập khác. Ngoại lệ khác thì sản phẩm phải ghi rõ, không ghi thì theo quy tắc chung.

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IKB-1201 | Gửi nhiều tin liên tiếp | Màn chat, ô soạn đang focus | 1. Gõ, bấm Gửi 2. Gõ tiếp ngay, không chạm lại ô 3. Lặp 5 lần | Bàn phím mở suốt, không nhấp nháy; mỗi lần gõ chữ vào ô ngay; 5 tin gửi đủ, đúng thứ tự | P1 | Mọi | Tay, Widget | Ngoại lệ; liên quan IKB-0909, IKB-0803 |
| IKB-1202 | Gửi bằng phím Gửi trên bàn phím | Màn chat, phím Return là "Gửi" | 1. Gõ 2. Nhấn phím Gửi trên bàn phím 3. Gõ tiếp | Tin gửi đi, bàn phím vẫn mở, gõ tiếp được ngay | P1 | Android, iOS | Tay, Widget | Ngoại lệ; liên quan IKB-0107 |
| IKB-1203 | Gửi khi mạng chậm hoặc gửi lỗi | Màn chat, đang gõ, mạng chậm / mất mạng | 1. Bấm Gửi 2. Gõ tiếp khi tin trước chưa gửi xong hoặc báo lỗi | Bàn phím vẫn mở trong lúc chờ và khi báo lỗi; chữ đang gõ không mất | P1 | Mọi | Tay | Ngoại lệ; liên quan IKB-0910, CNW |
| IKB-1204 | Mọi dạng của nút Gửi đều giữ bàn phím | App có nhiều loại hội thoại, hoặc nút Gửi có menu nhấn giữ, đổi thành nút khác khi ô trống | 1. Ở từng loại hội thoại, gõ rồi bấm Gửi 2. Làm lại với từng dạng của nút | Mọi loại, mọi dạng đều giữ bàn phím như nhau | P1 | Mọi | Tay, Widget | Ngoại lệ; dễ sót khi chỉ một loại hội thoại có thêm menu |
| IKB-1205 | Nút phục vụ ô đang gõ giữ bàn phím | Ô đang focus, có nút định dạng chữ, gợi ý nhắc tên, hiện mật khẩu | 1. Bấm từng nút 2. Gõ tiếp | Nút chạy; ô giữ focus, bàn phím vẫn mở, con trỏ đúng chỗ | P1 | Mọi | Tay, Widget | Ngoại lệ; liên quan IKB-0607, IKB-0405 |
| IKB-1206 | Danh sách tự cuộn không ẩn bàn phím | Màn chat, đang gõ | 1. Nhận tin mới 2. Gửi một tin để danh sách tự cuộn xuống cuối | Danh sách tự cuộn; bàn phím và ô giữ nguyên vì người dùng không kéo | P1 | Mọi | Tay, Widget | Ngoại lệ; liên quan IKB-0402 |
| IKB-1207 | Màn chat: chạm, kéo ngoài khung soạn thì ẩn | Màn chat, đang gõ dở | 1. Kéo danh sách tin 2. Chạm lại ô 3. Chạm chỗ trống hoặc một tin | Bàn phím ẩn theo quy tắc chung; chữ đang gõ còn | P1 | Android, iOS | Tay, Widget | Giáp ngoại lệ; liên quan IKB-0203, IKB-0402 |
| IKB-1208 | Gửi khi bàn phím đang ẩn | Màn chat, ô có chữ, bàn phím đã ẩn | 1. Bấm Gửi | Tin gửi đi; bàn phím không tự bật lên | P2 | Android, iOS | Tay, Widget | Giáp ngoại lệ; liên quan IKB-0802 |
| IKB-1209 | Gửi bình luận xong vẫn giữ bàn phím | Khung bình luận, trả lời dưới bài viết, ô đang focus | 1. Gõ, bấm Gửi 2. Gõ tiếp ngay, không chạm lại ô | Bình luận gửi đi; bàn phím vẫn mở, ô trống và vẫn focus, gõ tiếp được ngay | P1 | Mọi | Tay, Widget | Ngoại lệ; liên quan IKB-0909, IKB-1201 |

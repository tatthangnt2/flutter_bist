# Danh mục khía cạnh và nhóm nhỏ

[English](../../../testcase/catalog/README.md) · *Tiếng Việt*

Danh mục 8 khía cạnh kiểm thử, các nhóm, mã và số ca. Mã ca gồm 1 chữ khía cạnh, 2 chữ nhóm nhỏ, 2 số cụm, 2 số ca: `IKB-0201` là ca 01 của cụm 02, nhóm Bàn phím (KB), khía cạnh Tương tác (I). Mã đã cấp không đổi, không dùng lại.

Số ca do `scripts/update-catalog.py` đếm, không sửa tay.

| Khía cạnh | Mã | Thư mục | Số nhóm nhỏ | Số ca |
|---|---|---|---|---|
| Tương tác (Interaction) | I | `interaction/` | 17 | 428 |
| Giao diện (UI) | U | `ui/` | 16 | 248 |
| Dữ liệu (Data) | D | `data/` | 16 | 211 |
| Ổn định và phục hồi (Reliability) | R | `reliability/` | 11 | 122 |
| Chức năng (Function) | F | `function/` | 16 | 163 |
| Tương thích (Compatibility) | C | `compatibility/` | 12 | 107 |
| Bảo mật (Security) | S | `security/` | 14 | 150 |
| Hiệu năng (Performance) | P | `performance/` | 13 | 85 |
| **Tổng** | | | **115** | **1514** |

## I – Tương tác (Interaction)

| Mã | Tệp | Nhóm nhỏ | Số ca | Trạng thái |
|---|---|---|---|---|
| ITA | [`tap.md`](interaction/tap.md) | Chạm | 23 | Có |
| IDB | [`double_tap.md`](interaction/double_tap.md) | Chạm hai lần | 13 | Có |
| ILP | [`long_press.md`](interaction/long_press.md) | Nhấn giữ | 20 | Có |
| ISW | [`swipe.md`](interaction/swipe.md) | Vuốt trên một mục | 17 | Có |
| IDR | [`drag.md`](interaction/drag.md) | Kéo thả | 15 | Có |
| ISC | [`scroll.md`](interaction/scroll.md) | Cuộn nội dung | 38 | Có |
| IPN | [`pinch.md`](interaction/pinch.md) | Chụm, nhiều ngón: phóng to, thu nhỏ, xoay | 12 | Có |
| IKB | [`keyboard.md`](interaction/keyboard.md) | Bàn phím ảo | 108 | Có |
| IFC | [`focus.md`](interaction/focus.md) | Focus | 23 | Có |
| INV | [`navigation.md`](interaction/navigation.md) | Điều hướng | 32 | Có |
| IIP | [`input.md`](interaction/input.md) | Nhập liệu, chọn giá trị | 42 | Có |
| ICP | [`select_copy.md`](interaction/select_copy.md) | Chọn chữ, sao chép, dán | 17 | Có |
| IHW | [`hardware_key.md`](interaction/hardware_key.md) | Nút cứng, bàn phím rời | 9 | Có |
| ISG | [`system_gesture.md`](interaction/system_gesture.md) | Cử chỉ hệ thống | 9 | Có |
| INU | [`native_ui.md`](interaction/native_ui.md) | Giao diện gốc của hệ điều hành | 19 | Có |
| IRP | [`rapid_repeat.md`](interaction/rapid_repeat.md) | Thao tác nhanh, lặp, chồng nhau | 20 | Có |
| IPT | [`pointer.md`](interaction/pointer.md) | Con trỏ: chuột, bàn di, con lăn, hover | 11 | Có |

## U – Giao diện (UI)

| Mã | Tệp | Nhóm nhỏ | Số ca | Trạng thái |
|---|---|---|---|---|
| ULY | [`layout.md`](ui/layout.md) | Bố cục, căn chỉnh, vùng an toàn | 13 | Có |
| USZ | [`size_spacing.md`](ui/size_spacing.md) | Kích thước, khoảng cách | 11 | Có |
| UCO | [`color.md`](ui/color.md) | Màu, giao diện sáng / tối | 9 | Có |
| UTY | [`typography.md`](ui/typography.md) | Kiểu chữ | 11 | Có |
| UIC | [`image_icon.md`](ui/image_icon.md) | Hình ảnh, biểu tượng | 24 | Có |
| UTX | [`text_content.md`](ui/text_content.md) | Nội dung chữ, cắt chữ, tràn chữ | 19 | Có |
| UST | [`state.md`](ui/state.md) | Trạng thái: thường, nhấn, chọn, vô hiệu, focus, hover | 18 | Có |
| ULD | [`loading.md`](ui/loading.md) | Đang tải, tiến trình | 19 | Có |
| UEM | [`empty_state.md`](ui/empty_state.md) | Không có dữ liệu | 10 | Có |
| UER | [`error_state.md`](ui/error_state.md) | Hiển thị lỗi | 12 | Có |
| UDG | [`dialog_popup.md`](ui/dialog_popup.md) | Dialog, popup, bottom sheet | 34 | Có |
| UMN | [`menu_tooltip.md`](ui/menu_tooltip.md) | Menu, tooltip | 13 | Có |
| URE | [`responsive.md`](ui/responsive.md) | Bố cục theo cỡ màn | 9 | Có |
| UAC | [`accessibility.md`](ui/accessibility.md) | Khả năng tiếp cận | 27 | Có |
| UFB | [`feedback_message.md`](ui/feedback_message.md) | Thông báo ngắn: snackbar, toast, banner | 11 | Có |
| UAN | [`animation.md`](ui/animation.md) | Hiệu ứng chuyển động, chuyển màn | 8 | Có |

## D – Dữ liệu (Data)

| Mã | Tệp | Nhóm nhỏ | Số ca | Trạng thái |
|---|---|---|---|---|
| DVL | [`validation.md`](data/validation.md) | Hợp lệ, không hợp lệ | 23 | Có |
| DNL | [`empty_null.md`](data/empty_null.md) | Rỗng, null, khoảng trắng | 14 | Có |
| DBV | [`boundary.md`](data/boundary.md) | Biên, giới hạn | 17 | Có |
| DFM | [`format.md`](data/format.md) | Định dạng (email, số điện thoại, tiền, số) | 20 | Có |
| DTZ | [`datetime.md`](data/datetime.md) | Ngày giờ, múi giờ, lịch | 18 | Có |
| DCV | [`conversion.md`](data/conversion.md) | Chuyển đổi dữ liệu | 11 | Có |
| DST | [`storage.md`](data/storage.md) | Lưu, đọc lại | 14 | Có |
| DSY | [`sync.md`](data/sync.md) | Đồng bộ, offline | 13 | Có |
| DDU | [`duplicate.md`](data/duplicate.md) | Trùng lặp | 8 | Có |
| DIT | [`integrity.md`](data/integrity.md) | Toàn vẹn, nhất quán | 10 | Có |
| DCF | [`conflict.md`](data/conflict.md) | Xung đột khi nhiều nơi sửa | 8 | Có |
| DLG | [`large_data.md`](data/large_data.md) | Dữ liệu lớn | 9 | Có |
| DIE | [`import_export.md`](data/import_export.md) | Nhập, xuất | 13 | Có |
| DCH | [`cache.md`](data/cache.md) | Cache, dữ liệu tạm | 11 | Có |
| DUC | [`text_unicode.md`](data/text_unicode.md) | Chữ Unicode: tiếng Việt có dấu, emoji, chuẩn hoá, viết phải sang trái | 12 | Có |
| DMD | [`media_file.md`](data/media_file.md) | Tệp, ảnh, âm thanh, video: loại, dung lượng, hỏng | 10 | Có |

## R – Ổn định và phục hồi (Reliability)

| Mã | Tệp | Nhóm nhỏ | Số ca | Trạng thái |
|---|---|---|---|---|
| RIN | [`init.md`](reliability/init.md) | Khởi động, khởi tạo | 12 | Có |
| RLC | [`lifecycle.md`](reliability/lifecycle.md) | Vòng đời app: xuống nền, quay lại, khoá màn | 14 | Có |
| RIR | [`interruption.md`](reliability/interruption.md) | Gián đoạn: cuộc gọi, thông báo, hộp thoại hệ thống | 13 | Có |
| RNW | [`network_recovery.md`](reliability/network_recovery.md) | Mất mạng, có lại mạng, máy chủ lỗi | 10 | Có |
| RER | [`error_exception.md`](reliability/error_exception.md) | Lỗi, ngoại lệ, trạng thái treo | 9 | Có |
| RCR | [`crash_restart.md`](reliability/crash_restart.md) | Crash, mở lại | 7 | Có |
| RRS | [`state_restore.md`](reliability/state_restore.md) | Khôi phục trạng thái (kể cả khi hệ điều hành thu hồi app) | 11 | Có |
| RRP | [`repeat.md`](reliability/repeat.md) | Lặp lại nhiều lần | 9 | Có |
| RCN | [`task_cancel.md`](reliability/task_cancel.md) | Huỷ, tiếp tục tác vụ dài | 10 | Có |
| RRL | [`low_resource.md`](reliability/low_resource.md) | Thiếu tài nguyên: bộ nhớ, đĩa, pin | 8 | Có |
| RAU | [`audio_media_session.md`](reliability/audio_media_session.md) | Phiên âm thanh, video: phát nền, tai nghe, âm thanh của app khác | 19 | Có |

## F – Chức năng (Function)

| Mã | Tệp | Nhóm nhỏ | Số ca | Trạng thái |
|---|---|---|---|---|
| FIN | [`init.md`](function/init.md) | Khởi tạo, mở chức năng | 8 | Có |
| FCR | [`create.md`](function/create.md) | Thêm mới | 12 | Có |
| FLS | [`list.md`](function/list.md) | Xem danh sách | 12 | Có |
| FDT | [`detail.md`](function/detail.md) | Xem chi tiết | 7 | Có |
| FUP | [`update.md`](function/update.md) | Chỉnh sửa | 9 | Có |
| FDL | [`delete.md`](function/delete.md) | Xoá | 9 | Có |
| FSE | [`search.md`](function/search.md) | Tìm kiếm | 13 | Có |
| FFL | [`filter.md`](function/filter.md) | Lọc | 10 | Có |
| FSO | [`sort.md`](function/sort.md) | Sắp xếp | 7 | Có |
| FPG | [`pagination.md`](function/pagination.md) | Phân trang, tải thêm | 10 | Có |
| FRU | [`business_rule.md`](function/business_rule.md) | Điều kiện, quy tắc nghiệp vụ | 11 | Có |
| FNT | [`result_message.md`](function/result_message.md) | Thông báo kết quả | 6 | Có |
| FCA | [`cancel.md`](function/cancel.md) | Huỷ thao tác | 7 | Có |
| FPU | [`push_notification.md`](function/push_notification.md) | Thông báo đẩy, mở app từ thông báo | 25 | Có |
| FST | [`settings.md`](function/settings.md) | Cài đặt của người dùng: bật / tắt, áp dụng ngay, lưu lại | 12 | Có |
| FSH | [`share.md`](function/share.md) | Chia sẻ ra ngoài, mở link chia sẻ | 5 | Có |

## C – Tương thích (Compatibility)

| Mã | Tệp | Nhóm nhỏ | Số ca | Trạng thái |
|---|---|---|---|---|
| CPL | [`platform.md`](compatibility/platform.md) | Nền tảng: Android, iOS, web | 8 | Có |
| COV | [`os_version.md`](compatibility/os_version.md) | Phiên bản hệ điều hành | 7 | Có |
| CDV | [`device.md`](compatibility/device.md) | Máy, hãng máy | 7 | Có |
| CSZ | [`screen_size.md`](compatibility/screen_size.md) | Cỡ màn, chia màn, máy gập | 8 | Có |
| CDP | [`density.md`](compatibility/density.md) | Độ phân giải, mật độ điểm ảnh, phóng to | 7 | Có |
| COR | [`orientation.md`](compatibility/orientation.md) | Xoay màn | 10 | Có |
| CBR | [`browser.md`](compatibility/browser.md) | Trình duyệt | 13 | Có |
| CAV | [`app_upgrade.md`](compatibility/app_upgrade.md) | Phiên bản app, cài đè, phiên bản tối thiểu | 10 | Có |
| CNW | [`network_type.md`](compatibility/network_type.md) | Loại mạng | 8 | Có |
| CLC | [`locale.md`](compatibility/locale.md) | Ngôn ngữ, khu vực | 12 | Có |
| CSY | [`system_settings.md`](compatibility/system_settings.md) | Cài đặt hệ thống | 9 | Có |
| CPH | [`peripheral.md`](compatibility/peripheral.md) | Thiết bị ngoại vi | 8 | Có |

## S – Bảo mật (Security)

| Mã | Tệp | Nhóm nhỏ | Số ca | Trạng thái |
|---|---|---|---|---|
| SAU | [`authentication.md`](security/authentication.md) | Xác thực: đăng nhập, mật khẩu, OTP, sinh trắc học | 22 | Có |
| SAZ | [`authorization.md`](security/authorization.md) | Phân quyền, truy cập dữ liệu người khác | 12 | Có |
| SSS | [`session.md`](security/session.md) | Phiên đăng nhập | 14 | Có |
| SAP | [`api_access.md`](security/api_access.md) | Truy cập API | 9 | Có |
| SSD | [`sensitive_data.md`](security/sensitive_data.md) | Dữ liệu nhạy cảm: hiện, log, ảnh đa nhiệm, chụp màn hình | 10 | Có |
| SEN | [`encryption.md`](security/encryption.md) | Mã hoá, kết nối an toàn | 9 | Có |
| SIV | [`input_validation.md`](security/input_validation.md) | Kiểm đầu vào: chèn mã, chuỗi độc, đường dẫn | 11 | Có |
| STM | [`tampering.md`](security/tampering.md) | Giả mạo, sửa dữ liệu, sửa app, máy root / jailbreak | 8 | Có |
| STK | [`token.md`](security/token.md) | Token, thông tin xác thực | 8 | Có |
| SPV | [`privacy.md`](security/privacy.md) | Quyền riêng tư: đồng ý, xoá tài khoản, mặc định riêng tư | 11 | Có |
| SSG | [`secure_storage.md`](security/secure_storage.md) | Lưu trữ an toàn trên máy | 8 | Có |
| SCF | [`config.md`](security/config.md) | Cấu hình bảo mật: mặc định, chế độ debug | 7 | Có |
| SOP | [`os_permission.md`](security/os_permission.md) | Quyền của hệ điều hành | 11 | Có |
| SAB | [`abuse_rate_limit.md`](security/abuse_rate_limit.md) | Chống lạm dụng: giới hạn tần suất, chức năng tốn chi phí (SMS, email), spam | 10 | Có |

## P – Hiệu năng (Performance)

| Mã | Tệp | Nhóm nhỏ | Số ca | Trạng thái |
|---|---|---|---|---|
| PST | [`startup.md`](performance/startup.md) | Thời gian khởi động (lạnh, ấm, nóng; web tải lần đầu) | 8 | Có |
| PSC | [`screen_open.md`](performance/screen_open.md) | Thời gian mở màn | 6 | Có |
| PRS | [`response.md`](performance/response.md) | Phản hồi thao tác | 7 | Có |
| PLD | [`data_load.md`](performance/data_load.md) | Tốc độ tải dữ liệu | 7 | Có |
| PPR | [`processing.md`](performance/processing.md) | Tốc độ xử lý (nén ảnh, mã hoá, xuất tệp) | 7 | Có |
| PSM | [`smoothness.md`](performance/smoothness.md) | Cuộn, hiệu ứng mượt | 7 | Có |
| PME | [`memory.md`](performance/memory.md) | Bộ nhớ | 7 | Có |
| PCP | [`cpu.md`](performance/cpu.md) | CPU, nóng máy | 6 | Có |
| PBT | [`battery.md`](performance/battery.md) | Pin | 6 | Có |
| PNW | [`network_usage.md`](performance/network_usage.md) | Dùng mạng, dữ liệu di động | 6 | Có |
| PLT | [`load.md`](performance/load.md) | Chịu tải, tải cao (máy chủ) | 6 | Có |
| PSK | [`soak.md`](performance/soak.md) | Chạy lâu | 5 | Có |
| PSZ | [`app_size.md`](performance/app_size.md) | Dung lượng app, bản build web, dữ liệu lưu trên máy | 7 | Có |

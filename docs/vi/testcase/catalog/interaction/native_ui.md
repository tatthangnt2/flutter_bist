# Giao diện gốc của hệ điều hành (Native UI)

[English](../../../../testcase/catalog/interaction/native_ui.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: INU · Liên quan: IKB-09 (bàn phím khi mở giao diện gốc), SOP (quyền), DMD (tệp), FSH (chia sẻ), RLC (vòng đời)
Kiểm các màn của hệ điều hành mà app gọi ra: trình chọn ảnh, camera, chọn tệp, bảng chia sẻ, trình duyệt trong app, hộp hỏi quyền, mở Cài đặt, mở app khác (bản đồ, gọi điện, email). Chọn, huỷ, quay về đúng trạng thái.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Trình chọn ảnh, video |
| 02 | Camera |
| 03 | Chọn tệp |
| 04 | Chia sẻ, trình duyệt trong app, mở app khác |
| 05 | Quay về từ giao diện gốc |

## 01. Trình chọn ảnh, video

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| INU-0101 | Chọn một ảnh | Nút chọn ảnh | 1. Mở trình chọn 2. Chọn ảnh, xác nhận | Ảnh vào app đúng, đúng chiều | P0 | Mọi | Tay-máy thật | Liên quan UIC-0105 |
| INU-0102 | Huỷ trình chọn | Nút chọn ảnh | 1. Mở 2. Huỷ | Về app, không thay đổi gì, không lỗi | P1 | Mọi | Tay-máy thật | |
| INU-0104 | Ảnh trên iCloud / Google Photos chưa tải về | Ảnh chỉ có trên đám mây | 1. Chọn ảnh đó | Có tiến trình tải; xong thì vào app; lỗi thì báo | P2 | Android, iOS | Tay-máy thật | |
| INU-0105 | Quyền ảnh chỉ cho một số ảnh | iOS 14+ / Android 14+ cấp quyền ảnh một phần | 1. Mở trình chọn của app | Chỉ thấy ảnh được cấp; có cách chọn thêm ảnh | P2 | Android, iOS | Tay-máy thật | Liên quan SOP |
| INU-0106 | Chọn video dài, ảnh động | Thư viện có video dài, Live Photo, GIF | 1. Chọn | Xử lý đúng (cắt, báo giới hạn, lấy ảnh tĩnh), không treo | P2 | Mọi | Tay-máy thật | Liên quan DMD |

## 02. Camera

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| INU-0201 | Chụp ảnh, dùng ảnh | Nút camera | 1. Mở 2. Chụp 3. Dùng ảnh | Ảnh vào app đúng chiều | P1 | Android, iOS | Tay-máy thật | |
| INU-0202 | Chụp lại, huỷ | Nút camera | 1. Chụp 2. Chụp lại 3. Huỷ | Về app không có ảnh, không lỗi | P2 | Android, iOS | Tay-máy thật | |
| INU-0203 | Quay video, dùng | Camera quay video | 1. Quay 2. Bấm nút dùng video (OK / Dùng video) | Video vào app; không crash | P1 | Android, iOS | Tay-máy thật | |
| INU-0204 | Máy không có camera / bị từ chối quyền | Máy ảo không camera / quyền bị từ chối | 1. Bấm nút camera | Báo rõ, có nút mở Cài đặt; không crash | P1 | Mọi | Tay | Liên quan SOP |

## 03. Chọn tệp

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| INU-0301 | Chọn tệp từ máy / đám mây | Nút đính kèm tệp | 1. Mở 2. Chọn tệp ở bộ nhớ máy, Drive, iCloud | Tệp vào app đúng tên, đúng dung lượng | P1 | Mọi | Tay-máy thật | |
| INU-0302 | Lọc loại tệp | App chỉ nhận một số loại | 1. Mở trình chọn | Trình chọn chỉ cho chọn loại tệp cho phép | P2 | Mọi | Tay | Liên quan DMD |
| INU-0303 | Hộp chọn tệp trên web | Web | 1. Bấm đính kèm 2. Chọn / huỷ | Tệp vào app đúng tên, đúng dung lượng, chỉ chọn được loại cho phép; huỷ không lỗi | P1 | Web | Tay | |

## 04. Chia sẻ, trình duyệt trong app, mở app khác

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| INU-0401 | Bảng chia sẻ của hệ thống | Nút chia sẻ | 1. Mở 2. Chọn app nhận 3. Lần khác huỷ | Nội dung chia sẻ đúng; huỷ về app bình thường | P1 | Mọi | Tay-máy thật | Liên quan FSH |
| INU-0402 | Mở link trong trình duyệt trong app | Link ngoài | 1. Mở 2. Đóng | Trang hiện; đóng về đúng màn | P2 | Android, iOS | Tay-máy thật | |
| INU-0403 | Mở app khác (bản đồ, gọi điện, email) | Nút chỉ đường, gọi, gửi email | 1. Bấm | Mở đúng app với dữ liệu đúng; máy không có app thì báo / mở web | P2 | Android, iOS | Tay-máy thật | |
| INU-0404 | Mở Cài đặt của app | Nút "Mở Cài đặt" (cấp quyền) | 1. Bấm 2. Đổi quyền 3. Quay lại | Mở đúng trang Cài đặt của app; quay lại app nhận quyền mới | P2 | Android, iOS | Tay-máy thật | Liên quan SOP |

## 05. Quay về từ giao diện gốc

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| INU-0501 | Không kẹt bàn phím sau khi quay về | Ô đang gõ khi mở giao diện gốc | 1. Mở bất kỳ giao diện gốc nào 2. Quay về | Không có bàn phím mà không ô nào focus (chi tiết IKB-0901–IKB-0907) | P0 | iOS 26+ | Tay-máy thật | |
| INU-0502 | Dữ liệu đang nhập còn sau khi quay về | Đang soạn dở | 1. Mở giao diện gốc 2. Quay về | Mọi chữ, ảnh đã thêm còn | P1 | Mọi | Tay-máy thật | Liên quan DST |
| INU-0503 | Hệ điều hành thu hồi app khi đang ở giao diện gốc | Máy ít bộ nhớ, mở camera lâu | 1. Mở camera, để lâu / chụp 2. Quay về | App khôi phục đúng màn, nhận ảnh hoặc báo; không mất dữ liệu đang soạn | P2 | Android | Tay-máy thật | Liên quan RRS |

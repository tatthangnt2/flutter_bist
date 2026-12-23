# Image: ảnh hiển thị trên màn

[English](../../../testcase/components/image.md) · *Tiếng Việt*

Dùng khi: màn có ảnh từ dữ liệu hoặc ảnh có sẵn trong app (ảnh bài viết, ảnh đại diện, ảnh bìa, ảnh minh hoạ); bản đổi cách tải, nén, lưu tạm ảnh.

Nền tảng: Android, iOS, Web · Cần máy thật: các ca ghi "Tay-máy thật" (màn mật độ cao, trình đọc màn hình; chụm hai ngón ở biến thể)

Tương ứng: Flutter `Image`, `CachedNetworkImage`; web `<img>`, `<picture>`. Dự án dùng bộ này thì ghi thêm `Lớp:` và `Tệp code:` của ảnh dùng chung trong dự án.

Bộ này chỉ gồm ca chung cho mọi ảnh. Mỗi dòng dẫn tới cụm chứa ca trong kho; lấy đúng dòng ca theo mã, không chép nội dung ca sang đây.

## Thiết kế cần ghi trước khi kiểm

Ghi các điểm dưới đây trước khi kiểm; ca ghi "đúng với thiết kế" thì đối chiếu với các điểm này.

- Nguồn ảnh: <tải từ mạng | có sẵn trong app | tệp trên máy>
- Tỉ lệ khung: <1:1 | 16:9 | theo ảnh gốc | …>
- Ảnh khác tỉ lệ khung: <cắt cho đầy khung | thu vừa khung>
- Đang tải: <ô nền | ảnh mờ | khung giữ chỗ | vòng quay>
- Ảnh lỗi, không có ảnh: <ảnh thay thế | biểu tượng lỗi | chữ cái đầu | ẩn>
- Loại ảnh hỗ trợ: <JPG | PNG | HEIC | WebP | GIF động>
- Ý nghĩa: <ảnh nội dung, có mô tả | ảnh trang trí>

## 1. Hiển thị đúng

- [UIC-0101. Ảnh đúng nội dung](../catalog/ui/image_icon.md#01-ảnh-hiển-thị-đúng): P0, chạy cho mọi ảnh từ dữ liệu
- [UIC-0102. Ảnh nét trên màn mật độ cao](../catalog/ui/image_icon.md#01-ảnh-hiển-thị-đúng)
- [UIC-0103. Ảnh giữ đúng tỉ lệ](../catalog/ui/image_icon.md#01-ảnh-hiển-thị-đúng): theo "Ảnh khác tỉ lệ khung" ở trên
- [UIC-0104. Vùng cắt ảnh hợp lý](../catalog/ui/image_icon.md#01-ảnh-hiển-thị-đúng): chỉ khi thiết kế cắt ảnh
- [UIC-0105. Ảnh xoay đúng chiều](../catalog/ui/image_icon.md#01-ảnh-hiển-thị-đúng): ảnh do người dùng chụp
- [USZ-0104. Ảnh, thẻ giữ tỉ lệ](../catalog/ui/size_spacing.md#01-kích-thước-thành-phần)

## 2. Đang tải

- [UIC-0201. Ảnh đang tải có giữ chỗ](../catalog/ui/image_icon.md#02-ảnh-đang-tải-lỗi-không-có-ảnh): theo "Đang tải" ở trên
- [ULD-0202. Ảnh tải dần có chỗ giữ chỗ](../catalog/ui/loading.md#02-khung-giữ-chỗ-tải-từng-phần): màn có nhiều ảnh
- [UIC-0205. Ảnh đã tải không tải lại](../catalog/ui/image_icon.md#02-ảnh-đang-tải-lỗi-không-có-ảnh)

## 3. Lỗi, không có ảnh

- [UIC-0202. Ảnh lỗi có ảnh thay thế](../catalog/ui/image_icon.md#02-ảnh-đang-tải-lỗi-không-có-ảnh): theo "Ảnh lỗi, không có ảnh" ở trên
- [UIC-0204. Mất mạng giữa lúc tải ảnh](../catalog/ui/image_icon.md#02-ảnh-đang-tải-lỗi-không-có-ảnh)
- [DCH-0104. Cache khi mất mạng](../catalog/data/cache.md#01-dữ-liệu-cache-và-làm-mới): ảnh đã xem trước khi mất mạng
- [DCH-0105. Ảnh đổi nhưng cùng đường dẫn](../catalog/data/cache.md#01-dữ-liệu-cache-và-làm-mới): ảnh thay được mà đường dẫn giữ nguyên

## 4. Ảnh bất thường

- [UIC-0301. Ảnh rất lớn](../catalog/ui/image_icon.md#03-ảnh-theo-dữ-liệu-bất-thường)
- [UIC-0302. Ảnh rất nhỏ](../catalog/ui/image_icon.md#03-ảnh-theo-dữ-liệu-bất-thường)
- [UIC-0303. Ảnh định dạng đặc biệt](../catalog/ui/image_icon.md#03-ảnh-theo-dữ-liệu-bất-thường): theo "Loại ảnh hỗ trợ" ở trên

## 5. Chế độ màn, cỡ màn

- [UIC-0501. Ảnh, biểu tượng ở chế độ tối](../catalog/ui/image_icon.md#05-theo-chế-độ-hiển-thị-và-khả-năng-tiếp-cận): ảnh minh hoạ, ảnh nền trong suốt
- [USZ-0304. Thành phần trên màn rộng không giãn quá](../catalog/ui/size_spacing.md#03-kích-thước-khi-nội-dung-đổi): máy tính bảng, web màn rộng

## 6. Trình đọc màn hình

- [UIC-0503. Ảnh có chữ thay thế, ảnh trang trí bị bỏ qua](../catalog/ui/image_icon.md#05-theo-chế-độ-hiển-thị-và-khả-năng-tiếp-cận): theo "Ý nghĩa" ở trên

## 7. Hiệu năng

- [PLD-0201. Ảnh dùng cỡ phù hợp](../catalog/performance/data_load.md#02-tải-ảnh-tải-thêm)
- [PME-0102. Đỉnh khi xem nhiều ảnh lớn](../catalog/performance/memory.md#01-mức-dùng-đỉnh): màn có nhiều ảnh lớn

## Ca riêng

Chưa có. Mọi ca cần đều đã có trong kho; ca thiếu thì thêm vào tệp nhóm nhỏ trong `catalog/` trước (cấp mã mới) rồi dẫn link ở trên.

## Không áp dụng

- Biểu tượng (UIC-04, UIC-0504): thuộc về [Icon](icon.md); nhãn của nút chỉ có biểu tượng (UIC-0502): thuộc về [Button](button.md).
- Chọn ảnh, chụp ảnh, tải ảnh lên (INU-01, INU-02, ULD-0301, DMD, DBV-04): thuộc về luồng đăng ảnh, kiểm ở workflow.
- Nén, đổi cỡ ảnh trước khi gửi (DCV-0301, PPR-0101): kiểm ở workflow.
- Quyền xem ảnh riêng tư (SAZ-0204), vị trí ghi trong ảnh (SIV-0204): phụ thuộc dữ liệu và máy chủ, kiểm ở workflow.
- Chạm, vuốt, phóng to: ảnh thường chỉ để xem; ảnh bấm được, phóng được ghi ở biến thể.
- Tương thích (C): không có ca riêng; chạy lại theo mục "Chạy lại trên ma trận máy" của các tệp Tương thích.

## Ghi chú cho biến thể

Ca chỉ đúng với một biến thể. Chưa tạo tệp biến thể; khi tạo thì biến thể kế thừa bộ này rồi thêm hoặc bỏ ca.

- Ảnh có sẵn trong app (`AssetImage`): bỏ nhóm 2 (Đang tải), nhóm 3 (Lỗi, không có ảnh), UIC-0105, PLD-0201.
- Ảnh từ mạng (`NetworkImage`): chạy đủ bộ; thêm PNW-0102 (không tải lại ảnh đã có).
- Ảnh đại diện: thêm UIC-0203.
- Ảnh bấm được (mở chi tiết): thêm ITA-0101, ITA-0102, UAC-0101.
- Ảnh xem phóng to: thêm UIC-0106, IPN-0101, IPN-0102, IPN-0103, IPN-0104, IPN-0105, IPN-0201, IPN-0303, IDB-0104; web thêm IPN-0304.
- Dải ảnh vuốt ngang: thêm ISW-0201, ISW-0202, IPN-0301, ISW-0403 (web), DLG-0203; dải lặp vòng thì thay ISW-0202 bằng ISW-0205.
- Ảnh trong danh sách dài: thêm UIC-0304, PSM-0101.
- Ảnh động, băng chuyền tự chạy: thêm UAC-0604, UAN-0202.

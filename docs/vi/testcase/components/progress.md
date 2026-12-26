# Progress: dấu hiệu đang tải và thanh tiến trình

[English](../../../testcase/components/progress.md) · *Tiếng Việt*

Dùng khi: màn có vòng quay, thanh tiến trình, khung giữ chỗ; bản đổi cách báo đang tải, thêm tải lên / tải xuống tệp.

Nền tảng: Android, iOS, Web · Cần máy thật: các ca ghi "Tay-máy thật" (trình đọc màn hình; xuống nền khi đang tải ở biến thể)

Tương ứng: Flutter `CircularProgressIndicator`, `LinearProgressIndicator`, khung giữ chỗ (shimmer); web `<progress>`, `role="progressbar"`. Dự án dùng bộ này thì ghi thêm `Lớp:` và `Tệp code:` của dấu hiệu đang tải dùng chung trong dự án.

Bộ này chỉ gồm ca chung cho mọi dấu hiệu đang tải. Mỗi dòng dẫn tới cụm chứa ca trong kho; lấy đúng dòng ca theo mã, không chép nội dung ca sang đây.

## Thiết kế cần ghi trước khi kiểm

Ghi các điểm dưới đây trước khi kiểm; ca ghi "đúng với thiết kế" thì đối chiếu với các điểm này.

- Kiểu: <vòng quay | thanh không có phần trăm | thanh có phần trăm | khung giữ chỗ>
- Vị trí: <giữa màn | trong nút | đầu màn | cuối danh sách | lớp phủ cả màn>
- Hiện sau: vòng quay thì khoảng 1 giây (ULD-0102); kiểu khác: <ngay | … giây>
- Trong lúc tải: <vẫn dùng được màn | khoá màn>; thoát ra: <được | không>
- Tải quá lâu: <sau … giây báo và cho thử lại>
- Huỷ được: <có | không>

## 1. Hiện

- [ULD-0101. Có dấu hiệu khi tải lâu hơn khoảng 1 giây](../catalog/ui/loading.md#01-dấu-hiệu-đang-tải): theo "Hiện sau" ở trên
- [ULD-0102. Không nhấp nháy dấu hiệu khi tải nhanh](../catalog/ui/loading.md#01-dấu-hiệu-đang-tải): vòng quay; theo "Hiện sau" ở trên
- [ULD-0103. Dấu hiệu đúng chỗ](../catalog/ui/loading.md#01-dấu-hiệu-đang-tải): theo "Vị trí" ở trên
- [ULY-0104. Bố cục không nhảy khi tải xong](../catalog/ui/layout.md#01-đúng-thiết-kế-thẳng-hàng): lúc dấu hiệu hiện và lúc mất

## 2. Mất đi đúng lúc

- [ULD-0501. Không còn dấu hiệu sau khi xong](../catalog/ui/loading.md#05-tải-xong): kể cả lớp phủ cả màn
- [ULD-0402. Tải lỗi thì dấu hiệu tắt](../catalog/ui/loading.md#04-tải-lâu-tải-lỗi-huỷ)
- [ULD-0503. Trạng thái trống / lỗi sau khi xong đúng](../catalog/ui/loading.md#05-tải-xong)
- [RER-0201. Trạng thái đang xử lý luôn kết thúc](../catalog/reliability/error_exception.md#02-không-treo-ở-trạng-thái-đang-xử-lý)
- [RER-0202. Lớp phủ chặn chạm được gỡ khi lỗi](../catalog/reliability/error_exception.md#02-không-treo-ở-trạng-thái-đang-xử-lý): dấu hiệu có lớp phủ cả màn

## 3. Tải lâu, thoát ra

- [ULD-0401. Tải quá lâu có thông báo, thử lại](../catalog/ui/loading.md#04-tải-lâu-tải-lỗi-huỷ): theo "Tải quá lâu" ở trên
- [ULD-0403. Thoát được khi đang tải](../catalog/ui/loading.md#04-tải-lâu-tải-lỗi-huỷ): theo "Trong lúc tải" ở trên
- [ITA-0502. Chạm khi đang tải](../catalog/interaction/tap.md#05-chạm-khi-phần-tử-không-sẵn-sàng)
- [RNW-0302. Mạng rất chậm](../catalog/reliability/network_recovery.md#03-mạng-chập-chờn-chậm)
- [RNW-0402. Máy chủ không trả lời (quá thời gian)](../catalog/reliability/network_recovery.md#04-máy-chủ-lỗi)

## 4. Hiển thị, chuyển động

- [UCO-0101. Màu đúng bản thiết kế](../catalog/ui/color.md#01-màu-đúng-thiết-kế-đúng-vai-trò)
- [UAC-0402. Tương phản thành phần không phải chữ](../catalog/ui/accessibility.md#04-màu-tương-phản): vòng quay, thanh tiến trình trên nền
- [UCO-0201. Chế độ tối không còn màu cứng](../catalog/ui/color.md#02-chế-độ-sáng-tối)
- [UAN-0202. Hiệu ứng lặp dừng khi rời màn](../catalog/ui/animation.md#02-hiệu-ứng-trang-trí-lặp)
- [UAC-0601. Tôn trọng giảm chuyển động](../catalog/ui/accessibility.md#06-chuyển-động-thời-gian)

## 5. Trình đọc màn hình

- [ULD-0104. Trình đọc màn hình báo đang tải](../catalog/ui/loading.md#01-dấu-hiệu-đang-tải)

## Ca riêng

Chưa có. Mọi ca cần đều đã có trong kho; ca thiếu thì thêm vào tệp nhóm nhỏ trong `catalog/` trước (cấp mã mới) rồi dẫn link ở trên.

## Không áp dụng

- Chạm, kéo, focus (ITA, IDR, IFC): dấu hiệu đang tải không nhận thao tác; ITA-0502 kiểm phần còn lại của màn.
- Vòng quay trong nút (UST-0106, IRP-0301): thuộc về [Button](button.md).
- Thời gian tải có đạt mức đặt ra không (PSC, PLD): thuộc về màn, kiểm ở workflow.
- Dữ liệu (D), Bảo mật (S): dấu hiệu đang tải không giữ dữ liệu.
- Tương thích (C): không có ca riêng; chạy lại theo mục "Chạy lại trên ma trận máy" của các tệp Tương thích.

## Ghi chú cho biến thể

Ca chỉ đúng với một biến thể. Chưa tạo tệp biến thể; khi tạo thì biến thể kế thừa bộ này rồi thêm hoặc bỏ ca.

- Khung giữ chỗ: thêm ULD-0201.
- Thanh có phần trăm khi tải tệp lên: thêm ULD-0301, RNW-0102, RLC-0302, RCN-0201.
- Thanh có phần trăm khi tải tệp xuống: thêm ULD-0302, RCN-0202.
- Nhiều tệp cùng lúc: thêm ULD-0303.
- Nhiều bước (nén, tải lên, xử lý): thêm ULD-0304.
- Có nút huỷ: thêm ULD-0404, RCN-0101, RCN-0102, RCN-0104.
- Tải thêm ở cuối danh sách: thêm ULD-0204.
- Còn dữ liệu cũ khi làm mới: thêm ULD-0203.

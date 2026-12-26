# List: danh sách nhiều mục cùng kiểu

[English](../../../testcase/components/list.md) · *Tiếng Việt*

Dùng khi: màn có danh sách (bảng tin, tin nhắn, thông báo, kết quả tìm, danh sách quản trị); bản đổi mục danh sách, đổi cách tải thêm, làm mới. Phần cuộn chung thì chạy kèm [Scroll view](scroll_view.md).

Nền tảng: Android, iOS, Web · Cần máy thật: các ca ghi "Tay-máy thật" (cuộn mượt, thời gian tải, trình đọc màn hình)

Tương ứng: Flutter `ListView`, `GridView`, `SliverList`; web `<ul>`, `<table>`, danh sách ảo. Dự án dùng bộ này thì ghi thêm `Lớp:` và `Tệp code:` của danh sách dùng chung trong dự án.

Bộ này chỉ gồm ca chung cho mọi danh sách cuộn dọc có tải thêm. Mỗi dòng dẫn tới cụm chứa ca trong kho; lấy đúng dòng ca theo mã, không chép nội dung ca sang đây.

## Thiết kế cần ghi trước khi kiểm

Ghi các điểm dưới đây trước khi kiểm; ca ghi "đúng với thiết kế" thì đối chiếu với các điểm này.

- Một trang có: <… mục>; tải thêm bằng: <tự tải khi tới cuối | nút "Xem thêm" | phân trang có số | tải hết một lần>
- Thứ tự mặc định: <mới nhất trước | theo tên | …>
- Chạm vào mục: <mở chi tiết | chọn | không có gì>
- Vuốt mục, nhấn giữ mục: <… | không có>
- Đang tải lần đầu: <khung giữ chỗ | vòng quay>
- Khi trống: <chữ, hình, nút …>
- Mục mới tới khi đang xem: <chèn vào đầu | nút "Có mục mới" | chỉ hiện khi làm mới>

## 1. Số mục

- [FLS-0101. 0, 1, nhiều mục](../catalog/function/list.md#01-nội-dung-danh-sách)
- [UEM-0101. Danh sách trống có giải thích](../catalog/ui/empty_state.md#01-chưa-có-dữ-liệu): theo "Khi trống" ở trên
- [UEM-0103. Trống khác lỗi](../catalog/ui/empty_state.md#01-chưa-có-dữ-liệu)
- [UEM-0301. Xoá mục cuối cùng](../catalog/ui/empty_state.md#03-trống-sau-khi-thay-đổi): danh sách cho xoá mục
- [FPG-0101. Ít hơn một trang](../catalog/function/pagination.md#01-số-bản-ghi-quanh-biên-trang): N là số mục của một trang, theo "Một trang có" ở trên
- [FPG-0102. Đúng một trang](../catalog/function/pagination.md#01-số-bản-ghi-quanh-biên-trang)
- [FPG-0103. Hơn một trang một bản ghi](../catalog/function/pagination.md#01-số-bản-ghi-quanh-biên-trang)
- [FPG-0104. Nhiều trang](../catalog/function/pagination.md#01-số-bản-ghi-quanh-biên-trang)
- [DLG-0101. Cuộn danh sách hàng nghìn mục](../catalog/data/large_data.md#01-danh-sách-rất-dài): danh sách có thể tới hàng nghìn mục

## 2. Nội dung, thứ tự

- [FLS-0102. Thông tin tóm tắt đúng dữ liệu](../catalog/function/list.md#01-nội-dung-danh-sách)
- [FLS-0103. Thứ tự mặc định](../catalog/function/list.md#01-nội-dung-danh-sách): theo "Thứ tự mặc định" ở trên
- [DDU-0204. Không hiện trùng đối tượng trên màn](../catalog/data/duplicate.md#02-hiện-mục-trùng): một mục nằm ở nhiều khối trên cùng màn
- [DNL-0201. Trường không bắt buộc bị null](../catalog/data/empty_null.md#02-dữ-liệu-trả-về-thiếu-null): mục thiếu ảnh, thiếu tên
- [UTX-0201. Chữ dài xuống dòng hoặc cắt "…"](../catalog/ui/text_content.md#02-chữ-dài-xuống-dòng-cắt-tràn): tiêu đề, tên dài
- [ULY-0102. Thành phần cùng hàng thẳng hàng](../catalog/ui/layout.md#01-đúng-thiết-kế-thẳng-hàng): trong từng mục

## 3. Đang tải, tải lỗi

- [ULD-0101. Có dấu hiệu khi tải lâu hơn khoảng 1 giây](../catalog/ui/loading.md#01-dấu-hiệu-đang-tải): theo "Đang tải lần đầu" ở trên
- [UEM-0104. Trống không hiện trước khi tải xong](../catalog/ui/empty_state.md#01-chưa-có-dữ-liệu)
- [UER-0201. Mất mạng khi mở màn](../catalog/ui/error_state.md#02-lỗi-toàn-màn-lỗi-một-phần)
- [RNW-0101. Mất mạng khi đang tải danh sách](../catalog/reliability/network_recovery.md#01-mất-mạng)
- [ULD-0501. Không còn dấu hiệu sau khi xong](../catalog/ui/loading.md#05-tải-xong)

## 4. Tải thêm

- [ISC-0503. Tải thêm khi cuộn tới cuối](../catalog/interaction/scroll.md#05-làm-mới-tải-thêm)
- [ISC-0504. Cuộn nhanh tới cuối nhiều lần](../catalog/interaction/scroll.md#05-làm-mới-tải-thêm)
- [ULD-0204. Tải thêm hiện ở cuối danh sách](../catalog/ui/loading.md#02-khung-giữ-chỗ-tải-từng-phần)
- [DDU-0201. Tải thêm không lặp mục](../catalog/data/duplicate.md#02-hiện-mục-trùng)
- [FPG-0105. Hết dữ liệu thì dừng](../catalog/function/pagination.md#01-số-bản-ghi-quanh-biên-trang)
- [FPG-0302. Lỗi khi tải thêm](../catalog/function/pagination.md#03-dữ-liệu-đổi-lỗi-khi-tải)

## 5. Làm mới, cập nhật

- [ISC-0501. Kéo xuống để làm mới](../catalog/interaction/scroll.md#05-làm-mới-tải-thêm)
- [ISC-0502. Kéo làm mới khi mất mạng](../catalog/interaction/scroll.md#05-làm-mới-tải-thêm)
- [DDU-0202. Làm mới không nhân đôi](../catalog/data/duplicate.md#02-hiện-mục-trùng)
- [ISC-0404. Dữ liệu cập nhật không làm nhảy vị trí](../catalog/interaction/scroll.md#04-giữ-vị-trí-cuộn): theo "Mục mới tới khi đang xem" ở trên
- [UST-0404. Đồng bộ trạng thái giữa các màn](../catalog/ui/state.md#04-đổi-và-giữ-trạng-thái): đổi ở chi tiết rồi quay về

## 6. Chạm mục, quay lại

- [ITA-0101. Chạm một lần kích hoạt đúng hành động](../catalog/interaction/tap.md#01-kích-hoạt-và-phản-hồi): P0, theo "Chạm vào mục" ở trên
- [ITA-0102. Có phản hồi thị giác khi nhấn](../catalog/interaction/tap.md#01-kích-hoạt-và-phản-hồi)
- [ITA-0303. Chạm rồi cuộn thì không kích hoạt](../catalog/interaction/tap.md#03-huỷ-chạm)
- [ITA-0403. Phần tử con trong phần tử bấm được](../catalog/interaction/tap.md#04-chồng-lớp-chạm-trúng-đúng-phần-tử): mục có nút, ảnh bấm được
- [ITA-0503. Chạm khi danh sách đang cuộn quán tính](../catalog/interaction/tap.md#05-chạm-khi-phần-tử-không-sẵn-sàng)
- [IRP-0102. Bấm nút mở màn hai lần](../catalog/interaction/rapid_repeat.md#01-bấm-một-nút-nhiều-lần-nhanh): mục mở chi tiết
- [ISC-0401. Quay lại từ chi tiết giữ vị trí](../catalog/interaction/scroll.md#04-giữ-vị-trí-cuộn)
- [UST-0402. Giữ trạng thái khi cuộn ra khỏi màn](../catalog/ui/state.md#04-đổi-và-giữ-trạng-thái): danh sách có mục được chọn

## 7. Hiệu năng

- [PSM-0101. Cuộn danh sách có ảnh, video](../catalog/performance/smoothness.md#01-cuộn)
- [PLD-0101. Trang đầu danh sách trên mạng tốt](../catalog/performance/data_load.md#01-tải-danh-sách-gọi-api)
- [PLD-0202. Tải thêm không khựng](../catalog/performance/data_load.md#02-tải-ảnh-tải-thêm)
- [PRS-0203. Hiệu ứng nhấn không trễ khi danh sách nặng](../catalog/performance/response.md#02-luồng-giao-diện-không-bị-chặn)
- [UIC-0304. Danh sách nhiều ảnh cuộn nhanh](../catalog/ui/image_icon.md#03-ảnh-theo-dữ-liệu-bất-thường): mục có ảnh

## 8. Cỡ màn, chế độ màn, trình đọc màn hình

- [ISC-0101. Cuộn tới cuối thấy hết nội dung](../catalog/interaction/scroll.md#01-cuộn-tới-hết-nội-dung): P0, mục cuối không bị thanh dưới, nút nổi che
- [URE-0104. Màn rộng (trên 840 dp)](../catalog/ui/responsive.md#01-theo-lớp-cỡ-cửa-sổ): máy tính bảng, web màn rộng
- [UAC-0301. Cỡ chữ hệ thống lớn nhất](../catalog/ui/accessibility.md#03-cỡ-chữ-phóng-to-dàn-lại-nội-dung)
- [UST-0501. Mọi trạng thái ở chế độ tối](../catalog/ui/state.md#05-trạng-thái-theo-chế-độ-hiển-thị)
- [UAC-0101. Mọi phần tử bấm được có tên đọc được](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái): mục bấm được đọc đủ ý chính
- [UAC-0201. Thứ tự đọc hợp lý](../catalog/ui/accessibility.md#02-trình-đọc-màn-hình-thứ-tự-thông-báo-thao-tác)

## Ca riêng

Chưa có. Mọi ca cần đều đã có trong kho; ca thiếu thì thêm vào tệp nhóm nhỏ trong `catalog/` trước (cấp mã mới) rồi dẫn link ở trên.

## Không áp dụng

- Cảm giác cuộn, cuộn lồng nhau, con lăn (ISC-02, ISC-03, IPT-01): thuộc về [Scroll view](scroll_view.md).
- Tìm, lọc, sắp xếp (FSE, FFL, FSO, UEM-02): thuộc về chức năng của màn, kiểm ở workflow.
- Mục được phép thấy theo quyền (FLS-0104, SAZ-0102): P0 nhưng phụ thuộc tài khoản và dữ liệu, kiểm ở workflow.
- Tương thích (C): không có ca riêng; chạy lại theo mục "Chạy lại trên ma trận máy" của các tệp Tương thích.

## Ghi chú cho biến thể

Ca chỉ đúng với một biến thể. Chưa tạo tệp biến thể; khi tạo thì biến thể kế thừa bộ này rồi thêm hoặc bỏ ca.

- Phân trang có số (web quản trị): thêm FPG-0201, FPG-0202, FPG-0203; bỏ nhóm 4 (Tải thêm).
- Bảng nhiều cột (web quản trị): thêm FLS-0105, IPT-0103, IPT-0104.
- Tải hết một lần: bỏ FPG-0101, FPG-0102, FPG-0103, FPG-0104 và nhóm 4 (Tải thêm).
- Mục vuốt ra nút (Xoá, Lưu trữ): thêm ISW-0101, ISW-0102, ISW-0103, ISW-0104, ISW-0105, ISW-0301, ISW-0401, ISW-0402.
- Mục nhấn giữ ra menu hoặc chọn nhiều: thêm ILP-0101, ILP-0103, ILP-0201, ILP-0401; chọn nhiều thì thêm FLS-0301, FLS-0302, FLS-0303, FLS-0304, FLS-0305, FLS-0306, INV-0601.
- Kéo để sắp xếp: thêm IDR-0101, IDR-0102, IDR-0103, IDR-0104, IDR-0401.
- Danh sách thời gian thực (chat, thông báo): thêm FLS-0203, DDU-0203, RNW-0202; chat thì thêm ISC-0801, ISC-0802, ISC-0803, ISC-0804.
- Có xoá, ẩn mục hoặc có ảnh: thêm ISC-0805, ISC-0806.
- Có tìm, lọc, sắp xếp: thêm ISC-0807, FSE-0306.
- Có video, tin thoại: thêm RAU-0404, RAU-0405, RAU-0408.
- Lưới ảnh: thêm ULD-0202, PME-0102.
- Có dữ liệu lưu sẵn khi mất mạng: thêm DCH-0101, DCH-0104.

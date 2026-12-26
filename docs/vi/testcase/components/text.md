# Text: chữ hiển thị trên màn (tiêu đề, nội dung, nhãn, số, ngày giờ)

[English](../../../testcase/components/text.md) · *Tiếng Việt*

Dùng khi: màn có chữ tĩnh hoặc chữ lấy từ dữ liệu; bản đổi phông, thang chữ, bản dịch, hoặc đổi cách hiện số, tiền, ngày giờ.

Nền tảng: Android, iOS, Web · Cần máy thật: các ca ghi "Tay-máy thật" (cỡ chữ nhỏ nhất, trình đọc màn hình)

Tương ứng: Flutter `Text`, `RichText`, `SelectableText`; web `<p>`, `<h1>`–`<h6>`, `<span>`. Dự án dùng bộ này thì ghi thêm `Lớp:` và `Tệp code:` của thành phần chữ dùng chung trong dự án.

Bộ này chỉ gồm ca chung cho mọi chữ chỉ để đọc. Mỗi dòng dẫn tới cụm chứa ca trong kho; lấy đúng dòng ca theo mã, không chép nội dung ca sang đây.

## Thiết kế cần ghi trước khi kiểm

Ghi các điểm dưới đây trước khi kiểm; ca ghi "đúng với thiết kế" thì đối chiếu với các điểm này.

- Vai trò của chữ: <tiêu đề màn | tiêu đề khối | nội dung | chú thích | nhãn>
- Số dòng tối đa: <1 | 2 | … | không giới hạn>
- Khi chữ quá dài: <xuống dòng | cắt "…" | "Xem thêm" | thu nhỏ>
- Cho chọn, sao chép: <có | không>
- Khi không có dữ liệu: <ẩn dòng | hiện "Chưa có" | để trống>
- Số 0, danh sách 0 mục: <hiện "0" | ẩn> (UTX-0303)
- Theo cỡ chữ hệ thống: <có | có, tới mức tối đa … | không, lý do …>
- Ngôn ngữ app hỗ trợ: <tiếng Việt | tiếng Anh | …>

## 1. Nội dung đúng

- [UTX-0101. Chữ đúng bản thiết kế, tài liệu](../catalog/ui/text_content.md#01-đúng-nội-dung-chính-tả-nhất-quán): P1, chạy cho mọi chữ trên màn
- [UTX-0102. Đúng chính tả, dấu câu](../catalog/ui/text_content.md#01-đúng-nội-dung-chính-tả-nhất-quán)
- [UTX-0103. Từ ngữ nhất quán giữa các màn](../catalog/ui/text_content.md#01-đúng-nội-dung-chính-tả-nhất-quán): so với các màn cùng nhắc tới khái niệm đó
- [UTX-0105. Ngôn ngữ người dùng, không lộ chữ kỹ thuật](../catalog/ui/text_content.md#01-đúng-nội-dung-chính-tả-nhất-quán)

## 2. Chữ dài, chữ rỗng

- [UTX-0201. Chữ dài xuống dòng hoặc cắt "…"](../catalog/ui/text_content.md#02-chữ-dài-xuống-dòng-cắt-tràn): theo "Số dòng tối đa", "Khi chữ quá dài" ở trên
- [UTX-0202. Một từ rất dài không cách](../catalog/ui/text_content.md#02-chữ-dài-xuống-dòng-cắt-tràn): đường dẫn, mã, tên không có khoảng trắng
- [UTX-0204. Xem đầy đủ chữ bị cắt](../catalog/ui/text_content.md#02-chữ-dài-xuống-dòng-cắt-tràn): chỉ khi thiết kế cắt chữ
- [UTX-0205. Chữ không chồng lên nhau](../catalog/ui/text_content.md#02-chữ-dài-xuống-dòng-cắt-tràn): hai khối chữ nằm cùng hàng (tên và giờ, nhãn và giá trị)
- [USZ-0301. Thành phần giãn theo chữ dài](../catalog/ui/size_spacing.md#03-kích-thước-khi-nội-dung-đổi)
- [UTX-0301. Trường rỗng không để lại khoảng trống lạ](../catalog/ui/text_content.md#03-chữ-rỗng-chữ-chưa-có): theo "Khi không có dữ liệu" ở trên

## 3. Phông, cỡ chữ

- [UTY-0101. Đúng thang chữ thiết kế](../catalog/ui/typography.md#01-phông-cỡ-độ-đậm): theo "Vai trò của chữ" ở trên
- [UTY-0102. Cùng loại chữ nhất quán giữa các màn](../catalog/ui/typography.md#01-phông-cỡ-độ-đậm)
- [UTY-0103. Chữ đọc được ở cỡ nhỏ nhất](../catalog/ui/typography.md#01-phông-cỡ-độ-đậm): chú thích, nhãn nhỏ

## 4. Tiếng Việt, ký tự đặc biệt

- [UTY-0201. Dấu tiếng Việt không bị cắt](../catalog/ui/typography.md#02-chữ-có-dấu-ký-tự-đặc-biệt): tiêu đề in hoa, chữ có chiều cao dòng thấp
- [UTY-0202. Phông có đủ ký tự tiếng Việt](../catalog/ui/typography.md#02-chữ-có-dấu-ký-tự-đặc-biệt): app dùng phông riêng
- [UTY-0203. Emoji, ký tự lạ có phông dự phòng](../catalog/ui/typography.md#02-chữ-có-dấu-ký-tự-đặc-biệt): chữ do người dùng nhập
- [DUC-0101. Lưu, hiện đúng chữ có dấu](../catalog/data/text_unicode.md#01-tiếng-việt-có-dấu): P0, chữ lấy từ dữ liệu
- [DUC-0201. Emoji đơn và ghép](../catalog/data/text_unicode.md#02-emoji): chữ do người dùng nhập
- [DUC-0202. Cắt chữ có emoji](../catalog/data/text_unicode.md#02-emoji): chữ bị cắt "…" có emoji gần chỗ cắt
- [SIV-0101. Chuỗi script / HTML hiện dạng chữ](../catalog/security/input_validation.md#01-chèn-mã): P0, chữ do người dùng nhập

## 5. Ngôn ngữ, số, ngày giờ

- [UTX-0401. Không còn chữ chưa dịch](../catalog/ui/text_content.md#04-chữ-theo-ngôn-ngữ): app nhiều ngôn ngữ
- [UTX-0403. Chữ dịch dài không vỡ bố cục](../catalog/ui/text_content.md#04-chữ-theo-ngôn-ngữ): app nhiều ngôn ngữ
- [UTX-0501. Số, tiền đúng định dạng](../catalog/ui/text_content.md#05-số-ngày-đơn-vị-trong-chữ): chữ có số, tiền
- [UTX-0503. Ngày giờ đúng định dạng, đúng múi giờ](../catalog/ui/text_content.md#05-số-ngày-đơn-vị-trong-chữ): chữ có ngày giờ

## 6. Màu, chế độ màn, cỡ chữ hệ thống

- [UCO-0101. Màu đúng bản thiết kế](../catalog/ui/color.md#01-màu-đúng-thiết-kế-đúng-vai-trò)
- [UCO-0201. Chế độ tối không còn màu cứng](../catalog/ui/color.md#02-chế-độ-sáng-tối): chữ và nền đều đổi theo chế độ tối
- [UAC-0401. Tương phản chữ đủ](../catalog/ui/accessibility.md#04-màu-tương-phản): kể cả chữ nằm trên ảnh
- [UTY-0104. Chữ theo cỡ chữ hệ thống](../catalog/ui/typography.md#01-phông-cỡ-độ-đậm): theo "Theo cỡ chữ hệ thống" ở trên
- [UAC-0301. Cỡ chữ hệ thống lớn nhất](../catalog/ui/accessibility.md#03-cỡ-chữ-phóng-to-dàn-lại-nội-dung)
- [UAC-0302. Phóng to 200 % trên web](../catalog/ui/accessibility.md#03-cỡ-chữ-phóng-to-dàn-lại-nội-dung): web
- [UAC-0304. Giãn dòng, giãn chữ không vỡ](../catalog/ui/accessibility.md#03-cỡ-chữ-phóng-to-dàn-lại-nội-dung): web

## 7. Trình đọc màn hình

- [UAC-0102. Đọc đúng vai trò](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái): tiêu đề đọc là "tiêu đề"
- [UAC-0201. Thứ tự đọc hợp lý](../catalog/ui/accessibility.md#02-trình-đọc-màn-hình-thứ-tự-thông-báo-thao-tác): nhãn và giá trị đọc liền nhau

## 8. Web

- [UTY-0301. Phông web tải xong không nhảy bố cục](../catalog/ui/typography.md#03-phông-trên-web): phông tải từ mạng
- [UTY-0302. Không thiếu chữ khi phông chưa tải](../catalog/ui/typography.md#03-phông-trên-web): phông tải từ mạng
- [UTY-0303. Phông giống bản app](../catalog/ui/typography.md#03-phông-trên-web): dự án có cả web và app

## Ca riêng

Chưa có. Mọi ca cần đều đã có trong kho; ca thiếu thì thêm vào tệp nhóm nhỏ trong `catalog/` trước (cấp mã mới) rồi dẫn link ở trên.

## Không áp dụng

- Chức năng (F): chữ không chạy hành động; dữ liệu đúng hay sai kiểm ở màn chi tiết, danh sách (FDT-0101, FLS-0102).
- Chạm, vuốt, kéo (ITA, ISW, IDR): chữ thường không nhận cử chỉ; chữ bấm được ghi ở biến thể.
- Nhãn nút, chữ trong ô nhập, thông báo lỗi: thuộc về [Button](button.md), [Input](input.md).
- Hiệu năng (P), Ổn định và phục hồi (R): không có ca riêng cho chữ.
- Bảo mật (S): ngoài SIV-0101, che một phần dữ liệu nhạy cảm (SSD-0101) kiểm ở màn có dữ liệu đó.
- Tương thích (C): không có ca riêng cho chữ; chạy lại theo mục "Chạy lại trên ma trận máy" của các tệp Tương thích.

## Ghi chú cho biến thể

Ca chỉ đúng với một biến thể. Chưa tạo tệp biến thể; khi tạo thì biến thể kế thừa bộ này rồi thêm hoặc bỏ ca.

- Chữ chọn được (`SelectableText`): thêm ICP-0103, ICP-0104, ILP-0104, IPT-0203 (web).
- Chữ có link, @tên, #thẻ: thêm ITA-0101, ITA-0201, ILP-0105, IFC-0205 (web), DUC-0304, SIV-0103.
- Chữ có định dạng (đậm, nghiêng, Markdown): thêm DUC-0204, DUC-0304, SIV-0103.
- Số đếm (lượt thích, bình luận): thêm UTX-0303, UTX-0502, DIT-0102.
- Giờ tương đối ("5 phút trước"): thêm DTZ-0404, DTZ-0301.
- Nội dung rất dài (bài viết, điều khoản): thêm DLG-0201.
- Chữ lấy từ máy chủ theo ngôn ngữ: thêm UTX-0402.
- Chữ nước ngoài, viết từ phải sang trái: thêm UTY-0204, DUC-0302, CLC-0105.

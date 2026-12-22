# Bộ kiểm thành phần

[English](../../../testcase/components/README.md) · *Tiếng Việt*

Mỗi tệp gom các ca cần chạy cho một thành phần giao diện, dẫn bằng mã ca trong [catalog](../catalog/README.md). Dùng khi thêm thành phần mới, đổi giao diện hoặc sửa thành phần dùng chung.

| Thành phần | Dùng để làm gì | Số ca dẫn |
|---|---|---|
| [Button](button.md) | Nút bấm để chạy một hành động: nút chính, nút phụ, nút chữ, nút chỉ có biểu tượng, nút nổi. Kiểm chạm, vùng chạm, bấm nhiều lần, vô hiệu, nhãn, trạng thái hiển thị, trình đọc màn hình, bàn phím rời và chuột | 47 |
| [Text](text.md) | Chữ hiển thị trên màn. Kiểm nội dung, chữ dài, phông, tiếng Việt có dấu, emoji, ngôn ngữ, số và ngày giờ, cỡ chữ hệ thống | 36 |
| [Input](input.md) | Ô nhập chữ, số, mật khẩu. Kiểm gõ và sửa, giới hạn độ dài, để trống, báo lỗi, sao chép và dán, giữ nội dung đang nhập | 50 |
| [Image](image.md) | Ảnh trên màn. Kiểm ảnh đúng và nét, tỉ lệ, đang tải, lỗi tải, ảnh quá lớn hoặc quá nhỏ, mô tả cho trình đọc màn hình, bộ nhớ | 21 |
| [Icon](icon.md) | Biểu tượng. Kiểm đúng bộ, cỡ, màu, chế độ tối, mô tả cho trình đọc màn hình | 13 |
| [Checkbox](checkbox.md) | Ô đánh dấu. Kiểm chạm cả nhãn, giá trị mặc định, trạng thái khớp dữ liệu, vô hiệu, trình đọc màn hình | 30 |
| [Switch](switch.md) | Công tắc bật / tắt. Kiểm chạm và kéo, bấm liên tục, lưu lỗi thì trả về trạng thái cũ, còn sau khi tắt app | 32 |
| [Radio](radio.md) | Nút chọn một trong nhóm. Kiểm chỉ một mục được chọn, giá trị mặc định, bắt buộc chọn, phím mũi tên | 31 |
| [Select](select.md) | Ô chọn giá trị từ danh sách thả xuống. Kiểm mở và đóng danh sách, chọn, tìm, danh sách dài, bỏ chọn | 35 |
| [Slider](slider.md) | Thanh trượt chọn giá trị trong khoảng. Kiểm kéo, hai đầu, vùng chạm, cách đổi giá trị không cần kéo | 22 |
| [Scroll view](scroll_view.md) | Vùng nội dung cuộn được. Kiểm thấy hết nội dung, cuộn quán tính, vùng cuộn lồng nhau, giữ vị trí, cuộn khi đang gõ | 29 |
| [List](list.md) | Danh sách nhiều mục. Kiểm trống, một và nhiều trang, tải thêm, làm mới, mục trùng, chạm mục, độ mượt | 50 |
| [Dialog](dialog.md) | Hộp thoại và bottom sheet. Kiểm mở, đóng, nút, bấm nhiều lần, màn nhỏ, xoay màn, focus | 35 |
| [Progress](progress.md) | Dấu hiệu đang tải và thanh tiến trình. Kiểm hiện và mất đúng lúc, tải quá lâu, tải lỗi, trình đọc màn hình | 20 |
| [Keyboard](keyboard.md) | Bàn phím ảo khi gõ. Kiểm mở, đóng, che ô nhập, chuyển ô, mở màn khác, vòng đời app, rời app rồi quay về, bàn phím kẹt, ẩn hay giữ bàn phím khi chạm ra ngoài, bộ gõ tiếng Việt | 84 |

Thêm thành phần: chép [mẫu component](../templates/component.md) thành `<tên>.md` (chữ thường, vd. `scroll_view.md`), rồi thêm một dòng vào bảng trên.

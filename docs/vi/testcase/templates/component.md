# <Tên>: <mô tả ngắn thành phần>

Dùng khi: <màn nào, bản nào thì chạy bộ này>

Nền tảng: <Android, iOS, Web> · Cần máy thật: <các ca ghi "Tay-máy thật", hoặc "không">

Tương ứng: <tên thành phần ở các framework, vd. Flutter `ElevatedButton`, web `<button>`>. Dự án dùng bộ này thì ghi thêm `Lớp:` và `Tệp code:` của thành phần trong dự án.

Bộ này chỉ gồm ca chung cho mọi biến thể của thành phần. Mỗi dòng dẫn tới cụm chứa ca trong kho; lấy đúng dòng ca theo mã, không chép nội dung ca sang đây.

## Thiết kế cần ghi trước khi kiểm

Ghi các điểm dưới đây trước khi kiểm; ca ghi "đúng với thiết kế" thì đối chiếu với các điểm này.

- <điểm thiết kế>: <lựa chọn 1 | lựa chọn 2>

## 1. <nhóm tình huống>

- [<mã>. <tên ca>](../catalog/<khía cạnh>/<nhóm nhỏ>.md#<neo cụm>): <ghi chú áp dụng cho thành phần, bỏ nếu không có>

## 2. <nhóm tình huống>

- [<mã>. <tên ca>](../catalog/<khía cạnh>/<nhóm nhỏ>.md#<neo cụm>)

## Ca riêng

Chỉ ca đúng với riêng thành phần này. Ca dùng được cho thành phần khác thì thêm vào tệp nhóm nhỏ trong `catalog/` (cấp mã mới) rồi dẫn link ở trên.

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| <Tên>-01 | | | | | | | | |

## Không áp dụng

- <khía cạnh, nhóm nhỏ hoặc mã ca>: <lý do không chạy cho thành phần này>

## Ghi chú cho biến thể

Ca chỉ đúng với một biến thể. Chưa tạo tệp biến thể; khi tạo thì biến thể kế thừa bộ này rồi thêm hoặc bỏ ca.

- <biến thể>: <mã ca cần thêm hoặc bỏ, lý do>

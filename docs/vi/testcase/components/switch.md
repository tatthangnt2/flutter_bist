# Switch: công tắc bật / tắt một tuỳ chọn

[English](../../../testcase/components/switch.md) · *Tiếng Việt*

Dùng khi: màn có công tắc (cài đặt thông báo, quyền riêng tư, bật tính năng); bản đổi công tắc dùng chung hoặc đổi cách lưu cài đặt.

Nền tảng: Android, iOS, Web · Cần máy thật: các ca ghi "Tay-máy thật" (phản hồi ngay khi chạm, trình đọc màn hình; rung ở biến thể)

Tương ứng: Flutter `Switch`, `CupertinoSwitch`, `SwitchListTile`; web `role="switch"`. Dự án dùng bộ này thì ghi thêm `Lớp:` và `Tệp code:` của công tắc dùng chung trong dự án.

Bộ này chỉ gồm ca chung cho mọi công tắc. Mỗi dòng dẫn tới cụm chứa ca trong kho; lấy đúng dòng ca theo mã, không chép nội dung ca sang đây.

## Thiết kế cần ghi trước khi kiểm

Ghi các điểm dưới đây trước khi kiểm; ca ghi "đúng với thiết kế" thì đối chiếu với các điểm này.

- Giá trị mặc định: <bật | tắt>
- Chạm vào cả dòng: <cũng đổi công tắc | không>
- Lúc lưu: <ngay khi chạm | khi bấm Lưu>
- Đang lưu: <đổi ngay | khoá công tắc | vòng quay>
- Lưu lỗi: <trả về trạng thái cũ và báo lỗi | …>
- Cần xác nhận khi bật hoặc tắt: <có | không>

## 1. Chạm, kéo

- [IIP-0601. Bật / tắt công tắc, ô đánh dấu](../catalog/interaction/input.md#06-công-tắc-ô-đánh-dấu-nút-chọn-thanh-trượt): chạy cho mọi công tắc trên màn; theo "Chạm vào cả dòng" ở trên
- [IIP-0603. Kéo công tắc](../catalog/interaction/input.md#06-công-tắc-ô-đánh-dấu-nút-chọn-thanh-trượt)
- [ITA-0201. Vùng chạm đủ lớn](../catalog/interaction/tap.md#02-vùng-chạm): tính cả dòng nếu cả dòng bấm được
- [ITA-0303. Chạm rồi cuộn thì không kích hoạt](../catalog/interaction/tap.md#03-huỷ-chạm): công tắc trong danh sách cuộn
- [IDB-0302. Chạm hai lần vào công tắc](../catalog/interaction/double_tap.md#03-chạm-hai-lần-vào-phần-tử-không-có-hành-động-riêng)
- [IRP-0401. Bật / tắt công tắc liên tục](../catalog/interaction/rapid_repeat.md#04-bật--tắt-nhanh)
- [PRS-0103. Phát / dừng, bật / tắt phản hồi ngay](../catalog/performance/response.md#01-độ-trễ-thao-tác)

## 2. Lưu giá trị

- [FIN-0201. Giá trị mặc định đúng](../catalog/function/init.md#02-giá-trị-mặc-định-lần-đầu): theo "Giá trị mặc định" ở trên
- [FIN-0202. Mặc định an toàn với quyền riêng tư](../catalog/function/init.md#02-giá-trị-mặc-định-lần-đầu): công tắc về quyền riêng tư
- [UST-0401. Đổi trạng thái ngay khi thao tác](../catalog/ui/state.md#04-đổi-và-giữ-trạng-thái): theo "Đang lưu", "Lưu lỗi" ở trên
- [UST-0303. Trạng thái bật / tắt khớp dữ liệu](../catalog/ui/state.md#03-chọn-bật--tắt)
- [UST-0404. Đồng bộ trạng thái giữa các màn](../catalog/ui/state.md#04-đổi-và-giữ-trạng-thái): cài đặt hiện ở nhiều màn
- [FST-0101. Áp dụng ngay ở mọi nơi](../catalog/function/settings.md#01-áp-dụng-cài-đặt): khi "Lúc lưu" ở trên là "ngay khi chạm"
- [FST-0105. Áp dụng khi bấm Lưu](../catalog/function/settings.md#01-áp-dụng-cài-đặt): khi "Lúc lưu" ở trên là "khi bấm Lưu"
- [FST-0104. Lỗi khi lưu cài đặt](../catalog/function/settings.md#01-áp-dụng-cài-đặt): theo "Lưu lỗi" ở trên
- [FST-0201. Còn sau khi tắt app](../catalog/function/settings.md#02-lưu-khôi-phục-nền-tảng)

## 3. Trạng thái hiển thị

- [UST-0101. Trạng thái thường đúng thiết kế](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị)
- [UST-0301. Trạng thái chọn khác rõ chưa chọn](../catalog/ui/state.md#03-chọn-bật--tắt): nhìn ra bật / tắt mà không chỉ nhờ màu
- [UST-0201. Vô hiệu nhìn rõ là vô hiệu](../catalog/ui/state.md#02-vô-hiệu): công tắc có lúc bị vô hiệu
- [ITA-0501. Chạm phần tử vô hiệu](../catalog/interaction/tap.md#05-chạm-khi-phần-tử-không-sẵn-sàng): công tắc có lúc bị vô hiệu
- [UTX-0201. Chữ dài xuống dòng hoặc cắt "…"](../catalog/ui/text_content.md#02-chữ-dài-xuống-dòng-cắt-tràn): nhãn dài không đè lên công tắc
- [UAC-0402. Tương phản thành phần không phải chữ](../catalog/ui/accessibility.md#04-màu-tương-phản)
- [UST-0501. Mọi trạng thái ở chế độ tối](../catalog/ui/state.md#05-trạng-thái-theo-chế-độ-hiển-thị)
- [UAC-0301. Cỡ chữ hệ thống lớn nhất](../catalog/ui/accessibility.md#03-cỡ-chữ-phóng-to-dàn-lại-nội-dung)

## 4. Trình đọc màn hình

- [UAC-0101. Mọi phần tử bấm được có tên đọc được](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái): đọc cả tên cài đặt
- [UAC-0102. Đọc đúng vai trò](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái): đọc là "công tắc"
- [UAC-0103. Đọc trạng thái](../catalog/ui/accessibility.md#01-trình-đọc-màn-hình-tên-vai-trò-trạng-thái): đọc bật / tắt
- [IIP-0606. Đổi giá trị bằng trình đọc màn hình, bàn phím](../catalog/interaction/input.md#06-công-tắc-ô-đánh-dấu-nút-chọn-thanh-trượt)
- [UST-0204. Trình đọc màn hình đọc là vô hiệu](../catalog/ui/state.md#02-vô-hiệu)

## 5. Bàn phím rời, chuột (web, máy tính bảng)

- [IFC-0102. Focus nhìn thấy được khi dùng bàn phím](../catalog/interaction/focus.md#01-nhận-focus-dấu-hiệu-focus)
- [IFC-0205. Mọi phần tử bấm được đều tới được bằng bàn phím](../catalog/interaction/focus.md#02-thứ-tự-chuyển-focus)
- [IHW-0302. Enter / Space kích hoạt](../catalog/interaction/hardware_key.md#03-bàn-phím-rời): phím Space đổi công tắc
- [UST-0103. Trạng thái hover](../catalog/ui/state.md#01-đủ-các-trạng-thái-hiển-thị)

## Ca riêng

Chưa có. Mọi ca cần đều đã có trong kho; ca thiếu thì thêm vào tệp nhóm nhỏ trong `catalog/` trước (cấp mã mới) rồi dẫn link ở trên.

## Không áp dụng

- Cài đặt có tác dụng thật hay không (FST-0102, FPU-0302): thuộc về tính năng được bật, kiểm ở workflow.
- Nhấn giữ, vuốt (ILP, ISW): công tắc chỉ nhận chạm và kéo núm.
- Bảo mật (S): cài đặt riêng tư có được tôn trọng (SPV-0301) kiểm ở workflow.
- Hiệu năng (P): ngoài phản hồi khi chạm (PRS-0103), không có ca riêng.
- Tương thích (C): không có ca riêng; chạy lại theo mục "Chạy lại trên ma trận máy" của các tệp Tương thích.

## Ghi chú cho biến thể

Ca chỉ đúng với một biến thể. Chưa tạo tệp biến thể; khi tạo thì biến thể kế thừa bộ này rồi thêm hoặc bỏ ca.

- Công tắc phụ thuộc công tắc khác: thêm FST-0103.
- Công tắc cần quyền của máy (thông báo, vị trí): thêm SOP-0202, SOP-0203, FPU-0303.
- Công tắc cần xác nhận: thêm FCA-0102 và chạy [Dialog](dialog.md).
- Công tắc khi mất mạng: thêm RNW-0102.
- Công tắc có rung: thêm ITA-0104.

# Phiên bản hệ điều hành (OS version)

[English](../../../../testcase/catalog/compatibility/os_version.md) · *Tiếng Việt*

Khía cạnh: Tương thích (C) · Mã: COV · Liên quan: CPL (nền tảng), IKB-09 (lỗi bàn phím chỉ iOS 26+), ULY-0203 (tràn viền Android 15+), INV-0108 (Back dự đoán Android 14+), SOP (quyền thông báo Android 13+)
Kiểm app trên bản hệ điều hành tối thiểu, bản mới nhất, và các mốc thay đổi hành vi.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Bản tối thiểu, bản mới nhất |
| 02 | Mốc thay đổi hành vi |

## 01. Bản tối thiểu, bản mới nhất

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| COV-0101 | Bản tối thiểu app hỗ trợ | Máy / máy ảo bản thấp nhất | 1. Cài, mở, chạy luồng chính | Chạy đúng | P1 | Android, iOS | Tay | |
| COV-0102 | Bản mới nhất | Máy chạy bản hệ điều hành mới nhất (kể cả bản beta khi hệ điều hành sắp ra bản chính thức) | 1. Chạy các ca P0 | Đạt | P0 | Android, iOS | Tay-máy thật | |
| COV-0103 | Dưới bản tối thiểu | Máy bản thấp hơn tối thiểu | 1. Tìm trên store / cài | Store không cho cài, hoặc app báo cần nâng cấp | P3 | Android, iOS | Tay | |
| COV-0104 | Lỗi chỉ ở một phiên bản | Lỗi đã biết theo bản hệ điều hành | 1. Chạy lại các bước trên bản đó và bản khác | Ghi rõ phiên bản lỗi; bản sửa chạy trên mọi bản | P1 | Android, iOS | Tay-máy thật | |

## 02. Mốc thay đổi hành vi

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| COV-0201 | Quyền thông báo (Android 13+) | Android 13+ cài mới | 1. Mở app | Hỏi quyền thông báo đúng lúc; từ chối thì xử lý đúng (như SOP) | P1 | Android 13+ | Tay-máy thật | |
| COV-0204 | Bàn phím tự trả về ô cũ (iOS 26+) | iOS 26+ | 1. Chạy IKB-0901–IKB-0907 | Đạt | P0 | iOS 26+ | Tay-máy thật | |
| COV-0206 | Rà ghi chú phát hành bản hệ điều hành mới | Có bản hệ điều hành mới | 1. Đọc danh sách thay đổi hành vi 2. Thêm ca cho mốc ảnh hưởng | Kho có ca cho thay đổi ảnh hưởng tới app | P2 | Android, iOS | Tay | Android – Behavior changes; iOS release notes |

## Chạy lại trên ma trận máy

Chạy lại trên bản hệ điều hành tối thiểu và bản mới nhất:
- INV-0108 (Back dự đoán, Android 14+)
- ULY-0203 (tràn viền, Android 15+)
- INU-0105 (quyền ảnh một phần)
- IKB-0901 đến IKB-0907 (bàn phím sau giao diện gốc, iOS 26+)

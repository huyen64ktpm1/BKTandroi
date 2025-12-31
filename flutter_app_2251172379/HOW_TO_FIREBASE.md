---
description: Hướng dẫn lấy file google-services.json từ Firebase Console
---

# Cách lấy file google-services.json

Để kết nối ứng dụng Flutter với Firebase, bạn cần làm theo các bước sau:

1.  **Truy cập Firebase Console**:
    *   Đi tới [console.firebase.google.com](https://console.firebase.google.com/).
    *   Đăng nhập bằng tài khoản Google của bạn.

2.  **Tạo dự án mới (chọn "Add project")**:
    *   Đặt tên cho dự án (ví dụ: `Flutter Learning App`).
    *   Nhấn **Continue**, bạn có thể tắt Google Analytics nếu không cần.
    *   Nhấn **Create project**.

3.  **Thêm ứng dụng Android vào dự án**:
    *   Sau khi dự án tạo xong, tại màn hình chính (Project Overview), nhấn vào biểu tượng **Android** (hình robot).
    *   **Android package name**: Nhập chính xác tên gói này: `com.example.app2251172379` (Đã sửa lại cho hợp lệ).
    *   **App nickname**: Tùy chọn (ví dụ: `My Flutter App`).
    *   Nhấn **Register app**.

4.  **Tải file cấu hình**:
    *   Nhấn nút **Download google-services.json**.
    *   Lưu file này về máy tính.

5.  **Cài đặt vào dự án**:
    *   Copy file `google-services.json` vừa tải.
    *   Dán vào thư mục: `d:\KTCK\flutter_app_2251172379\android\app\`

6.  **Hoàn tất**:
    *   Quay lại trình duyệt, nhấn **Next** -> **Next** -> **Continue to console**.
    *   Chạy lại ứng dụng Flutter (`flutter run`).

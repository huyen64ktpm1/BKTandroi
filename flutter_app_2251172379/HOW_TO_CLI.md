# Hướng dẫn cấu hình Firebase bằng CLI

Nếu bạn muốn dùng CLI để cấu hình tự động (thay vì copy file thủ công), hãy làm theo các bước sau trong Terminal:

1.  **Cài đặt Firebase Tools** (nếu chưa có):
    ```bash
    npm install -g firebase-tools
    ```

2.  **Đăng nhập Firebase**:
    ```bash
    firebase login
    ```
    (Làm theo hướng dẫn trên trình duyệt để đăng nhập tài khoản Google của bạn).

3.  **Kích hoạt FlutterFire CLI**:
    ```bash
    dart pub global activate flutterfire_cli
    ```

4.  **Cấu hình dự án**:
    Chạy lệnh sau tại thư mục dự án (`d:\KTCK\flutter_app_2251172379`):
    ```bash
    flutterfire configure --project=ktra-a6e8c
    ```
    *(Lưu ý: ID project `ktra-a6e8c` lấy từ ảnh bạn gửi, nếu không đúng hãy chọn project trong danh sách hiện ra)*.

5.  **Chọn Platform**:
    Dùng phím mũi tên và Space để chọn `android` (và `ios`, `web` nếu cần). Nhấn Enter.

6.  **Xong**:
    CLI sẽ tự động tạo file `lib/firebase_options.dart` và cập nhật `android/build.gradle`.

---
**Lưu ý:** Nếu bạn đã làm cách thủ công (copy `google-services.json`) và app chạy được rồi thì **không cần** làm bước này nữa. Cách thủ công vẫn hoạt động tốt cho Android.

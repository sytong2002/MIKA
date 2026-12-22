# MIKA — source có thể tự quản lý và build APK bằng GitHub

## Build APK không cần máy tính

1. Tạo repository GitHub riêng và tải toàn bộ nội dung thư mục này lên (bao gồm thư mục ẩn `.github`).
2. Mở tab **Actions** của repository và bật Actions nếu GitHub hỏi.
3. Chọn workflow **MIKA Android APK** → **Run workflow** → **Run workflow**.
4. Chờ các bước `Install packages`, `Run tests`, `Build release APK` có dấu xanh.
5. Mở lần chạy vừa xong, kéo xuống **Artifacts**, tải `MIKA-Android-APK`, giải nén và cài `MIKA-Android.apk`.

Khi push commit lên nhánh `main` hoặc `master`, workflow cũng tự build APK.

## Tự đổi máy chủ API / Socket.IO

Trong **Actions → MIKA Android APK → Run workflow**, có hai trường:

- `api_base_url`: địa chỉ API, phải kết thúc bằng `/api/`.
- `socket_url`: địa chỉ máy chủ Socket.IO, thường kết thúc bằng `/`.

Mặc định source vẫn trỏ tới backend cũ `audiocomms-podcast-api.onrender.com`. Đổi hai URL chỉ đổi địa chỉ kết nối; nó **không tự tạo hoặc triển khai backend**. Muốn hệ thống độc lập hoàn toàn, bạn cần sở hữu/triển khai backend tương thích và nhập URL backend của mình khi build.

## Ghi chú tương thích và ký APK

- Package Android giữ nguyên: `com.example.mika`.
- Giao diện và các chức năng Flutter hiện có được giữ lại; các thay đổi tập trung vào khởi động an toàn và cấu hình endpoint.
- Workflow dùng Flutter `3.3.10` và Java `11` để phù hợp bộ dependency/Gradle cũ của source.
- APK hiện được ký bằng debug key mặc định của Android Gradle. Khi build trên GitHub runner mới, chữ ký debug có thể khác lần trước; nếu cài đè báo xung đột chữ ký, hãy gỡ bản cũ rồi cài APK mới. Để phát hành cập nhật lâu dài không cần gỡ app, cần tạo keystore riêng và lưu an toàn trong GitHub Secrets.
- Build xanh chỉ xác nhận biên dịch/test thành công; cần cài và thử trên thiết bị thật để xác nhận lỗi màn hình trắng đã hết. Nếu còn lỗi, lấy `adb logcat` để xác định chính xác.

## Các chỉnh sửa chính

- Khởi tạo Flutter binding và SharedPreferences trước khi đọc token/theme.
- Token cài mới được xử lý như chuỗi rỗng; theme nullable được xử lý an toàn.
- Lỗi khởi tạo thông báo/Wakelock không được phép chặn màn hình đầu tiên.
- Splash kiểm tra `mounted` trước khi điều hướng.
- Thêm màn hình báo lỗi khởi động thay vì để lỗi khởi tạo rơi vào màn hình trống.
- Gom URL API và Socket.IO thành cấu hình build-time để chủ repository tự quản lý endpoint.

## Cảnh báo

Không có cách đảm bảo ứng dụng “hoạt động bình thường” chỉ bằng việc build. Dịch vụ backend, Agora credentials, Cloudinary config và quyền runtime cũng phải hợp lệ. Source này chưa được xác nhận chạy thực tế trên thiết bị của bạn.

# PIN Authentication Feature

## Tính năng Xác thực bằng mã PIN

App đã được tích hợp tính năng xác thực bằng mã PIN để bảo mật dữ liệu thông báo ngân hàng.

## Các tính năng chính

### 1. Thiết lập PIN lần đầu
- Khi mở app lần đầu, bạn sẽ được yêu cầu thiết lập mã PIN 6 số
- Quy trình 2 bước:
  1. Nhập PIN mới (6 số)
  2. Xác nhận lại PIN
- PIN được mã hóa bằng SHA-256 trước khi lưu trữ

### 2. Xác thực PIN mỗi lần mở app
- Mỗi lần mở app, bạn phải nhập đúng mã PIN
- Giới hạn 5 lần nhập sai, sau đó phải chờ 30 giây
- Hiển thị số lần nhập sai để cảnh báo

### 3. Xác thực bằng sinh trắc học (Vân tay/Face ID)
- Nếu thiết bị hỗ trợ, bạn có thể dùng vân tay hoặc Face ID thay cho PIN
- Kích hoạt qua menu Settings > "Bật/Tắt sinh trắc học"
- Khi bật, sinh trắc học sẽ tự động hiện khi mở app

### 4. Đổi mã PIN
- Vào menu (3 chấm) > "Đổi mã PIN"
- Xác thực PIN cũ trước
- Nhập và xác nhận PIN mới

## Bảo mật

### Mã hóa PIN
- PIN được hash bằng SHA-256 trước khi lưu
- Không lưu trữ PIN dạng plain text
- Sử dụng `flutter_secure_storage` để lưu an toàn trong Keystore/Keychain

### Giới hạn thử
- Tối đa 5 lần nhập sai
- Sau 5 lần, khóa 30 giây
- Hiển thị cảnh báo sau 3 lần nhập sai

### Thoát app
- Nếu không thiết lập PIN, app sẽ thoát
- Nếu không xác thực được, app sẽ thoát
- Đảm bảo không ai có thể vào app mà không có PIN

## Cấu trúc Code

### Các file chính

1. **`lib/pin_manager.dart`**
   - Class `PinManager` quản lý PIN
   - Methods:
     - `isPinSet()` - Kiểm tra đã có PIN chưa
     - `setPin(String pin)` - Thiết lập PIN mới
     - `verifyPin(String pin)` - Xác thực PIN
     - `changePin(String oldPin, String newPin)` - Đổi PIN
     - `deletePin()` - Xóa PIN
     - `setBiometricEnabled(bool enabled)` - Bật/tắt sinh trắc học
     - `isBiometricEnabled()` - Kiểm tra trạng thái sinh trắc học

2. **`lib/pin_setup_screen.dart`**
   - Màn hình thiết lập PIN lần đầu
   - Quy trình 2 bước: nhập → xác nhận
   - Sử dụng widget `Pinput` cho UI đẹp

3. **`lib/pin_verify_screen.dart`**
   - Màn hình xác thực PIN khi mở app
   - Hỗ trợ sinh trắc học
   - Đếm số lần nhập sai
   - Khóa tạm thời sau 5 lần sai

4. **`lib/main.dart`**
   - Class `PinCheckScreen` - Kiểm tra trạng thái PIN khi khởi động
   - Tích hợp vào `MyApp` làm home screen
   - Thêm menu "Đổi mã PIN" và "Bật/Tắt sinh trắc học"

### Flow của app

```
App Start
    ↓
PinCheckScreen (kiểm tra isPinSet)
    ↓
    ├─→ Chưa có PIN → PinSetupScreen → NotificationListenerPage
    └─→ Đã có PIN → PinVerifyScreen → NotificationListenerPage
                           ↓
                      (nếu sai → thoát app)
```

## Dependencies

```yaml
dependencies:
  pinput: ^5.0.0              # UI widget cho nhập PIN
  local_auth: ^2.3.0          # Xác thực sinh trắc học
  flutter_secure_storage: ^9.0.0  # Lưu trữ an toàn
  crypto: ^3.0.3              # SHA-256 hashing
```

## Hướng dẫn sử dụng

### Lần đầu mở app
1. App yêu cầu thiết lập PIN
2. Nhập mã PIN 6 số
3. Xác nhận lại mã PIN
4. Vào app thành công

### Các lần sau
1. Nhập mã PIN đã thiết lập
2. Hoặc dùng vân tay/Face ID (nếu đã bật)
3. Vào app thành công

### Đổi mã PIN
1. Menu (3 chấm góc phải) → "Đổi mã PIN"
2. Xác thực PIN cũ
3. Nhập PIN mới
4. Xác nhận PIN mới

### Bật/Tắt sinh trắc học
1. Menu (3 chấm góc phải) → "Bật/Tắt sinh trắc học"
2. Trạng thái sẽ được chuyển đổi
3. Lần sau mở app sẽ thấy tùy chọn xác thực sinh trắc học

## Lưu ý

- PIN phải đủ 6 số
- Không thể bỏ qua việc thiết lập PIN
- Không thể vào app nếu không xác thực được
- Nếu quên PIN, cần gỡ và cài lại app (dữ liệu sẽ mất)
- Sinh trắc học chỉ hoạt động nếu thiết bị hỗ trợ

## Tương lai

Có thể mở rộng thêm:
- [ ] Khôi phục PIN qua email/SMS
- [ ] Câu hỏi bảo mật để reset PIN
- [ ] Thời gian khóa tự động sau khi không dùng app
- [ ] Chế độ khẩn cấp với PIN khác
- [ ] Lịch sử đăng nhập không thành công

# Tài Liệu Bảo Mật - App Đọc Thông Báo Ngân Hàng

## Các Biện Pháp Bảo Mật Đã Triển Khai

### 1. Bảo Vệ Code
- ✅ **Code Obfuscation**: Mã hóa code khi build release với ProGuard
- ✅ **Minification**: Thu nhỏ code để khó đọc
- ✅ **Resource Shrinking**: Xóa tài nguyên không sử dụng

### 2. Bảo Vệ Dữ Liệu
- ✅ **Encrypted Storage**: Sử dụng `flutter_secure_storage` để mã hóa dữ liệu
- ✅ **SHA-256 Hashing**: Kiểm tra integrity của dữ liệu
- ✅ **No Backup**: Tắt Android Auto Backup (`android:allowBackup="false"`)

### 3. Bảo Vệ Network
- ✅ **No Cleartext Traffic**: Chỉ cho phép HTTPS
- ✅ **Network Security Config**: Cấu hình bảo mật network
- ✅ **Certificate Pinning Ready**: Sẵn sàng cho SSL pinning

### 4. Bảo Vệ Input
- ✅ **Input Validation**: Kiểm tra package name hợp lệ
- ✅ **String Sanitization**: Loại bỏ ký tự nguy hiểm
- ✅ **Length Limiting**: Giới hạn độ dài input (1000 ký tự)

### 5. Bảo Vệ App
- ✅ **Screen Orientation Lock**: Chỉ cho phép portrait mode
- ✅ **Permission Management**: Quản lý quyền nghiêm ngặt
- ✅ **Service Protection**: Bảo vệ NotificationListenerService

## Cách Build App Bảo Mật

### Build Release APK
```bash
flutter build apk --release --obfuscate --split-debug-info=build/app/outputs/symbols
```

### Build App Bundle (Google Play)
```bash
flutter build appbundle --release --obfuscate --split-debug-info=build/app/outputs/symbols
```

## Khuyến Nghị Bổ Sung

### 1. Tạo Signing Key Riêng
```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

### 2. Cấu Hình build.gradle.kts
```kotlin
signingConfigs {
    create("release") {
        storeFile = file("path/to/keystore.jks")
        storePassword = System.getenv("KEYSTORE_PASSWORD")
        keyAlias = "upload"
        keyPassword = System.getenv("KEY_PASSWORD")
    }
}
```

### 3. Root Detection (Tùy chọn)
Có thể thêm package `flutter_jailbreak_detection` để phát hiện thiết bị bị root.

### 4. SSL Certificate Pinning (Nếu có API)
Thêm certificate pinning cho các API calls.

### 5. Logging Production
Tắt tất cả debug log trong production:
```dart
if (kReleaseMode) {
  debugPrint = (String? message, {int? wrapWidth}) {};
}
```

## Checklist Trước Khi Release

- [ ] Đã build với `--obfuscate`
- [ ] Đã tạo signing key riêng
- [ ] Đã test trên nhiều thiết bị
- [ ] Đã kiểm tra không có log nhạy cảm
- [ ] Đã cập nhật version code/name
- [ ] Đã kiểm tra permissions
- [ ] Đã test với ProGuard rules
- [ ] Đã backup mapping files (để debug crash)

## Lưu Ý Quan Trọng

⚠️ **KHÔNG BAO GIỜ**:
- Commit keystore vào Git
- Hard-code API keys
- Log thông tin nhạy cảm
- Tắt SSL verification
- Cho phép debug mode trong production

✅ **NÊN**:
- Sử dụng environment variables cho secrets
- Enable ProGuard/R8 cho release builds
- Test kỹ trước khi release
- Backup mapping files
- Cập nhật dependencies thường xuyên

## Contact
Nếu phát hiện lỗ hổng bảo mật, vui lòng liên hệ ngay.

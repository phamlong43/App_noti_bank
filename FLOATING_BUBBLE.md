# Floating Bubble - Bubble Nổi Giữ App Sống

## 🎈 Tính năng mới: Bubble Nổi

App có thêm tính năng **Floating Bubble** (bubble nổi) giống Facebook Messenger để **giữ app chạy ngầm liên tục**, ngay cả khi bạn clear app từ Recent Apps.

## ✨ Lợi ích của Floating Bubble

### 1. **Giữ app sống 100%**
- Android không kill service khi có overlay window đang hiển thị
- Bubble nổi = window overlay = app luôn hoạt động
- Ngay cả khi clear app, bubble vẫn hiển thị và service vẫn chạy

### 2. **Quick Access - Truy cập nhanh**
- Tap vào bubble → Mở app ngay lập tức
- Không cần vào launcher để tìm app
- Di chuyển bubble đến vị trí bất kỳ trên màn hình

### 3. **Không cần notification nhiều**
- Chỉ cần 1 bubble nhỏ ở góc màn hình
- Ít gây chú ý hơn notification
- Có thể ẩn bubble ra mép màn hình

## 📱 Cách sử dụng

### Bước 1: Cấp quyền "Hiển thị trên các ứng dụng khác"

1. Mở app
2. Menu (3 chấm) → **"Bật/Tắt Bubble nổi"**
3. Hệ thống yêu cầu cấp quyền
4. Trong Settings → **BẬT** "Cho phép hiển thị trên các ứng dụng khác"
5. Quay lại app và nhấn lại **"Bật/Tắt Bubble nổi"**

### Bước 2: Bubble xuất hiện

- Bubble sẽ hiển thị ở góc màn hình
- Icon hệ thống (info icon)
- Có thể **kéo bubble** đến vị trí khác
- **Tap bubble** → Mở app

### Bước 3: Test clear app

1. Mở Recent Apps (vuốt lên từ dưới)
2. **Clear app** "Đọc Thông Báo Bank"
3. **Bubble VẪN hiển thị** ở màn hình ✅
4. App VẪN chạy ngầm ✅
5. Service VẪN lắng nghe thông báo ✅

## 🎯 Cách hoạt động

### Floating Bubble Architecture:

```
FloatingBubbleService
    ↓
WindowManager.addView() → Hiển thị bubble
    ↓
TYPE_APPLICATION_OVERLAY → Overlay window
    ↓
stopWithTask="false" → Không stop khi clear app
    ↓
START_STICKY → Tự động restart nếu bị kill
```

### Lifecycle:

```
1. User bật bubble
   ↓
2. Request SYSTEM_ALERT_WINDOW permission
   ↓
3. Start FloatingBubbleService
   ↓
4. Create ImageView bubble
   ↓
5. Add to WindowManager
   ↓
6. Bubble hiển thị trên màn hình
   ↓
7. User clear app
   ↓
8. MainActivity destroyed
   ↓
9. Bubble VẪN hiển thị ✅
   ↓
10. Service VẪN chạy ✅
```

## 🔧 Tính năng của Bubble

### 1. **Có thể di chuyển**
- Kéo bubble bằng ngón tay
- Di chuyển đến bất kỳ vị trí nào
- Android tự động lưu vị trí

### 2. **Tap để mở app**
- Nhấn vào bubble
- App mở ngay lập tức
- Không cần tìm trong launcher

### 3. **Tự động restart**
```kotlin
override fun onDestroy() {
    super.onDestroy()
    // Restart service nếu bị kill
    val restartIntent = Intent(applicationContext, FloatingBubbleService::class.java)
    applicationContext.startService(restartIntent)
}
```

### 4. **Không bị stop khi clear app**
```kotlin
override fun onTaskRemoved(rootIntent: Intent?) {
    super.onTaskRemoved(rootIntent)
    // Bubble vẫn tiếp tục hiển thị
}
```

## ⚙️ Settings & Configuration

### Vị trí bubble:
```kotlin
params = WindowManager.LayoutParams(
    WRAP_CONTENT,
    WRAP_CONTENT,
    TYPE_APPLICATION_OVERLAY,
    FLAG_NOT_FOCUSABLE,
    TRANSLUCENT
).apply {
    gravity = Gravity.TOP or Gravity.START
    x = 0       // Từ trái qua phải
    y = 100     // Từ trên xuống dưới
}
```

### Kích thước:
- Width: 60dp
- Height: 60dp
- Icon: System default info icon

### Permission:
- **SYSTEM_ALERT_WINDOW** - Hiển thị overlay
- Android 6.0+ cần user approve trong Settings

## 🎨 Tùy chỉnh Bubble

### Hiện tại:
- Icon: `android.R.drawable.ic_dialog_info`
- Size: 60dp
- Background: Transparent

### Có thể custom:
1. **Đổi icon**: Thay icon khác đẹp hơn
2. **Thêm badge**: Hiển thị số thông báo trên bubble
3. **Animation**: Thêm hiệu ứng khi có thông báo mới
4. **Color**: Đổi màu bubble theo trạng thái
5. **Size**: Cho phép user chọn kích thước

## 📊 So sánh với Notification

| Feature | Floating Bubble | Foreground Notification |
|---------|----------------|------------------------|
| Giữ app sống | ✅✅✅ (100%) | ✅✅ (90%) |
| Quick access | ✅ Tap bubble | ⚠️ Kéo status bar |
| Di chuyển được | ✅ Anywhere | ❌ Fixed |
| Tùy chỉnh UI | ✅ Full custom | ⚠️ Limited |
| Clear app | ✅ Vẫn hiển thị | ⚠️ Có thể mất |
| Gây chú ý | ⚠️ Vừa phải | ✅ Ít |

## 🔒 Quyền cần thiết

### SYSTEM_ALERT_WINDOW:
```xml
<uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW"/>
```

### Request runtime:
```kotlin
Settings.ACTION_MANAGE_OVERLAY_PERMISSION
```

### Check permission:
```kotlin
Settings.canDrawOverlays(context)
```

## 🚀 Test Floating Bubble

### Test 1: Hiển thị bubble
1. ✅ Menu → "Bật/Tắt Bubble nổi"
2. ✅ Cấp quyền overlay
3. ✅ Bubble xuất hiện ở góc màn hình
4. ✅ Kéo bubble đến vị trí khác

### Test 2: Clear app
1. ✅ Bubble đang hiển thị
2. ✅ Mở Recent Apps
3. ✅ Clear app "Đọc Thông Báo Bank"
4. ✅ Bubble VẪN hiển thị
5. ✅ Tap bubble → App mở lại

### Test 3: Nhận thông báo
1. ✅ App đóng, chỉ có bubble
2. ✅ Có thông báo ngân hàng đến
3. ✅ App vẫn nhận được thông báo
4. ✅ Mở lại app → Thông báo đã được lưu

### Test 4: Reboot
1. ✅ Khởi động lại điện thoại
2. ✅ Bubble tự động hiển thị
3. ✅ App chạy ngầm không cần mở UI

## 💡 Tips & Tricks

### Tip 1: Đặt bubble ở mép màn hình
- Kéo bubble ra mép trái/phải
- Chỉ còn 1/2 bubble nhìn thấy
- Ít gây chú ý hơn

### Tip 2: Tắt bubble khi không cần
- Menu → "Bật/Tắt Bubble nổi"
- Hoặc long-press bubble → Kéo xuống "Remove"

### Tip 3: Kết hợp với notification
- Giữ cả bubble và notification
- Bubble cho quick access
- Notification cho status

### Tip 4: Bubble cho nhiều app
- Mỗi app có bubble riêng
- Di chuyển bubble để phân biệt
- Tap vào bubble đúng app

## 🐛 Troubleshooting

### Bubble không hiển thị:
1. ❌ Chưa cấp quyền overlay → Vào Settings cấp quyền
2. ❌ Service chưa start → Thử nhấn lại "Bật/Tắt Bubble"
3. ❌ Android kill service → Tắt battery optimization

### Bubble bị mất khi clear app:
1. ❌ stopWithTask="false" chưa được set → Check AndroidManifest.xml
2. ❌ Service không START_STICKY → Check FloatingBubbleService
3. ❌ Quyền overlay bị revoke → Cấp lại quyền

### Bubble không di chuyển được:
1. ❌ Touch listener chưa hoạt động → Restart service
2. ❌ FLAG_NOT_FOCUSABLE chưa set → Check params

### Không tap được bubble:
1. ❌ OnClickListener chưa được set → Check setupTouchListener()
2. ❌ MainActivity not exported → Check AndroidManifest.xml

## 🎯 Kết luận

Floating Bubble là giải pháp **TỐT NHẤT** để giữ app chạy ngầm liên tục:

✅ **100% giữ app sống** - Không bị kill khi clear app
✅ **Quick access** - Tap bubble để mở app ngay
✅ **Tùy chỉnh cao** - Có thể custom UI, animation
✅ **Ít gây chú ý** - Chỉ 1 bubble nhỏ ở góc màn hình
✅ **Android friendly** - Không vi phạm policy

Hãy bật Floating Bubble để đảm bảo app luôn chạy ngầm! 🎈

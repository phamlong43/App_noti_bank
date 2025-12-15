# App Chạy Ngầm Liên Tục

## ✅ Đã Implement

App được thiết kế để **chạy ngầm liên tục** ngay cả khi bạn đóng app. Dưới đây là các tính năng đã được thêm:

## 🔧 Các tính năng chính

### 1. **NotificationListenerService độc lập**
- Service này là **system service**, không phụ thuộc vào Activity
- Khi đóng app (MainActivity), service vẫn tiếp tục chạy
- Notification "🏦 App Đọc Thông Báo Ngân Hàng" vẫn hiển thị

### 2. **stopWithTask="false"**
```xml
<service
    android:name=".NotificationListener"
    android:stopWithTask="false"
    android:enabled="true">
```
- Service KHÔNG bị stop khi user clear task từ recent apps
- Service tự động tiếp tục chạy ngầm

### 3. **onTaskRemoved() Override**
```kotlin
override fun onTaskRemoved(rootIntent: Intent?) {
    super.onTaskRemoved(rootIntent)
    Log.d(TAG, "Task removed - Service continues running")
    // Service vẫn chạy, notification vẫn hiển thị
}
```
- Bắt sự kiện khi user xóa app khỏi recent apps
- Service vẫn tiếp tục hoạt động bình thường

### 4. **Foreground Service với Notification**
- Service chạy ở foreground → priority cao
- Android không kill service có foreground notification
- Notification persistent, không thể swipe xóa

### 5. **Auto-start on Boot**
- Khi khởi động lại điện thoại
- BootReceiver sẽ tự động start service
- App chạy ngầm mà không cần mở UI

### 6. **Battery Optimization Disabled**
- Đã request ignore battery optimization
- App không bị doze mode kill
- Service chạy 24/7 không bị gián đoạn

## 📱 Cách hoạt động

### Khi bạn đóng app:

#### 1. Nhấn Back Button:
```
User nhấn Back
    ↓
MainActivity.onDestroy() được gọi
    ↓
Service vẫn chạy ngầm ✅
    ↓
Notification vẫn hiển thị ✅
```

#### 2. Nhấn Home Button:
```
User nhấn Home
    ↓
MainActivity vào background
    ↓
Service vẫn chạy ngầm ✅
    ↓
Notification vẫn hiển thị ✅
```

#### 3. Clear từ Recent Apps:
```
User clear app từ Recent Apps
    ↓
onTaskRemoved() được gọi
    ↓
Service VẪN chạy ngầm ✅ (nhờ stopWithTask="false")
    ↓
Notification VẪN hiển thị ✅
```

#### 4. Force Stop trong Settings:
```
User force stop trong Settings → Apps
    ↓
Service bị stop ❌
    ↓
Notification biến mất ❌
    ↓
CẦN mở lại app để restart
```

## 🎯 Kiểm tra app đang chạy ngầm

### Cách 1: Xem Notification
1. Kéo status bar xuống
2. Tìm notification: "🏦 App Đọc Thông Báo Ngân Hàng"
3. Nếu có → App đang chạy ngầm ✅

### Cách 2: Xem Running Services
1. Settings → Developer Options → Running Services
2. Tìm "Đọc Thông Báo Bank"
3. Thấy "NotificationListener" đang chạy ✅

### Cách 3: Xem Log (Development)
```bash
adb logcat | grep NotificationListener
```
Output:
```
D/NotificationListener: NotificationListener connected
D/NotificationListener: Foreground service started with notification
D/NotificationListener: Notification received from: ...
```

## 🔄 Lifecycle của Service

### Kịch bản 1: Mở app lần đầu
```
1. User mở app
2. Cấp quyền Notification Access
3. NotificationListenerService.onListenerConnected()
4. startForeground() → Hiện notification
5. Service chạy ngầm
```

### Kịch bản 2: Đóng app bằng Back
```
1. User nhấn Back
2. MainActivity.onDestroy()
3. Service VẪN chạy ✅
4. Notification VẪN hiển thị ✅
5. Service tiếp tục lắng nghe thông báo
```

### Kịch bản 3: Clear từ Recent Apps
```
1. User clear app
2. onTaskRemoved() được gọi
3. Service VẪN chạy ✅ (stopWithTask="false")
4. Notification VẪN hiển thị ✅
5. Service tiếp tục hoạt động
```

### Kịch bản 4: Reboot điện thoại
```
1. Điện thoại khởi động
2. BootReceiver nhận BOOT_COMPLETED
3. Tự động start NotificationListener
4. Service chạy ngầm mà không cần mở UI
5. Notification hiển thị tự động
```

### Kịch bản 5: Force Stop
```
1. User force stop trong Settings
2. Service.onDestroy() được gọi
3. Service bị stop ❌
4. Notification biến mất ❌
5. CẦN user mở lại app
```

## ⚙️ Config quan trọng

### AndroidManifest.xml
```xml
<service
    android:name=".NotificationListener"
    android:permission="android.permission.BIND_NOTIFICATION_LISTENER_SERVICE"
    android:exported="true"
    android:stopWithTask="false"  ← QUAN TRỌNG!
    android:enabled="true">
    <intent-filter>
        <action android:name="android.service.notification.NotificationListenerService"/>
    </intent-filter>
</service>
```

### NotificationListener.kt
```kotlin
override fun onListenerDisconnected() {
    super.onListenerDisconnected()
    // KHÔNG xóa notification
    // Service sẽ tự reconnect
}

override fun onTaskRemoved(rootIntent: Intent?) {
    super.onTaskRemoved(rootIntent)
    // Service vẫn chạy
}

override fun onDestroy() {
    super.onDestroy()
    // Chỉ xóa notification khi thực sự bị destroy
    stopForegroundService()
}
```

## 🚨 Lưu ý quan trọng

### Khi nào service BỊ STOP:
1. ❌ User force stop app trong Settings → Apps
2. ❌ User revoke quyền Notification Access
3. ❌ Hệ thống Android kill do low memory (rất hiếm với foreground service)
4. ❌ User uninstall app

### Khi nào service VẪN CHẠY:
1. ✅ User đóng app bằng Back button
2. ✅ User nhấn Home button
3. ✅ User clear app từ Recent Apps
4. ✅ Màn hình khóa
5. ✅ Reboot điện thoại (tự động restart)

## 📊 Kiểm tra trạng thái

### Trong app:
1. Mở app
2. Menu (3 chấm) → "Trạng thái dịch vụ"
3. Xem:
   - Quyền đọc thông báo: ✅
   - Số thông báo đã nhận
   - Thông báo ngân hàng

### Test đóng app:
1. Mở app → Thấy notification đang hiển thị
2. Nhấn Back → App đóng
3. Kéo status bar → Notification VẪN hiển thị ✅
4. Mở Recent Apps → Clear app
5. Kéo status bar → Notification VẪN hiển thị ✅

## 🎯 Mục tiêu đạt được

✅ **App chạy ngầm liên tục** - Không bị stop khi đóng UI
✅ **Notification persistent** - Luôn hiển thị khi service chạy
✅ **Auto-start on boot** - Tự động chạy sau khi reboot
✅ **Battery optimized** - Không hao pin
✅ **Foreground service** - Priority cao, không bị kill

## 💡 Tips

### Để app chạy ngầm tốt nhất:
1. ✅ Cấp quyền Notification Access
2. ✅ Tắt Battery Optimization
3. ✅ Bật Auto-start (Xiaomi, Huawei, Oppo)
4. ✅ Không force stop app thủ công
5. ✅ Giữ notification hiển thị (không tắt trong Settings)

### Troubleshooting:
- Nếu service bị stop → Mở lại app
- Nếu notification biến mất → Check quyền Notification Access
- Nếu không nhận thông báo → Check log: `flutter run`

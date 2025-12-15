# Foreground Notification - Thông Báo App Chạy Ngầm

## 📱 Tính năng

App sẽ hiển thị một **persistent notification** (thông báo cố định) khi đang chạy ngầm để:
1. ✅ Thông báo cho người dùng biết app đang hoạt động
2. ✅ Giữ service luôn chạy, không bị kill bởi hệ thống
3. ✅ Hiển thị số lượng thông báo đã nhận
4. ✅ Cho phép người dùng tap để mở app
5. ✅ Tự động xóa khi service bị stop

## 🎨 Giao diện Notification

### Khi vừa khởi động:
```
🏦 App Đọc Thông Báo Ngân Hàng
✅ Đang chạy ngầm và lắng nghe thông báo...
```

### Khi đã nhận thông báo:
```
🏦 App Đọc Thông Báo Ngân Hàng
✅ Đã nhận 15 thông báo
```

## 🔧 Cách hoạt động

### 1. Khởi động Service (onListenerConnected)
- Tạo notification channel với priority LOW
- Start foreground service với notification
- Gửi test notification để Flutter biết service đã kết nối

### 2. Khi nhận thông báo (onNotificationPosted)
- Tăng counter số thông báo
- Cập nhật nội dung notification hiển thị số lượng mới
- Gửi data về Flutter qua EventChannel

### 3. Khi service ngắt kết nối (onListenerDisconnected / onDestroy)
- Reset counter về 0
- Gọi stopForeground(true) để xóa notification
- Log trạng thái disconnect

## ⚙️ Cấu hình Notification Channel

```kotlin
Channel ID: notification_listener_channel
Channel Name: Dịch vụ đọc thông báo
Importance: LOW (không gây phiền nhiễu)
Badge: Tắt
Vibration: Tắt
Lights: Tắt
```

## 📋 Chi tiết kỹ thuật

### Notification Builder
```kotlin
NotificationCompat.Builder(this, CHANNEL_ID)
    .setContentTitle("🏦 App Đọc Thông Báo Ngân Hàng")
    .setContentText("✅ Đã nhận $notificationCount thông báo")
    .setSmallIcon(android.R.drawable.stat_notify_sync)
    .setContentIntent(pendingIntent)
    .setOngoing(true) // Không cho swipe để xóa
    .setPriority(NotificationCompat.PRIORITY_LOW)
    .setCategory(NotificationCompat.CATEGORY_SERVICE)
    .setShowWhen(true)
```

### Các thuộc tính quan trọng:
- **setOngoing(true)** - Thông báo persistent, không thể swipe xóa
- **PRIORITY_LOW** - Không gây phiền nhiễu, không có âm thanh
- **CATEGORY_SERVICE** - Đánh dấu là service notification
- **setShowWhen(true)** - Hiển thị thời gian
- **stat_notify_sync** - Icon đồng bộ để biểu thị service đang chạy

### PendingIntent
- Khi tap notification → mở MainActivity
- Flags: NEW_TASK + CLEAR_TASK → Clear stack và tạo task mới
- FLAG_IMMUTABLE → Bảo mật, không cho modify intent

## 🔄 Lifecycle

```
App Start
    ↓
onListenerConnected()
    ↓
startForeground() → Hiện notification
    ↓
onNotificationPosted() (mỗi thông báo mới)
    ↓
updateForegroundNotification() → Cập nhật counter
    ↓
onListenerDisconnected() / onDestroy()
    ↓
stopForeground(true) → Xóa notification
```

## 🎯 Lợi ích

### 1. Giữ Service Sống
- Android yêu cầu foreground service phải có notification
- Service với foreground notification khó bị kill hơn
- Priority cao hơn background service thường

### 2. Trải nghiệm người dùng
- Người dùng biết app đang hoạt động
- Có thể nhanh chóng truy cập app qua notification
- Thấy được số lượng thông báo đã nhận

### 3. Tuân thủ Android Guidelines
- Android 8.0+ bắt buộc foreground service có notification
- Tránh bị OS kill do nghi ngờ service độc hại
- Minh bạch với người dùng về hoạt động của app

## 📊 Counter Logic

```kotlin
companion object {
    private var notificationCount = 0 // Static counter
}

// Khi nhận notification
notificationCount++
updateForegroundNotification()

// Khi disconnect/destroy
notificationCount = 0 // Reset
```

## 🚀 Test

### Kiểm tra notification đang hiển thị:
1. Mở app
2. Cấp quyền Notification Access
3. Kéo status bar xuống
4. Thấy notification "🏦 App Đọc Thông Báo Ngân Hàng"
5. Gửi thử notification từ app khác
6. Notification cập nhật: "✅ Đã nhận X thông báo"

### Kiểm tra xóa notification:
1. Force stop app trong Settings
2. Notification tự động biến mất
3. Hoặc revoke Notification Access permission
4. Notification cũng sẽ biến mất

## 🔒 Bảo mật

- Notification ID cố định (1001) để tránh spam nhiều notification
- Priority LOW để không làm phiền người dùng
- Immutable PendingIntent để tránh hijacking
- Không hiển thị thông tin nhạy cảm trong notification

## 📝 Log Messages

```
D/NotificationListener: NotificationListener connected
D/NotificationListener: Foreground service started with notification
D/NotificationListener: Notification channel created
D/NotificationListener: Notification received from: com.example.bank
D/NotificationListener: Sending to Flutter
D/NotificationListener: Foreground notification updated: 15 notifications
D/NotificationListener: NotificationListener disconnected
D/NotificationListener: Foreground service stopped and notification removed
```

## 🔮 Tương lai

Có thể mở rộng:
- [ ] Hiển thị thông báo ngân hàng gần nhất trong notification
- [ ] Action buttons: Pause/Resume listening
- [ ] Thống kê trong ngày trong notification
- [ ] Custom icon cho notification (thay vì icon Android mặc định)
- [ ] Expandable notification với danh sách thông báo gần nhất

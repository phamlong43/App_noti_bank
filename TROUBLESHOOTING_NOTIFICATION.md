# Hướng Dẫn Xem Thông Báo "App Đang Chạy Ngầm"

## 📱 Vấn đề: Không thấy thông báo "App đang chạy ngầm"

Nếu bạn không thấy thông báo rằng app đang chạy ngầm, hãy kiểm tra các bước sau:

## ✅ Bước 1: Kiểm tra quyền Notification Access

### Mở Settings:
1. Mở app → Nhấn icon 🔔 ở góc phải trên
2. Hoặc: Settings → Apps & notifications → Special app access → Notification access
3. Tìm "Đọc Thông Báo Bank" hoặc "app_noti_bank"
4. **BẬT** công tắc

### Xác nhận quyền đã được cấp:
- Trong app, nhấn menu (3 chấm) → "Trạng thái dịch vụ"
- Kiểm tra "Quyền đọc thông báo" có dấu ✅ xanh không

## ✅ Bước 2: Kiểm tra Notification Channel

### Android sẽ tạo notification channel:
- **Tên channel**: "Dịch vụ đọc thông báo"
- **Importance**: LOW (không gây phiền nhiễu)
- **Notification ID**: 1001

### Nếu channel bị tắt:
1. Settings → Apps → Đọc Thông Báo Bank → Notifications
2. Kiểm tra xem "Dịch vụ đọc thông báo" có được BẬT không
3. Nếu tắt, hãy bật lại

## ✅ Bước 3: Kéo Status Bar để xem

### Cách xem notification:
1. **Vuốt từ trên xuống** màn hình (kéo status bar xuống)
2. Tìm notification với nội dung:
   ```
   🏦 App Đọc Thông Báo Ngân Hàng
   ✅ Đang chạy ngầm và lắng nghe thông báo...
   ```
3. Hoặc sau khi nhận thông báo:
   ```
   🏦 App Đọc Thông Báo Ngân Hàng
   ✅ Đã nhận X thông báo
   ```

### Đặc điểm của notification:
- ✅ **Ongoing notification** - Không thể swipe để xóa
- ✅ **LOW priority** - Không có âm thanh, không rung
- ✅ **Persistent** - Sẽ luôn hiển thị khi service chạy
- ✅ **Tappable** - Nhấn vào để mở app

## ✅ Bước 4: Force Restart Service (Nếu cần)

### Cách 1: Restart app
1. Force stop app trong Settings
2. Mở lại app
3. Service sẽ tự động start

### Cách 2: Revoke và cấp lại quyền
1. Settings → Apps & notifications → Notification access
2. **TẮT** quyền cho app
3. Mở app → Cấp quyền lại
4. Service sẽ reconnect và hiển thị notification

### Cách 3: Reboot điện thoại
1. Khởi động lại điện thoại
2. App sẽ tự động start (nếu đã bật Auto-start)
3. Notification sẽ hiển thị ngay

## 🔍 Debug: Kiểm tra Log

### Sử dụng Android Studio / VS Code:
```bash
flutter run
```

### Tìm các log sau trong console:
```
D/NotificationListener: NotificationListener connected
D/NotificationListener: Notification channel created
D/NotificationListener: Foreground service started with notification
```

### Nếu KHÔNG thấy log trên:
- ❌ Service chưa được connect
- ❌ Quyền Notification Access chưa được cấp
- ❌ Service bị crash

### Nếu THẤY log nhưng không thấy notification:
- ❌ Notification channel bị tắt
- ❌ System notification bị block
- ❌ Do Not Disturb mode đang bật (nhưng notification vẫn nên hiển thị)

## 🔧 Các trường hợp đặc biệt

### 1. Xiaomi / MIUI:
```
Settings → Apps → Manage apps → Đọc Thông Báo Bank
→ Notifications → Enable "Show notifications"
→ Lock screen notifications → Enable
```

### 2. Huawei / EMUI:
```
Settings → Apps → Apps → Đọc Thông Báo Bank
→ Notifications → Allow all
```

### 3. Samsung:
```
Settings → Apps → Đọc Thông Báo Bank
→ Notifications → Enable all categories
```

### 4. Oppo / ColorOS:
```
Settings → Apps → App Management → Đọc Thông Báo Bank
→ Notifications → Allow notifications
```

## 📊 Xem trạng thái trong App

### Menu "Trạng thái dịch vụ":
1. Mở app
2. Nhấn menu (3 chấm góc phải)
3. Chọn "Trạng thái dịch vụ"
4. Xem:
   - ✅ Quyền đọc thông báo
   - ✅ Số thông báo đã nhận
   - ✅ Thông báo ngân hàng
   - ℹ️ Hướng dẫn kiểm tra notification

## 🎯 Kết quả mong đợi

Sau khi làm theo các bước trên, bạn nên thấy:

### Trong Status Bar:
- Icon 🔔 hoặc thông báo từ app
- Kéo xuống sẽ thấy: "🏦 App Đọc Thông Báo Ngân Hàng"

### Trong Notification Panel:
- Notification ongoing (không thể xóa)
- Text: "✅ Đang chạy ngầm và lắng nghe thông báo..."
- Cập nhật khi nhận thông báo mới: "✅ Đã nhận X thông báo"

### Trong App:
- Icon 🔔 ở AppBar màu xanh (isListening = true)
- Menu "Trạng thái dịch vụ" hiển thị ✅ cho tất cả

## ❓ FAQs

### Q: Notification có bị xóa khi tắt app không?
**A**: Có, khi force stop app hoặc revoke quyền, notification sẽ tự động biến mất.

### Q: Notification có làm hao pin không?
**A**: Không, vì:
- Priority LOW
- Không có sound/vibration
- Không có LED
- Foreground service đã được optimize

### Q: Có thể tắt notification này không?
**A**: Không nên tắt vì:
- Android yêu cầu foreground service phải có notification
- Tắt notification sẽ khiến service dễ bị kill
- App sẽ không chạy ngầm được

### Q: Notification có hiển thị khi màn hình khóa không?
**A**: Tùy cài đặt của điện thoại, nhưng thường thì có.

### Q: Tại sao notification không có âm thanh?
**A**: Đây là design:
- Foreground service notification không nên gây phiền nhiễu
- Priority LOW = no sound/vibration
- Chỉ hiển thị status, không phải thông báo quan trọng

## 📝 Checklist đầy đủ

- [ ] Đã cấp quyền Notification Access
- [ ] Đã tắt Battery Optimization
- [ ] Đã bật Auto-start (nếu có)
- [ ] Notification channel không bị tắt
- [ ] Kéo status bar có thấy notification
- [ ] App hiển thị icon 🔔 xanh
- [ ] Menu "Trạng thái dịch vụ" hiển thị ✅
- [ ] Log hiển thị "Foreground service started"

Nếu tất cả đều ✅ mà vẫn không thấy notification, hãy:
1. Chụp màn hình log
2. Kiểm tra Settings → Apps → Notifications
3. Thử reboot điện thoại

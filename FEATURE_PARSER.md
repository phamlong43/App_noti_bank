# Phân Tích Thông Báo Ngân Hàng ✅

## Tổng Quan

App đã được cập nhật với tính năng **phân tích tự động** thông báo ngân hàng, trích xuất các thông tin quan trọng và hiển thị một cách trực quan.

## Ví Dụ Phân Tích

### Input (Thông báo gốc):
```
TK 00xxx886 | GD: +10,000VND 16/12/25 03:35 ISD: 714,000VND | ND: MOMO-CASHOUT-0988601854-OQCOEYVldQly-111031074990
```

### Output (Kết quả phân tích):

| Trường | Giá Trị |
|--------|---------|
| **Ngân hàng** | 🏦 MoMo |
| **STK** | 💳 00xxx886 |
| **GD** | ⬇️ +10,000 VND (Tiền vào) |
| **Time** | ⏰ 16/12/2025 03:35 |
| **SD** | 💰 714,000 VND |
| **ND** | 📝 MOMO-CASHOUT-0988601854-OQCOEYVldQly-111031074990 |

## Tính Năng Mới

### 1. **Auto-Parse Notification**
- Tự động phân tích mỗi khi nhận được thông báo
- Hỗ trợ nhiều định dạng thông báo khác nhau
- Nhận diện 11+ ngân hàng phổ biến tại Việt Nam

### 2. **Hiển Thị Chi Tiết**
Khi nhấn vào một thông báo, dialog sẽ hiển thị:
- ✅ Thông tin đã phân tích với icon màu sắc
- ✅ Số tiền được format đẹp (10,000 VND)
- ✅ Phân biệt tiền vào (màu xanh ⬇️) / tiền ra (màu đỏ ⬆️)
- ✅ Thời gian chuẩn hóa
- ✅ Số dư hiện tại
- ✅ Nội dung giao dịch đầy đủ

### 3. **Smart Detection**
- Tự động nhận diện loại giao dịch (+/-)
- Parse số tiền với nhiều format (10,000 / 10.000 / 10000)
- Xử lý thời gian linh hoạt (dd/MM/yy hoặc dd/MM/yyyy)
- Lọc thông tin quan trọng từ nội dung phức tạp

## Ngân Hàng Được Hỗ Trợ

✅ **E-Wallets:**
- MoMo
- ZaloPay (dễ dàng thêm)

✅ **Ngân hàng thương mại:**
- Vietcombank (VCB)
- Techcombank (TCB)
- MB Bank (MBBANK)
- BIDV
- Agribank
- VietinBank
- Sacombank
- ACB
- TPBank
- VPBank

## Cách Sử Dụng

### 1. Trong App Chính
1. Mở app → Nhập PIN
2. App tự động đọc thông báo ngân hàng
3. Nhấn vào bất kỳ thông báo nào
4. Xem thông tin chi tiết đã được phân tích

### 2. Demo Parser (Test)
Chạy file demo để test parser với nhiều mẫu:
```bash
flutter run lib/bank_parser_demo.dart
```

## Code Structure

```
lib/
├── main.dart                      # App chính với parser tích hợp
├── bank_notification_parser.dart  # Core parser logic
├── bank_parser_demo.dart          # Demo UI để test parser
└── ...
```

## API Reference

### BankTransaction Class

```dart
// Parse từ string
BankTransaction transaction = BankTransaction.parse(content);

// Properties
transaction.bankName          // String?
transaction.accountNumber     // String?
transaction.transactionType   // String? ('+' hoặc '-')
transaction.amount            // double?
transaction.time              // DateTime?
transaction.balance           // double?
transaction.description       // String?

// Methods
transaction.formatAmount()    // '+10,000 VND'
transaction.formatBalance()   // '714,000 VND'
transaction.formatTime()      // '16/12/2025 03:35'
transaction.isIncoming()      // true nếu là tiền vào
transaction.isOutgoing()      // true nếu là tiền ra
transaction.toMap()           // Convert to Map
transaction.toJson()          // Convert to JSON string
```

### NotificationData Extension

```dart
NotificationData notif = ...;

// Tự động parse
BankTransaction transaction = notif.parsedTransaction;

// Kiểm tra có phải thông báo ngân hàng không
if (notif.isBankNotification) {
  // Xử lý thông báo ngân hàng
}
```

## Pattern Examples

Parser có thể xử lý nhiều format khác nhau:

### Format 1: MoMo
```
TK 00xxx886 | GD: +10,000VND 16/12/25 03:35 ISD: 714,000VND | ND: MOMO-CASHOUT
```

### Format 2: Vietcombank
```
VCB: TK 1234567890 GD: -500,000 VND. SD: 10,500,000 VND. ND: Chuyen tien
```

### Format 3: Techcombank
```
Techcombank: +2,000,000 VND vao TK xxx123. So du: 5,200,000 VND
```

### Format 4: Generic
```
+10000VND - TK: 123456 - 16/12/2025 10:30 - SD: 500000 - Luong thang 12
```

## Screenshots

### Before (Cũ):
- ❌ Chỉ hiển thị text thuần
- ❌ Khó đọc thông tin quan trọng
- ❌ Không phân biệt loại giao dịch

### After (Mới):
- ✅ Icon màu sắc cho từng loại thông tin
- ✅ Số tiền format đẹp, dễ đọc
- ✅ Phân biệt rõ tiền vào/ra
- ✅ Thông tin cấu trúc rõ ràng

## Future Improvements

🔮 **Có thể mở rộng:**
- [ ] Export CSV/Excel với dữ liệu đã phân tích
- [ ] Thống kê thu chi theo tháng
- [ ] Chart/Graph hiển thị biến động số dư
- [ ] Filter theo ngân hàng, loại giao dịch
- [ ] Search trong lịch sử giao dịch
- [ ] Backup/Restore dữ liệu

## Tài Liệu Chi Tiết

Xem thêm:
- [BANK_PARSER.md](./BANK_PARSER.md) - Documentation đầy đủ về parser
- [README.md](./README.md) - Hướng dẫn cài đặt và sử dụng app

## Git Commit

```
commit c6a9d54
Author: phamlong43
Date: Mon Dec 16 2025

Add bank notification parser with detailed analysis feature

- Created BankTransaction parser class
- Added auto-parse for NotificationData
- Updated UI to show detailed parsed information
- Support 11+ Vietnamese banks
- Added demo app for testing
```

## Repository

📦 **GitHub:** https://github.com/phamlong43/App_noti_bank

🌟 **Branch:** main

📝 **Latest Commit:** Add bank notification parser with detailed analysis feature

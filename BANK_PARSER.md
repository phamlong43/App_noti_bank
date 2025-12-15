# Bank Notification Parser

## Tính năng

Parser thông báo ngân hàng tự động phân tích và trích xuất các thông tin quan trọng từ thông báo SMS/Push notification của các ngân hàng tại Việt Nam.

## Thông tin được trích xuất

### 1. **STK (Số Tài Khoản)**
- Pattern: `TK 00xxx886` hoặc `TK: 00xxx886`
- Ví dụ: `00xxx886`

### 2. **GD (Giao Dịch)**
- **Loại giao dịch**: `+` (tiền vào) hoặc `-` (tiền ra)
- **Số tiền**: Tự động format với dấu phẩy ngăn cách hàng nghìn
- Pattern: `GD: +10,000VND` hoặc `+10,000 VND`
- Ví dụ: `+10,000 VND`

### 3. **Time (Thời gian)**
- Pattern: `16/12/25 03:35` hoặc `16/12/2025 03:35:56`
- Format: `dd/MM/yyyy HH:mm` hoặc `dd/MM/yyyy HH:mm:ss`
- Tự động chuyển đổi năm 2 chữ số thành 4 chữ số (25 → 2025)

### 4. **SD (Số Dư)**
- Pattern: `ISD: 714,000VND` hoặc `SD: 714,000 VND`
- Tự động format với dấu phẩy ngăn cách hàng nghìn
- Ví dụ: `714,000 VND`

### 5. **ND (Nội Dung)**
- Pattern: `ND: MOMO-CASHOUT-...` hoặc `Noi dung: ...`
- Lấy toàn bộ text sau prefix `ND:`
- Ví dụ: `MOMO-CASHOUT-0988601854-OQCOEYVldQly-111031074990`

### 6. **Bank Name (Tên Ngân Hàng)**
Tự động nhận diện ngân hàng dựa trên từ khóa trong thông báo:
- MoMo
- Vietcombank (VCB)
- Techcombank (TCB)
- MB Bank (MBBANK)
- BIDV
- Agribank
- VietinBank
- Sacombank
- ACB
- TPBank (TP BANK)
- VPBank

## Cách sử dụng

### 1. Import class

```dart
import 'bank_notification_parser.dart';
```

### 2. Parse thông báo

```dart
String notificationContent = '''
TK 00xxx886 | GD: +10,000VND 16/12/25 03:35 
ISD: 714,000VND | ND: MOMO-CASHOUT-0988601854-OQCOEYVldQly-111031074990
''';

BankTransaction transaction = BankTransaction.parse(notificationContent);
```

### 3. Truy xuất thông tin

```dart
// Lấy các thuộc tính
print('Ngân hàng: ${transaction.bankName}');
print('STK: ${transaction.accountNumber}');
print('Giao dịch: ${transaction.formatAmount()}'); // +10,000 VND
print('Thời gian: ${transaction.formatTime()}'); // 16/12/2025 03:35
print('Số dư: ${transaction.formatBalance()}'); // 714,000 VND
print('Nội dung: ${transaction.description}');

// Kiểm tra loại giao dịch
if (transaction.isIncoming()) {
  print('Đây là giao dịch tiền vào');
} else if (transaction.isOutgoing()) {
  print('Đây là giao dịch tiền ra');
}

// Convert to Map/JSON
Map<String, dynamic> data = transaction.toMap();
String json = transaction.toJson();
```

## Ví dụ đầy đủ

### Ví dụ 1: Thông báo MoMo

**Input:**
```
TK 00xxx886 | GD: +10,000VND 16/12/25 03:35 ISD: 714,000VND | ND: MOMO-CASHOUT-0988601854-OQCOEYVldQly-111031074990
```

**Output:**
```dart
BankTransaction {
  Bank: MoMo
  STK: 00xxx886
  GD: +10,000 VND
  Time: 16/12/2025 03:35
  SD: 714,000 VND
  ND: MOMO-CASHOUT-0988601854-OQCOEYVldQly-111031074990
}
```

### Ví dụ 2: Thông báo Vietcombank

**Input:**
```
VCB: TK 1234567890 GD: -500,000 VND. SD: 10,500,000 VND. ND: Chuyen tien cho nguoi than. 15/12/25 14:30
```

**Output:**
```dart
BankTransaction {
  Bank: Vietcombank
  STK: 1234567890
  GD: -500,000 VND
  Time: 15/12/2025 14:30
  SD: 10,500,000 VND
  ND: Chuyen tien cho nguoi than
}
```

### Ví dụ 3: Thông báo Techcombank

**Input:**
```
Techcombank: +2,000,000 VND vao TK xxx123. So du: 5,200,000 VND. Noi dung: Luong thang 12. Time: 15/12/2025 09:00
```

**Output:**
```dart
BankTransaction {
  Bank: Techcombank
  STK: xxx123
  GD: +2,000,000 VND
  Time: 15/12/2025 09:00
  SD: 5,200,000 VND
  ND: Luong thang 12
}
```

## Tích hợp với NotificationData

Trong app, mỗi `NotificationData` tự động có thuộc tính `parsedTransaction`:

```dart
NotificationData notif = // ... từ notification listener

// Tự động parse
BankTransaction transaction = notif.parsedTransaction;

// Kiểm tra có phải thông báo ngân hàng không
if (notif.isBankNotification) {
  print('Đây là thông báo ngân hàng!');
  print('Số tiền: ${transaction.formatAmount()}');
}
```

## Pattern Matching

Parser sử dụng Regex để nhận diện các pattern phổ biến:

| Thông tin | Regex Pattern | Ví dụ match |
|-----------|---------------|-------------|
| STK | `TK[:\s]*(\d+x*\d+\|\d+)` | TK 00xxx886, TK: 123456 |
| GD | `(?:GD[:\s]*)?([+\-])\s*([\d,\.]+)` | GD: +10,000, -500,000VND |
| Time | `(\d{1,2})/(\d{1,2})/(\d{2,4})\s+(\d{1,2}):(\d{2})` | 16/12/25 03:35 |
| SD | `(?:I?SD\|So\s+du)[:\s]+([\d,\.]+)` | ISD: 714,000, SD: 1000000 |
| ND | `(?:ND\|Noi\s+dung)[:\s]+(.+?)` | ND: MOMO-CASHOUT-... |

## Hỗ trợ

- Hỗ trợ cả tiếng Việt có dấu và không dấu
- Tự động xử lý các ký tự phân cách: dấu phẩy, dấu chấm
- Linh hoạt với nhiều format thông báo khác nhau
- Case-insensitive (không phân biệt chữ hoa/thường)

## Demo

Chạy file `bank_parser_demo.dart` để xem demo đầy đủ:

```bash
flutter run lib/bank_parser_demo.dart
```

Demo bao gồm:
- 5 mẫu thông báo từ các ngân hàng khác nhau
- Giao diện nhập liệu tùy chỉnh
- Hiển thị kết quả phân tích chi tiết với icon và màu sắc

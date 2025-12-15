# Package Name Detection for Bank Identification

## Thay Đổi

### ✅ Trước đây (Cũ):
Tên ngân hàng được detect từ **nội dung thông báo** (title + content)

```dart
BankTransaction.parse(content); // Tìm "MoMo", "VCB", v.v. trong content
```

**Vấn đề:**
- ❌ Không chính xác nếu content không chứa tên ngân hàng
- ❌ Dễ bị nhầm lẫn với các từ tương tự
- ❌ Không sử dụng thông tin package name có sẵn

### ✅ Bây giờ (Mới):
Tên ngân hàng được detect từ **package name của app** gửi thông báo

```dart
BankTransaction.parse(content, packageName: 'com.mservice.momotransfer');
// → Nhận diện chính xác: "MoMo"
```

**Ưu điểm:**
- ✅ Chính xác 100% dựa trên package name
- ✅ Không phụ thuộc vào nội dung thông báo
- ✅ Hỗ trợ nhiều ngân hàng hơn (30+ banks)
- ✅ Có fallback detect từ content nếu package name không khớp

## Package Name Mapping

### E-Wallets

| Package Name | Bank Name |
|-------------|-----------|
| `com.mservice.*` hoặc `momo` | MoMo |
| `vn.zalopay.*` hoặc `zalopay` | ZaloPay |
| `vn.viettelpay.*` | ViettelPay |
| `vn.vnpay.*` | VNPay |
| `shopee` | ShopeePay |

### Big Banks (4 lớn)

| Package Name | Bank Name |
|-------------|-----------|
| `vietcombank` hoặc `vcb` | Vietcombank |
| `techcombank` hoặc `tcb` | Techcombank |
| `com.mbmobile` hoặc `mbbank` | MB Bank |
| `bidv` | BIDV |

### Other Banks (26+ ngân hàng khác)

| Package Name | Bank Name |
|-------------|-----------|
| `agribank` | Agribank |
| `vietinbank` | VietinBank |
| `sacombank` | Sacombank |
| `acb` hoặc `vnaccs` | ACB |
| `tpbank` | TPBank |
| `vpbank` | VPBank |
| `vib` hoặc `intbankvn` | VIB |
| `hdbank` | HDBank |
| `scb` hoặc `saigonbank` | SCB |
| `ocb` | OCB |
| `shb` hoặc `saigonhanoi` | SHB |
| `msb` hoặc `maritimebank` | MSB |
| `seabank` hoặc `seab` | SeABank |
| `lienvietpost` hoặc `lpbank` | LPBank |
| `bacabank` hoặc `nasb` | BacABank |
| `pgbank` hoặc `petrolimex` | PGBank |
| `kienlongbank` hoặc `klb` | KienLongBank |
| `vietabank` hoặc `vab` | VietABank |
| `oceanbank` hoặc `gpb` | OceanBank |
| `abbank` | ABBank |
| `namabank` hoặc `navibank` | NamABank |
| `baovietbank` hoặc `bvb` | BaoViet Bank |
| `pvcombank` | PVcomBank |
| `vietbank` | VietBank |
| `cbbank` hoặc `conbbank` | CBBank |

## API Changes

### Old API (Deprecated)
```dart
BankTransaction transaction = BankTransaction.parse(content);
```

### New API (Recommended)
```dart
BankTransaction transaction = BankTransaction.parse(
  content,
  packageName: 'com.mservice.momotransfer', // Truyền package name
);
```

### Backward Compatible
Vẫn hoạt động nếu không truyền `packageName`:
```dart
BankTransaction transaction = BankTransaction.parse(content);
// → Sẽ fallback detect từ content
```

## Detection Logic

```
1. Kiểm tra packageName
   ├─ Có → _detectBankFromPackage(packageName)
   │        ├─ Khớp → Trả về tên bank ✅
   │        └─ Không khớp → "Unknown"
   │
   └─ Không có hoặc "Unknown" 
      └─ _detectBankFromContent(content) (fallback)
           ├─ Tìm thấy từ khóa → Trả về tên bank ✅
           └─ Không tìm thấy → "Unknown" ⚠️
```

## Examples

### Ví dụ 1: MoMo với Package Name
```dart
// Input
packageName: "com.mservice.momotransfer"
content: "TK 00xxx886 | GD: +10,000VND..."

// Output
BankTransaction {
  bankName: "MoMo" ✅ (từ package name)
  accountNumber: "00xxx886"
  ...
}
```

### Ví dụ 2: MB Bank với Package Name
```dart
// Input
packageName: "com.mbmobile"
content: "Bien dong so du TK xxx | GD: +50,000..."

// Output
BankTransaction {
  bankName: "MB Bank" ✅ (từ package name)
  accountNumber: "xxx"
  ...
}
```

### Ví dụ 3: Fallback to Content Detection
```dart
// Input
packageName: "com.unknown.app" // Không khớp
content: "Vietcombank: TK 123 | GD: -100,000..."

// Output
BankTransaction {
  bankName: "Vietcombank" ✅ (từ content - fallback)
  accountNumber: "123"
  ...
}
```

### Ví dụ 4: Unknown Bank
```dart
// Input
packageName: "com.random.app" // Không khớp
content: "Some random notification text" // Không có từ khóa

// Output
BankTransaction {
  bankName: "Unknown" ⚠️
  accountNumber: null
  ...
}
```

## Testing

### Demo App
File `bank_parser_demo.dart` đã được cập nhật để test với package name:

```dart
flutter run lib/bank_parser_demo.dart
```

**Features:**
- ✅ Input field cho package name
- ✅ 5 mẫu thông báo với package name thật
- ✅ Tự động update khi thay đổi package name
- ✅ Hiển thị kết quả detect từ package vs content

### Test Cases

```dart
// Test 1: MoMo
BankTransaction.parse(
  'GD: +10,000',
  packageName: 'com.mservice.momotransfer',
);
// Expected: bankName = "MoMo"

// Test 2: MB Bank
BankTransaction.parse(
  'Bien dong so du',
  packageName: 'com.mbmobile',
);
// Expected: bankName = "MB Bank"

// Test 3: Vietcombank
BankTransaction.parse(
  'VCB: GD -50,000',
  packageName: 'com.vietcombank.mobile',
);
// Expected: bankName = "Vietcombank"

// Test 4: Unknown with fallback
BankTransaction.parse(
  'Techcombank: +100,000',
  packageName: 'com.unknown',
);
// Expected: bankName = "Techcombank" (từ content)

// Test 5: No detection
BankTransaction.parse(
  'Random text',
  packageName: null,
);
// Expected: bankName = "Unknown"
```

## Integration

### In NotificationData (main.dart)

```dart
class NotificationData {
  final String packageName;
  
  BankTransaction get parsedTransaction {
    _parsedTransaction ??= BankTransaction.parse(
      '$title\n$content',
      packageName: packageName, // ✅ Truyền package name tự động
    );
    return _parsedTransaction!;
  }
}
```

Khi nhận notification từ Android:
```kotlin
// NotificationListener.kt
val packageName = sbn.packageName // "com.mservice.momotransfer"
// → Gửi qua EventChannel
// → Parser nhận được package name
// → Detect chính xác bank name
```

## Benefits

1. **Độ chính xác cao hơn**: 
   - Package name là unique identifier
   - Không bị nhầm lẫn với nội dung

2. **Hỗ trợ nhiều bank hơn**:
   - 30+ banks và e-wallets
   - Dễ dàng mở rộng thêm

3. **Không phụ thuộc nội dung**:
   - Thông báo có thể viết tắt, thiếu thông tin
   - Vẫn detect được bank từ package name

4. **Fallback thông minh**:
   - Nếu package name không khớp
   - Tự động thử detect từ content

## Migration

Không cần migration code! API mới backward compatible:

```dart
// Code cũ vẫn chạy
BankTransaction.parse(content); // ✅ OK

// Code mới tốt hơn
BankTransaction.parse(content, packageName: pkg); // ✅ Better
```

## Next Steps

- [ ] Test với real notifications trên device
- [ ] Thêm mapping cho các bank mới
- [ ] Cache package name mapping để tăng performance
- [ ] Export danh sách supported banks ra UI

## See Also

- [BANK_PARSER.md](./BANK_PARSER.md) - Full parser documentation
- [FEATURE_PARSER.md](./FEATURE_PARSER.md) - Feature overview

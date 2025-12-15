/// Class để phân tích thông báo ngân hàng
class BankTransaction {
  final String? accountNumber; // Số tài khoản (STK)
  final String? transactionType; // Loại giao dịch (GD): + hoặc -
  final double? amount; // Số tiền giao dịch
  final DateTime? time; // Thời gian giao dịch
  final double? balance; // Số dư (SD)
  final String? description; // Nội dung (ND)
  final String? bankName; // Tên ngân hàng
  
  BankTransaction({
    this.accountNumber,
    this.transactionType,
    this.amount,
    this.time,
    this.balance,
    this.description,
    this.bankName,
  });
  
  /// Parse từ nội dung thông báo với package name
  factory BankTransaction.parse(String content, {String? packageName}) {
    String? accountNumber;
    String? transactionType;
    double? amount;
    DateTime? time;
    double? balance;
    String? description;
    String? bankName;
    
    try {
      // Phát hiện ngân hàng dựa trên package name
      bankName = _detectBankFromPackage(packageName);
      
      // Nếu không detect được từ package name, thử từ content
      if (bankName == 'Unknown' && packageName != null) {
        bankName = _detectBankFromContent(content);
      }
      
      // Parse STK (Số tài khoản)
      // Pattern: TK 00xxx886 hoặc TK: 00xxx886
      final accountRegex = RegExp(r'TK[:\s]*(\d+x*\d+|\d+)', caseSensitive: false);
      final accountMatch = accountRegex.firstMatch(content);
      if (accountMatch != null) {
        accountNumber = accountMatch.group(1);
      }
      
      // Parse GD (Giao dịch) - số tiền và loại (+/-)
      // Pattern: GD: +10,000VND hoặc GD: -10,000 VND hoặc +10,000VND
      final amountRegex = RegExp(r'(?:GD[:\s]*)?([+\-])\s*([\d,\.]+)\s*(?:VND|VNĐ|đ)?', caseSensitive: false);
      final amountMatch = amountRegex.firstMatch(content);
      if (amountMatch != null) {
        transactionType = amountMatch.group(1); // + hoặc -
        final amountStr = amountMatch.group(2)?.replaceAll(',', '').replaceAll('.', '');
        amount = double.tryParse(amountStr ?? '0');
      }
      
      // Parse thời gian
      // Pattern: 16/12/25 03:35 hoặc 16/12/2025 03:35:56
      final timeRegex = RegExp(r'(\d{1,2})/(\d{1,2})/(\d{2,4})\s+(\d{1,2}):(\d{2})(?::(\d{2}))?');
      final timeMatch = timeRegex.firstMatch(content);
      if (timeMatch != null) {
        int day = int.parse(timeMatch.group(1)!);
        int month = int.parse(timeMatch.group(2)!);
        int year = int.parse(timeMatch.group(3)!);
        // Nếu năm chỉ có 2 chữ số, thêm 2000
        if (year < 100) {
          year += 2000;
        }
        int hour = int.parse(timeMatch.group(4)!);
        int minute = int.parse(timeMatch.group(5)!);
        int second = timeMatch.group(6) != null ? int.parse(timeMatch.group(6)!) : 0;
        
        time = DateTime(year, month, day, hour, minute, second);
      }
      
      // Parse SD (Số dư)
      // Pattern: ISD: 714,000VND hoặc SD: 714,000 VND hoặc So du: 714,000
      final balanceRegex = RegExp(r'(?:I?SD|So\s+du)[:\s]+([\d,\.]+)\s*(?:VND|VNĐ|đ)?', caseSensitive: false);
      final balanceMatch = balanceRegex.firstMatch(content);
      if (balanceMatch != null) {
        final balanceStr = balanceMatch.group(1)?.replaceAll(',', '').replaceAll('.', '');
        balance = double.tryParse(balanceStr ?? '0');
      }
      
      // Parse ND (Nội dung)
      // Pattern: ND: ... hoặc Noi dung: ...
      final descRegex = RegExp(r'(?:ND|Noi\s+dung)[:\s]+(.+?)(?:\s*$|\s+Thoi\s+gian|\s+Time)', caseSensitive: false);
      final descMatch = descRegex.firstMatch(content);
      if (descMatch != null) {
        description = descMatch.group(1)?.trim();
      } else {
        // Nếu không tìm thấy prefix ND:, lấy phần còn lại sau các thông tin khác
        // Tìm vị trí cuối cùng của ISD hoặc SD
        final lastInfoIndex = content.lastIndexOf(RegExp(r'(?:I?SD|So\s+du)[:\s]+[\d,\.]+', caseSensitive: false));
        if (lastInfoIndex != -1) {
          final afterBalance = content.substring(lastInfoIndex);
          final afterBalanceMatch = RegExp(r'(?:VND|VNĐ|đ)\s*\|\s*(.+)', caseSensitive: false).firstMatch(afterBalance);
          if (afterBalanceMatch != null) {
            description = afterBalanceMatch.group(1)?.trim();
          }
        }
      }
      
      // Nếu vẫn chưa có description, thử tìm pattern "ND: " hoặc "| ND: "
      if (description == null || description.isEmpty) {
        final ndIndex = content.indexOf(RegExp(r'\|\s*ND:\s*', caseSensitive: false));
        if (ndIndex != -1) {
          description = content.substring(ndIndex + content.substring(ndIndex).indexOf(':') + 1).trim();
        }
      }
      
    } catch (e) {
      print('Error parsing bank notification: $e');
    }
    
    return BankTransaction(
      accountNumber: accountNumber,
      transactionType: transactionType,
      amount: amount,
      time: time,
      balance: balance,
      description: description,
      bankName: bankName,
    );
  }
  
  /// Format số tiền theo định dạng Việt Nam
  String formatAmount() {
    if (amount == null) return 'N/A';
    final formatter = RegExp(r'(\d)(?=(\d{3})+(?!\d))');
    final amountStr = amount!.toStringAsFixed(0).replaceAllMapped(formatter, (match) => '${match[1]},');
    return '${transactionType ?? ''}$amountStr VND';
  }
  
  /// Format số dư
  String formatBalance() {
    if (balance == null) return 'N/A';
    final formatter = RegExp(r'(\d)(?=(\d{3})+(?!\d))');
    return balance!.toStringAsFixed(0).replaceAllMapped(formatter, (match) => '${match[1]},') + ' VND';
  }
  
  /// Format thời gian
  String formatTime() {
    if (time == null) return 'N/A';
    return '${time!.day.toString().padLeft(2, '0')}/${time!.month.toString().padLeft(2, '0')}/${time!.year} ${time!.hour.toString().padLeft(2, '0')}:${time!.minute.toString().padLeft(2, '0')}';
  }
  
  /// Kiểm tra giao dịch có phải là tiền vào không
  bool isIncoming() => transactionType == '+';
  
  /// Kiểm tra giao dịch có phải là tiền ra không
  bool isOutgoing() => transactionType == '-';
  
  @override
  String toString() {
    return '''
BankTransaction {
  Bank: $bankName
  STK: ${accountNumber ?? 'N/A'}
  GD: ${formatAmount()}
  Time: ${formatTime()}
  SD: ${formatBalance()}
  ND: ${description ?? 'N/A'}
}''';
  }
  
  /// Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'bankName': bankName,
      'accountNumber': accountNumber,
      'transactionType': transactionType,
      'amount': amount,
      'time': time?.toIso8601String(),
      'balance': balance,
      'description': description,
    };
  }
  
  /// Convert to JSON
  String toJson() {
    return toMap().toString();
  }
  
  /// Detect bank từ package name
  static String _detectBankFromPackage(String? packageName) {
    if (packageName == null || packageName.isEmpty) return 'Unknown';
    
    final package = packageName.toLowerCase();
    
    // E-wallets
    if (package.contains('momo') || package.contains('com.mservice')) {
      return 'MoMo';
    } else if (package.contains('zalopay') || package.contains('vn.zalopay')) {
      return 'ZaloPay';
    } else if (package.contains('viettelpay') || package.contains('vn.viettelpay')) {
      return 'ViettelPay';
    } else if (package.contains('vnpay') || package.contains('vn.vnpay')) {
      return 'VNPay';
    } else if (package.contains('shopeepay') || package.contains('shopee')) {
      return 'ShopeePay';
    }
    
    // Banks
    else if (package.contains('vietcombank') || package.contains('vcb')) {
      return 'Vietcombank';
    } else if (package.contains('techcombank') || package.contains('tcb')) {
      return 'Techcombank';
    } else if (package.contains('mbbank') || package.contains('com.mbmobile')) {
      return 'MB Bank';
    } else if (package.contains('bidv')) {
      return 'BIDV';
    } else if (package.contains('agribank')) {
      return 'Agribank';
    } else if (package.contains('vietinbank')) {
      return 'VietinBank';
    } else if (package.contains('sacombank')) {
      return 'Sacombank';
    } else if (package.contains('acb') || package.contains('com.vnaccs')) {
      return 'ACB';
    } else if (package.contains('tpbank')) {
      return 'TPBank';
    } else if (package.contains('vpbank')) {
      return 'VPBank';
    } else if (package.contains('vib') || package.contains('intbankvn')) {
      return 'VIB';
    } else if (package.contains('hdbank')) {
      return 'HDBank';
    } else if (package.contains('scb') || package.contains('saigonbank')) {
      return 'SCB';
    } else if (package.contains('ocb')) {
      return 'OCB';
    } else if (package.contains('shb') || package.contains('saigonhanoi')) {
      return 'SHB';
    } else if (package.contains('msb') || package.contains('maritimebank')) {
      return 'MSB';
    } else if (package.contains('seabank') || package.contains('seab')) {
      return 'SeABank';
    } else if (package.contains('lienvietpost') || package.contains('lpbank')) {
      return 'LPBank';
    } else if (package.contains('bacabank') || package.contains('nasb')) {
      return 'BacABank';
    } else if (package.contains('pgbank') || package.contains('petrolimex')) {
      return 'PGBank';
    } else if (package.contains('kienlongbank') || package.contains('klb')) {
      return 'KienLongBank';
    } else if (package.contains('vietabank') || package.contains('vab')) {
      return 'VietABank';
    } else if (package.contains('oceanbank') || package.contains('gpb')) {
      return 'OceanBank';
    } else if (package.contains('abbank')) {
      return 'ABBank';
    } else if (package.contains('namabank') || package.contains('navibank')) {
      return 'NamABank';
    } else if (package.contains('baovietbank') || package.contains('bvb')) {
      return 'BaoViet Bank';
    } else if (package.contains('pvcombank')) {
      return 'PVcomBank';
    } else if (package.contains('vietbank')) {
      return 'VietBank';
    } else if (package.contains('cbbank') || package.contains('conbbank')) {
      return 'CBBank';
    }
    
    return 'Unknown';
  }
  
  /// Detect bank từ content (fallback)
  static String _detectBankFromContent(String content) {
    final upperContent = content.toUpperCase();
    
    if (upperContent.contains('MOMO')) {
      return 'MoMo';
    } else if (upperContent.contains('ZALOPAY')) {
      return 'ZaloPay';
    } else if (upperContent.contains('VIETTELPAY')) {
      return 'ViettelPay';
    } else if (upperContent.contains('VNPAY')) {
      return 'VNPay';
    } else if (upperContent.contains('SHOPEEPAY')) {
      return 'ShopeePay';
    } else if (upperContent.contains('VIETCOMBANK') || upperContent.contains('VCB')) {
      return 'Vietcombank';
    } else if (upperContent.contains('TECHCOMBANK') || upperContent.contains('TCB')) {
      return 'Techcombank';
    } else if (upperContent.contains('MBBANK') || upperContent.contains('MB BANK')) {
      return 'MB Bank';
    } else if (upperContent.contains('BIDV')) {
      return 'BIDV';
    } else if (upperContent.contains('AGRIBANK')) {
      return 'Agribank';
    } else if (upperContent.contains('VIETINBANK')) {
      return 'VietinBank';
    } else if (upperContent.contains('SACOMBANK')) {
      return 'Sacombank';
    } else if (upperContent.contains('ACB')) {
      return 'ACB';
    } else if (upperContent.contains('TPBANK') || upperContent.contains('TP BANK')) {
      return 'TPBank';
    } else if (upperContent.contains('VPBANK')) {
      return 'VPBank';
    }
    
    return 'Unknown';
  }
}


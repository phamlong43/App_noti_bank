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
  
  /// Parse từ nội dung thông báo
  factory BankTransaction.parse(String content) {
    String? accountNumber;
    String? transactionType;
    double? amount;
    DateTime? time;
    double? balance;
    String? description;
    String? bankName;
    
    try {
      // Phát hiện ngân hàng
      if (content.toUpperCase().contains('MOMO')) {
        bankName = 'MoMo';
      } else if (content.toUpperCase().contains('VIETCOMBANK') || content.toUpperCase().contains('VCB')) {
        bankName = 'Vietcombank';
      } else if (content.toUpperCase().contains('TECHCOMBANK') || content.toUpperCase().contains('TCB')) {
        bankName = 'Techcombank';
      } else if (content.toUpperCase().contains('MBBANK') || content.toUpperCase().contains('MB BANK')) {
        bankName = 'MB Bank';
      } else if (content.toUpperCase().contains('BIDV')) {
        bankName = 'BIDV';
      } else if (content.toUpperCase().contains('AGRIBANK')) {
        bankName = 'Agribank';
      } else if (content.toUpperCase().contains('VIETINBANK')) {
        bankName = 'VietinBank';
      } else if (content.toUpperCase().contains('SACOMBANK')) {
        bankName = 'Sacombank';
      } else if (content.toUpperCase().contains('ACB')) {
        bankName = 'ACB';
      } else if (content.toUpperCase().contains('TPBANK') || content.toUpperCase().contains('TP BANK')) {
        bankName = 'TPBank';
      } else if (content.toUpperCase().contains('VPBANK')) {
        bankName = 'VPBank';
      } else {
        bankName = 'Unknown';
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
}

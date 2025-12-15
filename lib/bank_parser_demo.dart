import 'package:flutter/material.dart';
import 'bank_notification_parser.dart';

/// Demo phân tích thông báo ngân hàng
void main() {
  runApp(const BankParserDemo());
}

class BankParserDemo extends StatelessWidget {
  const BankParserDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bank Notification Parser Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const ParserTestPage(),
    );
  }
}

class ParserTestPage extends StatefulWidget {
  const ParserTestPage({super.key});

  @override
  State<ParserTestPage> createState() => _ParserTestPageState();
}

class _ParserTestPageState extends State<ParserTestPage> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _packageController = TextEditingController();
  BankTransaction? _parsedTransaction;
  
  // Các mẫu thông báo để test với package name
  final List<Map<String, String>> _sampleNotifications = [
    {
      'package': 'com.mservice.momotransfer',
      'content': 'TK 00xxx886 | GD: +10,000VND 16/12/25 03:35 ISD: 714,000VND | ND: MOMO-CASHOUT-0988601854-OQCOEYVldQly-111031074990',
    },
    {
      'package': 'com.mbmobile',
      'content': 'Thong bao bien dong so du\nSo tien: +10,000VND\nNoi dung: TK 00xx886|GD: +10,000VND 16/12/25 03:35 ISD: 714,000VND|ND: Chuyen tien\nThoi gian: 16/12/2025 03:35:56',
    },
    {
      'package': 'com.vietcombank.mobile',
      'content': 'VCB: TK 1234567890 GD: -500,000 VND. SD: 10,500,000 VND. ND: Chuyen tien cho nguoi than. 15/12/25 14:30',
    },
    {
      'package': 'com.techcombank.mobile',
      'content': 'Techcombank: +2,000,000 VND vao TK xxx123. So du: 5,200,000 VND. Noi dung: Luong thang 12. Time: 15/12/2025 09:00',
    },
    {
      'package': 'com.vnpay.bidv',
      'content': 'BIDV: Tai khoan 9876543210 -1,500,000d. So du: 3,500,000d. ND: Thanh toan hoa don dien. 14/12/25 16:45',
    },
  ];
  
  @override
  void initState() {
    super.initState();
    // Set mẫu đầu tiên
    _controller.text = _sampleNotifications[0]['content']!;
    _packageController.text = _sampleNotifications[0]['package']!;
    _parseNotification();
  }
  
  void _parseNotification() {
    setState(() {
      _parsedTransaction = BankTransaction.parse(
        _controller.text,
        packageName: _packageController.text.isEmpty ? null : _packageController.text,
      );
    });
  }
  
  void _loadSample(int index) {
    setState(() {
      _controller.text = _sampleNotifications[index]['content']!;
      _packageController.text = _sampleNotifications[index]['package']!;
      _parseNotification();
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bank Notification Parser'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Sample buttons
            const Text(
              'Chọn mẫu thông báo:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: List.generate(
                _sampleNotifications.length,
                (index) => ElevatedButton(
                  onPressed: () => _loadSample(index),
                  child: Text('Mẫu ${index + 1}'),
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // Package name field
            const Text(
              'Package name (tên app):',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _packageController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'com.mservice.momotransfer',
                prefixIcon: Icon(Icons.android),
              ),
              onChanged: (_) => _parseNotification(),
            ),
            const SizedBox(height: 20),
            
            // Input field
            const Text(
              'Nội dung thông báo:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              maxLines: 5,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Nhập nội dung thông báo ngân hàng...',
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _parseNotification,
              icon: const Icon(Icons.analytics),
              label: const Text('Phân tích'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Results
            if (_parsedTransaction != null) ...[
              const Text(
                'Kết quả phân tích:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildResultCard(),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildResultCard() {
    final transaction = _parsedTransaction!;
    
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildResultRow(
              icon: Icons.account_balance,
              label: 'Ngân hàng',
              value: transaction.bankName ?? 'N/A',
              color: Colors.blue,
            ),
            const Divider(),
            _buildResultRow(
              icon: Icons.credit_card,
              label: 'Số tài khoản (STK)',
              value: transaction.accountNumber ?? 'N/A',
              color: Colors.purple,
            ),
            const Divider(),
            _buildResultRow(
              icon: transaction.isIncoming() ? Icons.arrow_downward : Icons.arrow_upward,
              label: 'Giao dịch (GD)',
              value: transaction.formatAmount(),
              color: transaction.isIncoming() ? Colors.green : Colors.red,
            ),
            const Divider(),
            _buildResultRow(
              icon: Icons.access_time,
              label: 'Thời gian',
              value: transaction.formatTime(),
              color: Colors.orange,
            ),
            const Divider(),
            _buildResultRow(
              icon: Icons.account_balance_wallet,
              label: 'Số dư (SD)',
              value: transaction.formatBalance(),
              color: Colors.teal,
            ),
            const Divider(),
            _buildResultRow(
              icon: Icons.description,
              label: 'Nội dung (ND)',
              value: transaction.description ?? 'N/A',
              color: Colors.indigo,
              isMultiline: true,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildResultRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    bool isMultiline = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: isMultiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  @override
  void dispose() {
    _controller.dispose();
    _packageController.dispose();
    super.dispose();
  }
}

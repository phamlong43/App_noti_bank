import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'dart:async';
import 'pin_manager.dart';
import 'pin_setup_screen.dart';
import 'pin_verify_screen.dart';
import 'bank_notification_parser.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Đọc Thông Báo Ngân Hàng',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const PinCheckScreen(),
    );
  }
}

class PinCheckScreen extends StatefulWidget {
  const PinCheckScreen({super.key});

  @override
  State<PinCheckScreen> createState() => _PinCheckScreenState();
}

class _PinCheckScreenState extends State<PinCheckScreen> {
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkPinStatus();
  }

  Future<void> _checkPinStatus() async {
    final isPinSet = await PinManager.isPinSet();
    
    if (!mounted) return;
    
    if (isPinSet) {
      // Nếu đã có PIN, yêu cầu xác thực
      final verified = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (context) => const PinVerifyScreen(),
        ),
      );
      
      if (verified == true && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const NotificationListenerPage(),
          ),
        );
      } else {
        // Nếu không xác thực được, thoát app
        if (mounted) {
          SystemNavigator.pop();
        }
      }
    } else {
      // Nếu chưa có PIN, đi đến màn hình thiết lập PIN
      if (mounted) {
        final pinSet = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (context) => const PinSetupScreen(),
          ),
        );
        
        if (pinSet == true && mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const NotificationListenerPage(),
            ),
          );
        } else {
          // Nếu không thiết lập PIN, thoát app
          if (mounted) {
            SystemNavigator.pop();
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Đang kiểm tra...',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationData {
  final String id;
  final String packageName;
  final String title;
  final String content;
  final DateTime time;
  BankTransaction? _parsedTransaction;
  
  NotificationData({
    String? id,
    required this.packageName,
    required this.title,
    required this.content,
    required this.time,
  }) : id = id ?? '${packageName}_${title}_${content}_${time.millisecondsSinceEpoch}';
  
  /// Lấy thông tin giao dịch đã parse
  BankTransaction get parsedTransaction {
    _parsedTransaction ??= BankTransaction.parse(
      '$title\n$content',
      packageName: packageName,
    );
    return _parsedTransaction!;
  }
  
  /// Kiểm tra có phải thông báo ngân hàng không
  bool get isBankNotification {
    final transaction = parsedTransaction;
    return transaction.amount != null && transaction.amount! > 0;
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'packageName': packageName,
    'title': title,
    'content': content,
    'time': time.toIso8601String(),
  };
  
  factory NotificationData.fromJson(Map<String, dynamic> json) {
    return NotificationData(
      id: json['id'],
      packageName: json['packageName'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      time: DateTime.parse(json['time']),
    );
  }
  
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationData &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class NotificationListenerPage extends StatefulWidget {
  const NotificationListenerPage({super.key});

  @override
  State<NotificationListenerPage> createState() => _NotificationListenerPageState();
}

class _NotificationListenerPageState extends State<NotificationListenerPage> {
  static const platform = MethodChannel('com.phamlong.notireader/notifications');
  static const EventChannel eventChannel = EventChannel('com.phamlong.notireader/notification_stream');
  
  List<NotificationData> notifications = [];
  List<NotificationData> bankNotifications = [];
  bool isListening = false;
  StreamSubscription? _notificationSubscription;
  
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  
  final List<String> bankKeywords = [
    'vietcombank', 'vcb', 'techcombank', 'tcb', 'mb bank', 'mbbank',
    'vpbank', 'acb', 'tpbank', 'agribank', 'vietinbank', 'bidv',
    'sacombank', 'hdbank', 'viettinbank', 'shb', 'ocb', 'msb',
    'seabank', 'cake', 'timo', 'vib', 'lpbank', 'pgbank', 'kienlongbank',
    'nam a bank', 'bac a bank', 'dong a bank', 'giao dịch', 'chuyển tiền',
    'nhận tiền', 'số dư', 'tài khoản', 'VND', '+', '-'
  ];

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
    _loadNotifications();
    _checkPermission();
    _checkBatteryOptimization();
    _listenToNotifications();
  }

  @override
  void dispose() {
    _notificationSubscription?.cancel();
    super.dispose();
  }
  
  Future<void> _initializeNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await flutterLocalNotificationsPlugin.initialize(initSettings);
  }
  
  Future<void> _sendTestNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'test_channel',
      'Test Notifications',
      channelDescription: 'Channel for test notifications',
      importance: Importance.high,
      priority: Priority.high,
    );
    
    const notificationDetails = NotificationDetails(android: androidDetails);
    
    final testMessages = [
      {
        'title': 'Vietcombank',
        'body': 'TK *1234 +500,000 VND lúc 10:30 15/12. SD: 5,500,000 VND. Giao dịch thành công.'
      },
      {
        'title': 'Techcombank',
        'body': 'TK 0123456789 -200,000 VND. Chuyển tiền cho NGUYEN VAN A. SD: 3,300,000 VND'
      },
      {
        'title': 'MB Bank',
        'body': 'Nhận tiền +1,000,000 VND từ TRAN VAN B. TK: *5678. SD: 6,500,000 VND'
      },
      {
        'title': 'ACB',
        'body': 'TK *9999 +750,000 VND. Nội dung: Chuyen tien. SD: 4,250,000 VND'
      },
    ];
    
    final random = DateTime.now().millisecondsSinceEpoch % testMessages.length;
    final message = testMessages[random];
    
    await flutterLocalNotificationsPlugin.show(
      random,
      message['title']!,
      message['body']!,
      notificationDetails,
    );
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã gửi thông báo test: ${message['title']}'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final notificationsJson = prefs.getStringList('notifications') ?? [];
    
    setState(() {
      notifications = notificationsJson
          .map((json) => NotificationData.fromJson(jsonDecode(json)))
          .toList();
      _filterBankNotifications();
    });
  }

  Future<void> _saveNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final notificationsJson = notifications
        .map((notif) => jsonEncode(notif.toJson()))
        .toList();
    await prefs.setStringList('notifications', notificationsJson);
  }

  void _listenToNotifications() {
    debugPrint('Starting to listen for notifications...');
    _notificationSubscription = eventChannel.receiveBroadcastStream().listen(
      (dynamic event) {
        debugPrint('Received notification event: $event');
        if (event is Map) {
          final notification = NotificationData(
            packageName: event['packageName'] ?? '',
            title: event['title'] ?? '',
            content: event['content'] ?? '',
            time: DateTime.now(),
          );
          
          debugPrint('Notification: ${notification.title} - ${notification.content}');
          
          // Kiểm tra trùng lặp
          final isDuplicate = notifications.any((n) => 
            n.packageName == notification.packageName &&
            n.title == notification.title &&
            n.content == notification.content &&
            n.time.difference(notification.time).inSeconds.abs() < 2
          );
          
          debugPrint('Is duplicate: $isDuplicate');
          
          if (!isDuplicate) {
            setState(() {
              notifications.insert(0, notification);
              if (notifications.length > 100) {
                notifications = notifications.sublist(0, 100);
              }
              _filterBankNotifications();
            });
            
            debugPrint('Total notifications: ${notifications.length}');
            _saveNotifications();
          }
        }
      },
      onError: (error) {
        debugPrint('Error listening to notifications: $error');
      },
    );
  }

  void _filterBankNotifications() {
    // Loại bỏ trùng lặp trước khi filter
    final uniqueMap = <String, NotificationData>{};
    for (var notif in notifications) {
      final key = '${notif.title}_${notif.content}';
      if (!uniqueMap.containsKey(key) || 
          uniqueMap[key]!.time.isBefore(notif.time)) {
        uniqueMap[key] = notif;
      }
    }
    
    final uniqueNotifications = uniqueMap.values.toList();
    uniqueNotifications.sort((a, b) => b.time.compareTo(a.time));
    
    bankNotifications = uniqueNotifications.where((notif) {
      final text = '${notif.title} ${notif.content} ${notif.packageName}'.toLowerCase();
      return bankKeywords.any((keyword) => text.contains(keyword.toLowerCase()));
    }).toList();
  }

  void _removeDuplicates() {
    final uniqueNotifications = <String, NotificationData>{};
    
    for (var notif in notifications) {
      final key = '${notif.packageName}_${notif.title}_${notif.content}';
      if (!uniqueNotifications.containsKey(key)) {
        uniqueNotifications[key] = notif;
      }
    }
    
    setState(() {
      notifications = uniqueNotifications.values.toList();
      notifications.sort((a, b) => b.time.compareTo(a.time));
      _filterBankNotifications();
    });
    
    _saveNotifications();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã xóa thông báo trùng lặp')),
    );
  }

  void _showServiceStatus() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.blue),
            SizedBox(width: 8),
            Text('Trạng thái Dịch Vụ'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusRow(
                'Quyền đọc thông báo',
                isListening,
              ),
              const SizedBox(height: 12),
              _buildStatusRow(
                'Số thông báo đã nhận',
                notifications.isNotEmpty,
                subtitle: '${notifications.length} thông báo',
              ),
              const SizedBox(height: 12),
              _buildStatusRow(
                'Thông báo ngân hàng',
                bankNotifications.isNotEmpty,
                subtitle: '${bankNotifications.length} thông báo',
              ),
              const Divider(height: 24),
              const Text(
                'Để app chạy ngầm:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              const Text('1. ✅ Cấp quyền "Đọc thông báo" trong Settings'),
              const SizedBox(height: 8),
              const Text('2. ✅ Tắt tối ưu pin cho app'),
              const SizedBox(height: 8),
              const Text('3. ✅ Kéo status bar xuống, sẽ thấy:'),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🏦 App Đọc Thông Báo Ngân Hàng',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text('✅ Đang chạy ngầm và lắng nghe thông báo...'),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          if (!isListening)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _requestPermission();
              },
              child: const Text('Cấp quyền'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(String label, bool isActive, {String? subtitle}) {
    return Row(
      children: [
        Icon(
          isActive ? Icons.check_circle : Icons.cancel,
          color: isActive ? Colors.green : Colors.red,
          size: 20,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _checkPermission() async {
    try {
      final bool hasPermission = await platform.invokeMethod('hasNotificationPermission');
      setState(() {
        isListening = hasPermission;
      });
    } catch (e) {
      debugPrint('Error checking permission: $e');
    }
  }

  Future<void> _checkBatteryOptimization() async {
    try {
      final bool isOptimized = await platform.invokeMethod('isBatteryOptimizationDisabled');
      if (!isOptimized && mounted) {
        // Hiển thị dialog để yêu cầu tắt battery optimization
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            _showBatteryOptimizationDialog();
          }
        });
      }
    } catch (e) {
      debugPrint('Error checking battery optimization: $e');
    }
  }

  Future<void> _showBatteryOptimizationDialog() async {
    final shouldRequest = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tối ưu pin'),
        content: const Text(
          'Để app chạy ngầm tốt nhất, bạn nên tắt tối ưu pin cho app này.\n\n'
          'App sẽ tiêu tốn rất ít pin nhưng sẽ luôn hoạt động ở chế độ nền.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Để sau'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Tắt tối ưu pin'),
          ),
        ],
      ),
    );

    if (shouldRequest == true) {
      await _requestBatteryOptimization();
    }
  }

  Future<void> _requestBatteryOptimization() async {
    try {
      await platform.invokeMethod('requestBatteryOptimization');
    } catch (e) {
      debugPrint('Error requesting battery optimization: $e');
    }
  }

  Future<void> _requestPermission() async {
    try {
      await platform.invokeMethod('requestNotificationPermission');
      await Future.delayed(const Duration(seconds: 1));
      await _checkPermission();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }

  String _extractAmount(String text) {
    final amountRegex = RegExp(r'[\+\-]?\s?[\d,\.]+\s?(?:VND|đ|d)', caseSensitive: false);
    final match = amountRegex.firstMatch(text);
    if (match != null) {
      return match.group(0) ?? '';
    }
    
    final numberRegex = RegExp(r'[\+\-]?\s?[\d,\.]+');
    final numberMatch = numberRegex.firstMatch(text);
    if (numberMatch != null) {
      final number = numberMatch.group(0) ?? '';
      if (number.replaceAll(RegExp(r'[^\d]'), '').length >= 4) {
        return number;
      }
    }
    
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Đọc Thông Báo (${notifications.length})'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.account_balance), text: 'Ngân Hàng'),
              Tab(icon: Icon(Icons.notifications), text: 'Tất Cả'),
            ],
          ),
          actions: [
            IconButton(
              icon: Icon(isListening ? Icons.notifications_active : Icons.notifications_off),
              onPressed: _requestPermission,
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) async {
                if (value == 'test_notification') {
                  _sendTestNotification();
                } else if (value == 'remove_duplicates') {
                  _removeDuplicates();
                } else if (value == 'service_status') {
                  _showServiceStatus();
                } else if (value == 'change_pin') {
                  // Xác thực PIN cũ trước khi đổi
                  final verified = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (context) => const PinVerifyScreen(),
                    ),
                  );
                  
                  if (verified == true && mounted) {
                    // Sau khi xác thực, cho phép đặt PIN mới
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const PinSetupScreen(),
                      ),
                    );
                  }
                } else if (value == 'biometric') {
                  final currentEnabled = await PinManager.isBiometricEnabled();
                  await PinManager.setBiometricEnabled(!currentEnabled);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          currentEnabled
                              ? 'Đã tắt xác thực sinh trắc học'
                              : 'Đã bật xác thực sinh trắc học',
                        ),
                      ),
                    );
                  }
                } else if (value == 'delete_all') {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Xóa tất cả'),
                      content: const Text('Bạn có chắc muốn xóa tất cả thông báo?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Hủy'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Xóa'),
                        ),
                      ],
                    ),
                  );
                  
                  if (confirm == true) {
                    setState(() {
                      notifications.clear();
                      bankNotifications.clear();
                    });
                    _saveNotifications();
                  }
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'test_notification',
                  child: Row(
                    children: [
                      Icon(Icons.bug_report),
                      SizedBox(width: 8),
                      Text('Gửi thông báo test'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'remove_duplicates',
                  child: Row(
                    children: [
                      Icon(Icons.filter_list),
                      SizedBox(width: 8),
                      Text('Xóa trùng lặp'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'service_status',
                  child: Row(
                    children: [
                      Icon(Icons.info_outline),
                      SizedBox(width: 8),
                      Text('Trạng thái dịch vụ'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'change_pin',
                  child: Row(
                    children: [
                      Icon(Icons.lock),
                      SizedBox(width: 8),
                      Text('Đổi mã PIN'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'biometric',
                  child: Row(
                    children: [
                      Icon(Icons.fingerprint),
                      SizedBox(width: 8),
                      Text('Bật/Tắt sinh trắc học'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'delete_all',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline),
                      SizedBox(width: 8),
                      Text('Xóa tất cả'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            if (!isListening)
              Container(
                color: Colors.orange.shade100,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.warning, color: Colors.orange),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Chưa có quyền đọc thông báo',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          const Text('Nhấn nút bên dưới để cấp quyền'),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _requestPermission,
                      child: const Text('Cấp quyền'),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildNotificationList(bankNotifications, true),
                  _buildNotificationList(notifications, false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationList(List<NotificationData> notifs, bool isBankOnly) {
    debugPrint('Building notification list. Total: ${notifs.length}, isBankOnly: $isBankOnly');
    
    // Loại bỏ trùng lặp dựa trên title và content
    final uniqueMap = <String, NotificationData>{};
    for (var notif in notifs) {
      final key = '${notif.title}_${notif.content}';
      if (!uniqueMap.containsKey(key) || 
          uniqueMap[key]!.time.isBefore(notif.time)) {
        uniqueMap[key] = notif;
      }
    }
    
    final uniqueNotifs = uniqueMap.values.toList();
    uniqueNotifs.sort((a, b) => b.time.compareTo(a.time));
    
    debugPrint('After filtering unique: ${uniqueNotifs.length}');
    
    if (uniqueNotifs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isBankOnly ? Icons.account_balance : Icons.notifications_none,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              isBankOnly 
                ? 'Chưa có thông báo ngân hàng'
                : 'Chưa có thông báo nào',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: uniqueNotifs.length,
      itemBuilder: (context, index) {
        final notif = uniqueNotifs[index];
        final amount = _extractAmount('${notif.title} ${notif.content}');
        
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue.shade100,
              child: Icon(
                isBankOnly ? Icons.account_balance : Icons.notifications,
                color: Colors.blue.shade700,
              ),
            ),
            title: Text(
              notif.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (amount.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 4),
                    child: Text(
                      amount,
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                Text(
                  notif.content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('dd/MM/yyyy HH:mm:ss').format(notif.time),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            isThreeLine: true,
            onTap: () {
              _showNotificationDetail(context, notif);
            },
            trailing: Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ),
        );
      },
    );
  }
  
  void _showNotificationDetail(BuildContext context, NotificationData notif) {
    final transaction = notif.parsedTransaction;
    final bool hasParsedData = transaction.amount != null && transaction.amount! > 0;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              hasParsedData ? Icons.account_balance : Icons.notifications,
              color: hasParsedData ? Colors.blue : Colors.grey,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                notif.title,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasParsedData) ...[
                // Hiển thị thông tin đã parse
                _buildDetailSection(
                  icon: Icons.account_balance,
                  label: 'Ngân hàng',
                  value: transaction.bankName ?? 'N/A',
                  color: Colors.blue,
                ),
                const Divider(),
                _buildDetailSection(
                  icon: Icons.credit_card,
                  label: 'Số tài khoản (STK)',
                  value: transaction.accountNumber ?? 'N/A',
                  color: Colors.purple,
                ),
                const Divider(),
                _buildDetailSection(
                  icon: transaction.isIncoming() ? Icons.arrow_downward : Icons.arrow_upward,
                  label: 'Giao dịch (GD)',
                  value: transaction.formatAmount(),
                  color: transaction.isIncoming() ? Colors.green : Colors.red,
                  valueStyle: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Divider(),
                _buildDetailSection(
                  icon: Icons.access_time,
                  label: 'Thời gian',
                  value: transaction.formatTime(),
                  color: Colors.orange,
                ),
                const Divider(),
                _buildDetailSection(
                  icon: Icons.account_balance_wallet,
                  label: 'Số dư (SD)',
                  value: transaction.formatBalance(),
                  color: Colors.teal,
                ),
                const Divider(),
                _buildDetailSection(
                  icon: Icons.description,
                  label: 'Nội dung (ND)',
                  value: transaction.description ?? 'N/A',
                  color: Colors.indigo,
                ),
                const Divider(height: 24),
                const Text(
                  'Thông tin gốc:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              // Hiển thị thông tin gốc
              Text(
                'Nội dung:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                notif.content,
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 12),
              Text(
                'Ứng dụng:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                notif.packageName,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDetailSection({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    TextStyle? valueStyle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: valueStyle ?? TextStyle(
                    fontSize: 14,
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
}

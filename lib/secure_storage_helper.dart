import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class SecureStorageHelper {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  // Mã hóa dữ liệu trước khi lưu
  static String _encrypt(String data) {
    final bytes = utf8.encode(data);
    final hash = sha256.convert(bytes);
    return base64.encode(utf8.encode('$hash$data'));
  }

  // Lưu dữ liệu an toàn
  static Future<void> saveSecure(String key, String value) async {
    try {
      final encrypted = _encrypt(value);
      await _storage.write(key: key, value: encrypted);
    } catch (e) {
      print('Error saving secure data: $e');
    }
  }

  // Đọc dữ liệu an toàn
  static Future<String?> readSecure(String key) async {
    try {
      final encrypted = await _storage.read(key: key);
      if (encrypted == null) return null;
      
      // Giải mã (đơn giản hóa cho demo)
      final decoded = utf8.decode(base64.decode(encrypted));
      // Bỏ qua hash và lấy data gốc
      if (decoded.length > 64) {
        return decoded.substring(64);
      }
      return null;
    } catch (e) {
      print('Error reading secure data: $e');
      return null;
    }
  }

  // Xóa dữ liệu
  static Future<void> deleteSecure(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e) {
      print('Error deleting secure data: $e');
    }
  }

  // Xóa tất cả
  static Future<void> deleteAll() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      print('Error deleting all secure data: $e');
    }
  }

  // Kiểm tra integrity của dữ liệu
  static bool verifyIntegrity(String data, String hash) {
    final bytes = utf8.encode(data);
    final calculatedHash = sha256.convert(bytes).toString();
    return calculatedHash == hash;
  }
}

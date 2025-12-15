import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class PinManager {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );
  
  static const String _pinKey = 'user_pin_hash';
  static const String _pinSetKey = 'pin_is_set';
  static const String _biometricEnabledKey = 'biometric_enabled';
  
  // Hash PIN với SHA256
  static String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }
  
  // Kiểm tra xem đã set PIN chưa
  static Future<bool> isPinSet() async {
    try {
      final isSet = await _storage.read(key: _pinSetKey);
      return isSet == 'true';
    } catch (e) {
      print('Error checking PIN: $e');
      return false;
    }
  }
  
  // Set PIN mới
  static Future<bool> setPin(String pin) async {
    try {
      if (pin.length < 4 || pin.length > 6) {
        return false;
      }
      
      final hashedPin = _hashPin(pin);
      await _storage.write(key: _pinKey, value: hashedPin);
      await _storage.write(key: _pinSetKey, value: 'true');
      return true;
    } catch (e) {
      print('Error setting PIN: $e');
      return false;
    }
  }
  
  // Verify PIN
  static Future<bool> verifyPin(String pin) async {
    try {
      final storedHash = await _storage.read(key: _pinKey);
      if (storedHash == null) return false;
      
      final inputHash = _hashPin(pin);
      return storedHash == inputHash;
    } catch (e) {
      print('Error verifying PIN: $e');
      return false;
    }
  }
  
  // Change PIN
  static Future<bool> changePin(String oldPin, String newPin) async {
    try {
      final isValid = await verifyPin(oldPin);
      if (!isValid) return false;
      
      return await setPin(newPin);
    } catch (e) {
      print('Error changing PIN: $e');
      return false;
    }
  }
  
  // Delete PIN
  static Future<bool> deletePin(String currentPin) async {
    try {
      final isValid = await verifyPin(currentPin);
      if (!isValid) return false;
      
      await _storage.delete(key: _pinKey);
      await _storage.delete(key: _pinSetKey);
      return true;
    } catch (e) {
      print('Error deleting PIN: $e');
      return false;
    }
  }
  
  // Enable/Disable Biometric
  static Future<void> setBiometricEnabled(bool enabled) async {
    try {
      await _storage.write(
        key: _biometricEnabledKey, 
        value: enabled.toString()
      );
    } catch (e) {
      print('Error setting biometric: $e');
    }
  }
  
  static Future<bool> isBiometricEnabled() async {
    try {
      final enabled = await _storage.read(key: _biometricEnabledKey);
      return enabled == 'true';
    } catch (e) {
      print('Error checking biometric: $e');
      return false;
    }
  }
}

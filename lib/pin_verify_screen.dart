import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:local_auth/local_auth.dart';
import 'pin_manager.dart';

class PinVerifyScreen extends StatefulWidget {
  const PinVerifyScreen({super.key});

  @override
  State<PinVerifyScreen> createState() => _PinVerifyScreenState();
}

class _PinVerifyScreenState extends State<PinVerifyScreen> {
  final _pinController = TextEditingController();
  final _focusNode = FocusNode();
  final LocalAuthentication _localAuth = LocalAuthentication();
  
  bool _isLoading = false;
  int _failedAttempts = 0;
  bool _canUseBiometric = false;

  @override
  void initState() {
    super.initState();
    _checkBiometric();
  }

  @override
  void dispose() {
    _pinController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _checkBiometric() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isEnabled = await PinManager.isBiometricEnabled();
      
      setState(() {
        _canUseBiometric = canCheck && isEnabled;
      });
      
      if (_canUseBiometric) {
        _authenticateWithBiometric();
      }
    } catch (e) {
      debugPrint('Error checking biometric: $e');
    }
  }

  Future<void> _authenticateWithBiometric() async {
    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Xác thực để mở app',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
      
      if (authenticated && mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      debugPrint('Biometric authentication failed: $e');
    }
  }

  Future<void> _handlePinSubmit(String pin) async {
    if (_isLoading) return;
    
    setState(() => _isLoading = true);
    
    final isValid = await PinManager.verifyPin(pin);
    
    setState(() => _isLoading = false);
    
    if (isValid && mounted) {
      Navigator.of(context).pop(true);
    } else {
      _failedAttempts++;
      _pinController.clear();
      
      if (mounted) {
        _showError(
          _failedAttempts >= 3
              ? 'Sai mã PIN $_failedAttempts lần. Vui lòng thử lại sau.'
              : 'Mã PIN không đúng. Vui lòng thử lại.',
        );
      }
      
      if (_failedAttempts >= 5) {
        // Khóa app sau 5 lần nhập sai
        if (mounted) {
          _showError('Đã nhập sai quá nhiều lần. Vui lòng đợi 30 giây.');
          await Future.delayed(const Duration(seconds: 30));
          setState(() => _failedAttempts = 0);
        }
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade400),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: Colors.blue, width: 2),
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        color: Colors.blue.shade100,
        border: Border.all(color: Colors.blue),
      ),
    );

    final errorPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        color: Colors.red.shade100,
        border: Border.all(color: Colors.red),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock,
                size: 80,
                color: Colors.blue.shade700,
              ),
              const SizedBox(height: 32),
              const Text(
                'Nhập Mã PIN',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Nhập mã PIN để mở khóa app',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
              if (_failedAttempts > 0) ...[
                const SizedBox(height: 8),
                Text(
                  'Đã nhập sai $_failedAttempts lần',
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 14,
                  ),
                ),
              ],
              const SizedBox(height: 48),
              Pinput(
                controller: _pinController,
                focusNode: _focusNode,
                length: 6,
                obscureText: true,
                obscuringCharacter: '●',
                defaultPinTheme: defaultPinTheme,
                focusedPinTheme: focusedPinTheme,
                submittedPinTheme: submittedPinTheme,
                errorPinTheme: errorPinTheme,
                autofocus: true,
                onCompleted: _handlePinSubmit,
                enabled: !_isLoading && _failedAttempts < 5,
              ),
              if (_isLoading) ...[
                const SizedBox(height: 24),
                const CircularProgressIndicator(),
              ],
              if (_canUseBiometric) ...[
                const SizedBox(height: 48),
                IconButton(
                  onPressed: _authenticateWithBiometric,
                  icon: const Icon(
                    Icons.fingerprint,
                    size: 48,
                  ),
                  color: Colors.blue.shade700,
                ),
                const SizedBox(height: 8),
                Text(
                  'Hoặc dùng vân tay',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

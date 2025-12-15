import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'pin_manager.dart';

class PinSetupScreen extends StatefulWidget {
  const PinSetupScreen({super.key});

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  final _pinController = TextEditingController();
  final _confirmPinController = TextEditingController();
  final _focusNode = FocusNode();
  
  bool _isConfirmStep = false;
  String _firstPin = '';
  bool _isLoading = false;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmPinController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _handlePinSubmit(String pin) async {
    if (_isLoading) return;
    
    if (!_isConfirmStep) {
      // First step: save PIN and move to confirm
      setState(() {
        _firstPin = pin;
        _isConfirmStep = true;
        _pinController.clear();
      });
      _focusNode.requestFocus();
    } else {
      // Second step: confirm PIN
      if (pin != _firstPin) {
        _showError('Mã PIN không khớp. Vui lòng thử lại.');
        setState(() {
          _isConfirmStep = false;
          _firstPin = '';
          _pinController.clear();
          _confirmPinController.clear();
        });
        return;
      }
      
      setState(() => _isLoading = true);
      
      final success = await PinManager.setPin(pin);
      
      setState(() => _isLoading = false);
      
      if (success && mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã thiết lập mã PIN thành công'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
        _showError('Không thể thiết lập mã PIN. Vui lòng thử lại.');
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thiết Lập Mã PIN'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline,
                size: 80,
                color: Colors.blue.shade700,
              ),
              const SizedBox(height: 32),
              Text(
                _isConfirmStep ? 'Xác Nhận Mã PIN' : 'Tạo Mã PIN Mới',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _isConfirmStep
                    ? 'Nhập lại mã PIN để xác nhận'
                    : 'Nhập mã PIN từ 4-6 chữ số',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              Pinput(
                controller: _isConfirmStep ? _confirmPinController : _pinController,
                focusNode: _focusNode,
                length: 6,
                obscureText: true,
                obscuringCharacter: '●',
                defaultPinTheme: defaultPinTheme,
                focusedPinTheme: focusedPinTheme,
                submittedPinTheme: submittedPinTheme,
                autofocus: true,
                onCompleted: _handlePinSubmit,
                enabled: !_isLoading,
              ),
              if (_isLoading) ...[
                const SizedBox(height: 24),
                const CircularProgressIndicator(),
              ],
              const SizedBox(height: 48),
              if (_isConfirmStep)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isConfirmStep = false;
                      _firstPin = '';
                      _pinController.clear();
                      _confirmPinController.clear();
                    });
                  },
                  child: const Text('Quay lại'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../widgets/message_service.dart';

class SetPinScreen extends StatefulWidget {
  const SetPinScreen({super.key});

  @override
  State<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends State<SetPinScreen> {
  final _apiService = ApiService();
  final List<int> _pin = [];
  final List<int> _confirmPin = [];
  bool _isConfirming = false;
  bool _isLoading = false;

  static const _primaryBlue = Color(0xFF0A4196);

  void _onDigit(int digit) {
    if (_isLoading) return;
    setState(() {
      if (!_isConfirming) {
        if (_pin.length < 4) {
          _pin.add(digit);
          if (_pin.length == 4) {
            _autoAdvance();
          }
        }
      } else {
        if (_confirmPin.length < 4) {
          _confirmPin.add(digit);
          if (_confirmPin.length == 4) {
            _autoSubmit();
          }
        }
      }
    });
  }

  void _onDelete() {
    if (_isLoading) return;
    setState(() {
      if (!_isConfirming) {
        if (_pin.isNotEmpty) _pin.removeLast();
      } else {
        if (_confirmPin.isNotEmpty) _confirmPin.removeLast();
      }
    });
  }

  void _autoAdvance() {
    setState(() => _isConfirming = true);
  }

  Future<void> _autoSubmit() async {
    final pinStr = _pin.join();
    final confirmStr = _confirmPin.join();

    if (pinStr.length != 4 || confirmStr.length != 4) return;

    if (pinStr != confirmStr) {
      MessageService.error(context, 'PINs do not match. Try again.');
      setState(() {
        _confirmPin.clear();
        _isConfirming = false;
        _pin.clear();
      });
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await _apiService.setTransactionPin(pinStr, confirmStr);
      if (mounted) {
        setState(() => _isLoading = false);
        if (response.data['success']) {
          MessageService.success(context, 'Transaction PIN set successfully');
          Navigator.pop(context, true);
        } else {
          MessageService.error(
            context,
            response.data['message'] ?? 'Failed to set PIN',
          );
          setState(() {
            _confirmPin.clear();
            _isConfirming = false;
            _pin.clear();
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        MessageService.error(context, 'Error: $e');
        setState(() {
          _confirmPin.clear();
          _isConfirming = false;
          _pin.clear();
        });
      }
    }
  }

  void _onBack() {
    if (_isConfirming) {
      setState(() {
        _isConfirming = false;
        _confirmPin.clear();
      });
    } else {
      Navigator.pop(context);
    }
  }

  Widget _pinDots(int length) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (i) {
        final filled = i < length;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? _primaryBlue : Colors.grey.shade200,
            border: Border.all(
              color: filled ? _primaryBlue : Colors.grey.shade300,
              width: 2,
            ),
          ),
        );
      }),
    );
  }

  Widget _dialPadButton(String label, {VoidCallback? onTap, Widget? child}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey.shade50,
          border: Border.all(color: Colors.grey.shade200),
        ),
        alignment: Alignment.center,
        child:
            child ??
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                color: _primaryBlue,
              ),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLength = _isConfirming ? _confirmPin.length : _pin.length;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          _isConfirming ? 'Confirm PIN' : 'Set Transaction PIN',
          style: GoogleFonts.plusJakartaSans(
            color: _primaryBlue,
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _primaryBlue),
          onPressed: _onBack,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),

            // Title
            Text(
              _isConfirming ? 'Re-enter your PIN' : 'Create a transaction PIN',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 32),

            // PIN dots
            _pinDots(currentLength),

            const Spacer(flex: 2),

            // Loading overlay
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: CircularProgressIndicator(color: _primaryBlue),
              ),

            // Dial Pad
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  // Row 1: 1 2 3
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: ['1', '2', '3']
                        .map(
                          (n) => _dialPadButton(
                            n,
                            onTap: () => _onDigit(int.parse(n)),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  // Row 2: 4 5 6
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: ['4', '5', '6']
                        .map(
                          (n) => _dialPadButton(
                            n,
                            onTap: () => _onDigit(int.parse(n)),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  // Row 3: 7 8 9
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: ['7', '8', '9']
                        .map(
                          (n) => _dialPadButton(
                            n,
                            onTap: () => _onDigit(int.parse(n)),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  // Row 4: delete 0 blank
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _dialPadButton('', child: const SizedBox.shrink()),
                      _dialPadButton('0', onTap: () => _onDigit(0)),
                      _dialPadButton(
                        '',
                        onTap: _onDelete,
                        child: Icon(
                          Icons.backspace_outlined,
                          size: 26,
                          color: _primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

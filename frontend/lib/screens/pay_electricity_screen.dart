import 'package:flutter/material.dart';
import '../widgets/message_service.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'package:frontend/utils/currency_formatter.dart';
import 'payment_success_screens.dart';

class PayElectricityScreen extends StatefulWidget {
  const PayElectricityScreen({super.key});

  @override
  State<PayElectricityScreen> createState() => _PayElectricityScreenState();
}

class _PayElectricityScreenState extends State<PayElectricityScreen> {
  final _apiService = ApiService();
  final _meterCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String _selectedProvider = 'Ikeja Electric';
  String _paymentMethod = 'wallet';
  bool _isProcessing = false;

  static const _bg = Colors.white;
  static const _accent = Color(0xFF0A4196);
  static const _coral = Color(0xFFFF6400);
  static const _textMuted = Colors.black54;

  final List<String> _providers = [
    'Ikeja Electric',
    'Eko Electric',
    'Abuja Electric',
    'Kano Electric',
    'Port Harcourt Electric',
  ];

  void _showConfirmDialog() {
    final meter = _meterCtrl.text.trim();
    final amountText = _amountCtrl.text.trim();
    if (meter.isEmpty || amountText.isEmpty) return;

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Confirm Transaction',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                children: [
                  _detailRow('Service', 'Electricity Bill'),
                  const Divider(height: 20, color: Colors.white12),
                  _detailRow('Provider', _selectedProvider),
                  const Divider(height: 20, color: Colors.white12),
                  _detailRow('Meter Number', meter),
                  const Divider(height: 20, color: Colors.white12),
                  _detailRow(
                    'Amount',
                    '₦${CurrencyFormatter.format(num.tryParse(amountText.toString()) ?? 0)}',
                  ),
                  const Divider(height: 20, color: Colors.white12),
                  _detailRow('Payment Method', 'ParcelRun Wallet'),
                ],
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _showPinDialog();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Confirm →',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(fontSize: 13, color: _textMuted),
        ),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  void _showPinDialog() {
    final List<int> pinInput = [];
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      icon: Icon(Icons.close, color: _textMuted, size: 22),
                      onPressed: () => Navigator.pop(ctx),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Enter Transaction PIN',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (i) {
                      final filled = i < pinInput.length;
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: filled ? _coral : Colors.white10,
                          border: Border.all(
                            color: filled ? _coral : Colors.white24,
                            width: 2,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  _buildDialPad(ctx, setSheetState, pinInput),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDialPad(
    BuildContext ctx,
    void Function(void Function()) setSheetState,
    List<int> pinInput,
  ) {
    void onDigit(int d) {
      if (pinInput.length >= 4) return;
      setSheetState(() {
        pinInput.add(d);
      });
      if (pinInput.length == 4) {
        final pin = pinInput.join();
        Navigator.pop(ctx);
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) _handleElectricityPayment(pin);
        });
      }
    }

    void onDelete() {
      if (pinInput.isNotEmpty) setSheetState(() => pinInput.removeLast());
    }

    Widget dialBtn(String label, {VoidCallback? onTap, Widget? child}) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withAlpha(6),
            border: Border.all(color: Colors.white10),
          ),
          alignment: Alignment.center,
          child:
              child ??
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            '1',
            '2',
            '3',
          ].map((n) => dialBtn(n, onTap: () => onDigit(int.parse(n)))).toList(),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            '4',
            '5',
            '6',
          ].map((n) => dialBtn(n, onTap: () => onDigit(int.parse(n)))).toList(),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            '7',
            '8',
            '9',
          ].map((n) => dialBtn(n, onTap: () => onDigit(int.parse(n)))).toList(),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const SizedBox(width: 72),
            dialBtn('0', onTap: () => onDigit(0)),
            dialBtn(
              '',
              onTap: onDelete,
              child: const Icon(
                Icons.backspace_rounded,
                size: 24,
                color: _textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _handleElectricityPayment(String pin) async {
    final meter = _meterCtrl.text.trim();
    final amountText = _amountCtrl.text.trim();

    final amount = double.parse(amountText);

    setState(() => _isProcessing = true);

    try {
      final response = await _apiService.payElectricity(
        provider: _selectedProvider,
        meterNumber: meter,
        amount: amount,
        pin: pin,
      );

      if (mounted) {
        setState(() => _isProcessing = false);
        if (response.data['success']) {
          final receipt = response.data['receipt'];
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => ElectricitySuccessScreen(
                provider: _selectedProvider,
                meterNumber: meter,
                amount: amount,
                token: receipt?['token'] ?? 'N/A',
                reference: receipt?['reference'] ?? '',
              ),
            ),
          );
        } else {
          MessageService.error(
            context,
            response.data['message'] ?? 'Payment failed',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        String errorMsg = 'An unexpected error occurred';
        if (e.toString().contains('422')) {
          errorMsg = 'Invalid data or amount too small';
        } else if (e.toString().contains('403')) {
          errorMsg = 'Incorrect transaction PIN';
        } else if (e.toString().contains('400')) {
          errorMsg = 'Insufficient wallet balance';
        }
        MessageService.error(context, errorMsg);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [_coral.withAlpha(30), Colors.transparent],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(10),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'Pay Electricity',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ELECTRICITY PROVIDER',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: _textMuted,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(6),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedProvider,
                              dropdownColor: Colors.white,
                              isExpanded: true,
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: _textMuted,
                              ),
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                              items: _providers
                                  .map(
                                    (p) => DropdownMenuItem(
                                      value: p,
                                      child: Text(p),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedProvider = val);
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'METER NUMBER',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: _textMuted,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(6),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: TextField(
                            controller: _meterCtrl,
                            keyboardType: TextInputType.number,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'e.g. 1029384756',
                              hintStyle: GoogleFonts.plusJakartaSans(
                                color: Colors.white24,
                                fontSize: 15,
                              ),
                              icon: const Icon(
                                Icons.bolt_rounded,
                                color: _textMuted,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'AMOUNT',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: _textMuted,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(6),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: TextField(
                            controller: _amountCtrl,
                            keyboardType: TextInputType.number,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: '0.00',
                              hintStyle: GoogleFonts.plusJakartaSans(
                                color: Colors.white24,
                                fontSize: 15,
                              ),
                              prefixText: '₦ ',
                              prefixStyle: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: _coral,
                              ),
                              icon: const Icon(
                                Icons.payments_rounded,
                                color: _textMuted,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          'PAYMENT METHOD',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: _textMuted,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _paymentOption(
                          'wallet',
                          'ParcelRun Wallet',
                          Icons.account_balance_wallet_rounded,
                          _accent,
                        ),
                        const SizedBox(height: 40),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: _isProcessing
                                ? null
                                : _showConfirmDialog,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _coral,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            child: _isProcessing
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : Text(
                                    'Pay Electricity Bill',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentOption(
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    bool isSel = _paymentMethod == title;
    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = title),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSel ? color.withAlpha(20) : Colors.white.withAlpha(6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSel ? color : Colors.white12,
            width: isSel ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSel ? color : Colors.white.withAlpha(10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSel ? Colors.white : _textMuted,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Pay via in-app wallet balance',
                    style: GoogleFonts.plusJakartaSans(
                      color: _textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (isSel)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 14,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

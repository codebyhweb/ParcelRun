import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../widgets/message_service.dart';
import '../utils/currency_formatter.dart';

class ReferralWithdrawScreen extends StatefulWidget {
  final double referralBalance;
  const ReferralWithdrawScreen({super.key, required this.referralBalance});

  @override
  State<ReferralWithdrawScreen> createState() => _ReferralWithdrawScreenState();
}

class _ReferralWithdrawScreenState extends State<ReferralWithdrawScreen> {
  final _apiService = ApiService();
  final _amountCtrl = TextEditingController();
  bool _isLoading = false;

  static const _primaryPurple = Color(0xFF673AB7);

  void _handleWithdraw() async {
    final amountText = _amountCtrl.text.replaceAll(',', '').trim();
    if (amountText.isEmpty) {
      MessageService.error(context, 'Please enter an amount');
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      MessageService.error(context, 'Please enter a valid amount');
      return;
    }

    if (amount > widget.referralBalance) {
      MessageService.error(context, 'Insufficient referral balance');
      return;
    }

    if (amount < 100) {
      MessageService.error(context, 'Minimum withdrawal is ₦100.00');
      return;
    }

    _showConfirmSheet(amount);
  }

  void _showConfirmSheet(double amount) {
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
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Confirm Withdrawal',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _primaryPurple,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _primaryPurple.withAlpha(10),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _primaryPurple.withAlpha(20)),
              ),
              child: Column(
                children: [
                  _detailRow('From', 'Referral Balance'),
                  const Divider(height: 20, color: Colors.black12),
                  _detailRow('To', 'Main Wallet'),
                  const Divider(height: 20, color: Colors.black12),
                  _detailRow(
                    'Amount',
                    '₦${_formatCurrency(amount)}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _showPinSheet(amount);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryPurple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Confirm →',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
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
          style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.blueGrey),
        ),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _primaryPurple,
          ),
        ),
      ],
    );
  }

  void _showPinSheet(double amount) {
    final List<int> pinInput = [];
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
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
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey, size: 22),
                  onPressed: () => Navigator.pop(ctx),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Enter Transaction PIN',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _primaryPurple,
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
                      color: filled ? _primaryPurple : Colors.white,
                      border: Border.all(
                        color: filled ? _primaryPurple : Colors.grey.shade300,
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 30),
              _buildDialPad(ctx, setSheetState, pinInput, amount),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDialPad(
    BuildContext ctx,
    void Function(void Function()) setSheetState,
    List<int> pinInput,
    double amount,
  ) {
    void onDigit(int d) {
      if (pinInput.length >= 4) return;
      setSheetState(() => pinInput.add(d));
      if (pinInput.length == 4) {
        final pin = pinInput.join();
        Navigator.pop(ctx);
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) _processWithdraw(amount, pin);
        });
      }
    }

    void onDelete() {
      if (pinInput.isNotEmpty) setSheetState(() => pinInput.removeLast());
    }

    Widget dialBtn(String label, {VoidCallback? onTap, Widget? child}) =>
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 70,
            height: 70,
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
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: _primaryPurple,
                  ),
                ),
          ),
        );

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['1', '2', '3'].map((n) => dialBtn(n, onTap: () => onDigit(int.parse(n)))).toList(),
        ),
        const SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['4', '5', '6'].map((n) => dialBtn(n, onTap: () => onDigit(int.parse(n)))).toList(),
        ),
        const SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['7', '8', '9'].map((n) => dialBtn(n, onTap: () => onDigit(int.parse(n)))).toList(),
        ),
        const SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const SizedBox(width: 70),
            dialBtn('0', onTap: () => onDigit(0)),
            dialBtn(
              '',
              onTap: onDelete,
              child: const Icon(Icons.backspace_rounded, size: 26, color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }

  void _processWithdraw(double amount, String pin) async {

    try {
      final response = await _apiService.referralWithdraw(amount);
      if (mounted) {
        setState(() => _isLoading = false);
        if (response.data['success']) {
          MessageService.success(context, 'Successfully moved to main wallet');
          Navigator.pop(context, true);
        } else {
          MessageService.error(
            context,
            response.data['message'] ?? 'Withdrawal failed',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        String errorMsg = 'An unexpected error occurred';
        if (e.toString().contains('422')) {
          errorMsg = 'Invalid amount or minimum requirement not met';
        } else if (e.toString().contains('400')) {
          errorMsg = 'Insufficient balance or bad request';
        }
        MessageService.error(context, errorMsg);
      }
    }
  }

  String _formatCurrency(double amount) {
    return CurrencyFormatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Top Purple Section
          Container(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
            decoration: const BoxDecoration(color: _primaryPurple),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(40),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Withdraw',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 24,
                      horizontal: 40,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(20),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Available Balance',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white.withAlpha(200),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '₦${_formatCurrency(widget.referralBalance)}',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom White Section
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AMOUNT TO WITHDRAW',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.grey.shade400,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F8FA),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: TextField(
                      controller: _amountCtrl,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF5C6BC0),
                      ),
                      decoration: InputDecoration(
                        hintText: '0.00',
                        hintStyle: GoogleFonts.plusJakartaSans(
                          color: Colors.grey.shade400,
                        ),
                        border: InputBorder.none,
                        prefixText: '₦ ',
                        prefixStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF5C6BC0),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _primaryPurple.withAlpha(15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: _primaryPurple.withAlpha(200),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Funds will be moved to your main wallet balance immediately.',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: _primaryPurple.withAlpha(200),
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleWithdraw,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(
                              'Withdraw to Wallet',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

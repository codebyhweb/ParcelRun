import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../widgets/message_service.dart';
import '../utils/currency_formatter.dart';
import 'payment_success_screens.dart';

class WithdrawalScreen extends StatefulWidget {
  const WithdrawalScreen({super.key});

  @override
  State<WithdrawalScreen> createState() => _WithdrawalScreenState();
}

class _WithdrawalScreenState extends State<WithdrawalScreen> {
  final _apiService = ApiService();
  final _amountCtrl = TextEditingController();
  final _accountNumberCtrl = TextEditingController();
  double _balance = 0.0;
  bool _isLoadingBalance = true;
  bool _isProcessing = false;
  String _selectedBank = 'Guaranty Trust Bank';

  final List<String> _banks = [
    'Access Bank',
    'Fidelity Bank',
    'Guaranty Trust Bank',
    'Kuda Bank',
    'Opay',
    'United Bank for Africa',
    'Zenith Bank',
  ];

  static const _primaryPurple = Color(0xFF673AB7);

  @override
  void initState() {
    super.initState();
    _fetchBalance();
  }

  void _fetchBalance() async {
    try {
      final res = await _apiService.getWallet();
      if (mounted) {
        setState(() {
          _balance = (res.data['balance'] ?? 0.0).toDouble();
          _isLoadingBalance = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingBalance = false);
    }
  }

  String _formatCurrency(double amount) {
    return CurrencyFormatter.format(amount);
  }

  void _handleWithdrawal() async {
    final amtText = _amountCtrl.text.replaceAll(',', '').trim();
    final accNum = _accountNumberCtrl.text.trim();
    if (amtText.isEmpty || accNum.isEmpty) {
      MessageService.warning(context, 'Please fill all fields');
      return;
    }

    final amount = double.tryParse(amtText) ?? 0.0;
    if (amount <= 0 || amount > _balance) {
      MessageService.warning(context, 'Invalid amount or insufficient balance');
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final response = await _apiService.withdrawFunds(
        amount,
        _selectedBank,
        accNum,
      );

      if (mounted) {
        setState(() => _isProcessing = false);

        final reference = response.data['reference'];
        if (reference != null && reference.isNotEmpty) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => WithdrawalSuccessScreen(
                amount: amount,
                bankName: _selectedBank,
                reference: reference,
              ),
            ),
          );
        } else {
          MessageService.error(
            context,
            response.data['message'] ?? 'Withdrawal failed',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        MessageService.error(context, 'An error occurred. Please try again.');
      }
    }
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
                        _isLoadingBalance
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                '₦${_formatCurrency(_balance)}',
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
                        color: const Color(0xFF5C6BC0), // Soft blue for input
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
                  const SizedBox(height: 32),

                  Text(
                    'DESTINATION BANK',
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
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F8FA),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedBank,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Colors.grey,
                        ),
                        style: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFF5C6BC0),
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                        items: _banks
                            .map(
                              (b) => DropdownMenuItem(value: b, child: Text(b)),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedBank = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'ACCOUNT NUMBER',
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
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F8FA),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: TextField(
                      controller: _accountNumberCtrl,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: const Color(0xFF5C6BC0),
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'e.g. 0123456789',
                        hintStyle: GoogleFonts.plusJakartaSans(
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : _handleWithdrawal,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: _isProcessing
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(
                              'Withdraw Funds',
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

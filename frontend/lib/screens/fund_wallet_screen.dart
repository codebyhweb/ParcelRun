import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'payment_webview_screen.dart';
import '../widgets/message_service.dart';
import '../utils/currency_formatter.dart';

class FundWalletScreen extends StatefulWidget {
  const FundWalletScreen({super.key});

  @override
  State<FundWalletScreen> createState() => _FundWalletScreenState();
}

class _FundWalletScreenState extends State<FundWalletScreen> {
  final _apiService = ApiService();
  final _amountController = TextEditingController();
  bool _isProcessing = false;
  double _balance = 0.0;
  bool _isLoadingBalance = true;

  static const _primaryBlue = Color(0xFF1555A2);
  static const _accentOrange = Color(0xFFFF7200);

  @override
  void initState() {
    super.initState();
    _fetchBalance();
  }

  Future<void> _fetchBalance() async {
    try {
      final res = await _apiService.getWallet();
      if (mounted) {
        setState(() {
          _balance = double.parse((res.data['balance'] ?? 0).toString());
          _isLoadingBalance = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingBalance = false);
      }
    }
  }

  String _formatCurrency(double amount) {
    return CurrencyFormatter.format(amount);
  }

  Future<void> _handleFunding() async {
    final amountText = _amountController.text.replaceAll(',', '').trim();
    if (amountText.isEmpty) {
      MessageService.error(context, 'Please enter an amount');
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      MessageService.error(context, 'Please enter a valid amount');
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final response = await _apiService.initializePayment(amount);
      if (response.statusCode == 200 && response.data['success']) {
        final checkoutUrl = response.data['authorization_url'];
        final reference = response.data['reference'];
        if (checkoutUrl != null && reference != null) {
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PaymentWebViewScreen(
                  url: checkoutUrl,
                  reference: reference,
                  amount: amount,
                ),
              ),
            ).then((_) => _fetchBalance());
          }
        } else {
          throw Exception('Failed to get checkout URL from payment provider');
        }
      } else {
        throw Exception(
          response.data['message'] ?? 'Payment initialization failed',
        );
      }
    } catch (e) {
      if (mounted) {
        MessageService.error(context, 'Error: $e');
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Top Blue Section
          Container(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
            decoration: const BoxDecoration(color: _primaryBlue),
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
                      'Add Money',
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
                          'Current Balance',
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
                    'SELECT AMOUNT',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.grey.shade400,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildAmountTag('1000'),
                      _buildAmountTag('2000'),
                      _buildAmountTag('5000'),
                      _buildAmountTag('10000'),
                      _buildAmountTag('20000'),
                      _buildAmountTag('50000'),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'CUSTOM AMOUNT',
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
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: _primaryBlue,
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
                          color: _primaryBlue,
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : _handleFunding,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accentOrange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: _isProcessing
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(
                              'Proceed',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountTag(String amount) {
    final isSelected = _amountController.text == amount;
    return GestureDetector(
      onTap: () => setState(() => _amountController.text = amount),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: (MediaQuery.of(context).size.width - 72) / 3, // 3 columns
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? _primaryBlue.withAlpha(20) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? _primaryBlue : Colors.grey.shade200,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: Text(
            '₦${CurrencyFormatter.formatNoDecimals(int.parse(amount))}',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: isSelected ? _primaryBlue : Colors.grey.shade700,
            ),
          ),
        ),
      ),
    );
  }
}

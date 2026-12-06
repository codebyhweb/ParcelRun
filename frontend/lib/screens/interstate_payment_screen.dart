import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'package:frontend/utils/currency_formatter.dart';
import '../widgets/message_service.dart';
import 'payment_success_screens.dart';

class InterstatePaymentScreen extends StatefulWidget {
  const InterstatePaymentScreen({super.key});

  @override
  State<InterstatePaymentScreen> createState() =>
      _InterstatePaymentScreenState();
}

class _InterstatePaymentScreenState extends State<InterstatePaymentScreen> {
  final _apiService = ApiService();
  bool _isProcessing = false;
  String _paymentMethod = 'wallet';
  double _walletBalance = 0.0;
  bool _isLoadingWallet = true;

  static const _primaryBlue = Color(0xFF1555A2);
  static const _accentOrange = Color(0xFFFF7200);

  @override
  void initState() {
    super.initState();
    _fetchWalletBalance();
  }

  Future<void> _fetchWalletBalance() async {
    try {
      final res = await _apiService.getWallet();
      if (mounted) {
        setState(() {
          if (res.data != null && res.data['balance'] != null) {
            _walletBalance =
                double.tryParse(res.data['balance'].toString()) ?? 0.0;
          }
          _isLoadingWallet = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingWallet = false);
      }
    }
  }

  void _confirmPayment(Map<String, dynamic> args) async {
    setState(() => _isProcessing = true);

    try {
      final schedule = args['schedule'] ?? {};
      final selectedSeats = args['selected_seats'] ?? [];

      final response = await _apiService.bookInterstateSeat(
        scheduleId: int.tryParse(schedule['id'].toString()) ?? 0,
        seatNumbers: List<int>.from(selectedSeats),
        passengerName: args['passenger_name'],
        passengerPhone: args['passenger_phone'] ?? 'N/A',
        nextOfKinPhone: args['passenger_id'] ?? 'N/A',
        amount: args['total'],
        paymentMethod: _paymentMethod,
      );

      if (mounted) {
        setState(() => _isProcessing = false);
        if (response.data['success']) {
          final routeData = schedule['route'] ?? {};
          final origin = routeData['origin'] ?? 'Unknown';
          final destination = routeData['destination'] ?? 'Unknown';
          final date = schedule['departure_date'] ?? 'N/A';
          final time = schedule['departure_time'] ?? 'N/A';
          final seatsStr = (selectedSeats is List)
              ? selectedSeats.join(', ')
              : 'N/A';
          final passengerName = args['passenger_name'] ?? 'N/A';

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => BookingSuccessScreen(
                amount: (args['total'] as num?)?.toDouble() ?? 0.0,
                origin: origin,
                destination: destination,
                date: date.toString(),
                time: time.toString(),
                passengerName: passengerName,
                seatNumbers: seatsStr,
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
        MessageService.error(
          context,
          'Payment error. Please check your balance or try again.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {};
    final total = (args['total'] as num?)?.toDouble() ?? 0.0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: _primaryBlue,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Payment',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 30),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7F2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'TOTAL AMOUNT',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.grey.shade500,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '₦${CurrencyFormatter.format(num.tryParse(total.toString()) ?? 0)}',
                            style: GoogleFonts.plusJakartaSans(
                              color: _accentOrange,
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    _paymentMethodCard(
                      id: 'wallet',
                      title: 'Wallet Balance',
                      subtitle: _isLoadingWallet
                          ? 'Loading...'
                          : '₦${CurrencyFormatter.format(_walletBalance)} available',
                      icon: Icons.account_balance_wallet,
                      iconColor: _accentOrange,
                      iconBg: const Color(0xFFFFF0E6),
                    ),
                    const SizedBox(height: 16),
                    _paymentMethodCard(
                      id: 'cash',
                      title: 'Pay Cash',
                      subtitle: 'Pay at the station',
                      icon: Icons.money,
                      iconColor: Colors.green,
                      iconBg: Colors.green.shade50,
                    ),

                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            color: Colors.grey.shade600,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'All transactions are secured with 256-bit encryption.',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: InkWell(
                onTap: _isProcessing ? null : () => _confirmPayment(args),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color: _isProcessing
                        ? _primaryBlue.withAlpha(128)
                        : _accentOrange,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: _isProcessing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Confirm Payment',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward,
                                color: Colors.white,
                                size: 20,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentMethodCard({
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
  }) {
    final isSelected = _paymentMethod == id;

    return InkWell(
      onTap: () => setState(() => _paymentMethod = id),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? _accentOrange : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      color: _primaryBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.grey.shade500,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: _accentOrange,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 16),
              ),
          ],
        ),
      ),
    );
  }
}

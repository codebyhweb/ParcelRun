import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';

class DriverEarningsScreen extends StatefulWidget {
  const DriverEarningsScreen({super.key});

  @override
  State<DriverEarningsScreen> createState() => _DriverEarningsScreenState();
}

class _DriverEarningsScreenState extends State<DriverEarningsScreen> {
  final _apiService = ApiService();
  List<dynamic> _recentTrips = [];
  bool _isLoading = true;
  double _balance = 0;
  double _todayEarnings = 0;
  double _weekEarnings = 0;

  @override
  void initState() {
    super.initState();
    _fetchEarnings();
  }

  Future<void> _fetchEarnings() async {
    try {
      final results = await Future.wait([
        _apiService.getDriverTripHistory('completed'),
        _apiService.getWallet(),
      ]);
      final res = results[0];
      final walletRes = results[1];
      if (res.data['success']) {
        setState(() {
          _recentTrips = res.data['rides'];
          _balance =
              double.tryParse((walletRes.data['balance'] ?? 0).toString()) ?? 0;
          _calculateStats();
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _calculateStats() {
    double today = 0;
    double weekTotal = 0;
    DateTime now = DateTime.now();
    // Find the start of this week (Monday)
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    for (var trip in _recentTrips) {
      double fare = double.parse(trip['fare'].toString()) * 0.85; // 15% fee
      DateTime date = DateTime.parse(trip['created_at']);
      if (date.year == now.year &&
          date.month == now.month &&
          date.day == now.day) {
        today += fare;
      }
      if (date.isAfter(weekStart)) {
        weekTotal += fare;
      }
    }
    _todayEarnings = today;
    _weekEarnings = weekTotal;
  }

  String _formatCurrency(double val) {
    return CurrencyFormatter.formatNoDecimals(val);
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0A4196);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Earnings',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryColor))
          : RefreshIndicator(
              onRefresh: _fetchEarnings,
              color: primaryColor,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBalanceCard(primaryColor),
                      const SizedBox(height: 30),

                      Row(
                        children: [
                          Expanded(
                            child: _statCard(
                              'Today',
                              _formatCurrency(_todayEarnings),
                              Icons.today,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _statCard(
                              'This Week',
                              _formatCurrency(_weekEarnings),
                              Icons.date_range,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 35),

                      Text(
                        'Recent Trips history',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0A4196),
                        ),
                      ),
                      const SizedBox(height: 15),

                      if (_recentTrips.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 50),
                            child: Text(
                              'No trips yet',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        )
                      else
                        ..._recentTrips.map((trip) => _tripEarningTile(trip)),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildBalanceCard(Color primaryColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0A4196), Color(0xFF012A54)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0A4196).withAlpha(100),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Available Balance',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white54,
                size: 24,
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            _formatCurrency(_balance),
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 40,
              fontWeight: FontWeight.bold,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/withdrawal'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0A4196),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 0,
              ),
              child: Text(
                'Withdraw Funds',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String amount, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0A4196).withAlpha(10),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: const Color(0xFF0A4196).withAlpha(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF0A4196), size: 20),
          const SizedBox(height: 10),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.grey,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            amount,
            style: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF0A4196),
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tripEarningTile(dynamic trip) {
    String formattedDate = DateFormatter.formatDateTime(
      trip['created_at']?.toString(),
    );
    double amount = double.parse(trip['fare'].toString()) * 0.85;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.withAlpha(20)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.directions_car_filled_rounded,
              color: Colors.green,
              size: 24,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip['pickup_name'] ?? 'Trip',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: const Color(0xFF0A4196),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  formattedDate,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '+${_formatCurrency(amount)}',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.green,
            ),
          ),
        ],
      ),
    );
  }
}

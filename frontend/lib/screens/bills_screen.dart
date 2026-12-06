import 'package:flutter/material.dart';
import '../widgets/message_service.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  final _apiService = ApiService();
  List<dynamic> _history = [];

  bool _hasPin = false;

  static const _primaryBlue = Color(0xFF1555A2);

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  void _fetchHistory() async {
    try {
      final res = await _apiService.getBillHistory();
      final profileRes = await _apiService.getUserProfile();
      if (mounted) {
        setState(() {
          _history = res.data['history'] ?? [];
          _hasPin = profileRes.data['user']['has_pin'] ?? false;

        });
      }
    } catch (e) {
      // Handle error gracefully
    }
  }

  Future<void> _checkAndNavigate(String route) async {
    if (!_hasPin) {
      final set = await Navigator.pushNamed(context, '/set-pin');
      if (set == true) {
        _fetchHistory();
      }
      return;
    }
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Top Blue Section
          Container(
            width: double.infinity,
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
                      'Pay Bills',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(left: 48),
                  child: Text(
                    'Select a category to continue',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white.withAlpha(200),
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom White Section (Grid)
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.9,
                    children: [
                      _categoryCard(
                        Icons.phone_in_talk_rounded,
                        'Airtime',
                        const Color(0xFFF59E0B),
                        '/buy-airtime',
                      ),
                      _categoryCard(
                        Icons.wifi_rounded,
                        'Data',
                        const Color(0xFF3B82F6),
                        '/buy-data',
                      ),
                      _categoryCard(
                        Icons.bolt_rounded,
                        'Electricity',
                        const Color(0xFFEAB308),
                        '/pay-electricity',
                      ),
                      _categoryCard(
                        Icons.water_drop_rounded,
                        'Water',
                        const Color(0xFF06B6D4),
                        null,
                      ),
                      _categoryCard(
                        Icons.tv_rounded,
                        'Cable TV',
                        const Color(0xFFA855F7),
                        null,
                      ),
                      _categoryCard(
                        Icons.language_rounded,
                        'Internet',
                        const Color(0xFF2563EB),
                        null,
                      ),
                      _categoryCard(
                        Icons.school_rounded,
                        'School Fees',
                        const Color(0xFF10B981),
                        null,
                      ),
                      _categoryCard(
                        Icons.health_and_safety_rounded,
                        'Insurance',
                        const Color(0xFF0EA5E9),
                        null,
                      ),
                      _categoryCard(
                        Icons.sports_esports_rounded,
                        'Gaming',
                        const Color(0xFF8B5CF6),
                        null,
                      ),
                      _categoryCard(
                        Icons.sports_soccer_rounded,
                        'Betting',
                        const Color(0xFFF97316),
                        null,
                      ),
                      _categoryCard(
                        Icons.local_gas_station_rounded,
                        'Gas / Fuel',
                        const Color(0xFFEF4444),
                        null,
                      ),
                      _categoryCard(
                        Icons.savings_rounded,
                        'Savings',
                        const Color(0xFF14B8A6),
                        null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  if (_history.isNotEmpty) ...[
                    Text(
                      'RECENT PAYMENTS',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.grey.shade400,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Column(
                      children: _history.map((bill) {
                        IconData icon = Icons.receipt_rounded;
                        Color color = const Color(0xFF3B82F6);
                        if (bill['service_type'] == 'airtime') {
                          icon = Icons.phone_android_rounded;
                          color = const Color(0xFFF59E0B);
                        }
                        if (bill['service_type'] == 'data') {
                          icon = Icons.wifi_tethering_rounded;
                          color = const Color(0xFF3B82F6);
                        }
                        if (bill['service_type'] == 'electricity') {
                          icon = Icons.bolt_rounded;
                          color = const Color(0xFFEAB308);
                        }

                        final formattedDate = DateFormatter.formatDateTime(
                          bill['created_at']?.toString(),
                        );

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: color.withAlpha(20),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(icon, color: color, size: 22),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${bill['provider'].toString().toUpperCase()} ${bill['service_type']}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                        color: const Color(0xFF1F2937),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      bill['target_number'],
                                      style: GoogleFonts.plusJakartaSans(
                                        color: Colors.grey.shade500,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '-₦${CurrencyFormatter.format(num.tryParse(bill['amount'].toString()) ?? 0)}',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                      color: _primaryBlue,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    formattedDate,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.grey.shade400,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryCard(
    IconData icon,
    String title,
    Color color,
    String? route,
  ) {
    return GestureDetector(
      onTap: () {
        if (route != null) {
          _checkAndNavigate(route);
        } else {
          MessageService.error(context, '$title is coming soon!');
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: color.withAlpha(15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withAlpha(30)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: _primaryBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

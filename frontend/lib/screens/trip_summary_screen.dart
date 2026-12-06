import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend/utils/currency_formatter.dart';

class TripSummaryScreen extends StatefulWidget {
  final Map<String, dynamic> rideData;
  const TripSummaryScreen({super.key, required this.rideData});

  @override
  State<TripSummaryScreen> createState() => _TripSummaryScreenState();
}

class _TripSummaryScreenState extends State<TripSummaryScreen> {
  int _rating = 0;
  double _tipAmount = 0.0;

  static const _accent = Color(0xFF0A4196);
  static const _coral = Color(0xFFFF6400);

  void _done() => Navigator.pushReplacementNamed(context, '/home');

  @override
  Widget build(BuildContext context) {
    final driver = widget.rideData['driver'];
    String driverName = 'Assigned Driver';
    if (driver != null) {
      if (driver is Map) {
        final first = driver['first_name'] ?? driver['name'] ?? '';
        final last = driver['last_name'] ?? '';
        driverName = "$first $last".trim();
      }
    }

    final double fare =
        double.tryParse(widget.rideData['fare']?.toString() ?? '0') ?? 0.0;
    // Breakdown from actual ride data or use full fare
    final double base =
        double.tryParse(widget.rideData['base_fare']?.toString() ?? '0') ??
        fare;
    final double distance =
        double.tryParse(widget.rideData['distance_fare']?.toString() ?? '0') ??
        0.0;
    final double surge =
        double.tryParse(widget.rideData['surge']?.toString() ?? '0') ?? 0.0;
    final double fees =
        double.tryParse(widget.rideData['fees']?.toString() ?? '0') ?? 0.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Top Header (Blue)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 80, bottom: 40),
            decoration: const BoxDecoration(color: _accent),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: _coral,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(Icons.check, color: Colors.white, size: 36),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Trip Complete!',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          // Main Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Fare Breakdown Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Fare',
                                style: GoogleFonts.plusJakartaSans(
                                  color: _accent,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                '₦${CurrencyFormatter.format(num.tryParse(fare.toString()) ?? 0)}',
                                style: GoogleFonts.plusJakartaSans(
                                  color: _coral,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Divider(height: 1, color: Colors.grey.shade200),
                        _fareRow('Base', base),
                        _fareRow('Distance', distance),
                        _fareRow('Surge', surge),
                        _fareRow('Fees', fees),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Rate Driver
                  Text(
                    'Rate $driverName',
                    style: GoogleFonts.plusJakartaSans(
                      color: _accent,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return GestureDetector(
                        onTap: () => setState(() => _rating = index + 1),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            index < _rating ? Icons.star : Icons.star_border,
                            color: index < _rating
                                ? _coral
                                : Colors.grey.shade300,
                            size: 36,
                          ),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 32),

                  // Add a Tip
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Add a Tip',
                      style: GoogleFonts.plusJakartaSans(
                        color: _accent,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      100.0,
                      200.0,
                      500.0,
                      1000.0,
                    ].map((t) => _tipButton(t)).toList(),
                  ),
                ],
              ),
            ),
          ),

          // Done Button
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _done,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Done',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fareRow(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
          Text(
            '₦${CurrencyFormatter.format(num.tryParse(amount.toString()) ?? 0)}',
            style: GoogleFonts.plusJakartaSans(
              color: _accent,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tipButton(double amount) {
    bool isSelected = _tipAmount == amount;
    return GestureDetector(
      onTap: () => setState(() => _tipAmount = amount),
      child: Container(
        width: 70,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? _accent : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? _accent : Colors.grey.shade300,
          ),
        ),
        child: Center(
          child: Text(
            '₦${CurrencyFormatter.format(num.tryParse(amount.toString()) ?? 0)}',
            style: GoogleFonts.plusJakartaSans(
              color: isSelected ? Colors.white : _accent,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

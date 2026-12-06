import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'package:frontend/utils/currency_formatter.dart';
import 'package:frontend/utils/date_formatter.dart';

class InterstateSummaryScreen extends StatefulWidget {
  const InterstateSummaryScreen({super.key});

  @override
  State<InterstateSummaryScreen> createState() =>
      _InterstateSummaryScreenState();
}

class _InterstateSummaryScreenState extends State<InterstateSummaryScreen> {
  static const _primaryBlue = Color(0xFF1555A2);
  static const _accentOrange = Color(0xFFFF7200);

  double _serviceFeeRate = 0.0; // Default to 0% if fetch fails
  bool _isLoadingFee = true;

  @override
  void initState() {
    super.initState();
    _fetchSettings();
  }

  Future<void> _fetchSettings() async {
    try {
      final res = await ApiService().getSettings();
      if (res.data['success'] == true) {
        final fee = res.data['settings']?['service_fee'];
        if (fee != null) {
          setState(() {
            _serviceFeeRate = double.tryParse(fee.toString()) ?? 0.0;
          });
        }
      }
    } catch (e) {
      debugPrint('Failed to load settings: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingFee = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {};
    final schedule = args['schedule'] as Map<String, dynamic>? ?? {};
    final selectedSeats = List<int>.from(args['selected_seats'] as List? ?? []);
    final baseTotal = (args['total'] as num?)?.toDouble() ?? 0.0;

    final route = schedule['route'] as Map<String, dynamic>? ?? {};
    final company = route['company'] as Map<String, dynamic>? ?? {};
    final companyName = company['name'] ?? 'Bus Company';
    final type = route['bus_type'] ?? 'Standard';
    final dep = DateFormatter.formatTime(
      schedule['departure_time']?.toString(),
    );
    final arr = DateFormatter.formatTime(schedule['arrival_time']?.toString());
    final duration = schedule['duration_str'] ?? 'N/A';
    final origin = route['origin'] ?? 'N/A';
    final dest = route['destination'] ?? 'N/A';
    final date = DateFormatter.formatDate(
      schedule['departure_date']?.toString(),
    );

    final passengerName = args['passenger_name'] ?? 'Passenger';

    final seatCount = selectedSeats.length;

    // The admin setting 'service_fee' is treated as a percentage
    final calculatedServiceFee = baseTotal * (_serviceFeeRate / 100);
    final finalTotal = baseTotal + calculatedServiceFee;

    // Update args to pass the new total to the payment screen
    final paymentArgs = Map<String, dynamic>.from(args);
    paymentArgs['total'] = finalTotal;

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
        title: Text(
          'Booking Summary',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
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
                    // Trip Details Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            companyName,
                            style: GoogleFonts.plusJakartaSans(
                              color: _primaryBlue,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            type,
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.grey.shade500,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Route timeline
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dep,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: _primaryBlue,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    origin,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.grey.shade500,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Text(
                                    duration,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.grey.shade400,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Container(
                                        width: 20,
                                        height: 1,
                                        color: _accentOrange,
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.language,
                                        color: _accentOrange,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 4),
                                      Container(
                                        width: 20,
                                        height: 1,
                                        color: _accentOrange,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    arr,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: _primaryBlue,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    dest,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.grey.shade500,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),
                          const Divider(color: Color(0xFFF0F0F0)),
                          const SizedBox(height: 16),

                          // Info rows
                          _infoRow('Date', date),
                          const SizedBox(height: 16),
                          _infoRow('Seats', selectedSeats.join(', ')),
                          const SizedBox(height: 16),
                          _infoRow(
                            'Passengers',
                            '$seatCount person${seatCount != 1 ? 's' : ''}',
                          ),
                          const SizedBox(height: 16),
                          _infoRow(
                            'Passenger Names',
                            passengerName,
                            isLast: true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Fare Breakdown Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Fare Breakdown',
                                style: GoogleFonts.plusJakartaSans(
                                  color: _primaryBlue,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (!_isLoadingFee)
                                Text(
                                  '₦${CurrencyFormatter.format(num.tryParse(finalTotal.toString()) ?? 0)}',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: _accentOrange,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              else
                                const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Divider(color: Color(0xFFF0F0F0)),
                          const SizedBox(height: 16),
                          _fareRow(
                            'Ticket x $seatCount',
                            '₦${CurrencyFormatter.format(num.tryParse(baseTotal.toString()) ?? 0)}',
                          ),
                          const SizedBox(height: 16),
                          const Divider(color: Color(0xFFF0F0F0)),
                          const SizedBox(height: 16),
                          if (_isLoadingFee)
                            const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          else
                            _fareRow(
                              'Service fee (${_serviceFeeRate.toStringAsFixed(0)}%)',
                              '₦${CurrencyFormatter.format(num.tryParse(calculatedServiceFee.toString()) ?? 0)}',
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Free cancellation notice
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            color: Colors.green,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Free cancellation up to 24 hours before departure',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.green.shade800,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom CTA
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
              child: InkWell(
                onTap: _isLoadingFee
                    ? null
                    : () {
                        Navigator.pushNamed(
                          context,
                          '/interstate-payment',
                          arguments: paymentArgs,
                        );
                      },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color: _isLoadingFee
                        ? _primaryBlue.withAlpha(128)
                        : _accentOrange,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isLoadingFee
                            ? 'Calculating...'
                            : 'Pay ₦${CurrencyFormatter.format(num.tryParse(finalTotal.toString()) ?? 0)}',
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
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool isLast = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            color: Colors.grey.shade500,
            fontSize: 14,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.plusJakartaSans(
              color: _primaryBlue,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _fareRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            color: Colors.grey.shade500,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            color: _primaryBlue,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

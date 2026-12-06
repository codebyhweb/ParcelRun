import 'package:flutter/material.dart';
import '../widgets/message_service.dart';
import 'package:google_fonts/google_fonts.dart';

class PassengerForm {
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();

  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
  }
}

class InterstateCheckoutScreen extends StatefulWidget {
  const InterstateCheckoutScreen({super.key});

  @override
  State<InterstateCheckoutScreen> createState() =>
      _InterstateCheckoutScreenState();
}

class _InterstateCheckoutScreenState extends State<InterstateCheckoutScreen> {
  final List<PassengerForm> _passengers = [];
  final _specialCtrl = TextEditingController();
  bool _initialized = false;

  static const _primaryBlue = Color(0xFF1555A2);
  static const _accentOrange = Color(0xFFFF7200);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
          {};
      final selectedSeats = List<int>.from(
        args['selected_seats'] as List? ?? [],
      );
      final seatCount = selectedSeats.isEmpty ? 1 : selectedSeats.length;

      for (int i = 0; i < seatCount; i++) {
        _passengers.add(PassengerForm());
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    for (var p in _passengers) {
      p.dispose();
    }
    _specialCtrl.dispose();
    super.dispose();
  }

  void _handleBooking(
    Map<String, dynamic> schedule,
    List<int> selectedSeats,
    double total,
  ) {
    // Validate all passenger names
    for (int i = 0; i < _passengers.length; i++) {
      if (_passengers[i].nameCtrl.text.isEmpty) {
        _showError('Please enter Full Name for Passenger ${i + 1}');
        return;
      }
      if (_passengers[i].phoneCtrl.text.isEmpty) {
        _showError('Please enter Phone Number for Passenger ${i + 1}');
        return;
      }
    }

    final names = _passengers.map((e) => e.nameCtrl.text.trim()).join(', ');
    final emails = _passengers.map((e) => e.emailCtrl.text.trim()).join(', ');
    final phones = _passengers.map((e) => e.phoneCtrl.text.trim()).join(', ');

    Navigator.pushNamed(
      context,
      '/interstate-summary',
      arguments: {
        'schedule': schedule,
        'selected_seats': selectedSeats,
        'total': total,
        'passenger_name': names,
        'passenger_email': emails,
        'passenger_id': phones,
        'special_reqs': _specialCtrl.text.trim(),
      },
    );
  }

  void _showError(String msg) {
    MessageService.error(context, msg);
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {};
    final schedule = args['schedule'] as Map<String, dynamic>? ?? {};
    final selectedSeats = List<int>.from(args['selected_seats'] as List? ?? []);
    final total = (args['total'] as num?)?.toDouble() ?? 0.0;
    final seatCount = _passengers.length;

    return Scaffold(
      backgroundColor: _primaryBlue,
      body: Column(
        children: [
          // Blue Header
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(25),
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Passenger Details',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$seatCount passenger${seatCount != 1 ? 's' : ''}',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // White Form Body
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(color: Colors.white),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  // List of passenger forms
                  ...List.generate(_passengers.length, (index) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 24),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Passenger ${index + 1}',
                                style: GoogleFonts.plusJakartaSans(
                                  color: _primaryBlue,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (index == 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F0FE),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'Primary',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: _primaryBlue,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          _inputField(
                            label: 'FULL NAME',
                            ctrl: _passengers[index].nameCtrl,
                            hint: 'Enter Full Name',
                          ),
                          const SizedBox(height: 16),
                          _inputField(
                            label: 'EMAIL (OPTIONAL)',
                            ctrl: _passengers[index].emailCtrl,
                            hint: 'your@email.com',
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 16),
                          _inputField(
                            label: 'PHONE NUMBER',
                            ctrl: _passengers[index].phoneCtrl,
                            hint: 'Enter phone number',
                            keyboardType: TextInputType.phone,
                          ),
                        ],
                      ),
                    );
                  }),

                  // Special Requirements
                  _inputField(
                    label: 'SPECIAL REQUIREMENTS (OPTIONAL)',
                    ctrl: _specialCtrl,
                    hint: 'Wheelchair access, dietary needs, etc.',
                    maxLines: 4,
                  ),

                  const SizedBox(height: 24),

                  // Security Notice
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.shield_outlined,
                          color: _primaryBlue,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Your personal data is encrypted and only shared with the bus operator for booking purposes.',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 80), // Padding for bottom sheet
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom Button
      bottomSheet: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
        child: InkWell(
          onTap: () => _handleBooking(schedule, selectedSeats, total),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              color: _accentOrange,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Continue to Summary',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField({
    required String label,
    required TextEditingController ctrl,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            color: const Color(0xFF7B9CC5), // Muted blue grey
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8FBFF), // Light blue background
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFD4E3F5),
            ), // Soft blue border
          ),
          child: TextField(
            controller: ctrl,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: GoogleFonts.plusJakartaSans(
              color: _primaryBlue,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF7B9CC5),
                fontSize: 14,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

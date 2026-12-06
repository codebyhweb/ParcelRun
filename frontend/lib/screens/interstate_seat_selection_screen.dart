import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class InterstateSeatSelectionScreen extends StatefulWidget {
  const InterstateSeatSelectionScreen({super.key});

  @override
  State<InterstateSeatSelectionScreen> createState() =>
      _InterstateSeatSelectionScreenState();
}

class _InterstateSeatSelectionScreenState
    extends State<InterstateSeatSelectionScreen>
    with TickerProviderStateMixin {
  Map<String, dynamic>? _schedule;
  List<int> _bookedSeats = [];
  final List<int> _selectedSeats = [];

  late AnimationController _seatAnimCtrl;
  late AnimationController _pulseCtrl;

  static const _bg = Colors.white;
  static const _accent = Color(0xFF0A4196);
  static const _coral = Color(0xFFFF6400);
  static const _taken = Color(0xFFE5E7EB);
  static const _available = Colors.white;
  static const _textMuted = Colors.black54;

  // 10 rows × 4 columns: A B [aisle] C D
  List<List<int>> get _layout {
    return List.generate(10, (r) {
      final base = r * 4;
      return [base + 1, base + 2, -1, base + 3, base + 4];
    });
  }

  @override
  void initState() {
    super.initState();
    _seatAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_schedule == null) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        // The schedule data might be at the top level or nested under 'schedule' key
        _schedule = (args['schedule'] is Map)
            ? Map<String, dynamic>.from(args['schedule'])
            : args;
        final booked = _schedule!['booked_seat_numbers'];
        if (booked is List) {
          _bookedSeats = List<int>.from(
            booked.map((s) => int.tryParse(s.toString()) ?? 0),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _seatAnimCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _toggleSeat(int num) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedSeats.contains(num)) {
        _selectedSeats.remove(num);
      } else {
        _selectedSeats.add(num);
      }
    });
  }

  double get _totalPrice {
    final pricePerSeat = ((_schedule?['price'] as num?)?.toDouble() ?? 25000.0);
    return _selectedSeats.length * pricePerSeat;
  }

  @override
  Widget build(BuildContext context) {
    final route = (_schedule?['route'] as Map<String, dynamic>?) ?? {};
    final company = (route['company'] as Map<String, dynamic>?) ?? {};
    final companyName = company['name'] ?? '';
    final dep = _schedule?['departure_time'] ?? '';
    final arr = _schedule?['arrival_time'] ?? '';
    final count = _selectedSeats.length;

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          // Background accent orb
          Positioned(
            top: 40,
            right: -60,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [_accent.withAlpha(30), Colors.transparent],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Select Seats',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$companyName • $dep – $arr',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: _textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Legend
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _legendItem(
                        color: _available,
                        border: Colors.white.withAlpha(40),
                        label: 'Available',
                      ),
                      const SizedBox(width: 24),
                      _legendItem(color: _accent, label: 'Selected'),
                      const SizedBox(width: 24),
                      _legendItem(
                        color: _taken,
                        border: Colors.white10,
                        label: 'Taken',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Bus Map
                Expanded(
                  child: ScaleTransition(
                    scale: CurvedAnimation(
                      parent: _seatAnimCtrl,
                      curve: Curves.easeOutBack,
                    ),
                    child: FadeTransition(
                      opacity: _seatAnimCtrl,
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(24, 0, 24, 110),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(4),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              // Driver Area
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(6),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.white10),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.airline_seat_recline_extra_rounded,
                                      color: _textMuted,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'DRIVER',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: _textMuted,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Col Labels
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Row(
                                  children: [
                                    const SizedBox(
                                      width: 20,
                                    ), // row num spacing
                                    _colLabel('A'),
                                    _colLabel('B'),
                                    const SizedBox(width: 32), // aisle
                                    _colLabel('C'),
                                    _colLabel('D'),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),

                              // Seat Rows
                              ...List.generate(_layout.length, (rowIdx) {
                                final row = _layout[rowIdx];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        child: Text(
                                          '${rowIdx + 1}',
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 10,
                                            color: _textMuted,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Row(
                                          children: row.map((seatNum) {
                                            if (seatNum == -1) {
                                              return const SizedBox(width: 24);
                                            }
                                            final booked = _bookedSeats
                                                .contains(seatNum);
                                            final selected = _selectedSeats
                                                .contains(seatNum);
                                            return Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 4,
                                                    ),
                                                child: _buildSeat(
                                                  seatNum,
                                                  booked,
                                                  selected,
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: Color(0xFFE5E7EB))),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(80),
              blurRadius: 30,
              offset: const Offset(0, -10),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    count == 0
                        ? 'No seats selected'
                        : '$count seat${count > 1 ? 's' : ''} selected',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: count > 0 ? Colors.white : _textMuted,
                    ),
                  ),
                  if (count > 0)
                    Text(
                      '₦${_totalPrice.toStringAsFixed(0)}',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                        color: _coral,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            GestureDetector(
              onTap: count == 0
                  ? null
                  : () {
                      Navigator.pushNamed(
                        context,
                        '/interstate-checkout',
                        arguments: {
                          'schedule': _schedule,
                          'selected_seats': _selectedSeats,
                          'total': _totalPrice,
                        },
                      );
                    },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  gradient: count > 0
                      ? const LinearGradient(
                          colors: [_accent, Color(0xFF1565C0)],
                        )
                      : null,
                  color: count == 0 ? Colors.white.withAlpha(10) : null,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: count > 0
                      ? [
                          BoxShadow(
                            color: _accent.withAlpha(60),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : [],
                ),
                child: Text(
                  'Continue →',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    color: count > 0 ? Colors.white : Colors.white30,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeat(int seatNum, bool booked, bool selected) {
    Color bgColor;
    Color textColor;

    if (booked) {
      bgColor = _taken;
      textColor = _textMuted;
    } else if (selected) {
      bgColor = _accent;
      textColor = Colors.white;
    } else {
      bgColor = _available;
      textColor = Colors.white70;
    }

    return GestureDetector(
      onTap: booked ? null : () => _toggleSeat(seatNum),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 40,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: booked
                ? Colors.white.withAlpha(25)
                : (selected ? _accent : Colors.white.withAlpha(40)),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: _accent.withAlpha(80),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: booked
              ? Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: Colors.white.withAlpha(30),
                )
              : Text(
                  '$seatNum',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _colLabel(String label) {
    return Expanded(
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: _textMuted,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _legendItem({
    required Color color,
    required String label,
    Color? border,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: border ?? color),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

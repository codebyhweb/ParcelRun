import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend/utils/currency_formatter.dart';
import '../services/api_service.dart';

class InterstateScheduleScreen extends StatefulWidget {
  const InterstateScheduleScreen({super.key});

  @override
  State<InterstateScheduleScreen> createState() =>
      _InterstateScheduleScreenState();
}

class _InterstateScheduleScreenState extends State<InterstateScheduleScreen> {
  final _apiService = ApiService();
  List<Map<String, dynamic>> _schedules = [];
  bool _isLoading = true;
  int _selectedIndex = -1;
  Map<String, dynamic>? _args;

  static const _primaryBlue = Color(0xFF1555A2);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_args == null) {
      _args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      _fetchSchedules();
    }
  }

  Future<void> _fetchSchedules() async {
    if (_args == null) return;
    setState(() => _isLoading = true);

    try {
      final company = _args!['company'] as Map<String, dynamic>? ?? {};
      final companyId = int.tryParse(company['id']?.toString() ?? '0') ?? 0;

      final res = await _apiService.searchInterstateRoutes(
        _args!['origin'],
        _args!['destination'],
        _args!['date'],
      );

      if (mounted) {
        final List<dynamic> rawSchedules = res.data['schedules'] ?? [];

        // Filter schedules belonging to the selected company
        final filtered = rawSchedules
            .where((s) {
              final route = s['route'] as Map<String, dynamic>? ?? {};
              final comp = route['company'] as Map<String, dynamic>? ?? {};
              final cId = int.tryParse(comp['id']?.toString() ?? '0') ?? 0;
              return cId == companyId;
            })
            .map((s) => Map<String, dynamic>.from(s))
            .toList();

        setState(() {
          _schedules = filtered;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  bool _isPastDeparture(String date, String time) {
    try {
      final now = DateTime.now();
      final dateParts = date.split('-');
      final timeParts = time.split(':');
      if (dateParts.length != 3 || timeParts.length < 2) return false;
      final departure = DateTime(
        int.tryParse(dateParts[0]) ?? now.year,
        int.tryParse(dateParts[1]) ?? now.month,
        int.tryParse(dateParts[2]) ?? now.day,
        int.tryParse(timeParts[0]) ?? 0,
        int.tryParse(timeParts[1]) ?? 0,
      );
      return departure.isBefore(now);
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = _args ?? {};
    final company = args['company'] as Map<String, dynamic>? ?? {};
    final companyName = company['name'] ?? 'Bus Company';
    final rating = double.tryParse(company['rating']?.toString() ?? '0') ?? 0.0;
    final origin = args['origin']?.toString().split(',').first ?? '';
    final destination = args['destination']?.toString().split(',').first ?? '';
    final date = args['date'] ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.only(
              top: 60,
              left: 24,
              right: 24,
              bottom: 20,
            ),
            color: _primaryBlue,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            companyName,
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Text(
                                origin,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4),
                                child: Icon(
                                  Icons.arrow_forward,
                                  color: Colors.white38,
                                  size: 12,
                                ),
                              ),
                              Text(
                                destination,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (rating > 0) ...[
                                Icon(
                                  Icons.star_rounded,
                                  size: 14,
                                  color: Colors.amber.shade400,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  rating.toStringAsFixed(1),
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.amber.shade200,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Section label
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'AVAILABLE DEPARTURES',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.grey.shade500,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  '${_schedules.length} slot${_schedules.length == 1 ? '' : 's'}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: _primaryBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          // Schedule list
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: _primaryBlue),
                  )
                : _schedules.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.schedule_outlined,
                            size: 64,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No schedules available for this date',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              color: Colors.grey,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 4,
                    ),
                    itemCount: _schedules.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final s = _schedules[i];
                      final route = s['route'] as Map<String, dynamic>? ?? {};
                      final depTime =
                          s['departure_time']?.toString() ?? '00:00';
                      final arrTime = s['arrival_time']?.toString() ?? '00:00';
                      final duration = s['duration_str']?.toString() ?? '';
                      final busType = route['bus_type']?.toString() ?? 'Bus';
                      final price =
                          double.tryParse(route['price']?.toString() ?? '0') ??
                          0.0;
                      final availableSeats =
                          int.tryParse(
                            s['available_seats']?.toString() ?? '0',
                          ) ??
                          0;
                      final timeOfDay = s['time_of_day']?.toString() ?? '';
                      final isPast = _isPastDeparture(date, depTime);
                      final isSelected = _selectedIndex == i;

                      return _ScheduleCard(
                        departureTime: depTime,
                        arrivalTime: arrTime,
                        duration: duration,
                        busType: busType,
                        price: price,
                        availableSeats: availableSeats,
                        timeOfDay: timeOfDay,
                        isPast: isPast,
                        isSelected: isSelected,
                        onTap: isPast
                            ? null
                            : () => setState(() => _selectedIndex = i),
                      );
                    },
                  ),
          ),

          // CTA
          if (!_isLoading && _schedules.isNotEmpty)
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(10),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _selectedIndex >= 0
                      ? () {
                          final selectedSchedule = _schedules[_selectedIndex];
                          Navigator.pushNamed(
                            context,
                            '/interstate-seat-selection',
                            arguments: {...args, 'schedule': selectedSchedule},
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryBlue,
                    disabledBackgroundColor: Colors.grey.shade300,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    _selectedIndex >= 0
                        ? 'Continue to Seat Selection'
                        : 'Select a Departure Time',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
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
}

class _ScheduleCard extends StatelessWidget {
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final String busType;
  final double price;
  final int availableSeats;
  final String timeOfDay;
  final bool isPast;
  final bool isSelected;
  final VoidCallback? onTap;

  const _ScheduleCard({
    required this.departureTime,
    required this.arrivalTime,
    this.duration = '',
    required this.busType,
    required this.price,
    required this.availableSeats,
    this.timeOfDay = '',
    required this.isPast,
    required this.isSelected,
    this.onTap,
  });

  static const _primaryBlue = Color(0xFF1555A2);
  static const _accentOrange = Color(0xFFFF7200);
  static const _grey = Color(0xFF9CA3AF);

  IconData _timeIcon() {
    final t = timeOfDay.toLowerCase();
    if (t.contains('morning')) return Icons.wb_sunny;
    if (t.contains('afternoon')) return Icons.wb_cloudy;
    if (t.contains('night')) return Icons.nightlight_round;
    return Icons.access_time;
  }

  @override
  Widget build(BuildContext context) {
    final opacity = isPast ? 0.45 : 1.0;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected ? _primaryBlue.withAlpha(12) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? _primaryBlue
                : isPast
                ? Colors.grey.shade200
                : Colors.grey.shade200,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: _primaryBlue.withAlpha(30),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withAlpha(4),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Opacity(
          opacity: opacity,
          child: Row(
            children: [
              // Time icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: isPast
                      ? Colors.grey.shade100
                      : isSelected
                      ? _primaryBlue.withAlpha(20)
                      : _primaryBlue.withAlpha(10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _timeIcon(),
                  color: isPast ? _grey : _primaryBlue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Departure → Arrival times
                    Row(
                      children: [
                        Text(
                          _formatTime(departureTime),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: isPast ? _grey : const Color(0xFF1F2937),
                          ),
                        ),
                        if (duration.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              duration,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: Colors.grey.shade500,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        Text(
                          _formatTime(arrivalTime),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: isPast ? _grey : const Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          busType,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                        if (availableSeats > 0 && !isPast) ...[
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.withAlpha(15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$availableSeats seats left',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF16A34A),
                              ),
                            ),
                          ),
                        ],
                        if (isPast) ...[
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Departed',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Price
              Text(
                '₦${CurrencyFormatter.format(price)}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isPast ? _grey : _accentOrange,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(String time) {
    try {
      final parts = time.split(':');
      if (parts.length < 2) return time;
      final h = int.tryParse(parts[0]) ?? 0;
      final m = parts[1];
      final ampm = h >= 12 ? 'PM' : 'AM';
      final h12 = h == 0 ? 12 : (h > 12 ? h - 12 : h);
      return '$h12:$m $ampm';
    } catch (_) {
      return time;
    }
  }
}

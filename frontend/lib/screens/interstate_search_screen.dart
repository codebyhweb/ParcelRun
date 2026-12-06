import 'package:flutter/material.dart';
import '../widgets/message_service.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class InterstateSearchScreen extends StatefulWidget {
  const InterstateSearchScreen({super.key});

  @override
  State<InterstateSearchScreen> createState() => _InterstateSearchScreenState();
}

class _InterstateSearchScreenState extends State<InterstateSearchScreen> {
  final _fromCtrl = TextEditingController(text: 'Lagos');
  final _toCtrl = TextEditingController(text: 'FCT');
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  int _passengers = 1;

  List<dynamic> _states = [];

  Map<String, dynamic>? _upcomingTrip;
  bool _isLoadingTrip = true;

  static const _primaryBlue = Color(0xFF1555A2);
  static const _accentOrange = Color(0xFFFF7200);

  @override
  void initState() {
    super.initState();
    _fetchStates();
    _fetchUpcomingTrip();
  }

  @override
  void dispose() {
    _fromCtrl.dispose();
    _toCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchStates() async {
    try {
      final res = await ApiService().getStates();
      if (res.data['success']) {
        if (mounted) {
          setState(() {
            _states = res.data['data'];
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching states: $e');
    }
  }

  Future<void> _fetchUpcomingTrip() async {
    try {
      final res = await ApiService().getInterstateBookings();
      if (res.data['success']) {
        final List<dynamic> bookings = res.data['bookings'] ?? [];
        if (bookings.isNotEmpty) {
          if (mounted) {
            setState(() {
              _upcomingTrip = bookings[0];
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching trip: $e');
    } finally {
      if (mounted) setState(() => _isLoadingTrip = false);
    }
  }

  void _openLocationPicker(bool isOrigin) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _LocationPickerModal(
        states: _states,
        onSelect: (val) {
          setState(() {
            if (isOrigin) {
              _fromCtrl.text = val;
            } else {
              _toCtrl.text = val;
            }
          });
        },
      ),
    );
  }

  void _searchBuses() {
    if (_fromCtrl.text.isEmpty || _toCtrl.text.isEmpty) {
      MessageService.error(context, 'Please select origin and destination');
      return;
    }
    Navigator.pushNamed(
      context,
      '/interstate-companies',
      arguments: {
        'origin': _fromCtrl.text,
        'destination': _toCtrl.text,
        'date':
            "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}",
        'passengers': _passengers,
      },
    );
  }

  String _getWeekday(int wd) {
    const w = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return w[wd - 1];
  }

  void _swapLocations() {
    setState(() {
      final tmp = _fromCtrl.text;
      _fromCtrl.text = _toCtrl.text;
      _toCtrl.text = tmp;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with Location Inputs embedded
            Container(
              padding: const EdgeInsets.only(
                top: 60,
                left: 24,
                right: 24,
                bottom: 24,
              ),
              decoration: const BoxDecoration(color: _primaryBlue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'INTERSTATE',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                'Travel Hub',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text('🚌', style: TextStyle(fontSize: 24)),
                            ],
                          ),
                        ],
                      ),
                      InkWell(
                        onTap: () =>
                            Navigator.pushNamed(context, '/interstate-trips'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(50),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.confirmation_number_outlined,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'My Trips',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Location Search embedded inside header
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.centerRight,
                    children: [
                      Column(
                        children: [
                          _headerLocationField(
                            'FROM',
                            _fromCtrl,
                            true,
                            Icons.radio_button_unchecked,
                            Colors.white,
                          ),
                          const SizedBox(height: 8),
                          _headerLocationField(
                            'TO',
                            _toCtrl,
                            false,
                            Icons.location_on_outlined,
                            _accentOrange,
                            hint: 'Select destination',
                          ),
                        ],
                      ),
                      Positioned(
                        right: 24,
                        child: InkWell(
                          onTap: _swapLocations,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: _accentOrange,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_downward,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Body Content (No big white card)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionLabel('TRAVEL DATE'),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 80,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 14,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final d = DateTime.now().add(Duration(days: index));
                        final isSelected =
                            d.day == _selectedDate.day &&
                            d.month == _selectedDate.month;
                        return InkWell(
                          onTap: () => setState(() => _selectedDate = d),
                          child: Container(
                            width: 60,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.blue.shade50
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? _primaryBlue
                                    : Colors.grey.shade300,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  index == 0 ? 'TODAY' : _getWeekday(d.weekday),
                                  style: GoogleFonts.plusJakartaSans(
                                    color: isSelected
                                        ? _primaryBlue
                                        : Colors.grey,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${d.day}',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: isSelected
                                        ? _primaryBlue
                                        : Colors.black87,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                  _sectionLabel('PASSENGERS'),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.people_alt_outlined,
                          color: _primaryBlue,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '$_passengers Passenger${_passengers > 1 ? 's' : ''}',
                          style: GoogleFonts.plusJakartaSans(
                            color: _primaryBlue,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () {
                            if (_passengers > 1) setState(() => _passengers--);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: _primaryBlue),
                            ),
                            child: const Icon(
                              Icons.remove,
                              color: _primaryBlue,
                              size: 20,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            '$_passengers',
                            style: GoogleFonts.plusJakartaSans(
                              color: _primaryBlue,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            if (_passengers < 10) setState(() => _passengers++);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: _primaryBlue,
                            ),
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  InkWell(
                    onTap: _searchBuses,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB084),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.search,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Search Available Buses',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Upcoming Trip Section
            if (_isLoadingTrip)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                  child: CircularProgressIndicator(color: _primaryBlue),
                ),
              )
            else if (_upcomingTrip != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'UPCOMING TRIP',
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF9CA3AF),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/interstate-ticket',
                          arguments: {'trip': _upcomingTrip!},
                        );
                      },
                      child: _realUpcomingTripCard(_upcomingTrip!),
                    ),
                  ],
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'UPCOMING TRIP',
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF9CA3AF),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Center(
                        child: Text(
                          'No upcoming trips found.',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _headerLocationField(
    String label,
    TextEditingController ctrl,
    bool isOrigin,
    IconData icon,
    Color iconColor, {
    String? hint,
  }) {
    return GestureDetector(
      onTap: () => _openLocationPicker(isOrigin),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(25),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 18),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white.withAlpha(150),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ctrl.text.isEmpty ? (hint ?? '') : ctrl.text,
                    style: GoogleFonts.plusJakartaSans(
                      color: ctrl.text.isEmpty
                          ? Colors.white.withAlpha(150)
                          : Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down,
              color: Colors.white.withAlpha(150),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.plusJakartaSans(
        color: Colors.grey.shade500,
        fontSize: 10,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.0,
      ),
    );
  }

  Widget _realUpcomingTripCard(Map<String, dynamic> trip) {
    final schedule = trip['schedule'] ?? {};
    final route = schedule['route'] ?? {};
    final origin = route['origin'] ?? 'Unknown';
    final destination = route['destination'] ?? 'Unknown';
    final date = schedule['departure_date'] ?? 'No Date';
    final time = schedule['departure_time'] ?? '00:00';

    List<dynamic> seats = [];
    if (trip['seat_numbers'] != null) {
      if (trip['seat_numbers'] is List) {
        seats = trip['seat_numbers'];
      } else if (trip['seat_numbers'] is String) {
        seats = [trip['seat_numbers']];
      }
    }

    final seatsStr = seats.isNotEmpty ? seats.join(', ') : 'N/A';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _accentOrange),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                origin.split(',')[0],
                style: GoogleFonts.plusJakartaSans(
                  color: _primaryBlue,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  Icons.arrow_forward,
                  color: _accentOrange,
                  size: 16,
                ),
              ),
              Text(
                destination.split(',')[0],
                style: GoogleFonts.plusJakartaSans(
                  color: _primaryBlue,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _accentOrange,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'CONFIRMED',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                color: Colors.grey,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                date,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 12),
              const Icon(
                Icons.access_time_rounded,
                color: Colors.grey,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                time,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.chair_alt, color: Colors.grey, size: 14),
              const SizedBox(width: 4),
              Text(
                'Seat $seatsStr',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LocationPickerModal extends StatefulWidget {
  final List<dynamic> states;
  final Function(String) onSelect;

  const _LocationPickerModal({required this.states, required this.onSelect});

  @override
  State<_LocationPickerModal> createState() => _LocationPickerModalState();
}

class _LocationPickerModalState extends State<_LocationPickerModal> {
  final _searchCtrl = TextEditingController();
  List<dynamic> _filtered = [];

  static const _primaryBlue = Color(0xFF1555A2);

  @override
  void initState() {
    super.initState();
    _filtered = widget.states;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _filter(String query) {
    if (query.isEmpty) {
      setState(() => _filtered = widget.states);
      return;
    }
    setState(() {
      _filtered = widget.states.where((s) {
        final name = s['name']?.toString().toLowerCase() ?? '';
        return name.contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: _primaryBlue,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(100),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  'Select Location',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: _filter,
                    decoration: InputDecoration(
                      icon: const Icon(Icons.search, color: Colors.grey),
                      hintText: 'Search state...',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: Colors.grey,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _filtered.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final stateName = _filtered[i]['name'] ?? 'Unknown';
                return ListTile(
                  leading: const Icon(
                    Icons.location_on_outlined,
                    color: _primaryBlue,
                  ),
                  title: Text(
                    stateName,
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    widget.onSelect(stateName);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

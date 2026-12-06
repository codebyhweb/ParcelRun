import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'package:frontend/utils/date_formatter.dart';

class InterstateTripsScreen extends StatefulWidget {
  const InterstateTripsScreen({super.key});

  @override
  State<InterstateTripsScreen> createState() => _InterstateTripsScreenState();
}

class _InterstateTripsScreenState extends State<InterstateTripsScreen> {
  final _apiService = ApiService();
  bool _isLoading = true;
  List<dynamic> _upcomingTrips = [];
  List<dynamic> _pastTrips = [];
  List<dynamic> _cancelledTrips = [];

  static const _primaryBlue = Color(0xFF1555A2);
  static const _accentOrange = Color(0xFFFF7200);

  @override
  void initState() {
    super.initState();
    _fetchTrips();
  }

  Future<void> _fetchTrips() async {
    try {
      final res = await _apiService.getInterstateBookings();
      if (res.data['success']) {
        final List<dynamic> bookings = res.data['bookings'] ?? [];
        final now = DateTime.now();

        List<dynamic> up = [];
        List<dynamic> past = [];
        List<dynamic> canc = [];

        for (var b in bookings) {
          if (b['status'] == 'cancelled') {
            canc.add(b);
            continue;
          }

          final schedule = b['schedule'] ?? {};
          final dateStr = schedule['departure_date'];
          if (dateStr != null) {
            try {
              final tripDate = DateTime.parse(dateStr);
              if (tripDate.isBefore(DateTime(now.year, now.month, now.day))) {
                past.add(b);
              } else {
                up.add(b);
              }
            } catch (e) {
              up.add(b);
            }
          } else {
            up.add(b);
          }
        }

        if (mounted) {
          setState(() {
            _upcomingTrips = up;
            _pastTrips = past;
            _cancelledTrips = canc;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching trips: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          backgroundColor: _primaryBlue,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'My Trips',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          bottom: TabBar(
            indicatorColor: _accentOrange,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            labelStyle: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            tabs: const [
              Tab(text: 'Upcoming'),
              Tab(text: 'Past'),
              Tab(text: 'Cancelled'),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: _primaryBlue),
              )
            : TabBarView(
                children: [
                  _buildTripList(_upcomingTrips, 'No upcoming trips found'),
                  _buildTripList(_pastTrips, 'No past trips found'),
                  _buildTripList(_cancelledTrips, 'No cancelled trips found'),
                ],
              ),
      ),
    );
  }

  Widget _buildTripList(List<dynamic> trips, String emptyMessage) {
    if (trips.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.directions_bus_outlined,
              size: 60,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              style: GoogleFonts.plusJakartaSans(
                color: Colors.grey.shade500,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: trips.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final trip = trips[index];
        final schedule = trip['schedule'] ?? {};
        final route = schedule['route'] ?? {};
        final origin = route['origin'] ?? 'Unknown';
        final dest = route['destination'] ?? 'Unknown';
        final date = DateFormatter.formatDate(
          schedule['departure_date']?.toString(),
        );
        final time = DateFormatter.formatTime(
          schedule['departure_time']?.toString(),
        );
        final status = trip['status'] ?? 'confirmed';

        Color statusColor = Colors.green;
        if (status == 'cancelled') statusColor = Colors.red;

        return GestureDetector(
          onTap: () {
            Navigator.pushNamed(
              context,
              '/interstate-ticket',
              arguments: {'trip': trip},
            );
          },
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(5),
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
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Icon(
                        Icons.arrow_forward,
                        color: _accentOrange,
                        size: 16,
                      ),
                    ),
                    Text(
                      dest.split(',')[0],
                      style: GoogleFonts.plusJakartaSans(
                        color: _primaryBlue,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status.toString().toUpperCase(),
                        style: GoogleFonts.plusJakartaSans(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(color: Color(0xFFF0F0F0)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      color: Colors.grey,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      date,
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Icon(Icons.access_time, color: Colors.grey, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      time,
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'View Details',
                      style: GoogleFonts.plusJakartaSans(
                        color: _primaryBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right,
                      color: _primaryBlue,
                      size: 16,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

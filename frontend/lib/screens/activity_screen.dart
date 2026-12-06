import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';
import 'ride_tracking_screen.dart';
import 'ride_details_screen.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final _apiService = ApiService();
  List<dynamic> _allRides = [];
  bool _isLoading = true;
  int _selectedIndex = 0; // 0 = All, 1 = Completed, 2 = Cancelled

  @override
  void initState() {
    super.initState();
    _fetchRides();
  }

  Future<void> _fetchRides() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _apiService.getRideHistory('active'),
        _apiService.getRideHistory('history'),
        _apiService.getInterstateBookings(),
      ]);

      setState(() {
        final active = results[0].data['success'] ? results[0].data['rides'] ?? [] : [];
        final history = results[1].data['success'] ? results[1].data['rides'] ?? [] : [];
        final rawBookings = results[2].data['success'] ? results[2].data['bookings'] ?? [] : [];
        
        final formattedBookings = (rawBookings as List).map((b) {
          final schedule = b['bus_schedule'] ?? {};
          final route = schedule['route'] ?? {};
          final origin = route['origin_state']?['name'] ?? 'Interstate Origin';
          final dest = route['destination_state']?['name'] ?? 'Interstate Destination';
          
          return {
            'id': b['id'],
            'status': b['status'] == 'completed' ? 'completed' : 'pending',
            'fare': b['amount'] ?? 0,
            'created_at': b['created_at'],
            'service_type': 'Interstate Bus',
            'pickup_name': origin,
            'destination_name': dest,
            'is_interstate': true,
            'raw_booking': b,
          };
        }).toList();

        _allRides = [...active, ...history, ...formattedBookings];
      });
    } catch (e) {
      debugPrint('Error fetching rides: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<dynamic> get _filteredRides {
    if (_selectedIndex == 1) {
      return _allRides.where((r) => r['status'] == 'completed').toList();
    } else if (_selectedIndex == 2) {
      return _allRides.where((r) => r['status'] == 'cancelled').toList();
    }
    return _allRides;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 0, // Hide standard app bar, use custom header
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(25, 20, 25, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ride History',
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF0A4196),
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'All your past city rides',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.grey[400],
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            
            // Segmented Control
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(15),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    _buildSegment(0, 'All'),
                    _buildSegment(1, 'Completed'),
                    _buildSegment(2, 'Cancelled'),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Ride List
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Color(0xFF0A4196)),
                    )
                  : _buildRideList(_filteredRides),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegment(int index, String title) {
    final isSelected = _selectedIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedIndex = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF0A4196) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              color: isSelected ? Colors.white : Colors.blueGrey[300],
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRideList(List<dynamic> rides) {
    if (rides.isEmpty) {
      return Center(
        child: Text(
          'No rides found',
          style: GoogleFonts.plusJakartaSans(color: Colors.grey),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchRides,
      color: const Color(0xFF0A4196),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(25, 0, 25, 30),
        itemCount: rides.length,
        itemBuilder: (context, index) {
          final ride = rides[index];
          final status = ride['status'] ?? 'unknown';
          final isCompleted = status == 'completed';
          final isCancelled = status == 'cancelled';
          final isActive = !isCompleted && !isCancelled;
          
          final fare = num.tryParse(ride['fare']?.toString() ?? '0') ?? 0;
          final formattedFare = CurrencyFormatter.format(fare);
          
          final dateString = ride['created_at'] != null
              ? DateFormatter.formatDateTime(ride['created_at'].toString())
              : 'Unknown Date';
              
          final serviceType = (ride['service_type'] ?? 'Economy').toString();

          return GestureDetector(
            onTap: () {
              if (ride['is_interstate'] == true) {
                Navigator.pushNamed(
                  context, 
                  '/interstate-ticket',
                  arguments: {'trip': ride['raw_booking']},
                );
                return;
              }
              if (isActive) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RideTrackingScreen(rideId: ride['id'].toString()),
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RideDetailsScreen(ride: ride),
                  ),
                );
              }
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 15),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.withAlpha(40)),
              ),
              child: Column(
                children: [
                  // Top Row: Destination & Price
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFF0A4196),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                ride['destination_name'] ?? 'Unknown Destination',
                                style: GoogleFonts.plusJakartaSans(
                                  color: const Color(0xFF0A4196),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₦$formattedFare',
                        style: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFF0A4196),
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Middle Row: Pickup & Status Chip
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: Colors.orange,
                              size: 14,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                ride['pickup_name'] ?? 'Unknown Pickup',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isCompleted 
                              ? Colors.green.withAlpha(20) 
                              : isCancelled 
                                  ? Colors.red.withAlpha(20) 
                                  : const Color(0xFF0A4196).withAlpha(20),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status.toLowerCase(),
                          style: GoogleFonts.plusJakartaSans(
                            color: isCompleted 
                                ? Colors.green[600] 
                                : isCancelled 
                                    ? Colors.red[400] 
                                    : const Color(0xFF0A4196),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(height: 1, color: Colors.black12),
                  ),
                  
                  // Bottom Row: Date & Ride Type
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        dateString,
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.grey[400],
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          serviceType,
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF0A4196),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}


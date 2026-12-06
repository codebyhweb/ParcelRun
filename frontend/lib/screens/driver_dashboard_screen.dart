import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';
import '../services/call_service.dart';
import '../widgets/message_service.dart';
import 'driver_earnings_screen.dart';
import 'driver_trip_history_screen.dart';
import 'driver_trip_summary_screen.dart';
import 'chat_screen.dart';
import 'account_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DriverDashboardScreen extends StatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  State<DriverDashboardScreen> createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends State<DriverDashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  final _apiService = ApiService();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isOnline = false;
  Map<String, dynamic>? _activeRide;
  Timer? _pollingTimer;
  final LatLng _initialPosition = LatLng(6.5244, 3.3792);
  final TextEditingController _otpController = TextEditingController();
  int _currentTab = 0;

  String _earnings = "₦0";
  String _jobsCount = "0";
  LatLng? _driverPos;
  LatLng? _targetPos;
  List<LatLng> _polylinePoints = [];
  final MapController _mapController = MapController();
  bool _hasCentered = false;
  double _searchRadius = 3; // km

  /// Maps a radius in km to an appropriate map zoom level
  /// so the coverage circle is centered with visible padding around it.
  double _radiusZoomLevel(double radiusKm) {
    // Maintain same visual circle size regardless of radius
    // zoom = 13.0 - log2(radiusKm / 3)
    if (radiusKm <= 3) return 13.0;
    if (radiusKm <= 5) return 12.3;
    if (radiusKm <= 10) return 11.3;
    if (radiusKm <= 15) return 10.7;
    if (radiusKm <= 20) return 10.3;
    if (radiusKm <= 30) return 9.7;
    return 9.0;
  }

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _checkSavedStatus();
    _determineInitialPosition();
    CallService().startListening(context);
  }

  Future<void> _determineInitialPosition() async {
    try {
      Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (mounted) {
        setState(() {
          _driverPos = LatLng(pos.latitude, pos.longitude);
        });
        _mapController.move(_driverPos!, _radiusZoomLevel(_searchRadius));
        _hasCentered = true;
      }
    } catch (e) {
      debugPrint('Initial location error: $e');
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _pollingTimer?.cancel();
    _requestTimer?.cancel();
    super.dispose();
  }

  String? _driverName;
  String? _driverEmail;

  void _checkSavedStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final wasOnline = prefs.getBool('driver_online') ?? false;
    if (wasOnline && mounted) {
      setState(() => _isOnline = true);
    }
    _loadProfile();
    _startPolling();
  }

  Future<void> _loadProfile() async {
    try {
      final res = await _apiService.getUserProfile();
      if (res.data['success'] == true && mounted) {
        final user = res.data['user'] ?? res.data['data'] ?? {};
        setState(() {
          _driverName =
              user['name'] ??
              '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'.trim();
          _driverEmail = user['email'] ?? '';
          if (_driverName!.isEmpty) _driverName = 'Driver';
        });
      }
    } catch (_) {}
  }

  int _pollErrors = 0;

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollErrors = 0;
    _fetchDriverStats();
    _scheduleNextPoll();
  }

  void _scheduleNextPoll() {
    _pollingTimer?.cancel();
    // Backoff: 15s normal, up to 60s on repeated errors
    final delay = _pollErrors > 5
        ? const Duration(seconds: 60)
        : _pollErrors > 2
        ? const Duration(seconds: 30)
        : const Duration(seconds: 15);
    _pollingTimer = Timer(delay, () async {
      if (!mounted) return;
      if (_isOnline) {
        try {
          await _updateLocation();
          if (_activeRide == null) {
            await _checkForRequests();
            await _fetchDriverStats();
          } else {
            await _refreshRideStatus();
          }
          _pollErrors = 0;
        } catch (e) {
          debugPrint('Poll error: $e');
          _pollErrors++;
        }
      }
      if (mounted) _scheduleNextPoll();
    });
  }

  Future<void> _fetchDriverStats() async {
    try {
      final res = await _apiService.getDriverTripHistory('completed');
      if (res.data['success']) {
        final List rides = res.data['rides'];
        double total = 0;
        for (var r in rides) {
          total += double.tryParse(r['fare'].toString()) ?? 0;
        }
        setState(() {
          _earnings = "₦${total.toStringAsFixed(0)}";
          _jobsCount = rides.length.toString();
        });
      }
    } catch (e) {
      debugPrint('Stats error: $e');
    }
  }

  Future<void> _updateLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }

      if (permission == LocationPermission.deniedForever) return;

      Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
        ),
      );
      setState(() => _driverPos = LatLng(pos.latitude, pos.longitude));

      if (!_hasCentered && _driverPos != null) {
        _mapController.move(_driverPos!, _radiusZoomLevel(_searchRadius));
        _hasCentered = true;
      } else if (_isOnline && _driverPos != null) {
        _mapController.move(_driverPos!, _mapController.camera.zoom);
      }

      await _apiService.updateDriverLocation(pos.latitude, pos.longitude);
      debugPrint('Driver location synced: ${pos.latitude}, ${pos.longitude}');
    } catch (e) {
      debugPrint('Location update error: $e');
    }
  }

  Future<void> _checkForRequests() async {
    try {
      final res = await _apiService.getPendingRideRequest();
      if (res.data['success'] && res.data['ride'] != null) {
        if (mounted) {
          _showRequestModal(res.data['ride']);
        }
      }
    } catch (e) {
      debugPrint('Driver polling error: $e');
    }
  }

  Future<void> _fetchRoute() async {
    if (_driverPos == null || _targetPos == null) return;
    try {
      final res = await _apiService.getOSRMRoute(
        _driverPos!.latitude,
        _driverPos!.longitude,
        _targetPos!.latitude,
        _targetPos!.longitude,
      );
      if (res.data['routes'] != null && res.data['routes'].isNotEmpty) {
        final route = res.data['routes'][0];
        final geometry = route['geometry']['coordinates'];
        setState(() {
          _polylinePoints = geometry
              .map<LatLng>((c) => LatLng(c[1].toDouble(), c[0].toDouble()))
              .toList();
        });
      }
    } catch (e) {
      debugPrint('Route error: $e');
    }
  }

  Future<void> _refreshRideStatus() async {
    if (_activeRide == null) return;
    try {
      final res = await _apiService.getRideStatus(
        _activeRide!['id'].toString(),
      );
      if (res.data['success']) {
        final ride = res.data['ride'];
        if (ride != null) {
          final isPickup = ride['status'] == 'accepted';
          final lat = double.tryParse(
            (isPickup ? ride['pickup_latitude'] : ride['destination_latitude'])
                .toString(),
          );
          final lng = double.tryParse(
            (isPickup
                    ? ride['pickup_longitude']
                    : ride['destination_longitude'])
                .toString(),
          );
          setState(() {
            _activeRide = ride;
            if (lat != null && lng != null) {
              final newTarget = LatLng(lat, lng);
              if (_targetPos == null ||
                  _targetPos!.latitude != newTarget.latitude) {
                _targetPos = newTarget;
                _fetchRoute();
              }
            }
          });
          if (ride['status'] == 'completed') {
            setState(() {
              _activeRide = null;
              _targetPos = null;
              _polylinePoints = [];
            });
            if (mounted) {
              _showRatingDialog(ride);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Status update error: $e');
    }
  }

  Timer? _requestTimer;
  int _requestCountdown = 0;

  void _showRequestModal(Map<String, dynamic> ride) {
    _requestCountdown = 30;
    _requestTimer?.cancel();
    _requestTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _requestCountdown--;
      if (_requestCountdown <= 0 && mounted) {
        timer.cancel();
        Navigator.of(context).pop(); // Auto-decline
      }
    });

    final riderName = ride['rider'] != null
        ? '${ride['rider']['first_name'] ?? ''} ${ride['rider']['last_name'] ?? ''}'
              .trim()
        : 'A rider';
    final pickup = ride['pickup_address'] ?? ride['pickup_name'] ?? 'Unknown';
    final dest =
        ride['destination_address'] ?? ride['destination_name'] ?? 'Unknown';
    final fare = ride['offered_fare'] ?? ride['fare'] ?? '0';
    final dist = ride['distance'] != null
        ? '${double.parse(ride['distance'].toString()).toStringAsFixed(1)} km'
        : '';

    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          padding: const EdgeInsets.all(30),
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Countdown ring
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: CircularProgressIndicator(
                      value: _requestCountdown / 30,
                      strokeWidth: 4,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation(
                        Color(0xFF0A4196),
                      ),
                    ),
                  ),
                  Text(
                    '$_requestCountdown',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0A4196),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'New Ride Request!',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0A4196),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                riderName,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _requestRow(Icons.trip_origin, 'Pickup', pickup),
                    const SizedBox(height: 8),
                    _requestRow(Icons.location_on, 'Dest', dest),
                    if (dist.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _requestRow(Icons.straighten, 'Distance', dist),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A4196).withAlpha(10),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF0A4196).withAlpha(30),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Fare',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                    Text(
                      '₦$fare',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0A4196),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          _requestTimer?.cancel();
                          Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade200,
                          foregroundColor: Colors.black87,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Decline',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () async {
                          _requestTimer?.cancel();
                          try {
                            final res = await _apiService.acceptRide(
                              ride['id'].toString(),
                            );
                            if (res.data['success']) {
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              setState(() => _activeRide = res.data['ride']);
                            } else {
                              final msg =
                                  res.data['message'] ?? 'Accept failed';
                              if (ctx.mounted) {
                                MessageService.error(context, msg);
                              }
                            }
                          } catch (e) {
                            debugPrint('Accept error: $e');
                            if (ctx.mounted) {
                              MessageService.error(
                                context,
                                'Failed to accept ride. Please try again.',
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A4196),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Accept',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _requestRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade500),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  int _riderRating = 0;

  void _showRatingDialog(Map<String, dynamic> ride) {
    _riderRating = 0;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, size: 48, color: Color(0xFFFF6400)),
            const SizedBox(height: 16),
            Text(
              'Rate Your Rider',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'How was your experience?',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                return IconButton(
                  icon: Icon(
                    i < _riderRating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: const Color(0xFFFF6400),
                    size: 40,
                  ),
                  onPressed: () => setState(() => _riderRating = i + 1),
                );
              }),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _riderRating > 0
                    ? () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                DriverTripSummaryScreen(rideData: ride),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A4196),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Submit Rating',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleStatus(bool value) async {
    setState(() => _isOnline = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('driver_online', value);
    await _apiService.updateDriverStatus(value);
    _startPolling();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      drawer: _buildDrawer(),
      body: IndexedStack(
        index: _currentTab,
        children: [
          // Tab 0: Dashboard map view
          _buildDashboardView(),
          // Tab 1: Earnings
          const DriverEarningsScreen(),
          // Tab 2: Trip History
          const DriverTripHistoryScreen(),
          // Tab 3: Account
          const AccountScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 20,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: BottomNavigationBar(
              currentIndex: _currentTab,
              onTap: (i) => setState(() => _currentTab = i),
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              selectedItemColor: const Color(0xFF0A4196),
              unselectedItemColor: Colors.grey.shade400,
              selectedFontSize: 11,
              unselectedFontSize: 11,
              selectedLabelStyle: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
              ),
              unselectedLabelStyle: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w600,
              ),
              elevation: 0,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.monetization_on_outlined),
                  activeIcon: Icon(Icons.monetization_on_rounded),
                  label: 'Earnings',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.history_outlined),
                  activeIcon: Icon(Icons.history_rounded),
                  label: 'History',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  activeIcon: Icon(Icons.person_rounded),
                  label: 'Account',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardView() {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _driverPos ?? _initialPosition,
            initialZoom: _radiusZoomLevel(_searchRadius),
            minZoom: 3,
            maxZoom: 22,
          ),
          children: [
            TileLayer(
              urlTemplate:
                  'https://mt{s}.google.com/vt/lyrs=m&hl=en&gl=NG&x={x}&y={y}&z={z}',
              subdomains: const ['0', '1', '2', '3'],
              tileProvider: NetworkTileProvider(
                headers: {
                  'User-Agent':
                      'Mozilla/5.0 (iPhone; CPU iPhone OS 16_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.6 Mobile/15E148 Safari/604.1',
                  'Accept':
                      'image/webp,image/apng,image/svg+xml,image/*,*/*;q=0.8',
                },
              ),
              tileDisplay: const TileDisplay.fadeIn(),
              keepBuffer: 3,
              panBuffer: 1,
            ),
            if (_driverPos != null)
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: _driverPos!,
                    radius: _searchRadius * 1000,
                    useRadiusInMeter: true,
                    color: const Color(0xFF0A4196).withAlpha(30),
                    borderColor: const Color(0xFF0A4196).withAlpha(100),
                    borderStrokeWidth: 2.0,
                  ),
                ],
              ),
            if (_driverPos != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: _driverPos!,
                    child: _PulseMarker(controller: _pulseController),
                  ),
                ],
              ),
            if (_targetPos != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: _targetPos!,
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 45,
                    ),
                  ),
                ],
              ),
            if (_driverPos != null &&
                (_targetPos != null || _polylinePoints.isNotEmpty))
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: _polylinePoints.isNotEmpty
                        ? _polylinePoints
                        : (_targetPos != null
                              ? [_driverPos!, _targetPos!]
                              : []),
                    color: const Color(0xFF0A4196).withAlpha(150),
                    strokeWidth: 5,
                    borderStrokeWidth: 2,
                    borderColor: Colors.white70,
                  ),
                ],
              ),
          ],
        ),

        _buildDriverHeader(),
        if (_activeRide == null) _buildRadiusControl(),
        if (_activeRide != null)
          Positioned(bottom: 0, left: 0, right: 0, child: _activeRidePanel()),
        if (_activeRide == null)
          Positioned(bottom: 30, left: 20, right: 20, child: _statsRow()),
      ],
    );
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning 🌤️';
    if (hour < 17) return 'Good Afternoon ☀️';
    return 'Good Evening 🌙';
  }

  Widget _buildDriverHeader() {
    final firstName = _driverName ?? 'Driver';
    final initial = firstName.isNotEmpty ? firstName[0].toUpperCase() : 'D';

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 16,
          left: 20,
          right: 20,
          bottom: 20,
        ),
        decoration: const BoxDecoration(
          color: Color(0xFF0A4196),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _greeting,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        firstName,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Online toggle pill
                      GestureDetector(
                        onTap: () => _toggleStatus(!_isOnline),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _isOnline
                                ? Colors.green.withAlpha(40)
                                : Colors.white.withAlpha(25),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _isOnline
                                  ? Colors.green.withAlpha(100)
                                  : Colors.white.withAlpha(40),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: _isOnline
                                      ? Colors.greenAccent
                                      : Colors.white54,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _isOnline ? 'Online' : 'Offline',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _isOnline
                                      ? Colors.greenAccent
                                      : Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Menu button
                GestureDetector(
                  onTap: () => _scaffoldKey.currentState?.openDrawer(),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(25),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.menu,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadiusControl() {
    return Positioned(
      top: 180,
      right: 20,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${_searchRadius.toInt()} km',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0A4196),
                  ),
                ),
                Text(
                  'radius',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 9,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Column(
            children: [3, 5, 10, 15, 20].map((r) {
              final isActive = _searchRadius == r;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _searchRadius = r.toDouble();
                    if (_driverPos != null) {
                      _mapController.move(
                        _driverPos!,
                        _radiusZoomLevel(r.toDouble()),
                      );
                    }
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  width: 42,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isActive ? const Color(0xFF0A4196) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: const Color(0xFF0A4196).withAlpha(80),
                              blurRadius: 8,
                            ),
                          ]
                        : const [
                            BoxShadow(color: Colors.black12, blurRadius: 6),
                          ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$r',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isActive ? Colors.white : Colors.black54,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _activeRidePanel() {
    String status = _activeRide?['status'] ?? 'accepted';
    bool isHeadingToPickup = status == 'accepted';

    // Calculate distance & ETA
    final rideData = _activeRide;
    final targetLat = isHeadingToPickup
        ? (rideData?['pickup_latitude'])
        : (rideData?['destination_latitude']);
    final targetLng = isHeadingToPickup
        ? (rideData?['pickup_longitude'])
        : (rideData?['destination_longitude']);
    double distKm = 0;
    int etaMin = 0;
    if (_driverPos != null && targetLat != null && targetLng != null) {
      try {
        distKm =
            const Distance().distance(
              _driverPos!,
              LatLng(
                double.parse(targetLat.toString()),
                double.parse(targetLng.toString()),
              ),
            ) /
            1000;
        etaMin = (distKm / 0.35).ceil();
      } catch (_) {}
    }

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(40),
        topRight: Radius.circular(40),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(200),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(40),
              topRight: Radius.circular(40),
            ),
            border: Border.all(color: Colors.white30),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ETA & Distance row
              if (distKm > 0)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A4196).withAlpha(10),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 16,
                        color: Color(0xFF0A4196),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$etaMin min',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: const Color(0xFF0A4196),
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.straighten,
                        size: 16,
                        color: Color(0xFF0A4196),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${distKm.toStringAsFixed(1)} km',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: const Color(0xFF0A4196),
                        ),
                      ),
                    ],
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isHeadingToPickup
                            ? 'Heading to Pickup'
                            : 'Heading to Drop-off',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 5),
                      SizedBox(
                        width: 220,
                        child: Text(
                          isHeadingToPickup
                              ? _activeRide!['pickup_name']
                              : _activeRide!['destination_name'],
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0A4196),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A4196),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0A4196).withAlpha(100),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: IconButton(
                      onPressed: () {
                        final lat = _targetPos?.latitude;
                        final lng = _targetPos?.longitude;
                        if (lat != null && lng != null) {
                          launchUrl(
                            Uri.parse('geo:$lat,$lng?q=$lat,$lng'),
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                      icon: const Icon(
                        Icons.navigation_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Divider(color: Colors.black12),
              ),
              Row(
                children: [
                  // Call button
                  Container(
                    margin: const EdgeInsets.only(right: 12),
                    child: GestureDetector(
                      onTap: () {
                        MessageService.error(
                          context,
                          'In-app calling is disabled. Please use regular phone call.',
                        );
                      },
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.green.withAlpha(20),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.phone_rounded,
                          color: Colors.green,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ChatScreen(rideId: _activeRide!['id'].toString()),
                        ),
                      ),
                      icon: const Icon(Icons.chat_bubble_rounded),
                      label: const Text('Chat'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF0A4196),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: const Color(0xFF0A4196).withAlpha(50),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  if (isHeadingToPickup)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _showOtpDialog,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          elevation: 5,
                          shadowColor: Colors.green.withAlpha(100),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          'Start Trip',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          await _apiService.endRide(
                            _activeRide!['id'].toString(),
                          );
                          _refreshRideStatus();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          elevation: 5,
                          shadowColor: Colors.red.withAlpha(100),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          'End Trip',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showOtpDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Start Trip',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Enter the 4-digit OTP from the rider to start the journey.',
              style: GoogleFonts.plusJakartaSans(fontSize: 13),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _otpController,
              decoration: const InputDecoration(
                hintText: 'Enter OTP',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              maxLength: 4,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final res = await _apiService.startRide(
                _activeRide!['id'].toString(),
                _otpController.text,
              );
              if (res.data['success']) {
                if (!mounted || !ctx.mounted) return;
                Navigator.pop(ctx);
                _otpController.clear();
                _refreshRideStatus();
              } else {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Invalid OTP!'),
                    behavior: SnackBarBehavior.floating,
                    margin: EdgeInsets.only(
                      top: 20,
                      right: 20,
                      left: MediaQuery.of(context).size.width * 0.5,
                    ),
                  ),
                );
              }
            },
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }

  Widget _statsRow() {
    return Column(
      children: [
        Row(
          children: [
            _statBox(
              'Earnings',
              _earnings,
              Icons.wallet,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DriverEarningsScreen()),
              ),
            ),
            const SizedBox(width: 15),
            _statBox('Jobs', _jobsCount, Icons.directions_car),
          ],
        ),
        const SizedBox(height: 15),
        GestureDetector(
          onTap: _showBankSettings,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF0A4196).withAlpha(30)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.account_balance,
                  color: Color(0xFF0A4196),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  'Bank Payout Settings',
                  style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFF0A4196),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showBankSettings() {
    final name = TextEditingController();
    final bank = TextEditingController();
    final account = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 30,
          right: 30,
          top: 30,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(40),
            topRight: Radius.circular(40),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 25),
            Text(
              'Payout Settings',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0A4196),
              ),
            ),
            Text(
              'Where should riders send your payments?',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.grey[600],
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 30),

            _inputField(
              bank,
              'Bank Name',
              'e.g. GTBank',
              Icons.account_balance_rounded,
            ),
            _inputField(
              account,
              'Account Number',
              '10 digits',
              Icons.pin_rounded,
            ),
            _inputField(
              name,
              'Account Name',
              'Full Name',
              Icons.person_outline_rounded,
            ),

            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: () async {
                  if (bank.text.isEmpty ||
                      account.text.isEmpty ||
                      name.text.isEmpty) {
                    return;
                  }
                  await _apiService.updateDriverBankDetails({
                    'bank_name': bank.text,
                    'account_number': account.text,
                    'account_name': name.text,
                  });
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Payout details saved!',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        backgroundColor: const Color(0xFF0A4196),
                        behavior: SnackBarBehavior.floating,
                        margin: EdgeInsets.only(
                          top: 20,
                          right: 20,
                          left: MediaQuery.of(context).size.width * 0.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A4196),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 5,
                  shadowColor: const Color(0xFF0A4196).withAlpha(100),
                ),
                child: Text(
                  'Save Payout Method',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _inputField(
    TextEditingController ctrl,
    String label,
    String hint,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: ctrl,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: const Color(0xFF0A4196), size: 20),
              hintText: hint,
              hintStyle: GoogleFonts.plusJakartaSans(
                color: Colors.grey[400],
                fontWeight: FontWeight.normal,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statBox(String l, String v, IconData i, {VoidCallback? onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(220),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.white54),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 15,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A4196).withAlpha(20),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(i, color: const Color(0xFF0A4196), size: 22),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    v,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: const Color(0xFF0A4196),
                    ),
                  ),
                  Text(
                    l,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF0A4196)),
            accountName: Text(
              _driverName ?? 'Driver',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(
              _driverEmail ?? '',
              style: GoogleFonts.plusJakartaSans(fontSize: 12),
            ),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: Color(0xFF0A4196)),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: Text('Ride History', style: GoogleFonts.plusJakartaSans()),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DriverTripHistoryScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.wallet),
            title: Text('Wallet', style: GoogleFonts.plusJakartaSans()),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/wallet');
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: Text('Settings', style: GoogleFonts.plusJakartaSans()),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/settings');
            },
          ),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: Text(
              'Logout',
              style: GoogleFonts.plusJakartaSans(color: Colors.red),
            ),
            onTap: () async {
              await _apiService.logout();
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _PulseMarker extends StatelessWidget {
  final AnimationController controller;
  const _PulseMarker({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 50 * controller.value,
              height: 50 * controller.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(
                  0xFF0B1B2B,
                ).withAlpha((100 * (1 - controller.value)).toInt()),
              ),
            ),
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF0A4196),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 10),
                ],
              ),
              child: const Icon(
                Icons.directions_car,
                color: Colors.white,
                size: 16,
              ),
            ),
          ],
        );
      },
    );
  }
}

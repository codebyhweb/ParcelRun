// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';

class RideTrackingScreen extends StatefulWidget {
  final String rideId;
  const RideTrackingScreen({super.key, required this.rideId});

  @override
  State<RideTrackingScreen> createState() => _RideTrackingScreenState();
}

class _RideTrackingScreenState extends State<RideTrackingScreen> {
  final _apiService = ApiService();
  final MapController _mapController = MapController();
  Map<String, dynamic>? _rideData;
  Timer? _timer;
  bool _didCenterMap = false;
  LatLng _initialPosition = const LatLng(6.5244, 3.3792);
  LatLng? _prevDriverPos;
  List<LatLng> _polylinePoints = [];
  double _lastDistance = 0;
  String _calculatedSpeed = '--';

  static const _accent = Color(0xFF0A4196);
  static const _coral = Color(0xFFFF6400);

  @override
  void initState() {
    super.initState();
    _fetchRideStatus();
    _timer = Timer.periodic(
      const Duration(seconds: 4),
      (_) => _fetchRideStatus(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchRideStatus() async {
    try {
      final response = await _apiService.getRideStatus(widget.rideId);
      if (response.data is Map && response.data['success'] == true) {
        if (mounted) {
          final ride = response.data['ride'];
          setState(() => _rideData = ride);
          if (ride != null && ride['status'] == 'completed') {
            _timer?.cancel();
            Navigator.pushReplacementNamed(
              context,
              '/trip-summary',
              arguments: ride,
            );
            return;
          }
          if (ride != null && ride['driver_lat'] != null) {
            final driverPos = LatLng(
              double.parse(ride['driver_lat'].toString()),
              double.parse(ride['driver_lng'].toString()),
            );

            // Calculate speed from position change
            if (_prevDriverPos != null) {
              final distMoved = const Distance().distance(
                _prevDriverPos!,
                driverPos,
              );
              // 4 second polling interval => speed in km/h
              final speedKmh = (distMoved / 1000) / (4 / 3600);
              if (speedKmh > 1) _calculatedSpeed = speedKmh.round().toString();
            }
            _prevDriverPos = driverPos;

            // Update distance
            _lastDistance = _calculateDistance();

            // Build polyline: during pickup phase → driver → pickup, during trip → driver → destination
            final status = ride['status'] ?? '';
            final isInTrip = status == 'in_trip' || status == 'ongoing';
            if (isInTrip && ride['destination_lat'] != null) {
              _polylinePoints = [
                driverPos,
                LatLng(
                  double.parse(ride['destination_lat'].toString()),
                  double.parse(ride['destination_lng'].toString()),
                ),
              ];
            } else if (ride['pickup_lat'] != null) {
              _polylinePoints = [
                driverPos,
                LatLng(
                  double.parse(ride['pickup_lat'].toString()),
                  double.parse(ride['pickup_lng'].toString()),
                ),
              ];
            }

            if (!_didCenterMap) {
              _didCenterMap = true;
              _fitDriverAndTarget(driverPos);
            } else {
              _mapController.move(driverPos, _mapController.camera.zoom);
            }
          } else if (!_didCenterMap &&
              ride != null &&
              ride['pickup_lat'] != null) {
            _didCenterMap = true;
            _initialPosition = LatLng(
              double.parse(ride['pickup_lat'].toString()),
              double.parse(ride['pickup_lng'].toString()),
            );
            _mapController.move(_initialPosition, 14.0);
          }
        }
      }
    } catch (e) {
      debugPrint('Polling error: $e');
    }
  }

  double _calculateDistance() {
    if (_rideData == null || _rideData!['driver_lat'] == null) {
      return 0;
    }
    final status = _rideData!['status'] ?? '';
    final isInTrip = status == 'in_trip' || status == 'ongoing';
    final targetLat = isInTrip
        ? _rideData!['destination_lat']
        : _rideData!['pickup_lat'];
    final targetLng = isInTrip
        ? _rideData!['destination_lng']
        : _rideData!['pickup_lng'];
    if (targetLat == null) return 0;
    try {
      return const Distance().distance(
            LatLng(
              double.parse(_rideData!['driver_lat'].toString()),
              double.parse(_rideData!['driver_lng'].toString()),
            ),
            LatLng(
              double.parse(targetLat.toString()),
              double.parse(targetLng.toString()),
            ),
          ) /
          1000;
    } catch (_) {
      return 0;
    }
  }

  void _fitDriverAndTarget(LatLng driverPos) {
    if (_rideData == null) return;
    final status = _rideData!['status'] ?? '';
    final isInTrip = status == 'in_trip' || status == 'ongoing';
    final targetLat = isInTrip
        ? _rideData!['destination_lat']
        : _rideData!['pickup_lat'];
    final targetLng = isInTrip
        ? _rideData!['destination_lng']
        : _rideData!['pickup_lng'];
    if (targetLat == null) {
      _mapController.move(driverPos, 14.0);
      return;
    }
    final targetPos = LatLng(
      double.parse(targetLat.toString()),
      double.parse(targetLng.toString()),
    );
    final bounds = LatLngBounds.fromPoints([driverPos, targetPos]);
    _mapController.fitCamera(
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(60)),
    );
  }

  double _calcProgress() {
    if (_rideData == null) return 0;
    final status = _rideData!['status'] ?? '';
    if (status == 'completed') return 1;
    if (status == 'in_trip' || status == 'ongoing') return 0.7;
    if (status == 'accepted' || status == 'driver_assigned') return 0.3;
    if (status == 'driver_at_pickup') return 0.5;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Top Half: Map
          Expanded(
            flex: 4,
            child: Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter:
                        _rideData != null && _rideData!['pickup_lat'] != null
                        ? LatLng(
                            double.parse(_rideData!['pickup_lat'].toString()),
                            double.parse(_rideData!['pickup_lng'].toString()),
                          )
                        : _initialPosition,
                    initialZoom: 14.0,
                    minZoom: 3,
                    maxZoom: 22,
                  ),
                  mapController: _mapController,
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
                    ),
                    if (_rideData != null && _rideData!['driver_lat'] != null)
                      PolylineLayer(
                        polylines: [
                          if (_polylinePoints.length >= 2)
                            Polyline(
                              points: _polylinePoints,
                              color: const Color(0xFF0A4196).withAlpha(120),
                              strokeWidth: 4,
                              borderStrokeWidth: 2,
                              borderColor: Colors.white54,
                            ),
                        ],
                      ),
                    if (_rideData != null && _rideData!['driver_lat'] != null)
                      MarkerLayer(
                        markers: [
                          // Moving car marker
                          Marker(
                            point: LatLng(
                              double.parse(_rideData!['driver_lat'].toString()),
                              double.parse(_rideData!['driver_lng'].toString()),
                            ),
                            width: 60,
                            height: 60,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(8),
                              child: const Icon(
                                Icons.directions_car_rounded,
                                color: Color(0xFF0A4196),
                                size: 30,
                              ),
                            ),
                          ),
                          // Pickup marker
                          Marker(
                            point: LatLng(
                              double.parse(_rideData!['pickup_lat'].toString()),
                              double.parse(_rideData!['pickup_lng'].toString()),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0A4196),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'PICKUP',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.white,
                                      fontSize: 8,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.location_on,
                                  color: Color(0xFF0A4196),
                                  size: 28,
                                ),
                              ],
                            ),
                          ),
                          // Destination marker
                          Marker(
                            point: LatLng(
                              double.parse(
                                _rideData!['destination_lat'].toString(),
                              ),
                              double.parse(
                                _rideData!['destination_lng'].toString(),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  color: Color(0xFFFF6400),
                                  size: 32,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF6400),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'DEST',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.white,
                                      fontSize: 8,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),

                // Badges
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _accent,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Colors.greenAccent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Live',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _coral,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            'ETA: ${(_lastDistance / 0.35).ceil()} min',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Half: Details Panel
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(20),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Progress Section
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: _accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                _rideData?['pickup_name'] ?? 'Pickup',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_forward,
                        size: 14,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Flexible(
                              child: Text(
                                _rideData?['destination_name'] ?? 'Destination',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.location_on_outlined,
                              color: _coral,
                              size: 14,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 8,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: _calcProgress().clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_accent, _coral],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(_calcProgress() * 100).round()}% completed',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.grey.shade500,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 3 Stat Cards
                  Row(
                    children: [
                      Expanded(
                        child: _statCard(
                          'DISTANCE',
                          '${_lastDistance.toStringAsFixed(1)} km',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _statCard('SPEED', '$_calculatedSpeed km/h'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _statCard(
                          'FARE',
                          '₦${_rideData?['fare'] ?? '0'}',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Driver Card
                  _buildDriverCard(),

                  const Spacer(),

                  // Cancel Button
                  TextButton(
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(
                            'Cancel Ride?',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          content: Text(
                            'Are you sure you want to cancel this ride?',
                            style: GoogleFonts.plusJakartaSans(),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text(
                                'No',
                                style: GoogleFonts.plusJakartaSans(),
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: Text(
                                'Yes, Cancel',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true && mounted) {
                        try {
                          await _apiService.cancelRide(widget.rideId);
                          if (mounted) Navigator.pop(context);
                        } catch (_) {
                          if (mounted) Navigator.pop(context);
                        }
                      }
                    },
                    child: Text(
                      'Cancel Ride',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.redAccent,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.grey.shade500,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              color: _accent,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverCard() {
    final driver = _rideData?['driver'];
    final status = _rideData?['status'] ?? '';
    final hasDriverId = _rideData?['driver_id'] != null;
    final hasDriver =
        driver != null ||
        status == 'accepted' ||
        status == 'driver_assigned' ||
        hasDriverId;

    // No driver yet — show Find Driver button
    if (!hasDriver) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _accent.withAlpha(50), width: 1.5),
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
            const Icon(Icons.person_search_rounded, size: 40, color: _accent),
            const SizedBox(height: 12),
            Text(
              'No driver assigned yet',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _findDrivers,
                icon: const Icon(Icons.search_rounded, size: 20),
                label: Text(
                  'Find Available Drivers',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Has driver — show driver card
    final driverProfile = driver is Map ? driver : <String, dynamic>{};
    final driverModel = driverProfile['driver'] as Map<String, dynamic>? ?? {};
    final carInfo =
        _rideData?['vehicle_info']?.toString() ??
        _rideData?['driver_car']?.toString() ??
        driverModel['vehicle_model']?.toString() ??
        '';
    final first =
        driverProfile['first_name']?.toString() ??
        driverProfile['name']?.toString() ??
        '';
    final last = driverProfile['last_name']?.toString() ?? '';
    final driverName = "$first $last".trim();
    final initial = driverName.isNotEmpty ? driverName[0].toUpperCase() : 'D';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: _accent,
            child: Text(
              initial,
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  driverName.isNotEmpty ? driverName : 'Driver',
                  style: GoogleFonts.plusJakartaSans(
                    color: _accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                if (status == 'pending') ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 10,
                          height: 10,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.5,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Waiting for acceptance...',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.orange.shade700,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Text(
                    carInfo.isNotEmpty ? carInfo : 'Vehicle assigned',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
          GestureDetector(
            onTap: () async {
              final phone =
                  driverProfile['phone']?.toString() ??
                  _rideData?['driver_phone']?.toString();
              if (phone != null && phone.isNotEmpty) {
                final uri = Uri.parse('tel:$phone');
                if (await canLaunchUrl(uri)) await launchUrl(uri);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(12),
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
        ],
      ),
    );
  }

  Future<void> _findDrivers() async {
    if (_rideData == null || _rideData!['pickup_lat'] == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _DriversSheet(
        pickupLat: double.parse(_rideData!['pickup_lat'].toString()),
        pickupLng: double.parse(_rideData!['pickup_lng'].toString()),
        onDriverSelected:
            (String driverUserId, Map<String, dynamic> driverInfo) {
              Navigator.pop(ctx);
              if (mounted) {
                _timer?.cancel();
                _assignDriverAndWait(driverUserId, driverInfo);
              }
            },
      ),
    );
  }

  Future<void> _assignDriverAndWait(
    String driverUserId,
    Map<String, dynamic> driverInfo,
  ) async {
    if (_rideData == null) return;

    // Cancel current pending ride
    try {
      await _apiService.cancelRide(widget.rideId);
    } catch (_) {
      // Ride may already be cancelled or not cancellable — proceed
    }

    // Create a new ride with this driver assigned
    try {
      final newRide = await _apiService.requestRide({
        'pickup_name': _rideData!['pickup_name'] ?? 'Pickup',
        'pickup_lat': _rideData!['pickup_lat'],
        'pickup_lng': _rideData!['pickup_lng'],
        'destination_name': _rideData!['destination_name'] ?? 'Destination',
        'destination_lat': _rideData!['destination_lat'],
        'destination_lng': _rideData!['destination_lng'],
        'offered_fare': _rideData!['fare'] ?? 0,
        'payment_method': _rideData!['payment_method'] ?? 'cash',
        'driver_id': driverUserId,
      });

      if (newRide.data['success'] && newRide.data['ride'] != null) {
        final newRideId = newRide.data['ride']['id'].toString();

        // Build fake driver data for the waiting UI
        final user = driverInfo['user'] as Map<String, dynamic>? ?? {};
        final name = '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'
            .trim();

        setState(() {
          _rideData = {
            'id': newRideId,
            'status': 'pending',
            'driver_id': driverUserId,
            'pickup_name': _rideData!['pickup_name'],
            'pickup_lat': _rideData!['pickup_lat'],
            'pickup_lng': _rideData!['pickup_lng'],
            'destination_name': _rideData!['destination_name'],
            'destination_lat': _rideData!['destination_lat'],
            'destination_lng': _rideData!['destination_lng'],
            'fare': _rideData!['fare'],
            'driver': {
              'first_name': user['first_name'] ?? '',
              'last_name': user['last_name'] ?? '',
              'name': name.isNotEmpty ? name : 'Driver',
              'phone': user['phone'] ?? '',
            },
            'vehicle_info': driverInfo['vehicle_model']?.toString() ?? '',
            'driver_car': driverInfo['vehicle_model']?.toString() ?? '',
          };
        });

        // Restart polling with new ride ID
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => RideTrackingScreen(rideId: newRideId),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Failed to create ride with driver: $e');
    }
  }
}

/// Bottom sheet listing available drivers near the pickup
class _DriversSheet extends StatefulWidget {
  final double pickupLat;
  final double pickupLng;
  final void Function(String driverUserId, Map<String, dynamic> driverInfo)
  onDriverSelected;

  const _DriversSheet({
    required this.pickupLat,
    required this.pickupLng,
    required this.onDriverSelected,
  });

  @override
  State<_DriversSheet> createState() => _DriversSheetState();
}

class _DriversSheetState extends State<_DriversSheet> {
  final _apiService = ApiService();
  List<Map<String, dynamic>> _drivers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      final res = await _apiService.getAvailableDrivers(
        widget.pickupLat,
        widget.pickupLng,
        radius: 10,
      );
      if (mounted && res.data['success'] && res.data['drivers'] is List) {
        setState(() {
          _drivers = (res.data['drivers'] as List)
              .map((d) => Map<String, dynamic>.from(d))
              .toList();
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  String _formatETA(double distKm) {
    final mins = (distKm / 40 * 60).round();
    if (mins < 1) return 'Less than 1 min';
    return '$mins min';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Available Drivers',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0A4196),
                  ),
                ),
                Text(
                  '${_drivers.length} nearby',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0A4196),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _drivers.isEmpty
                ? Center(
                    child: Text(
                      'No drivers available nearby',
                      style: GoogleFonts.plusJakartaSans(color: Colors.grey),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _drivers.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final d = _drivers[i];
                      final user = d['user'] as Map<String, dynamic>? ?? {};
                      final name =
                          '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'
                              .trim();
                      final dist =
                          double.tryParse(d['distance']?.toString() ?? '0') ??
                          0.0;
                      return GestureDetector(
                        onTap: () {
                          final uid =
                              d['user_id']?.toString() ??
                              (d['user'] is Map
                                  ? (d['user'] as Map)['id']?.toString()
                                  : null) ??
                              '';
                          widget.onDriverSelected(
                            uid,
                            Map<String, dynamic>.from(d),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFF0A4196).withAlpha(40),
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: const Color(0xFF0A4196),
                                child: Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : 'D',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name.isNotEmpty ? name : 'Driver',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF1F2937),
                                      ),
                                    ),
                                    Text(
                                      d['vehicle_model']?.toString() ?? '',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${dist.toStringAsFixed(1)} km',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF0A4196),
                                    ),
                                  ),
                                  Text(
                                    _formatETA(dist),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF0A4196),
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
          ),
        ],
      ),
    );
  }
}

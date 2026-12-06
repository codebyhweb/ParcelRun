import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/message_service.dart';
import 'chat_screen.dart';
import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';
import '../services/call_service.dart';
import '../utils/currency_formatter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

enum RideBookingState {
  home,
  searchDestination,
  fareEstimate,
  paymentSelection,
  confirmRide,
  searching,
  tracking,
  active,
  summary,
  rating,
}

class BookRideScreen extends StatefulWidget {
  final ValueNotifier<bool>? showBottomNav;

  const BookRideScreen({super.key, this.showBottomNav});

  @override
  State<BookRideScreen> createState() => _BookRideScreenState();
}

class _BookRideScreenState extends State<BookRideScreen> {
  final _apiService = ApiService();
  RideBookingState _state = RideBookingState.home;

  void _setStateAndNotify(RideBookingState newState) {
    if (_state == newState) return;
    _state = newState;
    widget.showBottomNav?.value = newState == RideBookingState.home;
  }

  String? _currentRideId;
  Timer? _statusTimer;
  Map<String, dynamic>? _rideData;

  final _pickupController = TextEditingController();
  final _destinationController = TextEditingController();
  LatLng _pickupLatLng = const LatLng(6.5244, 3.3792);
  LatLng? _destinationLatLng;
  LatLng _userLocation = const LatLng(6.5244, 3.3792);
  List<LatLng> _polylinePoints = [];
  bool _isFetchingLocation = false;
  bool _isProcessing = false;
  double _tripDistanceKm = 0.0;
  final MapController _mapController = MapController();

  final String _selectedVehicle = 'Private';
  final int _passengerCount = 1;
  List<Marker> _markers = [];
  double _offeredFare = 0.0;
  String _selectedPaymentMethod = 'wallet';
  final String _selectedRideType = 'Economy';
  Map? _profileData;
  double _userRating = 0.0;
  String _arrivalTime = '';
  bool _isCalculatingRoute = false;

  @override
  void initState() {
    super.initState();
    // Critical: load immediately
    _checkActiveRide();
    _determinePosition();
    // Defer non-critical calls to after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchDrivers();
      _fetchProfile();
      _fetchSavedAddresses();
      _startDriverPolling();
      CallService().startListening(context);
    });
  }

  Timer? _driverTimer;
  int _driverPollErrors = 0;

  void _startDriverPolling() {
    _driverTimer?.cancel();
    _driverPollErrors = 0;
    _scheduleDriverPoll();
  }

  void _scheduleDriverPoll() {
    _driverTimer?.cancel();
    // Backoff: 15s normal, up to 60s on errors
    final delay = _driverPollErrors > 5
        ? const Duration(seconds: 60)
        : _driverPollErrors > 2
        ? const Duration(seconds: 30)
        : const Duration(seconds: 15);
    _driverTimer = Timer(delay, () async {
      if (_state == RideBookingState.home && mounted) {
        await _fetchDrivers();
      }
      if (mounted) _scheduleDriverPoll();
    });
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    _driverTimer?.cancel();
    super.dispose();
  }

  Future<void> _checkActiveRide() async {
    try {
      final res = await _apiService.getRideHistory('active');
      if (res.data is Map &&
          res.data['success'] == true &&
          res.data['rides'] is List &&
          res.data['rides'].isNotEmpty) {
        final ride = res.data['rides'][0];
        setState(() {
          _currentRideId = ride['id'].toString();
          _rideData = Map<String, dynamic>.from(ride);

          final pLat = double.tryParse(ride['pickup_lat'].toString());
          final pLng = double.tryParse(ride['pickup_lng'].toString());
          final dLat = double.tryParse(ride['destination_lat'].toString());
          final dLng = double.tryParse(ride['destination_lng'].toString());

          if (pLat != null && pLng != null) {
            _pickupLatLng = LatLng(pLat, pLng);
            _pickupController.text = ride['pickup_name'] ?? '';
          }
          if (dLat != null && dLng != null) {
            _destinationLatLng = LatLng(dLat, dLng);
            _destinationController.text = ride['destination_name'] ?? '';
            // Defer route fetch to not block init
            WidgetsBinding.instance.addPostFrameCallback((_) => _fetchRoute());
          }

          final status = ride['status'];
          if (status == 'pending') {
            _apiService.cancelRide(ride['id'].toString());
            return; // Do not resume, and cancel the stale search
          } else if (status == 'accepted' ||
              status == 'driver_assigned' ||
              status == 'driver_at_pickup') {
            _setStateAndNotify(RideBookingState.tracking);
          } else if (status == 'ongoing' || status == 'in_trip') {
            _setStateAndNotify(RideBookingState.active);
          }
          _startStatusPolling();
        });
      }
    } catch (e) {
      debugPrint('Active ride check error: $e');
    }
  }

  Future<void> _fetchProfile() async {
    // Try cache first
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString('cached_profile');
      if (cached != null && mounted) {
        final data = jsonDecode(cached) as Map?;
        if (data != null) {
          setState(() => _profileData = data);
        }
      }
    } catch (_) {}

    try {
      final res = await _apiService.getUserProfile();
      if (mounted && res.data is Map && res.data['success'] == true) {
        final user = res.data['user'] as Map?;
        if (user != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('cached_profile', jsonEncode(user));
          if (mounted) setState(() => _profileData = user);
        }
      }
    } catch (e) {
      debugPrint('Profile error: $e');
    }
  }

  Future<void> _fetchSavedAddresses() async {
    // Try cache first
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString('cached_addresses');
      if (cached != null && mounted) {
        jsonDecode(cached) as List?;
      }
    } catch (_) {}

    try {
      final res = await _apiService.getUserAddresses();
      if (mounted &&
          res.statusCode == 200 &&
          res.data is Map &&
          res.data['success'] == true) {
        final addresses = res.data['addresses'] ?? [];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_addresses', jsonEncode(addresses));
      }
    } catch (e) {
      debugPrint('Addresses error: $e');
    }
  }

  String _formatETA(double distanceKm) {
    // Average driver speed ~40 km/h
    final minutes = (distanceKm / 40 * 60).round();
    if (minutes < 1) return 'Less than 1 min';
    return '$minutes min';
  }

  /// Shows a bottom sheet listing all available drivers with distance & ETA
  void _showDriversSheet() {
    if (_availableDrivers.isEmpty) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          children: [
            // Handle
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
            // Header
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A4196).withAlpha(15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_availableDrivers.length} nearby',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0A4196),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Driver list
            Expanded(
              child: _availableDrivers.isEmpty
                  ? Center(
                      child: Text(
                        'No drivers available',
                        style: GoogleFonts.plusJakartaSans(color: Colors.grey),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _availableDrivers.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, i) {
                        final d = _availableDrivers[i];
                        final user = d['user'] as Map<String, dynamic>? ?? {};
                        final name =
                            '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'
                                .trim();
                        final dist =
                            double.tryParse(d['distance']?.toString() ?? '0') ??
                            0.0;
                        final driverUserId =
                            d['user_id']?.toString() ??
                            user['id']?.toString() ??
                            '';
                        return _DriverListTile(
                          name: name.isNotEmpty ? name : 'Driver',
                          distance: dist,
                          eta: _formatETA(dist),
                          vehicle: d['vehicle_model']?.toString() ?? '',
                          plate: d['license_plate']?.toString() ?? '',
                          rating:
                              double.tryParse(d['rating']?.toString() ?? '0') ??
                              0.0,
                          onTap: driverUserId.isNotEmpty
                              ? () {
                                  _selectedDriver = d;
                                  Navigator.pop(ctx);
                                  _requestRide(driverId: driverUserId);
                                }
                              : null,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCurrency(double amount) {
    return CurrencyFormatter.format(amount);
  }

  String _formatTime(double distanceKm) {
    final speedKmph = 30.0;
    final totalMinutes = (distanceKm / speedKmph * 60).round();
    if (totalMinutes < 1) return 'Less than 1 min';
    final days = totalMinutes ~/ 1440;
    final hours = (totalMinutes % 1440) ~/ 60;
    final mins = totalMinutes % 60;
    final parts = <String>[];
    if (days > 0) parts.add('$days ${days == 1 ? 'day' : 'days'}');
    if (hours > 0) parts.add('$hours ${hours == 1 ? 'hour' : 'hours'}');
    if (mins > 0) parts.add('$mins ${mins == 1 ? 'min' : 'mins'}');
    return parts.join(', ');
  }

  Future<void> _determinePosition() async {
    setState(() => _isFetchingLocation = true);
    try {
      // Use cached position first for instant map load
      try {
        final lastPos = await Geolocator.getLastKnownPosition();
        if (lastPos != null && mounted) {
          final cached = LatLng(lastPos.latitude, lastPos.longitude);
          _userLocation = cached;
          _pickupLatLng = cached;
          _mapController.move(cached, 13.0);
        }
      } catch (_) {}

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
      final newPos = LatLng(pos.latitude, pos.longitude);
      if (mounted) {
        setState(() {
          _userLocation = newPos;
          _pickupLatLng = newPos;
          _isFetchingLocation = false;
        });
        _mapController.move(newPos, 13.0);
      }

      // Defer reverse geocode — not critical for first render
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          final res = await _apiService.reverseGeocode(
            pos.latitude,
            pos.longitude,
          );
          if (mounted && res.statusCode == 200) {
            setState(() {
              _pickupController.text =
                  res.data['display_name'] ?? 'Current Location';
            });
          }
        } catch (_) {}
      });
    } catch (e) {
      debugPrint('Location error: $e');
      if (mounted) setState(() => _isFetchingLocation = false);
    }
  }

  void _fetchRoute() async {
    if (_destinationLatLng == null) return;
    setState(() => _isCalculatingRoute = true);

    try {
      // Try backend first
      final res = await _apiService.getRoute(
        _pickupLatLng.latitude,
        _pickupLatLng.longitude,
        _destinationLatLng!.latitude,
        _destinationLatLng!.longitude,
      );

      if (mounted && res.data['success']) {
        final geometry =
            res.data['route']['routes'][0]['geometry']['coordinates'];
        setState(() {
          _polylinePoints = geometry
              .map<LatLng>((c) => LatLng(c[1].toDouble(), c[0].toDouble()))
              .toList();
          _tripDistanceKm = res.data['distance'].toDouble() / 1000;
          _offeredFare = res.data['estimated_fare'].toDouble();
          _isCalculatingRoute = false;
        });
        _fitMapToRoute();
      } else {
        // Fallback to direct OSRM
        await _fetchRouteDirect();
      }
    } catch (e) {
      debugPrint('Route backend error, trying direct OSRM: $e');
      await _fetchRouteDirect();
    }
  }

  Future<void> _fetchRouteDirect() async {
    try {
      final res = await _apiService.getOSRMRoute(
        _pickupLatLng.latitude,
        _pickupLatLng.longitude,
        _destinationLatLng!.latitude,
        _destinationLatLng!.longitude,
      );

      if (mounted &&
          res.data['routes'] != null &&
          res.data['routes'].isNotEmpty) {
        final route = res.data['routes'][0];
        final geometry = route['geometry']['coordinates'];
        setState(() {
          _polylinePoints = geometry
              .map<LatLng>((c) => LatLng(c[1].toDouble(), c[0].toDouble()))
              .toList();
          _tripDistanceKm = route['distance'].toDouble() / 1000;

          // Calculate fare: Base 500 + 200 per KM
          _offeredFare = 500 + (_tripDistanceKm * 200);
          // Round to nearest 50
          _offeredFare = (_offeredFare / 50).round() * 50.0;
          if (_offeredFare < 500) _offeredFare = 500;
          _isCalculatingRoute = false;
        });
        _fitMapToRoute();
      }
    } catch (e) {
      debugPrint('Direct OSRM error: $e');
      if (mounted) setState(() => _isCalculatingRoute = false);
    }
  }

  void _fitMapToRoute() {
    if (_destinationLatLng == null) return;

    // Create a list of points to fit. Priority is the full path if available.
    final List<LatLng> pointsToFit = _polylinePoints.isNotEmpty
        ? _polylinePoints
        : [_pickupLatLng, _destinationLatLng!];

    final bounds = LatLngBounds.fromPoints(pointsToFit);

    // Add a small delay to ensure the UI has updated before we trigger the camera move
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: bounds,
            padding: const EdgeInsets.only(
              left: 70,
              right: 70,
              top: 150,
              bottom: 400, // Account for the Fare Estimate sheet
            ),
          ),
        );
      }
    });
  }

  double _searchRadius = 3; // km
  int _driversCount = 0;
  List<Map<String, dynamic>> _availableDrivers = [];
  Map<String, dynamic>? _selectedDriver;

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

  Future<void> _fetchDrivers() async {
    try {
      final res = await _apiService.getAvailableDrivers(
        _pickupLatLng.latitude,
        _pickupLatLng.longitude,
        radius: _searchRadius,
      );
      _driverPollErrors = 0;
      if (mounted &&
          res.data is Map &&
          res.data['success'] == true &&
          res.data['drivers'] is List) {
        final List drivers = res.data['drivers'];
        _driversCount = drivers.length;
        _availableDrivers = drivers
            .map((d) => Map<String, dynamic>.from(d))
            .toList();
        setState(() {
          _markers = drivers
              .where((d) => d['latitude'] != null && d['longitude'] != null)
              .map((d) {
                final dist = d['distance'];
                final distText = dist != null
                    ? '${double.parse(dist.toString()).toStringAsFixed(1)}km'
                    : '';
                return Marker(
                  point: LatLng(
                    double.tryParse(d['latitude'].toString()) ?? 0.0,
                    double.tryParse(d['longitude'].toString()) ?? 0.0,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (distText.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: const [
                              BoxShadow(color: Colors.black12, blurRadius: 4),
                            ],
                          ),
                          child: Text(
                            distText,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0A4196),
                            ),
                          ),
                        ),
                      const SizedBox(height: 2),
                      const Icon(
                        Icons.directions_car,
                        color: Color(0xFF0A4196),
                        size: 28,
                      ),
                    ],
                  ),
                );
              })
              .toList();
        });
      }
    } catch (e) {
      debugPrint('Driver fetch error: $e');
      _driverPollErrors++;
    }
  }

  void _requestRide({String? driverId}) async {
    if (_destinationLatLng == null || _isProcessing) {
      return;
    }

    setState(() {
      _isProcessing = true;
      widget.showBottomNav?.value = false;
    });

    try {
      final rideData = {
        'pickup_name': _pickupController.text,
        'pickup_lat': _pickupLatLng.latitude,
        'pickup_lng': _pickupLatLng.longitude,
        'destination_name': _destinationController.text,
        'destination_lat': _destinationLatLng!.latitude,
        'destination_lng': _destinationLatLng!.longitude,
        'vehicle_type': _selectedVehicle.toLowerCase().replaceAll(' ', '_'),
        'offered_fare': _offeredFare,
        'payment_method': _selectedPaymentMethod,
        'passengers': _passengerCount,
      };

      // If rider selected a specific driver, include their user_id
      if (driverId != null) {
        rideData['driver_id'] = driverId;
      }

      final response = await _apiService.requestRide(rideData);

      if (response.data['success'] && response.data['ride'] != null) {
        _currentRideId = response.data['ride']['id'].toString();

        if (driverId != null && _selectedDriver != null) {
          // Pre-selected driver — show driver info immediately
          final sDriver = _selectedDriver!;
          final user = sDriver['user'] as Map<String, dynamic>? ?? {};
          final name = '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'
              .trim();
          final dLat = sDriver['current_location_lat'];
          final dLng = sDriver['current_location_lng'];

          _rideData = {
            'id': _currentRideId,
            'status': 'accepted',
            'driver': {
              'name': name.isNotEmpty ? name : 'Driver',
              'phone': user['phone'] ?? '',
              'driver': {
                'make': '',
                'model': sDriver['vehicle_model'] ?? '',
                'license_plate': sDriver['license_plate'] ?? '',
                'rating': sDriver['rating'] ?? '4.5',
              },
            },
          };

          if (dLat != null && dLng != null) {
            final driverPos = LatLng(
              double.parse(dLat.toString()),
              double.parse(dLng.toString()),
            );
            final dist = Geolocator.distanceBetween(
              _pickupLatLng.latitude,
              _pickupLatLng.longitude,
              driverPos.latitude,
              driverPos.longitude,
            );
            final mins = (dist / 350).ceil();
            _arrivalTime = dist < 150
                ? 'Driver is here'
                : '${(dist / 1000).toStringAsFixed(1)} km away ($mins min)';

            _markers = [
              Marker(
                point: driverPos,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black26, blurRadius: 4),
                    ],
                  ),
                  child: const Icon(
                    Icons.directions_car,
                    color: Color(0xFF0A4196),
                    size: 30,
                  ),
                ),
              ),
            ];
            _mapController.move(driverPos, 15.0);
          }

          setState(() => _setStateAndNotify(RideBookingState.tracking));
        } else {
          // No specific driver — show searching screen
          setState(() => _state = RideBookingState.searching);
        }
        _startStatusPolling();
      } else {
        if (mounted) {
          _setStateAndNotify(RideBookingState.home);
          MessageService.error(
            context,
            response.data['message'] ?? 'Booking failed',
          );
        }
      }
    } on DioException catch (e) {
      if (mounted) {
        _setStateAndNotify(RideBookingState.home);
        String msg = 'Connection error';
        if (e.response?.data != null && e.response?.data['message'] != null) {
          msg = e.response!.data['message'];
        } else if (e.type == DioExceptionType.connectionTimeout) {
          msg = 'Server took too long to respond. Please try again.';
        }
        MessageService.error(context, msg);
      }
    } catch (e) {
      if (mounted) {
        _setStateAndNotify(RideBookingState.home);
        MessageService.error(context, 'Error: $e');
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _startStatusPolling() {
    _statusTimer?.cancel();
    int attempts = 0;
    int statusErrors = 0;
    _statusTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      attempts++;
      // Timeout after ~2.5 minutes (30 attempts * 5s = 150s)
      if (_state == RideBookingState.searching && attempts > 30) {
        timer.cancel();
        if (mounted) {
          setState(() => _setStateAndNotify(RideBookingState.home));
          MessageService.warning(
            context,
            'No drivers found at the moment. Please try again.',
          );
          _fetchDrivers();
        }
        return;
      }
      // Backoff on repeated errors
      if (statusErrors > 3) {
        timer.cancel();
        return;
      }
      if (_currentRideId == null || !mounted) {
        timer.cancel();
        return;
      }
      try {
        final res = await _apiService.getRideStatus(_currentRideId!);
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (res.data is Map && res.data['success'] == true) {
          final ride = res.data['ride'];
          if (ride == null || ride is! Map) return;

          final status = ride['status'];
          setState(() => _rideData = Map<String, dynamic>.from(ride));

          if (status == 'accepted' ||
              status == 'driver_assigned' ||
              status == 'driver_at_pickup') {
            setState(() => _setStateAndNotify(RideBookingState.tracking));
            // Arrival Estimation
            final dLat = ride['driver_lat'];
            final dLng = ride['driver_lng'];
            if (dLat != null && dLng != null) {
              final double distance = Geolocator.distanceBetween(
                double.parse(dLat.toString()),
                double.parse(dLng.toString()),
                _pickupLatLng.latitude,
                _pickupLatLng.longitude,
              );
              final int mins = (distance / 350).ceil();
              setState(() {
                _arrivalTime = distance < 150
                    ? 'Driver is here'
                    : '${(distance / 1000).toStringAsFixed(1)} km away ($mins min)';

                // Update driver marker
                _markers = [
                  Marker(
                    point: LatLng(
                      double.parse(dLat.toString()),
                      double.parse(dLng.toString()),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.black26, blurRadius: 4),
                        ],
                      ),
                      child: const Icon(
                        Icons.directions_car,
                        color: Color(0xFF0A4196),
                        size: 30,
                      ),
                    ),
                  ),
                ];

                // Keep driver in view
                _mapController.move(
                  LatLng(
                    double.parse(dLat.toString()),
                    double.parse(dLng.toString()),
                  ),
                  _mapController.camera.zoom,
                );
              });
            }
          } else if (status == 'in_trip' || status == 'ongoing') {
            setState(() {
              _setStateAndNotify(RideBookingState.active);
              // Also update driver marker during trip
              final dLat = ride['driver_lat'];
              final dLng = ride['driver_lng'];
              if (dLat != null && dLng != null) {
                _markers = [
                  Marker(
                    point: LatLng(
                      double.parse(dLat.toString()),
                      double.parse(dLng.toString()),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.black26, blurRadius: 4),
                        ],
                      ),
                      child: const Icon(
                        Icons.directions_car,
                        color: Color(0xFF0A4196),
                        size: 30,
                      ),
                    ),
                  ),
                ];
              }
            });
          } else if (status == 'completed') {
            _fetchProfile();
            _statusTimer?.cancel();
            timer.cancel();
            setState(() => _setStateAndNotify(RideBookingState.summary));
          } else if (status == 'cancelled' || status == 'canceled') {
            _statusTimer?.cancel();
            timer.cancel();
            setState(() {
              _setStateAndNotify(RideBookingState.home);
              _currentRideId = null;
              _rideData = null;
              _markers = [];
              _polylinePoints = [];
              _destinationLatLng = null;
              _destinationController.clear();
            });
            _fetchDrivers();
            if (mounted) {
              MessageService.info(context, 'Your ride was cancelled.');
            }
          }
        }
      } catch (e) {
        debugPrint('Polling error: $e');
        statusErrors++;
        if (statusErrors > 3) timer.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(child: _buildMapLayer()),
          if (_state == RideBookingState.home) ...[
            _buildHomeHeader(),
            _buildLocationButton(),
            _buildRadiusControl(),
          ] else if (_state != RideBookingState.summary &&
              _state != RideBookingState.rating)
            _buildFloatingAddressHeader(),

          if (_state == RideBookingState.tracking ||
              _state == RideBookingState.active)
            _buildMapOverlays(),

          Positioned(bottom: 0, left: 0, right: 0, child: _buildBottomUI()),
        ],
      ),
    );
  }

  Widget _buildMapLayer() {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        return FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _pickupLatLng,
            initialZoom: 13.0,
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
            if (_polylinePoints.isNotEmpty)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: _polylinePoints,
                    color: const Color(0xFF0A4196),
                    strokeWidth: 5,
                    borderStrokeWidth: 2,
                    borderColor: Colors.white,
                  ),
                ],
              ),
            // Coverage circle showing the selected search radius
            CircleLayer(
              circles: [
                CircleMarker(
                  point: _userLocation,
                  radius: _searchRadius * 1000, // km -> meters
                  useRadiusInMeter: true,
                  color: const Color(0xFF0A4196).withAlpha(30),
                  borderColor: const Color(0xFF0A4196).withAlpha(100),
                  borderStrokeWidth: 2.0,
                ),
              ],
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: _userLocation,
                  width: 60,
                  height: 60,
                  child: _PulseMarker(isFetching: _isFetchingLocation),
                ),
                if (_pickupLatLng != _userLocation)
                  Marker(
                    point: _pickupLatLng,
                    child: const Icon(
                      Icons.location_on,
                      color: Color(0xFF0A4196),
                      size: 40,
                    ),
                  ),
                if (_destinationLatLng != null)
                  Marker(
                    point: _destinationLatLng!,
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 40,
                    ),
                  ),
                ..._markers,
              ],
            ),
          ],
        );
      },
    );
  }

  // ── Time-based greeting ─────────────────────────────────────────────────────
  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning 🌤️';
    if (hour < 17) return 'Good Afternoon ☀️';
    return 'Good Evening 🌙';
  }

  Widget _buildHomeHeader() {
    final firstName = _profileData?['first_name'] as String? ?? 'Rider';
    final initial = firstName.isNotEmpty ? firstName[0].toUpperCase() : 'R';
    final location = _pickupController.text.isNotEmpty
        ? _pickupController.text
        : _isFetchingLocation
        ? 'Fetching location…'
        : 'Current Location';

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
            // ── Greeting row ───────────────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Greeting + name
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.directions_car,
                              size: 12,
                              color: _driversCount > 0
                                  ? Colors.greenAccent
                                  : Colors.white54,
                            ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: _driversCount > 0
                                  ? _showDriversSheet
                                  : null,
                              child: Text(
                                '$_driversCount drivers nearby',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w500,
                                  decoration: _driversCount > 0
                                      ? TextDecoration.underline
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Notification bell
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(context, '/notifications'),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.notifications_outlined,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                    // Orange unread dot
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF6400),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: 10),

                // Avatar circle
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/profile'),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF6400),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        initial,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ── Location pill ──────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: Color(0xFFFF6400),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CURRENT LOCATION',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Colors.white54,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          location,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Colors.white54,
                    size: 20,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingAddressHeader() {
    const primaryColor = Color(0xFF0A4196);
    return Positioned(
      top: 60,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: primaryColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(50),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            IconButton(
              onPressed: () {
                if (_state == RideBookingState.searching) {
                  _cancelCurrentRide();
                } else if (_state == RideBookingState.tracking ||
                    _state == RideBookingState.active) {
                  MessageService.warning(
                    context,
                    'You cannot go back during an active ride.',
                  );
                } else {
                  setState(() => _setStateAndNotify(RideBookingState.home));
                }
              },
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => _showSearchInterface(isPickup: true),
                    child: Text(
                      _pickupController.text,
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () => _showSearchInterface(isPickup: false),
                    child: Text(
                      _destinationController.text,
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(width: 1.5, height: 30, color: Colors.white10),
            const SizedBox(width: 10),
            IconButton(
              onPressed: () => _showSearchInterface(isPickup: false),
              icon: const Icon(
                Icons.edit_location_alt_rounded,
                color: Colors.white,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationButton() {
    return Positioned(
      bottom: 230,
      right: 20,
      child: FloatingActionButton(
        onPressed: _determinePosition,
        mini: true,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0A4196),
        elevation: 5,
        child: const Icon(Icons.my_location),
      ),
    );
  }

  Widget _buildRadiusControl() {
    return Positioned(
      top: 160,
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
                    // Zoom map to show the coverage area
                    _mapController.move(
                      _userLocation,
                      _radiusZoomLevel(r.toDouble()),
                    );
                  });
                  _fetchDrivers();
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

  Widget _buildBottomUI() {
    switch (_state) {
      case RideBookingState.home:
        return _buildHomeState();
      case RideBookingState.searchDestination:
        return _buildHomeState();
      case RideBookingState.fareEstimate:
        return _buildFareEstimate();
      case RideBookingState.paymentSelection:
        return _buildPaymentSelection();
      case RideBookingState.searching:
        return _buildSearchingState();
      case RideBookingState.tracking:
        return _buildTrackingState();
      case RideBookingState.active:
        return _buildActiveRideState();
      case RideBookingState.summary:
        return _buildSummaryState();
      case RideBookingState.rating:
        return _buildRatingState();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildHomeState() {
    return Container(
      padding: const EdgeInsets.only(left: 25, right: 25, top: 20, bottom: 40),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 5),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withAlpha(50),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 25),
          Row(
            children: [
              Expanded(
                child: _serviceCard(
                  Icons.directions_bus,
                  'Ride',
                  'Get a ride in minutes',
                  const Color(0xFF0A4196),
                  () => _showSearchInterface(),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: _serviceCard(
                  Icons.directions_car,
                  'Interstate',
                  'Travel across states',
                  const Color(0xFFFF6400),
                  () => Navigator.pushNamed(context, '/interstate-search'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  void _showSearchInterface({bool isPickup = false}) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 0),
      pageBuilder: (ctx, anim1, anim2) => _SearchBottomSheet(
        isPickup: isPickup,
        initialQuery: isPickup
            ? _pickupController.text
            : _destinationController.text,
        onSelect: (name, lat, lng, selectionWasPickup) {
          setState(() {
            if (selectionWasPickup) {
              _pickupController.text = name;
              _pickupLatLng = LatLng(lat, lng);
            } else {
              _destinationController.text = name;
              _destinationLatLng = LatLng(lat, lng);
            }
            if (_destinationLatLng != null) {
              _setStateAndNotify(RideBookingState.fareEstimate);
              _fetchRoute();
            }
          });
        },
      ),
    );
  }

  Widget _serviceCard(
    IconData icon,
    String title,
    String sub,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              sub,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSOSDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning, color: Colors.red),
            const SizedBox(width: 10),
            Text(
              'Emergency SOS',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          'Are you in danger? This will notify our security team and share your live location with emergency contacts.',
          style: GoogleFonts.plusJakartaSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              MessageService.error(context, 'Emergency alert sent! Stay safe.');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Notify Security'),
          ),
        ],
      ),
    );
  }

  Widget _buildFareEstimate() {
    return Container(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 25, bottom: 40),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 5),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TRIP SUMMARY',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.blueGrey.shade300,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 15),

          // Pickup & Destination locations
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                // Pickup row
                GestureDetector(
                  onTap: () => _showSearchInterface(isPickup: true),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0A4196),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _pickupController.text.isNotEmpty
                              ? _pickupController.text
                              : 'Current Location',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF0A4196),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        Icons.edit_location_alt,
                        size: 16,
                        color: Colors.grey.shade400,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Connecting line
                Container(
                  margin: const EdgeInsets.only(left: 4),
                  width: 2,
                  height: 12,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 8),
                // Destination row
                GestureDetector(
                  onTap: () => _showSearchInterface(isPickup: false),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Color(0xFFFF6400),
                        size: 14,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _destinationController.text.isNotEmpty
                              ? _destinationController.text
                              : 'Where to?',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0A4196),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        Icons.edit_location_alt,
                        size: 16,
                        color: Colors.grey.shade400,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),

          // Distance & Fare Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF0A4196).withAlpha(25)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A4196),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.directions_car_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_tripDistanceKm.toStringAsFixed(1)} km',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0A4196),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatTime(_tripDistanceKm),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₦${_formatCurrency(_offeredFare)}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0A4196),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Estimated fare',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _isCalculatingRoute
                  ? null
                  : () => setState(
                      () =>
                          _setStateAndNotify(RideBookingState.paymentSelection),
                    ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6400),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                _isCalculatingRoute ? 'Calculating Route...' : 'Continue →',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSelection() {
    return Container(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 25, bottom: 40),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 5),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PAYMENT METHOD',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.blueGrey.shade300,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 15),

          // Trip summary mini card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF0A4196).withAlpha(25)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.route_rounded,
                  color: Color(0xFF0A4196),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${_tripDistanceKm.toStringAsFixed(1)} km • ${_formatTime(_tripDistanceKm)}',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: const Color(0xFF0A4196),
                    ),
                  ),
                ),
                Text(
                  '₦${_formatCurrency(_offeredFare)}',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: const Color(0xFF0A4196),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          _buildPaymentOption(
            id: 'wallet',
            title: 'Wallet',
            icon: Icons.account_balance_wallet_rounded,
            iconBg: const Color(0xFFE8EEF8),
            iconColor: const Color(0xFF0A4196),
          ),
          const SizedBox(height: 10),
          _buildPaymentOption(
            id: 'bank_transfer',
            title: 'Bank Transfer',
            icon: Icons.sync_alt_rounded,
            iconBg: const Color(0xFFF3E8FF),
            iconColor: const Color(0xFF9333EA),
          ),
          const SizedBox(height: 10),
          _buildPaymentOption(
            id: 'cash',
            title: 'Cash',
            icon: Icons.money_rounded,
            iconBg: const Color(0xFFFFF0E6),
            iconColor: const Color(0xFFFF6400),
          ),

          const SizedBox(height: 25),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: () {
                if (_availableDrivers.isNotEmpty) {
                  _showDriversSheet();
                } else {
                  _requestRide();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6400),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                'Confirm Ride →',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption({
    required String id,
    required String title,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
  }) {
    final isSelected = _selectedPaymentMethod == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedPaymentMethod = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF0A4196) : Colors.grey.shade200,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0A4196),
                    ),
                  ),
                  Text(
                    id == 'wallet'
                        ? 'Pay with wallet balance'
                        : id == 'bank_transfer'
                        ? 'Transfer to bank account'
                        : 'Pay when you arrive',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A4196),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 16),
              )
            else
              const SizedBox(width: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchingState() {
    final screenHeight = MediaQuery.of(context).size.height;
    return Container(
      height: screenHeight,
      color: const Color(0xFF0A4196),
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Row(
                children: [
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    onPressed: () {
                      if (_currentRideId != null) {
                        _cancelCurrentRide();
                      } else {
                        setState(
                          () => _setStateAndNotify(RideBookingState.home),
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Finding Driver',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Pulse Graphic
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Concentric rings
                      Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.05),
                            width: 1,
                          ),
                        ),
                      ),
                      Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                            width: 1,
                          ),
                        ),
                      ),
                      Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.15),
                            width: 1,
                          ),
                        ),
                      ),
                      // Core Orange Circle
                      Container(
                        width: 80,
                        height: 80,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF6400),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.directions_car_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 35),
                  Text(
                    'Searching....',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Looking for nearby drivers in your area',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 40),
                  // Mini map preview
                  Container(
                    height: 140,
                    width: 260,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Stack(
                      children: [
                        // Grid lines
                        GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                childAspectRatio: 2,
                                crossAxisSpacing: 4,
                                mainAxisSpacing: 4,
                              ),
                          padding: const EdgeInsets.all(8),
                          itemCount: 12,
                          itemBuilder: (ctx, i) => Container(
                            decoration: BoxDecoration(
                              color: Colors.blueGrey.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        // Car pin
                        Positioned(
                          top: 50,
                          left: 100,
                          child: Icon(
                            Icons.directions_car,
                            color: const Color(0xFF0A4196),
                            size: 30,
                          ),
                        ),
                        // Dot pin
                        Positioned(
                          top: 80,
                          left: 70,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF0A4196),
                                width: 3,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Cancel button
            Padding(
              padding: EdgeInsets.only(
                left: 25,
                right: 25,
                bottom: MediaQuery.of(context).padding.bottom + 20,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_currentRideId != null) {
                      await _cancelCurrentRide();
                    } else {
                      setState(() => _setStateAndNotify(RideBookingState.home));
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Cancel Search',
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
      ),
    );
  }

  Widget _buildMapOverlays() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 20,
      left: 20,
      right: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_state == RideBookingState.active)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0A4196),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Colors.greenAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Trip Live',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
          else
            const SizedBox(), // Spacer

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _state == RideBookingState.tracking
                  ? const Color(0xFF0A4196)
                  : const Color(0xFFFF6400),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'ETA: ${_arrivalTime.isNotEmpty ? _arrivalTime : "4 min"}',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackingState() {
    final driverUser = _rideData?['driver'] ?? {};
    final driverProfile = driverUser['driver'] ?? {};
    final car = driverProfile['make'] != null
        ? "${driverProfile['make']} ${driverProfile['model']}"
        : 'Toyota Camry';
    final plate = driverProfile['license_plate'] ?? 'NYC 4829';
    final rating = driverProfile['rating'] ?? '4.8';
    final name = driverUser['name'] ?? 'Marcus Rivera';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Driver Info Row
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 55,
                  height: 55,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFF6B4B8A), Color(0xFFFF6400)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : 'M',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            name,
                            style: GoogleFonts.plusJakartaSans(
                              color: const Color(0xFF0A4196),
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8EEF8),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _selectedRideType,
                              style: GoogleFonts.plusJakartaSans(
                                color: const Color(0xFF0A4196),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Color(0xFFFF6400),
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            rating.toString(),
                            style: GoogleFonts.plusJakartaSans(
                              color: const Color(0xFFFF6400),
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '  · 1,240 trips',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.grey.shade400,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),

          // Vehicle Details Row
          Row(
            children: [
              Expanded(child: _buildDetailBox('VEHICLE', car)),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDetailBox(
                  'COLOR',
                  driverProfile['color'] ?? 'N/A',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: _buildDetailBox('PLATE', plate)),
            ],
          ),
          const SizedBox(height: 15),

          // Contact Buttons Row
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    final phone = driverUser['phone'] ?? '';
                    CallService().callPhoneNumber(phone);
                  },
                  icon: const Icon(
                    Icons.call_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                  label: Text(
                    'Call',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A4196),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (_currentRideId != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (ctx) => ChatScreen(
                            rideId: _currentRideId!,
                            otherUserName: name,
                            otherUserPhone: driverUser['phone'] ?? '',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: Color(0xFF0A4196),
                    size: 20,
                  ),
                  label: Text(
                    'Message',
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF0A4196),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade100,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 35),

          // Start Trip Button
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: () {
                // Mock transitioning to active state
                setState(() => _setStateAndNotify(RideBookingState.active));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6400),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                'Driver Is Here — Start Trip',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
          ),

          // Cancel Ride
          TextButton(
            onPressed: _showCancelConfirmation,
            child: Text(
              'Cancel Ride',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.blueGrey.shade300,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.blueGrey.shade300,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF0A4196),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildActiveRideState() {
    final driverUser = _rideData?['driver'] ?? {};
    final driverProfile = driverUser['driver'] ?? {};
    final car = driverProfile['make'] != null
        ? "${driverProfile['make']} ${driverProfile['model']}"
        : 'Vehicle assigned';
    final plate = driverProfile['license_plate'] ?? 'N/A';
    final name = driverUser['name'] ?? 'Driver';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Progress Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      color: Color(0xFF0A4196),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Times Square',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.blueGrey,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    'JFK Airport',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.blueGrey,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.location_on_outlined,
                    color: Color(0xFFFF6400),
                    size: 16,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Progress Bar
          Container(
            height: 6,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 22,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0A4196), Color(0xFFFF6400)],
                      ),
                    ),
                  ),
                ),
                Expanded(flex: 78, child: const SizedBox()),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '22% of trip completed',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.grey.shade400,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),

          // Stats Boxes
          Row(
            children: [
              Expanded(child: _buildDetailBox('DISTANCE', '12.4 mi')),
              const SizedBox(width: 10),
              Expanded(child: _buildDetailBox('SPEED', '38 mph')),
              const SizedBox(width: 10),
              Expanded(child: _buildDetailBox('FARE EST.', '\$18.50')),
            ],
          ),
          const SizedBox(height: 20),

          // Driver Mini Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF0A4196),
                  ),
                  child: Center(
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : 'M',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFF0A4196),
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '$car · $plate',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                // Phone
                IconButton(
                  onPressed: () async {
                    final phone = driverUser['phone'] ?? '';
                    if (phone.isNotEmpty) {
                      final uri = Uri.parse('tel:$phone');
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri);
                      }
                    }
                  },
                  icon: const Icon(
                    Icons.call_outlined,
                    color: Color(0xFF0A4196),
                    size: 20,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFE8EEF8),
                  ),
                ),
                const SizedBox(width: 8),
                // Alert
                IconButton(
                  onPressed: _showSOSDialog,
                  icon: const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFFF6400),
                    size: 20,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFFFF0E6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),

          // Cancel Ride
          TextButton(
            onPressed: _showCancelConfirmation,
            child: Text(
              'Cancel Ride',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.blueGrey.shade300,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCancelConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Cancel Ride?',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to cancel this ride? A cancellation fee might apply.',
          style: GoogleFonts.plusJakartaSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'No, Keep It',
              style: GoogleFonts.plusJakartaSans(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              _cancelCurrentRide();
            },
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
  }

  Future<void> _cancelCurrentRide() async {
    if (_currentRideId == null) return;
    try {
      setState(() => _isProcessing = true);
      await _apiService.cancelRide(_currentRideId!);
      setState(() {
        _setStateAndNotify(RideBookingState.home);
        _currentRideId = null;
        _rideData = null;
        _polylinePoints = [];
      });
      _statusTimer?.cancel();
      _fetchDrivers();
      if (mounted) {
        MessageService.success(context, 'Ride cancelled successfully');
      }
    } catch (e) {
      if (mounted) {
        MessageService.error(context, 'Failed to cancel ride: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Widget _buildSummaryState() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 60),
          const SizedBox(height: 15),
          Text(
            'Ride Completed!',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Total fare: ₦${_rideData?['fare'] ?? _offeredFare}',
            style: GoogleFonts.plusJakartaSans(color: Colors.grey),
          ),
          const SizedBox(height: 25),
          _fullWidthButton(
            'Rate Experience',
            () => setState(() => _setStateAndNotify(RideBookingState.rating)),
            const Color(0xFF0A4196),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingState() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'How was your trip?',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (i) => IconButton(
                icon: Icon(
                  i < _userRating ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 40,
                ),
                onPressed: () => setState(() => _userRating = i + 1.0),
              ),
            ),
          ),
          const SizedBox(height: 25),
          _fullWidthButton(
            'Done',
            () => setState(() {
              _setStateAndNotify(RideBookingState.home);
              _polylinePoints = [];
              _destinationLatLng = null;
              _destinationController.clear();
              _rideData = null;
              _currentRideId = null;
            }),
            const Color(0xFF0A4196),
          ),
        ],
      ),
    );
  }

  Widget _fullWidthButton(String label, VoidCallback? onTap, Color color) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 0,
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

/// A tile showing a nearby driver with distance, ETA, vehicle info and rating
class _DriverListTile extends StatelessWidget {
  final String name;
  final double distance;
  final String eta;
  final String vehicle;
  final String plate;
  final double rating;
  final VoidCallback? onTap;

  const _DriverListTile({
    required this.name,
    required this.distance,
    required this.eta,
    this.vehicle = '',
    this.plate = '',
    this.rating = 0.0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: onTap != null
                ? const Color(0xFF0A4196).withAlpha(30)
                : Colors.grey.shade200,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(6),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0A4196), Color(0xFF1565C0)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'D',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1F2937),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (rating > 0) ...[
                        const SizedBox(width: 6),
                        Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: Colors.amber.shade600,
                        ),
                        Text(
                          rating.toStringAsFixed(1),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.amber.shade700,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.directions_car_rounded,
                        size: 14,
                        color: Color(0xFF0A4196),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          vehicle.isNotEmpty ? vehicle : 'Vehicle assigned',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (plate.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.confirmation_number_rounded,
                            size: 14,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            plate,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Distance & ETA
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${distance.toStringAsFixed(1)} km',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0A4196),
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A4196).withAlpha(15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    eta,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0A4196),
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
}

class _PulseMarker extends StatefulWidget {
  final bool isFetching;
  const _PulseMarker({required this.isFetching});

  @override
  State<_PulseMarker> createState() => _PulseMarkerState();
}

class _PulseMarkerState extends State<_PulseMarker>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.isFetching
        ? const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        : Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Container(
                  width: 40 * _controller.value,
                  height: 40 * _controller.value,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(
                      0xFF0B1B2B,
                    ).withAlpha((255 * (1 - _controller.value)).toInt()),
                  ),
                ),
              ),
              Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Color(0xFF0A4196),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ],
          );
  }
}

class _SearchBottomSheet extends StatefulWidget {
  final Function(String, double, double, bool) onSelect;
  final bool isPickup;
  final String initialQuery;

  const _SearchBottomSheet({
    required this.onSelect,
    required this.isPickup,
    required this.initialQuery,
  });

  @override
  State<_SearchBottomSheet> createState() => _SearchBottomSheetState();
}

class _SearchBottomSheetState extends State<_SearchBottomSheet> {
  final _apiService = ApiService();
  final _pickupInputController = TextEditingController();
  final _destinationInputController = TextEditingController();
  List<Map<String, dynamic>> _suggestions = [];
  List<dynamic> _savedAddresses = [];
  bool _isEditingPickup = false;
  Timer? _debounce;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isEditingPickup = widget.isPickup;
    _pickupInputController.text = widget.isPickup
        ? widget.initialQuery
        : 'Current Location';
    _destinationInputController.text = widget.isPickup
        ? ''
        : widget.initialQuery;

    _fetchSavedAddresses();

    if (widget.initialQuery.isNotEmpty) {
      _onSearch(widget.initialQuery);
    }
  }

  Future<void> _fetchSavedAddresses() async {
    try {
      final res = await _apiService.getUserAddresses();
      if (mounted &&
          res.statusCode == 200 &&
          res.data is Map &&
          res.data['success'] == true) {
        setState(() => _savedAddresses = res.data['addresses'] ?? []);
      }
    } catch (e) {
      debugPrint('Saved addresses error: $e');
    }
  }

  Future<void> _saveAddress(Map<String, dynamic> location) async {
    try {
      await _apiService.addUserAddress(
        name: location['display_name'].toString().split(',').first.trim(),
        address: location['display_name'],
        latitude: location['lat'],
        longitude: location['lon'],
      );
      _fetchSavedAddresses();
      if (mounted) {
        MessageService.success(context, 'Address saved!');
      }
    } catch (e) {
      debugPrint('Save address error: $e');
    }
  }

  Future<void> _deleteAddress(int id) async {
    try {
      await _apiService.deleteUserAddress(id);
      _fetchSavedAddresses();
      if (mounted) {
        MessageService.success(context, 'Address removed');
      }
    } catch (e) {
      debugPrint('Delete address error: $e');
    }
  }

  void _onSearch(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      if (query.length < 3) {
        if (!mounted) return;
        setState(() => _suggestions = []);
        return;
      }
      if (mounted) setState(() => _isLoading = true);
      try {
        final res = await _apiService.geocode(query);
        if (!mounted) return;
        if (res.statusCode == 200 && res.data is List) {
          final List results = res.data;
          setState(() {
            _suggestions = results
                .map(
                  (item) => {
                    'display_name': item['display_name'] ?? 'Unknown location',
                    'lat': double.parse((item['lat'] ?? '0').toString()),
                    'lon': double.parse((item['lon'] ?? '0').toString()),
                  },
                )
                .toList();
          });
        }
      } catch (e) {
        debugPrint('Search error: $e');
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _pickupInputController.dispose();
    _destinationInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF0A4196);
    const orangeColor = Color(0xFFFF6400);

    return Scaffold(
      backgroundColor: primaryBlue,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Action Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Row(
                children: [
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Book a Ride',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),

            // Search Inputs (Stacked)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Column(
                children: [
                  // Pickup Input
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _buildTextField(
                            controller: _pickupInputController,
                            hint: 'Current Location',
                            isPickup: true,
                            isActive: _isEditingPickup,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Small connecting line visually
                  Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 36),
                    child: Container(
                      width: 1.5,
                      height: 10,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                  ),

                  // Destination Input
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: orangeColor,
                          size: 16,
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _buildTextField(
                            controller: _destinationInputController,
                            hint: 'Where are you going?',
                            isPickup: false,
                            isActive: !_isEditingPickup,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // White Content Sheet
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(color: Colors.white),
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    // Saved Addresses title
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'SAVED ADDRESSES',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.blueGrey.shade300,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          if (_savedAddresses.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Text(
                                '(${_savedAddresses.length})',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.blueGrey.shade300,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // List
                    Expanded(
                      child: _isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: primaryBlue,
                              ),
                            )
                          : _suggestions.isEmpty
                          ? _buildSavedAddresses(primaryBlue)
                          : ListView.separated(
                              padding: EdgeInsets.zero,
                              itemCount: _suggestions.length,
                              separatorBuilder: (ctx, i) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (ctx, i) {
                                final s = _suggestions[i];
                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 25,
                                  ),
                                  leading: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade50,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.location_on_rounded,
                                      color: primaryBlue.withValues(alpha: 0.8),
                                      size: 18,
                                    ),
                                  ),
                                  title: Text(
                                    s['display_name'],
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: primaryBlue,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: IconButton(
                                    icon: Icon(
                                      Icons.bookmark_add_outlined,
                                      color: primaryBlue.withValues(alpha: 0.5),
                                      size: 20,
                                    ),
                                    onPressed: () => _saveAddress(s),
                                    tooltip: 'Save address',
                                  ),
                                  onTap: () {
                                    widget.onSelect(
                                      s['display_name'],
                                      s['lat'],
                                      s['lon'],
                                      _isEditingPickup,
                                    );
                                    Navigator.pop(context);
                                  },
                                );
                              },
                            ),
                    ),

                    // Confirm Button at bottom
                    Padding(
                      padding: EdgeInsets.only(
                        left: 20,
                        right: 20,
                        bottom: MediaQuery.of(context).padding.bottom + 20,
                        top: 10,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: () {
                            // If they typed something but didn't select, we might handle it.
                            // For now, let them pop.
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(
                              0xFFFFB480,
                            ), // Light orange as in mockup
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Confirm Ride →',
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
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedAddresses(Color primaryBlue) {
    if (_savedAddresses.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark_border, size: 40, color: Colors.grey.shade300),
            const SizedBox(height: 10),
            Text(
              'No saved addresses yet',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.grey.shade400,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Search for a location and save it',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.grey.shade300,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: _savedAddresses.length,
      separatorBuilder: (ctx, i) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final addr = _savedAddresses[i];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 25),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.bookmark_rounded,
              color: const Color(0xFFFF6400).withValues(alpha: 0.8),
              size: 18,
            ),
          ),
          title: Text(
            addr['name'] ?? 'Saved Location',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: primaryBlue,
            ),
          ),
          subtitle: Text(
            addr['address'] ?? '',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: Colors.grey.shade500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: IconButton(
            icon: Icon(
              Icons.delete_outline,
              color: Colors.red.shade300,
              size: 20,
            ),
            onPressed: () => _deleteAddress(addr['id']),
            tooltip: 'Remove address',
          ),
          onTap: () {
            widget.onSelect(
              addr['address'],
              double.parse(addr['latitude'].toString()),
              double.parse(addr['longitude'].toString()),
              _isEditingPickup,
            );
            Navigator.pop(context);
          },
        );
      },
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required bool isPickup,
    required bool isActive,
  }) {
    return TextField(
      controller: controller,
      onChanged: (val) {
        if (isActive) _onSearch(val);
      },
      onTap: () {
        if (!isActive) {
          setState(() => _isEditingPickup = isPickup);
        }
      },
      style: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      cursorColor: const Color(0xFFFF6400),
      decoration: InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.zero,
        border: InputBorder.none,
        hintText: hint,
        hintStyle: GoogleFonts.plusJakartaSans(
          color: Colors.white.withValues(alpha: 0.6),
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
      ),
    );
  }
}

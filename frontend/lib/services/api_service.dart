import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../main.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  late final Dio _dio;

  factory ApiService() => _instance;

  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'https://metrodrop.codebyhweb.name.ng/api/v1',
        connectTimeout: const Duration(seconds: 90),
        receiveTimeout: const Duration(seconds: 90),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    // Bypass SSL certificate validation to resolve HandshakeException issues
    _dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.badCertificateCallback =
            (X509Certificate cert, String host, int port) => true;
        // Standard timeout for the socket itself
        client.connectionTimeout = const Duration(seconds: 30);
        return client;
      },
    );

    // Detailed Logging and Safety Interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          if (kDebugMode) {
            print('--- API REQ: ${options.method} ${options.path} ---');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            print(
              '--- API RES: ${response.statusCode} for ${response.requestOptions.path} ---',
            );
          }
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          if (kDebugMode) {
            print('--- API ERR: ${e.type} | Msg: ${e.message} ---');
            if (e.response != null) {
              print('Status: ${e.response?.statusCode}');
              print('Error Body: ${e.response?.data}');
            }
          }
          if (e.response?.statusCode == 401) {
            // Global 401 handling: Clear token and go to login
            logout();
          }
          return handler.next(e);
        },
      ),
    );
  }

  // --- Auth Management ---
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<void> saveUserType(String type) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_type', type);
  }

  Future<void> logout() async {
    try {
      final token = await getToken();
      if (token != null) {
        await _dio.post('/logout');
      }
    } catch (e) {
      // Ignore errors on logout
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('access_token');
      await prefs.remove('user_type');
      // Global redirect to login
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        '/login',
        (route) => false,
      );
    }
  }

  Future<String?> getUserType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_type');
  }

  // Helper to check if user has finished onboarding
  static Future<bool> hasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('onboarding_completed') ?? false;
  }

  static Future<void> setOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
  }

  // --- API Endpoints ---

  // Auth
  Future<Response> sendOtp(String phone) async {
    return await _dio.post('/auth/otp/send', data: {'phone': phone});
  }

  Future<Response> verifyOtp(String phone, String otp) async {
    return await _dio.post(
      '/auth/otp/verify',
      data: {'phone': phone, 'otp': otp},
    );
  }

  Future<Response> completeProfile({
    required String firstName,
    required String lastName,
    required String userType,
  }) async {
    return await _dio.post(
      '/auth/complete-profile',
      data: {
        'first_name': firstName,
        'last_name': lastName,
        'user_type': userType,
      },
    );
  }

  Future<Response> registerDriver(Map<String, dynamic> data) async {
    return await _dio.post('/driver/register', data: data);
  }

  // Legal Page
  Future<Response> getLegalPage(String pageSlug) async {
    return await _dio.get('/legal/$pageSlug');
  }

  // Profile & Settings
  Future<Response> getUserProfile() async {
    return await _dio.get('/user/profile');
  }

  Future<Response> getUserAddresses() async {
    return await _dio.get('/user/addresses');
  }

  Future<Response> addUserAddress({
    required String name,
    required String address,
    bool isDefault = false,
    double? latitude,
    double? longitude,
  }) async {
    return await _dio.post(
      '/user/addresses',
      data: {
        'name': name,
        'address': address,
        'is_default': isDefault,
        'latitude': latitude,
        'longitude': longitude,
      },
    );
  }

  Future<Response> deleteUserAddress(int id) async {
    return await _dio.delete('/user/addresses/$id');
  }

  Future<Response> getPreferences() async {
    return await _dio.get('/profile/preferences');
  }

  Future<Response> updatePreferences(Map<String, dynamic> data) async {
    return await _dio.post('/profile/preferences', data: data);
  }

  Future<Response> setTransactionPin(String pin, String pinConfirmation) async {
    return await _dio.post(
      '/profile/set-pin',
      data: {'pin': pin, 'pin_confirmation': pinConfirmation},
    );
  }

  Future<Response> getSettings() async {
    return await _dio.get('/admin/settings');
  }

  // Wallet
  Future<Response> getWallet() async {
    return await _dio.get('/wallet/balance');
  }

  Future<Response> getWalletHistory({
    String? type,
    String? status,
    String? startDate,
    String? endDate,
    String? search,
    int page = 1,
    int perPage = 15,
  }) async {
    final Map<String, dynamic> query = {'page': page, 'per_page': perPage};
    if (type != null) query['type'] = type;
    if (status != null) query['status'] = status;
    if (startDate != null) query['start_date'] = startDate;
    if (endDate != null) query['end_date'] = endDate;
    if (search != null) query['search'] = search;

    return await _dio.get('/wallet/transactions', queryParameters: query);
  }

  Future<Response> referralWithdraw(double amount) async {
    return await _dio.post(
      '/wallet/referral-withdraw',
      data: {'amount': amount},
    );
  }

  Future<Response> withdrawFunds(
    double amount,
    String bank,
    String accountNumber,
  ) async {
    return await _dio.post(
      '/wallet/withdraw',
      data: {'amount': amount, 'bank': bank, 'account_number': accountNumber},
    );
  }

  Future<Response> initializePayment(double amount) async {
    return await _dio.post('/wallet/fund/initialize', data: {'amount': amount});
  }

  Future<Response> verifyPayment(String reference) async {
    return await _dio.post(
      '/wallet/fund/verify',
      data: {'reference': reference},
    );
  }

  // Rider Flow
  Future<Response> getAvailableDrivers(
    double lat,
    double lng, {
    double radius = 10,
  }) async {
    return await _dio.get(
      '/ride/available-drivers',
      queryParameters: {'latitude': lat, 'longitude': lng, 'radius': radius},
    );
  }

  Future<Response> requestRide(Map<String, dynamic> data) async {
    return await _dio.post('/ride/request', data: data);
  }

  Future<Response> getRideStatus(String id) async {
    return await _dio.get('/ride/status/$id');
  }

  Future<Response> getRideHistory(String status) async {
    return await _dio.get(
      '/rides/history',
      queryParameters: {'status': status},
    );
  }

  Future<Response> cancelRide(String id) async {
    return await _dio.post('/ride/cancel/$id');
  }

  // Driver Flow
  Future<Response> updateDriverStatus(bool isOnline) async {
    return await _dio.post('/driver/status', data: {'is_online': isOnline});
  }

  Future<Response> updateDriverLocation(double lat, double lng) async {
    return await _dio.post(
      '/driver/update-location',
      data: {'latitude': lat, 'longitude': lng},
    );
  }

  Future<Response> getPendingRideRequest() async {
    return await _dio.get('/driver/ride-request');
  }

  Future<Response> acceptRide(String rideId) async {
    return await _dio.post('/ride/accept/$rideId');
  }

  Future<Response> startRide(String rideId, String otp) async {
    return await _dio.post('/ride/start/$rideId', data: {'otp': otp});
  }

  Future<Response> endRide(String rideId) async {
    return await _dio.post('/ride/end/$rideId');
  }

  Future<Response> getDriverTripHistory(String status) async {
    return await _dio.get(
      '/driver/history',
      queryParameters: {'status': status},
    );
  }

  Future<Response> updateDriverBankDetails(Map<String, dynamic> data) async {
    return await _dio.post('/driver/bank-details', data: data);
  }

  // Chat
  Future<Response> getChatMessages(String rideId) async {
    return await _dio.get('/ride/$rideId/messages');
  }

  Future<Response> sendChatMessage(String rideId, String message) async {
    return await _dio.post(
      '/ride/$rideId/messages',
      data: {'message': message},
    );
  }

  // Payments
  Future<Response> getPaymentMethods() async {
    return await _dio.get('/payment-methods');
  }

  Future<Response> addPaymentMethod({
    required String type,
    String? cardName,
    String? cardNumberLastFour,
    String? expiryDate,
  }) async {
    return await _dio.post(
      '/payment-methods',
      data: {
        'type': type,
        'card_name': cardName,
        'card_number_last_four': cardNumberLastFour,
        'expiry_date': expiryDate,
      },
    );
  }

  // Promotions & Rewards
  Future<Response> getPromocodes() async {
    return await _dio.get('/promocodes');
  }

  Future<Response> applyPromocode(String code) async {
    return await _dio.post('/promocodes/apply', data: {'code': code});
  }

  Future<Response> getRewards() async {
    return await _dio.get('/user/rewards');
  }

  Future<Response> getReferralStats() async {
    return await _dio.get('/referrals/stats');
  }

  // Interstate
  Future<Response> getStates() async {
    return await _dio.get('/locations/states');
  }

  Future<Response> getInterstateCompanies() async {
    return await _dio.get('/interstate/companies');
  }

  Future<Response> searchInterstateRoutes(
    String origin,
    String destination,
    String date,
  ) async {
    return await _dio.post(
      '/interstate/search',
      data: {'origin': origin, 'destination': destination, 'date': date},
    );
  }

  Future<Response> bookInterstateSeat({
    required int scheduleId,
    required List<int> seatNumbers,
    required String passengerName,
    required String passengerPhone,
    required String nextOfKinPhone,
    required double amount,
    String? pickupOption,
    String paymentMethod = 'wallet',
  }) async {
    return await _dio.post(
      '/interstate/book',
      data: {
        'bus_schedule_id': scheduleId,
        'seat_numbers': seatNumbers,
        'passenger_name': passengerName,
        'passenger_phone': passengerPhone,
        'next_of_kin_phone': nextOfKinPhone,
        'amount': amount,
        'pickup_option': pickupOption,
        'payment_method': paymentMethod.toLowerCase(),
      },
    );
  }

  Future<Response> getInterstateBookings() async {
    return await _dio.get('/interstate/bookings');
  }

  // Bills & Packages
  Future<Response> getBillHistory() async {
    return await _dio.get('/bills/history');
  }

  Future<Response> buyAirtime({
    required String provider,
    required String phone,
    required double amount,
    required String pin,
  }) async {
    return await _dio.post(
      '/bills/airtime',
      data: {
        'provider': provider,
        'phone': phone,
        'amount': amount,
        'pin': pin,
      },
    );
  }

  Future<Response> buyData({
    required String provider,
    required String phone,
    required String bundle,
    required double amount,
    required String pin,
    String? serviceId,
    String? variationCode,
  }) async {
    return await _dio.post(
      '/bills/data',
      data: {
        'provider': provider,
        'phone': phone,
        'bundle': bundle,
        'amount': amount,
        'pin': pin,
        'service_id': serviceId ?? '',
        'variation_code': variationCode ?? '',
      },
    );
  }

  Future<Response> getDataPlans(String provider) async {
    return await _dio.get(
      '/bills/data/plans',
      queryParameters: {'provider': provider},
    );
  }

  Future<Response> payElectricity({
    required String provider,
    required String meterNumber,
    required double amount,
    required String pin,
  }) async {
    return await _dio.post(
      '/bills/electricity',
      data: {
        'provider': provider,
        'meter_number': meterNumber,
        'amount': amount,
        'pin': pin,
      },
    );
  }

  Future<Response> getPackages() async {
    return await _dio.get('/packages');
  }

  Future<Response> purchasePackage(
    int packageId, {
    String paymentMethod = 'wallet',
  }) async {
    return await _dio.post(
      '/packages/purchase',
      data: {
        'package_id': packageId,
        'payment_method': paymentMethod.toLowerCase(),
      },
    );
  }

  // Maps & Geocoding
  Future<Response> geocode(String query) async {
    return await _dio.get(
      'https://nominatim.openstreetmap.org/search',
      queryParameters: {
        'q': query,
        'format': 'json',
        'addressdetails': 1,
        'limit': 10,
        'countrycodes': 'ng',
      },
      options: Options(headers: {'User-Agent': 'MetroDrop/1.0'}),
    );
  }

  Future<Response> reverseGeocode(double lat, double lng) async {
    return await _dio.get(
      'https://nominatim.openstreetmap.org/reverse',
      queryParameters: {
        'lat': lat,
        'lon': lng,
        'format': 'json',
        'countrycodes': 'ng',
      },
      options: Options(headers: {'User-Agent': 'MetroDrop/1.0'}),
    );
  }

  Future<Response> getRoute(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) async {
    return await _dio.get(
      '/ride/route',
      queryParameters: {
        'pickup_lat': startLat,
        'pickup_lng': startLng,
        'destination_lat': endLat,
        'destination_lng': endLng,
      },
    );
  }

  Future<Response> getOSRMRoute(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) async {
    final url =
        'https://router.project-osrm.org/route/v1/driving/$startLng,$startLat;$endLng,$endLat';
    return await _dio.get(
      url,
      queryParameters: {'overview': 'full', 'geometries': 'geojson'},
    );
  }
}

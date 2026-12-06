import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login_screen.dart';
import 'screens/registration_screen.dart';
import 'screens/otp_verification_screen.dart';
import 'screens/driver_dashboard_screen.dart';
import 'screens/trip_summary_screen.dart';
import 'screens/interstate_search_screen.dart';
import 'screens/interstate_companies_screen.dart';
import 'screens/interstate_schedule_screen.dart';
import 'screens/interstate_seat_selection_screen.dart';
import 'screens/interstate_checkout_screen.dart';
import 'screens/interstate_summary_screen.dart';
import 'screens/interstate_payment_screen.dart';
import 'screens/interstate_ticket_screen.dart';
import 'screens/interstate_trips_screen.dart';
import 'screens/withdrawal_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/bills_screen.dart';
import 'screens/buy_airtime_screen.dart';
import 'screens/buy_data_screen.dart';
import 'screens/pay_electricity_screen.dart';
import 'screens/referral_screen.dart';
import 'screens/sos_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/help_center_screen.dart';
import 'screens/book_ride_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/notification_options_screen.dart';
import 'screens/language_screen.dart';
import 'screens/currency_screen.dart';
import 'screens/about_us_screen.dart';
import 'screens/privacy_policy_screen.dart';
import 'screens/contact_us_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/security_settings_screen.dart';
import 'screens/ride_tracking_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/success_screen.dart';
import 'screens/location_screen.dart';
import 'screens/rider_main_screen.dart';
import 'screens/activity_screen.dart';
import 'screens/account_screen.dart';
import 'screens/offline_screen.dart';
import 'screens/set_pin_screen.dart';
import 'screens/referral_withdraw_screen.dart';
import 'screens/transaction_history_screen.dart';
import 'services/api_service.dart';

import 'dart:io';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  HttpOverrides.global = MyHttpOverrides();
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

// ⚡ Fonts are bundled locally in assets/fonts/ using variable font files.
// This eliminates google_fonts network downloads during build. 🎉

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isOffline = false;
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    _checkInitialConnectivity();
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) {
      _updateConnectionStatus(results);
    });
  }

  Future<void> _checkInitialConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    _updateConnectionStatus(results);
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    setState(() {
      _isOffline =
          results.isEmpty || results.every((r) => r == ConnectivityResult.none);
    });
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0A4196);
    const accentColor = Color(0xFFFF6400);

    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Metro Drop',
      theme: ThemeData(
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: accentColor,
        ),
        useMaterial3: true,
      ),
      builder: (context, child) {
        return Stack(
          children: [
            child ?? const SizedBox(),
            if (_isOffline) const OfflineScreen(),
          ],
        );
      },
      home: const SplashScreen(),
      onGenerateRoute: (settings) {
        if (settings.name == '/verify-otp') {
          final phone = settings.arguments as String;
          return MaterialPageRoute(
            builder: (context) => OtpVerificationScreen(phone: phone),
          );
        }
        if (settings.name == '/ride-tracking') {
          final rideId = settings.arguments as String;
          return MaterialPageRoute(
            builder: (context) => RideTrackingScreen(rideId: rideId),
          );
        }
        if (settings.name == '/success') {
          final data = settings.arguments as Map<String, dynamic>? ?? {};
          return MaterialPageRoute(
            builder: (context) => SuccessScreen(
              title: data['title'] ?? 'Congratulations!',
              message:
                  data['message'] ?? 'Your account is ready. Welcome aboard!',
              userType: data['userType'] as String?,
              onButtonPressed:
                  data['onButtonPressed'] ??
                  () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/home',
                    (route) => false,
                  ),
            ),
          );
        }
        return null;
      },
      routes: {
        '/login': (context) => const LoginScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/register': (context) => const RegistrationScreen(),
        '/home': (context) => const HomeScreen(),
        '/book-ride': (context) => const BookRideScreen(),
        '/enable-location': (context) => const LocationEnableScreen(),
        '/driver/dashboard': (context) => const DriverDashboardScreen(),
        '/wallet': (context) => const WalletScreen(),
        '/trip-summary': (context) {
          final ride =
              ModalRoute.of(context)!.settings.arguments
                  as Map<String, dynamic>;
          return TripSummaryScreen(rideData: ride);
        },
        '/activity': (context) => const ActivityScreen(),
        '/account': (context) => const AccountScreen(),
        '/interstate-search': (context) => const InterstateSearchScreen(),
        '/interstate-companies': (context) => const InterstateCompaniesScreen(),
        '/interstate-schedule': (context) => const InterstateScheduleScreen(),
        '/interstate-seat-selection': (context) =>
            const InterstateSeatSelectionScreen(),
        '/interstate-checkout': (context) => const InterstateCheckoutScreen(),
        '/interstate-summary': (context) => const InterstateSummaryScreen(),
        '/interstate-payment': (context) => const InterstatePaymentScreen(),
        '/interstate-ticket': (context) => const InterstateTicketScreen(),
        '/interstate-trips': (context) => const InterstateTripsScreen(),
        '/withdrawal': (context) => const WithdrawalScreen(),
        '/bills': (context) => const BillsScreen(),
        '/buy-airtime': (context) => const BuyAirtimeScreen(),
        '/buy-data': (context) => const BuyDataScreen(),
        '/pay-electricity': (context) => const PayElectricityScreen(),
        '/referrals': (context) => const ReferralScreen(),
        '/sos': (context) => const SosScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/help': (context) => const HelpCenterScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/settings/notifications': (context) =>
            const NotificationOptionsScreen(),
        '/settings/language': (context) => const LanguageScreen(),
        '/settings/currency': (context) => const CurrencyScreen(),
        '/settings/about': (context) => const AboutUsScreen(),
        '/settings/privacy': (context) => const PrivacyPolicyScreen(),
        '/settings/contact': (context) => const ContactUsScreen(),
        '/settings/security': (context) => const SecuritySettingsScreen(),
        '/edit-profile': (context) => const EditProfileScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/set-pin': (context) => const SetPinScreen(),
        '/referral-withdraw': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as double;
          return ReferralWithdrawScreen(referralBalance: args);
        },
        '/transaction-history': (context) => const TransactionHistoryScreen(),
        '/bootstrap': (context) => const AppBootstrap(),
      },
    );
  }
}

class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key});

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final token = await ApiService().getToken();

    if (!mounted) return;

    // Move permissions to a more stable place later, but for now don't block boot
    Future.delayed(const Duration(seconds: 1), () {
      [Permission.location, Permission.contacts, Permission.storage].request();
    });

    if (token != null) {
      try {
        final response = await ApiService().getUserProfile();
        if (response.data['success']) {
          final user = response.data['user'];
          if (user['status'] != null && user['status'] != 'active') {
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove('access_token');
            await prefs.remove('user_type');
            if (mounted) Navigator.pushReplacementNamed(context, '/login');
            return;
          }
          if (user['first_name'] == null ||
              user['first_name'].toString().trim().isEmpty) {
            if (mounted) Navigator.pushReplacementNamed(context, '/register');
            return;
          }
          if (mounted) Navigator.pushReplacementNamed(context, '/home');
        } else {
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('access_token');
          await prefs.remove('user_type');
          if (mounted) Navigator.pushReplacementNamed(context, '/login');
        }
      } catch (e) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('access_token');
        await prefs.remove('user_type');
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const OnboardingScreen()),
          );
        }
      }
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _userType;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserType();
  }

  void _loadUserType() async {
    final type = await ApiService().getUserType();
    setState(() {
      _userType = type;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_userType == 'driver') {
      return const DriverDashboardScreen();
    }

    return const RiderMainScreen();
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'book_ride_screen.dart';
import 'activity_screen.dart';
import 'wallet_screen.dart';
import 'account_screen.dart';

class RiderMainScreen extends StatefulWidget {
  const RiderMainScreen({super.key});

  @override
  State<RiderMainScreen> createState() => _RiderMainScreenState();
}

class _RiderMainScreenState extends State<RiderMainScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _apiService = ApiService();
  int _currentIndex = 0;
  Map<String, dynamic>? _profileData;
  final ValueNotifier<bool> _showBottomNav = ValueNotifier<bool>(true);

  late final List<Widget> _screens;

  static const _accent = Color(0xFF0A4196);

  @override
  void initState() {
    super.initState();
    _screens = [
      BookRideScreen(showBottomNav: _showBottomNav),
      const ActivityScreen(),
      const WalletScreen(),
      const AccountScreen(),
    ];
    _fetchProfile();
  }

  @override
  void dispose() {
    _showBottomNav.dispose();
    super.dispose();
  }

  Future<void> _fetchProfile() async {
    try {
      final res = await _apiService.getUserProfile();
      if (res.data['success']) {
        setState(() => _profileData = res.data['user']);
      }
    } catch (e) {
      debugPrint('Profile fetch error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      drawer: _buildDrawer(),
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: ValueListenableBuilder<bool>(
        valueListenable: _showBottomNav,
        builder: (ctx, show, child) {
          if (!show) return const SizedBox.shrink();
          return Container(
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
                  currentIndex: _currentIndex,
                  onTap: (index) => setState(() => _currentIndex = index),
                  type: BottomNavigationBarType.fixed,
                  backgroundColor: Colors.white,
                  selectedItemColor: _accent,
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
                      icon: Icon(Icons.history_outlined),
                      activeIcon: Icon(Icons.history_rounded),
                      label: 'Activity',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.account_balance_wallet_outlined),
                      activeIcon: Icon(Icons.account_balance_wallet_rounded),
                      label: 'Wallet',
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
          );
        },
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: _accent),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person, color: Colors.white, size: 35),
                ),
                const SizedBox(height: 10),
                Text(
                  _profileData != null
                      ? "${_profileData!['first_name']} ${_profileData!['last_name']}"
                      : "ParcelRunper",
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  _profileData != null ? _profileData!['phone'] : "",
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          _drawerItem(
            Icons.settings,
            "Settings",
            () => Navigator.pushNamed(context, '/settings'),
          ),
          _drawerItem(
            Icons.card_giftcard,
            "Refer & Earn",
            () => Navigator.pushNamed(context, '/referral'),
          ),
          _drawerItem(
            Icons.help_outline,
            "Help & Support",
            () => Navigator.pushNamed(context, '/help'),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87),
      title: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          color: Colors.black87,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: () {
        Navigator.pop(context); // Close drawer
        onTap();
      },
    );
  }
}

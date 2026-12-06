import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const _primaryBlue = Color(0xFF0A4196);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: _primaryBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Notifications',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
        actions: [
          TextButton(
            onPressed: () {},
            child: Text(
              'Clear All',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white70,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        children: [
          _groupLabel('Today'),
          _notifTile(
            icon: Icons.local_offer_rounded,
            title: '50% Off Promo!',
            body: 'Use code METRO50 for half off your next 3 rides.',
            time: '10:30 AM',
            color: Colors.red,
          ),
          _notifTile(
            icon: Icons.account_balance_wallet_rounded,
            title: 'Wallet Funded',
            body: '₦5,000.00 has been added to your wallet successfully.',
            time: '09:15 AM',
            color: const Color(0xFF00897B),
          ),

          const SizedBox(height: 8),
          _groupLabel('Yesterday'),
          _notifTile(
            icon: Icons.directions_car_rounded,
            title: 'Trip Completed',
            body: 'Your trip with John Doe was completed successfully.',
            time: 'Yesterday',
            color: _primaryBlue,
          ),
          _notifTile(
            icon: Icons.security_rounded,
            title: 'Security Alert',
            body: 'New login from a new device detected. Not you? Contact support.',
            time: 'Yesterday',
            color: Colors.orange,
          ),
          _notifTile(
            icon: Icons.receipt_long_rounded,
            title: 'Electricity Bill Paid',
            body: 'Token: 1234-5678-9012 for ₦3,000.00 generated.',
            time: 'Yesterday',
            color: const Color(0xFF673AB7),
          ),
        ],
      ),
    );
  }

  Widget _groupLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Colors.blueGrey[300],
          letterSpacing: 1.4,
        ),
      ),
    );
  }

  Widget _notifTile({
    required IconData icon,
    required String title,
    required String body,
    required String time,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withAlpha(35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: const Color(0xFF0A4196),
                        ),
                      ),
                    ),
                    Text(
                      time,
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.blueGrey[200],
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.blueGrey[400],
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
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
          'Settings',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Blue top section
          Container(
            color: _primaryBlue,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Text(
              'Manage your app preferences',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white60,
                fontSize: 14,
              ),
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              children: [
                _sectionLabel('Preferences'),
                _settingsItem(
                  Icons.notifications_none_rounded,
                  'Notification Options',
                  'Customize alerts and sounds',
                  onTap: () => Navigator.pushNamed(context, '/settings/notifications'),
                ),
                _settingsItem(
                  Icons.translate_rounded,
                  'Language',
                  'App display language',
                  onTap: () => Navigator.pushNamed(context, '/settings/language'),
                ),
                _settingsItem(
                  Icons.currency_exchange_rounded,
                  'Currency',
                  'Display currency format',
                  onTap: () => Navigator.pushNamed(context, '/settings/currency'),
                ),

                const SizedBox(height: 20),
                _sectionLabel('About'),
                _settingsItem(
                  Icons.info_outline_rounded,
                  'About Us',
                  'Learn about ParcelRun',
                  onTap: () => Navigator.pushNamed(context, '/settings/about'),
                ),
                _settingsItem(
                  Icons.lock_outline_rounded,
                  'Privacy Policy',
                  'How we handle your data',
                  onTap: () => Navigator.pushNamed(context, '/settings/privacy'),
                ),
                _settingsItem(
                  Icons.help_outline_rounded,
                  'FAQs',
                  'Frequently asked questions',
                  onTap: () => Navigator.pushNamed(context, '/help'),
                ),

                const SizedBox(height: 20),
                _sectionLabel('Support'),
                _settingsItem(
                  Icons.feedback_outlined,
                  'Send Feedback',
                  'Help us improve the app',
                  onTap: () {},
                ),
                _settingsItem(
                  Icons.support_agent_rounded,
                  'Contact Us',
                  'Reach our support team',
                  onTap: () => Navigator.pushNamed(context, '/settings/contact'),
                ),
                _settingsItem(
                  Icons.person_add_outlined,
                  'Invite Friends',
                  'Refer and earn rewards',
                  onTap: () => Navigator.pushNamed(context, '/referrals'),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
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

  Widget _settingsItem(
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _primaryBlue.withAlpha(15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: _primaryBlue, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: _primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: Colors.blueGrey[300],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.grey.shade300, size: 20),
          ],
        ),
      ),
    );
  }
}

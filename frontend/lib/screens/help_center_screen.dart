import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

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
          'Help & Support',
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
          // Blue top section with search
          Container(
            color: _primaryBlue,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How can we help you today?',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white60,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    style: GoogleFonts.plusJakartaSans(color: Colors.white),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Search for help...',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: Colors.white54,
                        fontSize: 14,
                      ),
                      prefixIcon: const Icon(Icons.search_rounded, color: Colors.white54, size: 20),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Contact Cards
                  _sectionLabel('Contact Us Directly'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _contactCard(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'Live Chat',
                        subtitle: 'Chat with an agent',
                        color: _primaryBlue,
                      ),
                      const SizedBox(width: 12),
                      _contactCard(
                        icon: Icons.email_outlined,
                        title: 'Email',
                        subtitle: 'support@parcelrun.ng',
                        color: const Color(0xFF00897B),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // FAQs
                  _sectionLabel('Frequently Asked Questions'),
                  const SizedBox(height: 12),
                  _faqTile(
                    'How do I reset my password?',
                    'You can reset your password from the login screen by tapping "Forgot Password" and following the instructions sent to your registered phone number.',
                  ),
                  _faqTile(
                    'Why was my driver application rejected?',
                    'Applications may be rejected due to incomplete documentation, failed vehicle inspection, or unverified identity. Please contact support for details.',
                  ),
                  _faqTile(
                    'How are trip fares calculated?',
                    'Fares are computed based on distance, current demand, vehicle type selected, and any applicable promo codes or packages active on your account.',
                  ),
                  _faqTile(
                    'Can I cancel an interstate bus booking?',
                    'Yes, cancellations can be made up to 24 hours before departure. Refund policies vary based on the bus company and cancellation timeline.',
                  ),
                  _faqTile(
                    'How long do wallet withdrawals take?',
                    'Referral balance withdrawals to your main wallet are instant. Bank withdrawals may take 1–3 business days depending on your financial institution.',
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(
      label.toUpperCase(),
      style: GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: Colors.blueGrey[300],
        letterSpacing: 1.4,
      ),
    );
  }

  Widget _contactCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(35)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: Colors.blueGrey[300],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _faqTile(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Theme(
        data: ThemeData().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          title: Text(
            question,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _primaryBlue,
            ),
          ),
          iconColor: _primaryBlue,
          collapsedIconColor: Colors.blueGrey[200],
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                answer,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.blueGrey[400],
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

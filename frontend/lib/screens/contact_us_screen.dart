import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Contact Us',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
        child: Column(
          children: [
            // Using a nice illustrated container space as a placeholder for the graphic
            Container(
              height: 250,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F4F8),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.support_agent,
                    size: 100,
                    color: Color(0xFF0A4196),
                  ),
                  Positioned(
                    top: 40,
                    right: 60,
                    child: Icon(
                      Icons.help_outline,
                      color: Colors.red.withAlpha(150),
                      size: 40,
                    ),
                  ),
                  Positioned(
                    bottom: 40,
                    left: 60,
                    child: Icon(
                      Icons.chat_bubble_outline,
                      color: Colors.blue.withAlpha(150),
                      size: 40,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Text(
              'Contact Us',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'If you face any trouble for item ordering feel free to contact us.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),

            _contactCard(Icons.phone_in_talk, '+1 232 456 7789'),
            const SizedBox(height: 15),
            _contactCard(Icons.email_outlined, 'help@parcelrun.example'),
          ],
        ),
      ),
    );
  }

  Widget _contactCard(IconData icon, String detail) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.withAlpha(50)),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF0A4196).withAlpha(30),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF0A4196)),
          ),
          const SizedBox(width: 20),
          Text(
            detail,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

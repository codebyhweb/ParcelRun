import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Privacy Policy',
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _policySection(
              title: null,
              content:
                  "Egestas nunc neque sed lobortis tellus, sociis justo felis. Id amet orci auctor diam dolor vt metus. Fringilla nulla mauris fermentum, nisl diam diam urus nec maecenas id non.",
            ),
            _policySection(
              title: "User Information",
              content:
                  "Phasellus porttitor sed vulputate quis eget eu urna. Et tempus lectus arcu. In Morbi dolor volutpat vitae eu, tempor adipiscing vitae, per vitae. Sed eu condimentum turpis, tempus ullamcorper sem faucibus sem. Vel congue diam pretium duis ultricies mauris.",
            ),
            _policySection(
              title: "Cookies",
              content:
                  "Quis ultrices donec cursus eget tempus in ut in lorem accumsan magna dignissim praesent auctor pellentesque aenean.\n\nLobortis adipiscing vitae semper id tellus tortor massa. Egestas in amet bibendum turpis eu interdum vitae in laoreet. Nunc, pulvinar volutpat rutrum diam rhoncus in.",
            ),
            _policySection(
              title: "Links To The Other Sites",
              content:
                  "Ornare pulvinar eleifend auctor eget. Quam ad sapien, augue pellentesque purus arcu tortor. Venenatis in id id tempus vitae lectus eu porttitor quis. Leo diam ipsum consequat mi pharetra egestas iaculis. Amet orci nisl eleifend enim amet, dui.",
            ),
            _policySection(
              title: "Information Sharing",
              content:
                  "Nulla in enim eget aliquet morbi et. Lobortis curae mattis turpis sed eu. Odio sed odio odio eu faucibus venenatis, bibendum aliquet dignissim feugiat rhoncus egestas massa dictum augue. Laoreet ante proin nec massa mi consectetuer iaculis.",
            ),
          ],
        ),
      ),
    );
  }

  Widget _policySection({String? title, required String content}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 10),
          ],
          Text(
            content,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: Colors.black54,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

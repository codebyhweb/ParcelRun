import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class OfflineScreen extends StatefulWidget {
  const OfflineScreen({super.key});

  @override
  State<OfflineScreen> createState() => _OfflineScreenState();
}

class _OfflineScreenState extends State<OfflineScreen> {
  bool _isChecking = false;

  Future<void> _checkConnection() async {
    setState(() => _isChecking = true);
    await Future.delayed(const Duration(seconds: 1));
    final result = await Connectivity().checkConnectivity();
    if (result.isNotEmpty && result.any((r) => r != ConnectivityResult.none)) {
      // Connection restored, handled by main listener
    }
    if (mounted) setState(() => _isChecking = false);
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0A4196);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 40),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, const Color(0xFFF1F5F9).withAlpha(150)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            const Spacer(flex: 2),
            // Illustration Area
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: primaryColor.withAlpha(5),
                    shape: BoxShape.circle,
                  ),
                ),
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: primaryColor.withAlpha(10),
                    shape: BoxShape.circle,
                  ),
                ),
                const Icon(
                  Icons.wifi_off_rounded,
                  size: 80,
                  color: primaryColor,
                ),
              ],
            ),
            const SizedBox(height: 50),
            // Text Content
            Text(
              'Connection Lost',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              'Your journey is paused. Please check your internet settings so we can continue your ParcelRun session.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                color: Colors.grey[500],
                height: 1.6,
                fontWeight: FontWeight.w400,
              ),
            ),
            const Spacer(flex: 3),
            // Actions
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _isChecking ? null : _checkConnection,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: _isChecking
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Text(
                        'Reconnect Now',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 15),
            TextButton(
              onPressed: () {
                // Open system settings placeholder
              },
              child: Text(
                'Open Settings',
                style: GoogleFonts.plusJakartaSans(
                  color: primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

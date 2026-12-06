import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';
import 'vehicle_details_screen.dart';

class DriverVerificationScreen extends StatefulWidget {
  const DriverVerificationScreen({super.key});

  @override
  State<DriverVerificationScreen> createState() =>
      _DriverVerificationScreenState();
}

class _DriverVerificationScreenState extends State<DriverVerificationScreen> {
  final _apiService = ApiService();
  bool _licenseUploaded = false;
  bool _profileUploaded = false;
  String? _licensePath;
  String? _profilePath;
  final primaryColor = const Color(0xFF0A4196);

  Future<void> _pickFile(bool isLicense) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );
      if (result != null && result.files.single.path != null) {
        setState(() {
          if (isLicense) {
            _licensePath = result.files.single.path;
          } else {
            _profilePath = result.files.single.path;
          }
        });
        if (mounted) await _uploadFile(isLicense);
      }
    } catch (e) {
      debugPrint('Pick error: $e');
    }
  }

  Future<void> _uploadFile(bool isLicense) async {
    try {
      final path = isLicense ? _licensePath! : _profilePath!;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          path,
          filename: path.split('\\').last.split('/').last,
        ),
        'type': isLicense ? 'license' : 'face_scan',
      });
      await _apiService.registerDriver({'document': formData});
      if (mounted) {
        setState(() {
          if (isLicense) {
            _licenseUploaded = true;
          } else {
            _profileUploaded = true;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    bool canProceed = _licenseUploaded && _profileUploaded;
    double progress =
        ((_licenseUploaded ? 0.5 : 0.0) + (_profileUploaded ? 0.5 : 0.0));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Identity Verification',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Progress Bar
              Container(
                height: 10,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0A4196), Color(0xFF012A54)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0A4196).withAlpha(100),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 35),

              Text(
                'Security First',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'To ensure a safe ecosystem, please provide the following details.',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.grey[600],
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 40),

              _documentCard(
                title: 'Driver\'s License',
                desc: 'A valid front and back scan of your identification.',
                isDone: _licenseUploaded,
                icon: Icons.badge_rounded,
                onTap: () => _pickFile(true),
              ),
              const SizedBox(height: 25),
              _documentCard(
                title: 'Profile FaceScan',
                desc: 'A high-fidelity photo for rider recognition.',
                isDone: _profileUploaded,
                icon: Icons.face_retouching_natural_rounded,
                onTap: () => _pickFile(false),
              ),

              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 65,
                child: ElevatedButton(
                  onPressed: canProceed
                      ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const VehicleDetailsScreen(),
                          ),
                        )
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canProceed
                        ? primaryColor
                        : Colors.grey[200],
                    foregroundColor: canProceed ? Colors.white : Colors.grey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: canProceed ? 10 : 0,
                    shadowColor: canProceed
                        ? primaryColor.withAlpha(100)
                        : Colors.transparent,
                  ),
                  child: Text(
                    'Continue to Vehicle',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _documentCard({
    required String title,
    required String desc,
    required bool isDone,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: isDone ? Colors.green.withAlpha(10) : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isDone ? Colors.green : Colors.grey[200]!,
            width: 2,
          ),
          boxShadow: isDone
              ? []
              : [
                  const BoxShadow(
                    color: Colors.black12,
                    blurRadius: 15,
                    offset: Offset(0, 5),
                  ),
                ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: isDone ? Colors.green : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                isDone ? Icons.check_circle_rounded : icon,
                color: isDone ? Colors.white : primaryColor,
                size: 28,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDone ? Colors.green[800] : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    desc,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

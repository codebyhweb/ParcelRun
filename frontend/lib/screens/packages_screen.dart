import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class PackagesScreen extends StatefulWidget {
  const PackagesScreen({super.key});

  @override
  State<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends State<PackagesScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  List<dynamic> _packages = [];
  int _selectedPackageIndex = 0;
  String _paymentMethod = 'wallet';

  static const _accent = Color(0xFF0A4196);
  static const _coral = Color(0xFFFF6400);

  @override
  void initState() {
    super.initState();
    _fetchPackages();
  }

  Future<void> _fetchPackages() async {
    try {
      final response = await _apiService.getPackages();
      if (response.data['success']) {
        setState(() => _packages = response.data['packages'] ?? []);
      }
    } catch (e) {
      debugPrint('Error fetching packages: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _purchasePackage(int id) async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.purchasePackage(
        id,
        paymentMethod: _paymentMethod,
      );
      if (response.data['success']) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Package purchased successfully!'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.only(
                top: 20,
                right: 20,
                left: MediaQuery.of(context).size.width * 0.5,
              ),
            ),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.only(
              top: 20,
              right: 20,
              left: MediaQuery.of(context).size.width * 0.5,
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Subscription Packages',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.black87,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _accent))
          : _packages.isEmpty
          ? Center(
              child: Text(
                'No packages available at the moment.',
                style: GoogleFonts.plusJakartaSans(color: Colors.grey.shade600),
              ),
            )
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select a package that works for you and save on your daily rides.',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 25),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_packages.length, (index) {
                        return GestureDetector(
                          onTap: () => setState(() => _selectedPackageIndex = index),
                          child: Container(
                            margin: const EdgeInsets.only(right: 15),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: _selectedPackageIndex == index ? _coral : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _selectedPackageIndex == index ? _coral : Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              _packages[index]['name'],
                              style: GoogleFonts.plusJakartaSans(
                                color: _selectedPackageIndex == index ? Colors.white : Colors.black87,
                                fontWeight: _selectedPackageIndex == index ? FontWeight.w800 : FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildPackageDetailsCard(_packages[_selectedPackageIndex]),
                  const SizedBox(height: 30),
                  Text(
                    'Payment Method',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _paymentOption(
                    'wallet',
                    'ParcelRun Wallet',
                    Icons.account_balance_wallet,
                    _accent,
                  ),
                  _paymentOption(
                    'card',
                    'Credit/Debit Card',
                    Icons.credit_card,
                    _coral,
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () => _purchasePackage(_packages[_selectedPackageIndex]['id']),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: Text(
                        'Purchase Package',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _paymentOption(String title, String subtitle, IconData icon, Color highlightColor) {
    bool isSel = _paymentMethod == title;
    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = title),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSel ? highlightColor : Colors.grey.shade200,
            width: isSel ? 2 : 1,
          ),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: highlightColor.withAlpha(20), shape: BoxShape.circle),
              child: Icon(icon, color: highlightColor, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Instant processing',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (isSel) Icon(Icons.check_circle, color: highlightColor, size: 24)
            else Icon(Icons.radio_button_unchecked, color: Colors.grey.shade300, size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPackageDetailsCard(dynamic package) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _accent,
            _accent.withAlpha(200),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: _accent.withAlpha(80), blurRadius: 15, offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  package['name'],
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _coral.withAlpha(30),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _coral.withAlpha(50)),
                ),
                child: Text(
                  'Save ${package['discount_percentage']}%',
                  style: GoogleFonts.plusJakartaSans(
                    color: _coral,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Enjoy premium discounts on your upcoming rides.',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white70,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              Text(
                '₦${package['price']}',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                'Valid for ${package['valid_days']} days',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white60,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

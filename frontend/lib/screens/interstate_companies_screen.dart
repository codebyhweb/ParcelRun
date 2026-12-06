// ignore_for_file: unnecessary_underscores

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class InterstateCompaniesScreen extends StatefulWidget {
  const InterstateCompaniesScreen({super.key});

  @override
  State<InterstateCompaniesScreen> createState() =>
      _InterstateCompaniesScreenState();
}

class _InterstateCompaniesScreenState extends State<InterstateCompaniesScreen> {
  final _apiService = ApiService();
  List<Map<String, dynamic>> _companies = [];
  Set<int> _companiesWithSchedules = {};
  bool _isLoading = true;
  Map<String, dynamic>? _args;

  static const _primaryBlue = Color(0xFF1555A2);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_args == null) {
      _args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      _fetchData();
    }
  }

  Future<void> _fetchData() async {
    if (_args == null) return;
    setState(() => _isLoading = true);

    try {
      // Fetch all companies and schedules in parallel
      final results = await Future.wait([
        _apiService.getInterstateCompanies(),
        _apiService.searchInterstateRoutes(
          _args!['origin'],
          _args!['destination'],
          _args!['date'],
        ),
      ]);

      final companiesRes = results[0];
      final schedulesRes = results[1];

      if (mounted) {
        final List<dynamic> rawCompanies = companiesRes.data['companies'] ?? [];
        final List<dynamic> schedules = schedulesRes.data['schedules'] ?? [];

        // Build set of company IDs that have schedules
        final companyIdsWithSchedules = <int>{};
        for (final s in schedules) {
          final route = s['route'] as Map<String, dynamic>? ?? {};
          final company = route['company'] as Map<String, dynamic>? ?? {};
          final cId = company['id'];
          if (cId != null) {
            companyIdsWithSchedules.add(int.tryParse(cId.toString()) ?? 0);
          }
        }

        setState(() {
          _companies = rawCompanies
              .map((c) => Map<String, dynamic>.from(c))
              .toList();
          _companiesWithSchedules = companyIdsWithSchedules;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final origin = _args?['origin']?.toString().split(',').first ?? 'N/A';
    final destination =
        _args?['destination']?.toString().split(',').first ?? 'N/A';
    final date = _args?['date'] ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.only(
              top: 60,
              left: 24,
              right: 24,
              bottom: 20,
            ),
            color: _primaryBlue,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(25),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                origin,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8.0),
                                child: Icon(
                                  Icons.arrow_forward,
                                  color: Colors.white70,
                                  size: 16,
                                ),
                              ),
                              Text(
                                destination,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatDate(date),
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'SELECT A BUS COMPANY',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),

          // Company Grid
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: _primaryBlue),
                  )
                : _companies.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.directions_bus_outlined,
                            size: 64,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No transport companies found',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(20),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.85,
                        ),
                    itemCount: _companies.length,
                    itemBuilder: (context, index) {
                      final company = _companies[index];
                      final cId = company['id'] ?? 0;
                      final hasSchedules = _companiesWithSchedules.contains(
                        int.tryParse(cId.toString()) ?? 0,
                      );
                      return _CompanyGridCard(
                        company: company,
                        hasSchedules: hasSchedules,
                        onTap: hasSchedules
                            ? () {
                                Navigator.pushNamed(
                                  context,
                                  '/interstate-schedule',
                                  arguments: {...?_args, 'company': company},
                                );
                              }
                            : null,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String date) {
    if (date.isEmpty) return '';
    try {
      final parts = date.split('-');
      if (parts.length != 3) return date;
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      final m = int.tryParse(parts[1]) ?? 1;
      final d = int.tryParse(parts[2]) ?? 1;
      final y = int.tryParse(parts[0]) ?? 2026;
      final dt = DateTime(y, m, d);
      const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return '${weekdays[dt.weekday - 1]}, ${months[m - 1]} $d';
    } catch (_) {
      return date;
    }
  }
}

class _CompanyGridCard extends StatelessWidget {
  final Map<String, dynamic> company;
  final bool hasSchedules;
  final VoidCallback? onTap;

  const _CompanyGridCard({
    required this.company,
    required this.hasSchedules,
    this.onTap,
  });

  static const _primaryBlue = Color(0xFF1555A2);
  static const _green = Color(0xFF16A34A);

  @override
  Widget build(BuildContext context) {
    final name = company['name'] ?? 'Unknown';
    final rating = double.tryParse(company['rating']?.toString() ?? '0') ?? 0.0;
    final verified = company['is_verified'] == true;
    final logo = company['logo']?.toString() ?? '';

    return GestureDetector(
      onTap: hasSchedules ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasSchedules ? Colors.grey.shade200 : Colors.grey.shade100,
            width: 1,
          ),
          boxShadow: hasSchedules
              ? [
                  BoxShadow(
                    color: Colors.black.withAlpha(6),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo / Icon
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: hasSchedules
                    ? _primaryBlue.withAlpha(15)
                    : Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: logo.isNotEmpty
                    ? ClipOval(
                        child: Image.network(
                          logo,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.directions_bus_rounded,
                            size: 28,
                            color: hasSchedules
                                ? _primaryBlue
                                : Colors.grey.shade400,
                          ),
                        ),
                      )
                    : Icon(
                        Icons.directions_bus_rounded,
                        size: 28,
                        color: hasSchedules
                            ? _primaryBlue
                            : Colors.grey.shade400,
                      ),
              ),
            ),
            const SizedBox(height: 10),

            // Company Name
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                name,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: hasSchedules
                      ? const Color(0xFF1F2937)
                      : Colors.grey.shade400,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 4),

            // Rating + Verified badge
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (rating > 0) ...[
                  Icon(
                    Icons.star_rounded,
                    size: 14,
                    color: Colors.amber.shade600,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    rating.toStringAsFixed(1),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.amber.shade700,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                if (verified)
                  Icon(Icons.verified_rounded, size: 14, color: _green),
              ],
            ),
            const SizedBox(height: 8),

            // Availability badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: hasSchedules
                    ? _green.withAlpha(20)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                hasSchedules ? 'Available' : 'No buses',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: hasSchedules ? _green : Colors.grey.shade500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

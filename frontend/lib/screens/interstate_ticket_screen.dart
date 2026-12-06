import 'package:flutter/material.dart';
import 'package:frontend/utils/date_formatter.dart';
import 'dart:io';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend/utils/currency_formatter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import '../widgets/message_service.dart';

class InterstateTicketScreen extends StatefulWidget {
  const InterstateTicketScreen({super.key});

  @override
  State<InterstateTicketScreen> createState() => _InterstateTicketScreenState();
}

class _InterstateTicketScreenState extends State<InterstateTicketScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ticketCtrl;
  late Animation<Offset> _ticketSlide;
  late Animation<double> _ticketFade;

  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isSharing = false;
  bool _isDownloading = false;

  static const _primaryBlue = Color(0xFF1555A2);
  static const _accentOrange = Color(0xFFFF7200);

  @override
  void initState() {
    super.initState();
    _ticketCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _ticketSlide = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ticketCtrl, curve: Curves.easeOutCubic));

    _ticketFade = CurvedAnimation(parent: _ticketCtrl, curve: Curves.easeOut);

    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _ticketCtrl.forward();
    });
  }

  @override
  void dispose() {
    _ticketCtrl.dispose();
    super.dispose();
  }

  Future<void> _downloadTicket() async {
    setState(() => _isDownloading = true);
    try {
      final image = await _screenshotController.capture(
        delay: const Duration(milliseconds: 10),
      );
      if (image != null) {
        final result = await ImageGallerySaverPlus.saveImage(
          image,
          quality: 100,
          name: "parcelrun_ticket_${DateTime.now().millisecondsSinceEpoch}",
        );
        if (mounted) {
          if (result['isSuccess']) {
            MessageService.success(
              context,
              'Ticket saved to gallery successfully!',
            );
          } else {
            MessageService.error(context, 'Failed to save ticket.');
          }
        }
      }
    } catch (e) {
      if (mounted) MessageService.error(context, 'Error downloading ticket.');
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  Future<void> _shareTicket() async {
    setState(() => _isSharing = true);
    try {
      final image = await _screenshotController.capture(
        delay: const Duration(milliseconds: 10),
      );
      if (image != null) {
        final directory = await getTemporaryDirectory();
        final imagePath = await File('${directory.path}/ticket.png').create();
        await imagePath.writeAsBytes(image);

        await Share.shareXFiles([
          XFile(imagePath.path),
        ], text: 'Here is my ParcelRun Interstate Bus Ticket!');
      }
    } catch (e) {
      if (mounted) MessageService.error(context, 'Error sharing ticket.');
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final trip = args?['trip'] as Map<String, dynamic>? ?? {};

    final schedule = trip['schedule'] as Map<String, dynamic>? ?? {};
    final route = schedule['route'] as Map<String, dynamic>? ?? {};
    final company = route['company'] as Map<String, dynamic>? ?? {};

    final seats =
        (trip['seat_numbers'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    final from = route['origin'] ?? 'N/A';
    final to = route['destination'] ?? 'N/A';
    final companyName = company['name'] ?? 'Bus Company';
    final busType = schedule['bus_type'] ?? 'Standard';
    final park = company['park'] ?? 'Main Terminal';
    final travelDate = DateFormatter.formatDate(
      schedule['departure_date']?.toString(),
    );
    final travelTime = DateFormatter.formatTime(
      schedule['departure_time']?.toString(),
    );
    final reference =
        trip['ticket_qr_code']?.toString() ??
        trip['reference']?.toString() ??
        'MD-${DateTime.now().millisecondsSinceEpoch}';
    final amount = trip['total_amount'] ?? trip['amount'] ?? 0;

    return Scaffold(
      backgroundColor: _primaryBlue,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Boarding Pass',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'PlusJakartaSans',
                      ),
                    ),
                  ),
                  const SizedBox(width: 40), // Balance the back button
                ],
              ),
            ),

            // Ticket Card
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 10,
                ),
                child: FadeTransition(
                  opacity: _ticketFade,
                  child: SlideTransition(
                    position: _ticketSlide,
                    child: Column(
                      children: [
                        Screenshot(
                          controller: _screenshotController,
                          child: _buildTicket(
                            companyName: companyName,
                            from: from,
                            to: to,
                            busType: busType,
                            park: park,
                            travelDate: travelDate,
                            travelTime: travelTime,
                            seats: seats,
                            reference: reference,
                            amount: amount.toString(),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Actions
                        Row(
                          children: [
                            Expanded(
                              child: _actionBtn(
                                icon: Icons.share_rounded,
                                label: _isSharing ? 'Sharing...' : 'Share Pass',
                                isPrimary: false,
                                onTap: _isSharing ? () {} : _shareTicket,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _actionBtn(
                                icon: Icons.download_rounded,
                                label: _isDownloading
                                    ? 'Saving...'
                                    : 'Download',
                                isPrimary: true,
                                onTap: _isDownloading ? () {} : _downloadTicket,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicket({
    required String companyName,
    required String from,
    required String to,
    required String busType,
    required String park,
    required String travelDate,
    required String travelTime,
    required List<String> seats,
    required String reference,
    required String amount,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(30),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top section
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      companyName,
                      style: GoogleFonts.plusJakartaSans(
                        color: _primaryBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.withAlpha(20),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'CONFIRMED',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            from.split(',')[0].toUpperCase(),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            'Departure',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Icon(
                        Icons.directions_bus,
                        color: _accentOrange,
                        size: 32,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            to.split(',')[0].toUpperCase(),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            'Destination',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _infoBox('Date', travelDate),
                      _infoBox('Time', travelTime),
                      _infoBox(
                        'Seat',
                        seats.isNotEmpty ? seats.join(', ') : 'N/A',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Divider
          Row(
            children: [
              Container(
                width: 16,
                height: 32,
                decoration: const BoxDecoration(
                  color: _primaryBlue,
                  borderRadius: BorderRadius.horizontal(
                    right: Radius.circular(16),
                  ),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Flex(
                      direction: Axis.horizontal,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      mainAxisSize: MainAxisSize.max,
                      children: List.generate(
                        (constraints.constrainWidth() / 10).floor(),
                        (index) => const SizedBox(
                          width: 5,
                          height: 1.5,
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: Colors.grey),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                width: 16,
                height: 32,
                decoration: const BoxDecoration(
                  color: _primaryBlue,
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(16),
                  ),
                ),
              ),
            ],
          ),

          // Bottom section (QR Code)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PASSENGER',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.grey,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Primary Passenger', // Could fetch from DB if available
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.black87,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'PNR / REF',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.grey,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          reference,
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.black87,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'TOTAL FARE',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.grey,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '₦${CurrencyFormatter.format(num.tryParse(amount.toString()) ?? 0)}',
                          style: GoogleFonts.plusJakartaSans(
                            color: _accentOrange,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.qr_code_2,
                        size: 100,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Terminal: $park',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.grey.shade700,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoBox(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(color: Colors.grey, fontSize: 11),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            color: _primaryBlue,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _actionBtn({
    required IconData icon,
    required String label,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: isPrimary ? _accentOrange : Colors.white.withAlpha(25),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

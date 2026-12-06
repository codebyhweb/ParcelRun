import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';

class TransactionDetailsScreen extends StatelessWidget {
  final dynamic transaction;
  final IconData iconData;
  final Color iconColor;
  final Color iconBgColor;
  final bool isDebit;

  const TransactionDetailsScreen({
    super.key,
    required this.transaction,
    required this.iconData,
    required this.iconColor,
    required this.iconBgColor,
    required this.isDebit,
  });

  static const _primaryBlue = Color(0xFF0A4196);

  @override
  Widget build(BuildContext context) {
    final amount = num.tryParse(transaction['amount']?.toString() ?? '0') ?? 0;
    final formattedAmount = CurrencyFormatter.format(amount);
    final sign = isDebit ? '-' : '+';
    final desc = transaction['description']?.toString() ?? 'Transaction';
    
    final dateString = transaction['created_at'] != null
        ? DateFormatter.formatDateTime(transaction['created_at']?.toString())
        : 'Unknown Date';
        
    final reference = transaction['reference'] ?? transaction['id']?.toString() ?? 'N/A';
    final type = transaction['type']?.toString().toUpperCase() ?? 'UNKNOWN';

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
          'Transaction Details',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Blue Header Area
          Container(
            width: double.infinity,
            color: _primaryBlue,
            padding: const EdgeInsets.only(bottom: 30),
            child: Column(
              children: [
                const SizedBox(height: 20),
                // Large Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(20),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Icon(iconData, color: Colors.white, size: 40),
                ),
                const SizedBox(height: 20),
                // Large Amount
                Text(
                  '$sign₦$formattedAmount',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                // Description
                Text(
                  desc,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 15),
                // Success Pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00C853), // Bright green
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'SUCCESS',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // White Body Area with Details Card
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.withAlpha(50)),
                ),
                child: Column(
                  children: [
                    _buildDetailRow('Date & Time', dateString),
                    const Divider(height: 1, color: Colors.black12),
                    _buildDetailRow('Reference', reference),
                    const Divider(height: 1, color: Colors.black12),
                    _buildDetailRow('Type', type),
                    
                    // Extra rows for specific types like Ride
                    if (desc.toLowerCase().contains('ride')) ...[
                      const Divider(height: 1, color: Colors.black12),
                      _buildDetailRow('From', transaction['pickup_name'] ?? 'N/A'),
                      const Divider(height: 1, color: Colors.black12),
                      _buildDetailRow('To', transaction['destination_name'] ?? 'N/A'),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.grey[500],
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.plusJakartaSans(
                color: _primaryBlue,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

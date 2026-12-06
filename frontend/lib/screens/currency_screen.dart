import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  String _selectedCurrency = 'Dollar';

  final List<Map<String, dynamic>> _currencies = [
    {'name': 'Dollar', 'icon': Icons.attach_money},
    {'name': 'Bitcoin', 'icon': Icons.currency_bitcoin},
    {'name': 'Ethereum', 'icon': Icons.currency_exchange},
    {'name': 'Euro', 'icon': Icons.euro_symbol},
    {'name': 'Pound', 'icon': Icons.currency_pound},
    {'name': 'Ruble', 'icon': Icons.currency_ruble},
    {'name': 'Rupee', 'icon': Icons.currency_rupee},
    {'name': 'Yen', 'icon': Icons.currency_yen},
  ];

  static const _accent = Color(0xFF0A4196);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Currency',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.black87,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black87),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        itemCount: _currencies.length,
        itemBuilder: (context, index) {
          final currency = _currencies[index];
          final isSelected = _selectedCurrency == currency['name'];

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? _accent : Colors.grey.shade200,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 4,
              ),
              onTap: () => setState(() => _selectedCurrency = currency['name']),
              leading: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isSelected ? _accent : Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isSelected ? Icons.check : Icons.circle,
                      color: isSelected ? Colors.white : Colors.transparent,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Icon(
                      currency['icon'],
                      size: 18,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              title: Text(
                currency['name'],
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

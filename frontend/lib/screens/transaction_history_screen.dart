import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/api_service.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';
import 'transaction_details_screen.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  final _apiService = ApiService();
  final List<dynamic> _transactions = [];
  bool _isLoading = true;
  int _currentPage = 1;
  bool _hasMore = true;
  final ScrollController _scrollController = ScrollController();
  final _searchCtrl = TextEditingController();

  // Filters
  String _selectedFilter = 'All'; // All, Bills, Transfers, Rides, Topup, Bookings
  final List<String> _filters = ['All', 'Bills', 'Transfers', 'Rides', 'Topup', 'Bookings'];

  static const _primaryBlue = Color(0xFF0A4196);

  @override
  void initState() {
    super.initState();
    _fetchTransactions();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200 &&
          !_isLoading &&
          _hasMore) {
        _fetchTransactions(loadMore: true);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchTransactions({bool loadMore = false}) async {
    if (loadMore) {
      _currentPage++;
    } else {
      _currentPage = 1;
      _transactions.clear();
      setState(() => _isLoading = true);
    }

    try {
      String? apiType;
      if (_selectedFilter == 'Bills') apiType = 'bill';
      if (_selectedFilter == 'Transfers') apiType = 'transfer';
      if (_selectedFilter == 'Rides') apiType = 'ride';
      if (_selectedFilter == 'Topup') apiType = 'fund';
      if (_selectedFilter == 'Bookings') apiType = 'booking';

      final response = await _apiService.getWalletHistory(
        type: apiType,
        search: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
        page: _currentPage,
      );

      if (mounted) {
        final newData = response.data['transactions']['data'] as List;
        setState(() {
          _transactions.addAll(newData);
          _hasMore = response.data['transactions']['next_page_url'] != null;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onSearchChanged(String val) {
    _fetchTransactions();
  }

  void _onFilterChanged(String filter) {
    setState(() {
      _selectedFilter = filter;
    });
    _fetchTransactions();
  }

  @override
  Widget build(BuildContext context) {
    // Group transactions
    final today = <dynamic>[];
    final earlier = <dynamic>[];
    final now = DateTime.now();

    for (var tx in _transactions) {
      if (tx['created_at'] != null) {
        final txDate = DateTime.parse(tx['created_at'].toString());
        if (txDate.year == now.year && txDate.month == now.month && txDate.day == now.day) {
          today.add(tx);
        } else {
          earlier.add(tx);
        }
      } else {
        earlier.add(tx);
      }
    }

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
          'All Transactions',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Blue Top Section
          Container(
            color: _primaryBlue,
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Container(
              height: 45,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: TextField(
                controller: _searchCtrl,
                onSubmitted: _onSearchChanged,
                style: GoogleFonts.plusJakartaSans(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search transactions...',
                  hintStyle: GoogleFonts.plusJakartaSans(color: Colors.white70),
                  prefixIcon: const Icon(Icons.search, color: Colors.white70),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          
          // White Body
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Filters Row
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  child: Row(
                    children: _filters.map((filter) {
                      final isSelected = _selectedFilter == filter;
                      return GestureDetector(
                        onTap: () => _onFilterChanged(filter),
                        child: Container(
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? _primaryBlue : Colors.grey[100],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            filter,
                            style: GoogleFonts.plusJakartaSans(
                              color: isSelected ? Colors.white : _primaryBlue,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // Transactions List
                Expanded(
                  child: _isLoading && _currentPage == 1
                      ? const Center(child: CircularProgressIndicator(color: _primaryBlue))
                      : RefreshIndicator(
                          onRefresh: () => _fetchTransactions(),
                          color: _primaryBlue,
                          child: ListView(
                            controller: _scrollController,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            children: [
                              if (today.isNotEmpty) ...[
                                Text(
                                  'TODAY',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.blueGrey[200],
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                ...today.map((tx) => _buildTxItem(tx)),
                                const SizedBox(height: 20),
                              ],
                              if (earlier.isNotEmpty) ...[
                                Text(
                                  'EARLIER',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.blueGrey[200],
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                ...earlier.map((tx) => _buildTxItem(tx)),
                              ],
                              if (_transactions.isEmpty)
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(40.0),
                                    child: Text(
                                      'No transactions found',
                                      style: GoogleFonts.plusJakartaSans(color: Colors.grey),
                                    ),
                                  ),
                                ),
                              if (_isLoading && _currentPage > 1)
                                const Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Center(child: CircularProgressIndicator(color: _primaryBlue)),
                                ),
                            ],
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

  Widget _buildTxItem(dynamic tx) {
    final type = tx['type']?.toString().toLowerCase() ?? 'unknown';
    final desc = tx['description']?.toString() ?? 'Transaction';
    
    // Determine icon and colors based on transaction type/description
    IconData iconData = Icons.receipt_long;
    Color iconColor = _primaryBlue;
    Color iconBgColor = _primaryBlue.withAlpha(20);

    if (type == 'debit' || type == 'transfer') {
      iconData = Icons.arrow_outward;
      iconColor = Colors.red[400]!;
      iconBgColor = Colors.red.withAlpha(20);
    }
    if (type == 'credit' || type == 'fund') {
      iconData = Icons.arrow_downward;
      iconColor = Colors.green[600]!;
      iconBgColor = Colors.green.withAlpha(20);
    }
    
    // More specific parsing
    final descLower = desc.toLowerCase();
    if (descLower.contains('ride')) {
      iconData = Icons.directions_car;
      iconColor = _primaryBlue;
      iconBgColor = _primaryBlue.withAlpha(20);
    } else if (descLower.contains('bus') || descLower.contains('ticket')) {
      iconData = Icons.directions_bus;
      iconColor = Colors.purple[400]!;
      iconBgColor = Colors.purple.withAlpha(20);
    } else if (descLower.contains('airtime') || descLower.contains('recharge')) {
      iconData = Icons.phone_in_talk;
      iconColor = Colors.orange[400]!;
      iconBgColor = Colors.orange.withAlpha(20);
    } else if (descLower.contains('data') || descLower.contains('bundle')) {
      iconData = Icons.wifi;
      iconColor = Colors.lightBlue[400]!;
      iconBgColor = Colors.lightBlue.withAlpha(20);
    } else if (descLower.contains('electricity') || descLower.contains('token')) {
      iconData = Icons.bolt;
      iconColor = Colors.orange[400]!;
      iconBgColor = Colors.orange.withAlpha(20);
    } else if (descLower.contains('dstv') || descLower.contains('subscription')) {
      iconData = Icons.tv;
      iconColor = Colors.purple[400]!;
      iconBgColor = Colors.purple.withAlpha(20);
    } else if (descLower.contains('top up') || descLower.contains('fund')) {
      iconData = Icons.call_received;
      iconColor = Colors.green[600]!;
      iconBgColor = Colors.green.withAlpha(20);
    }

    final amount = num.tryParse(tx['amount']?.toString() ?? '0') ?? 0;
    final formattedAmount = CurrencyFormatter.format(amount);
    
    final isDebit = type == 'debit' || type == 'transfer';
    final amountColor = isDebit ? const Color(0xFF0A4196) : Colors.green[600]!;
    final sign = isDebit ? '-' : '+';
    
    final dateString = tx['created_at'] != null
        ? DateFormatter.formatDateTime(tx['created_at']?.toString())
        : 'Unknown Date';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TransactionDetailsScreen(
              transaction: tx,
              iconData: iconData,
              iconColor: iconColor,
              iconBgColor: iconBgColor,
              isDebit: isDebit,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 25),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(iconData, color: iconColor),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    desc,
                    style: GoogleFonts.plusJakartaSans(
                      color: _primaryBlue,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateString,
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.grey[400],
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '$sign₦$formattedAmount',
              style: GoogleFonts.plusJakartaSans(
                color: amountColor,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

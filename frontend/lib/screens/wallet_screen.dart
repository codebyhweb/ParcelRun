import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../widgets/message_service.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';
import 'fund_wallet_screen.dart';
import 'referral_withdraw_screen.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen>
    with TickerProviderStateMixin {
  final _apiService = ApiService();
  double _balance = 0.0;
  double _referralBalance = 0.0;
  List<dynamic> _transactions = [];
  bool _isLoading = true;
  bool _hasPin = false;

  double _incomeAmount = 0.0;
  double _expenseAmount = 0.0;
  bool _isBalanceVisible = true;

  late AnimationController _fadeCtrl;

  static const _primaryBlue = Color(0xFF1555A2);

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fetchData();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final balanceRes = await _apiService.getWallet();
      final transRes = await _apiService.getWalletHistory();
      final profileRes = await _apiService.getUserProfile();

      if (mounted) {
        setState(() {
          _balance = double.parse((balanceRes.data['balance'] ?? 0).toString());
          _referralBalance = double.parse(
            (balanceRes.data['referral_balance'] ?? 0).toString(),
          );
          _hasPin = profileRes.data['user']['has_pin'] ?? false;

          final rawTransactions = transRes.data['transactions'];
          if (rawTransactions is Map && rawTransactions.containsKey('data')) {
            _transactions = rawTransactions['data'];
          } else {
            _transactions = rawTransactions ?? [];
          }

          _incomeAmount = 0.0;
          _expenseAmount = 0.0;
          for (var tx in _transactions) {
            double amt = double.tryParse(tx['amount'].toString()) ?? 0.0;
            if (tx['type'] == 'credit') {
              _incomeAmount += amt;
            } else if (tx['type'] == 'debit') {
              _expenseAmount += amt;
            }
          }

          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        MessageService.error(
          context,
          'Unable to load wallet. Please try again later.',
        );
      }
    }
  }

  Future<void> _checkAndNavigate(String route) async {
    if (!_hasPin) {
      final set = await Navigator.pushNamed(context, '/set-pin');
      if (set == true) {
        _fetchData();
      }
      return;
    }
    Navigator.pushNamed(context, route);
  }

  String _formatCurrency(double amount) {
    return CurrencyFormatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _primaryBlue))
          : Stack(
              children: [
                // Deep Blue Background Layer
                Container(
                  height: 380,
                  decoration: const BoxDecoration(color: _primaryBlue),
                  child: Stack(
                    children: [
                      Positioned(
                        top: -50,
                        right: -50,
                        child: Container(
                          width: 250,
                          height: 250,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withAlpha(20),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -80,
                        left: -80,
                        child: Container(
                          width: 300,
                          height: 300,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withAlpha(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SafeArea(
                  child: RefreshIndicator(
                    onRefresh: _fetchData,
                    color: _primaryBlue,
                    backgroundColor: Colors.white,
                    child: FadeTransition(
                      opacity: _fadeCtrl,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTopSection(),
                            _buildQuickActions(),
                            const SizedBox(height: 32),
                            _buildRecentTransactions(),
                            const SizedBox(height: 50),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildTopSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 30, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TOTAL BALANCE',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white.withAlpha(200),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              GestureDetector(
                onTap: () =>
                    setState(() => _isBalanceVisible = !_isBalanceVisible),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(30),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isBalanceVisible
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _isBalanceVisible ? '₦${_formatCurrency(_balance)}' : '₦ ********',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 42,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              _buildMetricItem(
                icon: Icons.arrow_downward_rounded,
                iconColor: Colors.greenAccent,
                iconBg: Colors.greenAccent.withAlpha(40),
                label: 'Income',
                amount: _isBalanceVisible
                    ? '₦${_formatCurrency(_incomeAmount)}'
                    : '₦ ***',
              ),
              Container(
                height: 40,
                width: 1,
                color: Colors.white30,
                margin: const EdgeInsets.symmetric(horizontal: 24),
              ),
              _buildMetricItem(
                icon: Icons.arrow_upward_rounded,
                iconColor: Colors.orangeAccent,
                iconBg: Colors.orangeAccent.withAlpha(40),
                label: 'Expense',
                amount: _isBalanceVisible
                    ? '₦${_formatCurrency(_expenseAmount)}'
                    : '₦ ***',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String label,
    required String amount,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 16),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white.withAlpha(200),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              amount,
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _quickActionIcon(
            icon: Icons.add_rounded,
            label: 'Top Up',
            color: const Color(0xFF26C6DA),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FundWalletScreen()),
            ).then((_) => _fetchData()),
          ),
          _quickActionIcon(
            icon: Icons.send_rounded,
            label: 'Withdraw',
            color: const Color(0xFF5C6BC0),
            onTap: () {
              if (!_hasPin) {
                Navigator.pushNamed(context, '/set-pin').then((val) {
                  if (val == true) _fetchData();
                });
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ReferralWithdrawScreen(referralBalance: _referralBalance),
                ),
              ).then((_) => _fetchData());
            },
          ),
          _quickActionIcon(
            icon: Icons.phone_android_rounded,
            label: 'Airtime',
            color: const Color(0xFFAB47BC),
            onTap: () => _checkAndNavigate('/buy-airtime'),
          ),
          _quickActionIcon(
            icon: Icons.receipt_long_rounded,
            label: 'More',
            color: const Color(0xFFFFA726),
            onTap: () => _checkAndNavigate('/bills'),
          ),
        ],
      ),
    );
  }

  Widget _quickActionIcon({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: _primaryBlue,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'RECENT TRANSACTIONS',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Colors.grey.shade400,
                  letterSpacing: 1.2,
                ),
              ),
              GestureDetector(
                onTap: () =>
                    Navigator.pushNamed(context, '/transaction-history'),
                child: Text(
                  'View All',
                  style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFFFF7200),
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_transactions.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Text(
                  'No transactions yet.',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.grey.shade500,
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _transactions.length > 5 ? 5 : _transactions.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final tx = _transactions[index];
                final isCredit = tx['type'] == 'credit';
                final desc =
                    tx['description'] ?? (isCredit ? 'Funding' : 'Payment');

                IconData txIcon;
                Color txColor;

                if (desc.toLowerCase().contains('bus') ||
                    desc.toLowerCase().contains('ticket')) {
                  txIcon = Icons.directions_bus_rounded;
                  txColor = const Color(0xFFAB47BC);
                } else if (desc.toLowerCase().contains('car') ||
                    desc.toLowerCase().contains('ride')) {
                  txIcon = Icons.directions_car_rounded;
                  txColor = const Color(0xFF5C6BC0);
                } else if (isCredit) {
                  txIcon = Icons.arrow_downward_rounded;
                  txColor = Colors.greenAccent.shade700;
                } else {
                  txIcon = Icons.arrow_upward_rounded;
                  txColor = Colors.orangeAccent.shade700;
                }

                return Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: txColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(txIcon, color: txColor, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            desc,
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: _primaryBlue,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tx['created_at'] != null
                                ? DateFormatter.formatDateTime(
                                    tx['created_at']?.toString(),
                                  )
                                : 'Today',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.grey.shade500,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${isCredit ? "+" : "-"} ₦${_formatCurrency(double.parse(tx['amount'].toString()))}',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            color: _primaryBlue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tx['status']?.toString().toLowerCase() == 'completed'
                              ? 'success'
                              : tx['status']?.toString().toLowerCase() ??
                                    'pending',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.greenAccent.shade700,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

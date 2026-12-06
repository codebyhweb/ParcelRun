import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/currency_formatter.dart';

/// Shown after a successful wallet top-up (fund wallet)
class TopUpSuccessScreen extends StatelessWidget {
  final double amount;
  final String reference;
  final String? channel; // e.g. "Paystack", "Bank Transfer"

  const TopUpSuccessScreen({
    super.key,
    required this.amount,
    required this.reference,
    this.channel,
  });

  static const _primaryBlue = Color(0xFF0A4196);

  @override
  Widget build(BuildContext context) {
    return _SuccessShell(
      icon: Icons.account_balance_wallet_rounded,
      iconColor: _primaryBlue,
      title: 'Wallet Funded!',
      subtitle: 'Your wallet has been topped up successfully.',
      amount: amount,
      rows: [
        _Row('Amount', '₦${CurrencyFormatter.format(amount)}'),
        _Row('Channel', channel ?? 'Online Payment'),
        _Row('Reference', reference, muted: true),
      ],
      primaryLabel: 'Back to Home',
      onPrimary: () =>
          Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false),
      secondaryLabel: 'View Wallet',
      onSecondary: () => Navigator.of(
        context,
      ).pushNamedAndRemoveUntil('/wallet', (_) => false),
    );
  }
}

/// Shown after a successful bank withdrawal
class WithdrawalSuccessScreen extends StatelessWidget {
  final double amount;
  final String bankName;
  final String reference;

  const WithdrawalSuccessScreen({
    super.key,
    required this.amount,
    required this.bankName,
    required this.reference,
  });

  static const _primaryBlue = Color(0xFF0A4196);

  @override
  Widget build(BuildContext context) {
    return _SuccessShell(
      icon: Icons.arrow_upward_rounded,
      iconColor: _primaryBlue,
      title: 'Withdrawal Sent!',
      subtitle:
          'Your withdrawal is being processed. Funds arrive in 1–3 business days.',
      amount: amount,
      rows: [
        _Row('Amount', '₦${CurrencyFormatter.format(amount)}'),
        _Row('Bank', bankName),
        _Row('Reference', reference, muted: true),
      ],
      primaryLabel: 'Back to Home',
      onPrimary: () =>
          Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false),
      secondaryLabel: 'View Transactions',
      onSecondary: () => Navigator.of(
        context,
      ).pushNamedAndRemoveUntil('/transactions', (_) => false),
    );
  }
}

/// Shown after successfully moving referral balance to main wallet
class ReferralWithdrawSuccessScreen extends StatelessWidget {
  final double amount;

  const ReferralWithdrawSuccessScreen({super.key, required this.amount});

  static const _purple = Color(0xFF673AB7);

  @override
  Widget build(BuildContext context) {
    return _SuccessShell(
      icon: Icons.card_giftcard_rounded,
      iconColor: _purple,
      title: 'Transfer Complete!',
      subtitle: 'Your referral earnings have been moved to your main wallet.',
      amount: amount,
      rows: [
        _Row('From', 'Referral Balance'),
        _Row('To', 'Main Wallet'),
        _Row('Amount', '₦${CurrencyFormatter.format(amount)}'),
      ],
      primaryLabel: 'View Wallet',
      onPrimary: () => Navigator.of(
        context,
      ).pushNamedAndRemoveUntil('/wallet', (_) => false),
      secondaryLabel: 'Back to Home',
      onSecondary: () =>
          Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false),
    );
  }
}

/// Shown after successful airtime purchase
class AirtimeSuccessScreen extends StatelessWidget {
  final String provider;
  final String phone;
  final double amount;
  final String reference;

  const AirtimeSuccessScreen({
    super.key,
    required this.provider,
    required this.phone,
    required this.amount,
    required this.reference,
  });

  @override
  Widget build(BuildContext context) {
    return _SuccessShell(
      icon: Icons.phone_android_rounded,
      iconColor: const Color(0xFF0A4196),
      title: 'Airtime Sent!',
      subtitle: 'Airtime has been delivered to the number below.',
      amount: amount,
      rows: [
        _Row('Network', provider),
        _Row('Phone', phone),
        _Row('Amount', '₦${CurrencyFormatter.format(amount)}'),
        _Row('Reference', reference, muted: true),
      ],
      primaryLabel: 'Back to Home',
      onPrimary: () =>
          Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false),
      secondaryLabel: 'Buy Again',
      onSecondary: () => Navigator.of(
        context,
      ).pushNamedAndRemoveUntil('/airtime', (_) => false),
    );
  }
}

/// Shown after successful data bundle purchase
class DataSuccessScreen extends StatelessWidget {
  final String provider;
  final String phone;
  final String bundle;
  final double amount;
  final String reference;

  const DataSuccessScreen({
    super.key,
    required this.provider,
    required this.phone,
    required this.bundle,
    required this.amount,
    required this.reference,
  });

  @override
  Widget build(BuildContext context) {
    return _SuccessShell(
      icon: Icons.wifi_rounded,
      iconColor: const Color(0xFF0A4196),
      title: 'Data Activated!',
      subtitle: 'Your data bundle has been activated successfully.',
      amount: amount,
      rows: [
        _Row('Network', provider),
        _Row('Phone', phone),
        _Row('Bundle', bundle),
        _Row('Amount', '₦${CurrencyFormatter.format(amount)}'),
        _Row('Reference', reference, muted: true),
      ],
      primaryLabel: 'Back to Home',
      onPrimary: () =>
          Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false),
      secondaryLabel: 'Buy Again',
      onSecondary: () =>
          Navigator.of(context).pushNamedAndRemoveUntil('/data', (_) => false),
    );
  }
}

/// Shown after successful electricity payment
class ElectricitySuccessScreen extends StatelessWidget {
  final String provider;
  final String meterNumber;
  final double amount;
  final String token;
  final String reference;

  const ElectricitySuccessScreen({
    super.key,
    required this.provider,
    required this.meterNumber,
    required this.amount,
    required this.token,
    required this.reference,
  });

  @override
  Widget build(BuildContext context) {
    return _SuccessShell(
      icon: Icons.bolt_rounded,
      iconColor: const Color(0xFFFF8F00),
      title: 'Token Generated!',
      subtitle: 'Your electricity token is ready. Copy and use it to recharge.',
      amount: amount,
      rows: [
        _Row('Provider', provider),
        _Row('Meter No.', meterNumber),
        _Row('Amount', '₦${CurrencyFormatter.format(amount)}'),
        _Row('Token', token, highlight: true),
        _Row('Reference', reference, muted: true),
      ],
      primaryLabel: 'Back to Home',
      onPrimary: () =>
          Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false),
      secondaryLabel: 'Pay Another Bill',
      onSecondary: () =>
          Navigator.of(context).pushNamedAndRemoveUntil('/bills', (_) => false),
    );
  }
}

/// Shown after successful interstate bus booking
class BookingSuccessScreen extends StatelessWidget {
  final double amount;
  final String origin;
  final String destination;
  final String date;
  final String time;
  final String passengerName;
  final String seatNumbers;
  final String? reference;

  const BookingSuccessScreen({
    super.key,
    required this.amount,
    required this.origin,
    required this.destination,
    required this.date,
    required this.time,
    required this.passengerName,
    required this.seatNumbers,
    this.reference,
  });

  static const _primaryBlue = Color(0xFF0A4196);

  @override
  Widget build(BuildContext context) {
    return _SuccessShell(
      icon: Icons.directions_bus_rounded,
      iconColor: _primaryBlue,
      title: 'Booking Confirmed!',
      subtitle: 'Your interstate ticket has been booked successfully.',
      amount: amount,
      rows: [
        _Row('From', origin),
        _Row('To', destination),
        _Row('Date', date),
        _Row('Time', time),
        _Row('Passenger', passengerName),
        _Row('Seats', seatNumbers),
        if (reference != null) _Row('Reference', reference!, muted: true),
      ],
      primaryLabel: 'View My Trips',
      onPrimary: () => Navigator.of(
        context,
      ).pushNamedAndRemoveUntil('/interstate-trips', (route) => false),
      secondaryLabel: 'Back to Home',
      onSecondary: () =>
          Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false),
    );
  }
}

// ─── Shared data model ────────────────────────────────────────────────────────

class _Row {
  final String label;
  final String value;
  final bool muted;
  final bool highlight;

  const _Row(
    this.label,
    this.value, {
    this.muted = false,
    this.highlight = false,
  });
}

// ─── Shared success shell ─────────────────────────────────────────────────────

class _SuccessShell extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final double? amount;
  final List<_Row> rows;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  const _SuccessShell({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.amount,
    required this.rows,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A4196),
      body: SafeArea(
        child: Column(
          children: [
            // ── Top blue section ─────────────────────────────────────────────
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Animated success badge
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(20),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withAlpha(50),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withAlpha(60),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            color: iconColor,
                            size: 36,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: Colors.white60,
                        height: 1.6,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (amount != null) ...[
                      const SizedBox(height: 20),
                      Text(
                        '₦${CurrencyFormatter.format(amount!)}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: -1,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // ── White receipt card ────────────────────────────────────────────
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle
                  Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  // Receipt rows
                  ...rows.map((r) => _receiptRow(r)),

                  const SizedBox(height: 24),

                  // Primary button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: onPrimary,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0A4196),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        primaryLabel,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),

                  if (secondaryLabel != null && onSecondary != null) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: TextButton(
                        onPressed: onSecondary,
                        child: Text(
                          secondaryLabel!,
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0A4196),
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _receiptRow(_Row r) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            r.label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: Colors.blueGrey[300],
              fontWeight: FontWeight.w500,
            ),
          ),
          Flexible(
            child: Text(
              r.value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: r.highlight
                    ? const Color(0xFF0A4196)
                    : r.muted
                    ? Colors.blueGrey[300]
                    : const Color(0xFF0A4196),
                letterSpacing: r.highlight ? 1.5 : 0,
              ),
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

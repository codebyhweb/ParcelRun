import 'package:flutter/material.dart';
import '../widgets/message_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../services/api_service.dart';
import 'payment_success_screens.dart';

class PaymentWebViewScreen extends StatefulWidget {
  final String url;
  final String reference;
  final double amount;

  const PaymentWebViewScreen({
    super.key,
    required this.url,
    required this.reference,
    required this.amount,
  });

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _isComplete = false;

  static const _primaryBlue = Color(0xFF0A4196);

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _isLoading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
          onUrlChange: (change) {
            final url = change.url ?? '';
            // Listen for Paystack callback URL to detect payment completion
            if (url.contains('paystack/callback') ||
                url.contains('success') && !_isComplete) {
              _onPaymentComplete();
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  Future<void> _onPaymentComplete() async {
    if (_isComplete) return;
    _isComplete = true;

    try {
      final res = await ApiService().verifyPayment(widget.reference);
      if (mounted) {
        if (res.data['success'] == true) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => TopUpSuccessScreen(
                amount: widget.amount,
                reference: widget.reference,
                channel: 'Paystack',
              ),
            ),
          );
        } else {
          _showStatus(
            'Payment verified but could not update balance. Contact support.',
          );
        }
      }
    } catch (_) {
      if (mounted) {
        _showStatus('Payment may have succeeded. Check your wallet balance.');
      }
    }
  }

  void _showStatus(String msg) {
    MessageService.error(context, msg);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Complete Payment',
          style: GoogleFonts.plusJakartaSans(
            color: _primaryBlue,
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _primaryBlue),
          onPressed: () => showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(
                'Cancel Payment?',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
              ),
              content: Text(
                'Your payment may not be processed if you leave.',
                style: GoogleFonts.plusJakartaSans(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    'Continue',
                    style: GoogleFonts.plusJakartaSans(color: _primaryBlue),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Yes, Cancel',
                    style: GoogleFonts.plusJakartaSans(color: Colors.red),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(child: CircularProgressIndicator(color: _primaryBlue)),
        ],
      ),
    );
  }
}

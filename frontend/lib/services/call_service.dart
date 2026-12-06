import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CallService {
  static final CallService _instance = CallService._internal();
  factory CallService() => _instance;
  CallService._internal();

  /// Opens the device dialer with the given [phoneNumber] using `tel:` URI.
  Future<void> callPhoneNumber(String phoneNumber) async {
    if (phoneNumber.isEmpty) return;
    final uri = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  /// No-op — kept for compatibility.
  void startListening(BuildContext context) {}

  /// No-op — kept for compatibility.
  void stopListening() {}
}

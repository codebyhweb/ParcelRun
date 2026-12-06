class Config {
  // Load these from --dart-define at build time; never hardcode real keys.
  //   flutter run --dart-define=PAYSTACK_PUBLIC_KEY=pk_test_xxx
  static const String paystackPublicKey =
      String.fromEnvironment('PAYSTACK_PUBLIC_KEY', defaultValue: '');
  // Secret keys must stay server-side only. This entry exists for local API
  // calls in development; leave it empty in any committed build.
  static const String paystackSecretKey =
      String.fromEnvironment('PAYSTACK_SECRET_KEY', defaultValue: '');

  // API Configuration
  static const String baseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8000');
}

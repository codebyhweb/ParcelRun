import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../widgets/message_service.dart';
import '../screens/payment_success_screens.dart';
import 'bill_error_screen.dart';
import '../utils/currency_formatter.dart';

class BuyDataScreen extends StatefulWidget {
  const BuyDataScreen({super.key});

  @override
  State<BuyDataScreen> createState() => _BuyDataScreenState();
}

class _BuyDataScreenState extends State<BuyDataScreen> {
  final _apiService = ApiService();
  final _phoneCtrl = TextEditingController();
  String _selectedProvider = 'MTN';
  final List<Map<String, dynamic>> _providers = [
    {'name': 'MTN', 'color': const Color(0xFFFFCC00)},
    {'name': 'Airtel', 'color': const Color(0xFFFF0000)},
    {'name': 'Glo', 'color': const Color(0xFF009900)},
    {'name': '9mobile', 'color': const Color(0xFF006600)},
  ];
  
  List<Map<String, dynamic>> _plans = [];
  List<Map<String, dynamic>> _filteredPlans = [];
  List<String> _categories = [];
  int _selectedCategoryIndex = 0;
  Map<String, dynamic>? _selectedPlan;
  bool _isProcessing = false;
  bool _loadingPlans = false;
  double _walletBalance = 0.0;

  static const _primaryBlue = Color(0xFF0A4196);
  static const _coral = Color(0xFFFF6400);

  @override
  void initState() {
    super.initState();
    _fetchWalletBalance();
    _fetchPlans();
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchWalletBalance() async {
    try {
      final res = await _apiService.getWallet();
      if (mounted && res.data['success'] == true) {
        setState(
          () => _walletBalance = (res.data['balance'] ?? 0.0).toDouble(),
        );
      }
    } catch (_) {}
  }

  Future<void> _fetchPlans() async {
    setState(() => _loadingPlans = true);
    try {
      final res = await _apiService.getDataPlans(_selectedProvider);
      if (mounted && res.data['success'] == true) {
        final plans = List<Map<String, dynamic>>.from(res.data['plans'] ?? []);
        final cats = _computeCategories(plans);
        setState(() {
          _plans = plans;
          _categories = cats;
          _selectedCategoryIndex = 0;
          _filteredPlans = _filterByCategory(cats.isNotEmpty ? cats[0] : '');
          _selectedPlan = _filteredPlans.isNotEmpty ? _filteredPlans[0] : null;
          _loadingPlans = false;
        });
      } else {
        if (mounted) setState(() => _loadingPlans = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loadingPlans = false);
    }
  }

  List<String> _computeCategories(List<Map<String, dynamic>> plans) {
    final cats = <String>{};
    for (final p in plans) {
      final name = (p['name'] as String? ?? '').toLowerCase();
      if (name.contains('day') || name.contains('daily')) {
        cats.add('Daily');
      } else if (name.contains('week') || name.contains('weekly')) {
        cats.add('Weekly');
      } else if (name.contains('month') || name.contains('monthly')) {
        cats.add('Monthly');
      } else if (name.contains('year') || name.contains('yearly')) {
        cats.add('Yearly');
      } else {
        cats.add('Other');
      }
    }
    final ordered = [
      'Daily',
      'Weekly',
      'Monthly',
      'Yearly',
      'Other',
    ].where((c) => cats.contains(c)).toList();
    
    // Fallback if empty
    if (ordered.isEmpty) {
      return ['Daily', 'Weekly', 'Monthly'];
    }
    return ordered;
  }

  List<Map<String, dynamic>> _filterByCategory(String cat) {
    if (_plans.isEmpty) return [];
    // If the API didn't return properly categorized plans but we forced fallback categories, 
    // just return all plans or try to loosely filter
    final filtered = _plans.where((p) {
      final name = (p['name'] as String? ?? '').toLowerCase();
      switch (cat) {
        case 'Daily': return name.contains('day') || name.contains('daily');
        case 'Weekly': return name.contains('week') || name.contains('weekly');
        case 'Monthly': return name.contains('month') || name.contains('monthly');
        case 'Yearly': return name.contains('year') || name.contains('yearly');
        default: return !name.contains('day') && !name.contains('week') && !name.contains('month') && !name.contains('year');
      }
    }).toList();
    
    return filtered.isNotEmpty ? filtered : _plans;
  }

  void _onProviderChange(String p) {
    setState(() {
      _selectedProvider = p;
      _selectedPlan = null;
    });
    _fetchPlans();
  }

  void _onCategoryTap(int index) {
    final cat = _categories[index];
    setState(() {
      _selectedCategoryIndex = index;
      _filteredPlans = _filterByCategory(cat);
      _selectedPlan = _filteredPlans.isNotEmpty ? _filteredPlans[0] : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: _primaryBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Buy Data',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            Text(
              'Wallet: ₦${CurrencyFormatter.format(_walletBalance)}',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        centerTitle: false,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Network Provider Selection
                Text(
                  'SELECT NETWORK',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.blueGrey[300],
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 2.5,
                  ),
                  itemCount: _providers.length,
                  itemBuilder: (context, index) {
                    final provider = _providers[index];
                    final name = provider['name'] as String;
                    final color = provider['color'] as Color;
                    final isSelected = _selectedProvider == name;
                    
                    return GestureDetector(
                      onTap: () => _onProviderChange(name),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? const Color(0xFFFFB300) : Colors.grey.withAlpha(50),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(name == 'Airtel' || name == '9mobile' ? 8 : 15),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                name.substring(0, 3).toUpperCase(),
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                name,
                                style: GoogleFonts.plusJakartaSans(
                                  color: const Color(0xFF0A4196),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            if (isSelected)
                              const Icon(Icons.check, color: Color(0xFFFFB300), size: 16),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 25),
                
                // Phone Number
                Text(
                  'PHONE NUMBER',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.blueGrey[300],
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.shade50.withAlpha(100),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blueGrey.shade100.withAlpha(150)),
                  ),
                  child: TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0A4196),
                    ),
                    decoration: InputDecoration(
                      hintText: '+234 801 234 5678',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: Colors.blueGrey[200],
                        fontSize: 15,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                
                const SizedBox(height: 25),
                
                // Categories Segmented Control
                if (_categories.isNotEmpty)
                  Container(
                    height: 45,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(25),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      children: _categories.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final cat = entry.value;
                        final isSel = _selectedCategoryIndex == idx;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => _onCategoryTap(idx),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: isSel ? _primaryBlue : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                cat,
                                style: GoogleFonts.plusJakartaSans(
                                  color: isSel ? Colors.white : Colors.blueGrey[400],
                                  fontWeight: isSel ? FontWeight.w700 : FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  
                const SizedBox(height: 20),
                
                // Plans List
                if (_loadingPlans)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40.0),
                      child: CircularProgressIndicator(color: _primaryBlue),
                    ),
                  )
                else if (_filteredPlans.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: Text(
                        'No plans available in this category',
                        style: GoogleFonts.plusJakartaSans(color: Colors.grey),
                      ),
                    ),
                  )
                else
                  ..._filteredPlans.map((plan) {
                    final isSel = _selectedPlan == plan;
                    final amt = num.tryParse(plan['variation_amount']?.toString() ?? '0') ?? 0;
                    final name = plan['name']?.toString() ?? 'Data Plan';
                    
                    // Parse GB and Days from name if possible
                    // In UI: "5GB", "30 Days"
                    // If name is "MTN 5GB 30Days", we just show name for simplicity
                    // or try to extract it. Here we just use the name as the main title.
                    
                    return GestureDetector(
                      onTap: () => setState(() => _selectedPlan = plan),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSel ? _primaryBlue : Colors.grey.withAlpha(40),
                            width: isSel ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blueGrey.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.wifi,
                                color: _primaryBlue,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                      color: const Color(0xFF0A4196),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Validity: ${_categories.isNotEmpty ? _categories[_selectedCategoryIndex] : '30 Days'}',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: Colors.blueGrey[300],
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '₦${CurrencyFormatter.format(amt)}',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                color: _coral,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
          
          // Bottom Sticky Button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(10),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SizedBox(
                height: 55,
                child: ElevatedButton(
                  onPressed: _selectedPlan == null || _isProcessing ? null : _onConfirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[300],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                    disabledBackgroundColor: Colors.grey[300],
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          'Buy Data',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onConfirm() {
    if (_phoneCtrl.text.trim().isEmpty) {
      MessageService.error(context, 'Please enter phone number');
      return;
    }
    if (_selectedPlan == null) {
      MessageService.error(context, 'Please select a data plan');
      return;
    }
    
    final amount = num.tryParse(_selectedPlan!['variation_amount']?.toString() ?? '0') ?? 0;
    final planName = _selectedPlan!['name'] ?? 'Data Plan';
    
    // Check balance
    if (amount > _walletBalance) {
      MessageService.error(context, 'Insufficient balance. Please fund your wallet.');
      return;
    }

    _showConfirmSheet(amount.toDouble(), planName);
  }

  void _showConfirmSheet(double amount, String planName) {
    final phone = _phoneCtrl.text.trim();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Confirm Purchase',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _primaryBlue,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blueGrey.shade50.withAlpha(100),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.blueGrey.shade100),
              ),
              child: Column(
                children: [
                  _detailRow('Service', 'Data Bundle'),
                  const Divider(height: 20, color: Colors.black12),
                  _detailRow('Provider', _selectedProvider),
                  const Divider(height: 20, color: Colors.black12),
                  _detailRow('Phone', phone),
                  const Divider(height: 20, color: Colors.black12),
                  _detailRow('Plan', planName),
                  const Divider(height: 20, color: Colors.black12),
                  _detailRow(
                    'Amount',
                    '₦${CurrencyFormatter.format(amount)}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _showPinSheet(amount, planName);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Confirm →',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.blueGrey),
        ),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _primaryBlue,
          ),
        ),
      ],
    );
  }

  void _showPinSheet(double amount, String planName) {
    final List<int> pinInput = [];
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey, size: 22),
                  onPressed: () => Navigator.pop(ctx),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Enter Transaction PIN',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _primaryBlue,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  final filled = i < pinInput.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? _primaryBlue : Colors.white,
                      border: Border.all(
                        color: filled ? _primaryBlue : Colors.grey.shade300,
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 30),
              _buildDialPad(ctx, setSheetState, pinInput, amount, planName),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDialPad(
    BuildContext ctx,
    void Function(void Function()) setSheetState,
    List<int> pinInput,
    double amount,
    String planName,
  ) {
    void onDigit(int d) {
      if (pinInput.length >= 4) return;
      setSheetState(() => pinInput.add(d));
      if (pinInput.length == 4) {
        final pin = pinInput.join();
        Navigator.pop(ctx);
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) _handlePurchase(pin, amount, planName);
        });
      }
    }

    void onDelete() {
      if (pinInput.isNotEmpty) setSheetState(() => pinInput.removeLast());
    }

    Widget dialBtn(String label, {VoidCallback? onTap, Widget? child}) =>
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade50,
              border: Border.all(color: Colors.grey.shade200),
            ),
            alignment: Alignment.center,
            child:
                child ??
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: _primaryBlue,
                  ),
                ),
          ),
        );

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['1', '2', '3'].map((n) => dialBtn(n, onTap: () => onDigit(int.parse(n)))).toList(),
        ),
        const SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['4', '5', '6'].map((n) => dialBtn(n, onTap: () => onDigit(int.parse(n)))).toList(),
        ),
        const SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['7', '8', '9'].map((n) => dialBtn(n, onTap: () => onDigit(int.parse(n)))).toList(),
        ),
        const SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const SizedBox(width: 70),
            dialBtn('0', onTap: () => onDigit(0)),
            dialBtn(
              '',
              onTap: onDelete,
              child: const Icon(Icons.backspace_rounded, size: 26, color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _handlePurchase(String pin, double amount, String planName) async {
    final phone = _phoneCtrl.text.trim();
    setState(() => _isProcessing = true);
    try {
      final response = await _apiService.buyData(
        provider: _selectedProvider,
        phone: phone,
        bundle: planName,
        amount: amount,
        pin: pin,
        serviceId: '${_selectedProvider.toLowerCase()}-data',
        variationCode: _selectedPlan?['variation_code'] ?? '',
      );
      if (mounted) {
        setState(() => _isProcessing = false);
        if (response.data['success']) {
          final receipt = response.data['receipt'];
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => DataSuccessScreen(
                provider: _selectedProvider,
                phone: phone,
                bundle: planName,
                amount: amount,
                reference: receipt?['reference'] ?? '',
              ),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => BillErrorScreen(
                serviceType: 'data',
                provider: _selectedProvider,
                targetNumber: phone,
                amount: amount,
                errorMessage: response.data['message'] ?? 'Purchase failed',
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BillErrorScreen(
              serviceType: 'data',
              provider: _selectedProvider,
              targetNumber: phone,
              amount: amount,
              errorMessage: 'An unexpected error occurred',
            ),
          ),
        );
      }
    }
  }
}

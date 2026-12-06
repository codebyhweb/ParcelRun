import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../services/api_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  bool _isLastPage = false;
  int _currentPage = 0;

  final List<Map<String, dynamic>> _onboardingData = [
    {
      'title': 'Move Around With Ease',
      'description':
          'Book fast, safe, and reliable rides anytime. ParcelRun connects you to nearby destinations with just a few taps.',
      'icon': Icons.directions_car_rounded,
    },
    {
      'title': 'Travel Beyond Borders',
      'description':
          'Plan your inter-state trips effortlessly with comfortable journeys, trusted drivers, and smooth travel experiences.',
      'icon': Icons.map_rounded,
    },
    {
      'title': 'Earn While You Drive',
      'description':
          'Join ParcelRun as a driver, accept trips, manage your schedule, and grow your income on your terms.',
      'icon': Icons.work_history_rounded,
    },
    {
      'title': 'Ready to Launch Your Journey?',
      'description':
          'Join thousands of users already enjoying a smarter, better experience.',
      'icon': Icons.rocket_launch_rounded,
    },
  ];

  // Slides 0 & 2 → blue bg; slides 1 & 3 → white bg
  bool get _isBlueBg => _currentPage % 2 == 0;

  Future<void> _goToLogin() async {
    await ApiService.setOnboardingCompleted();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isBlueBg ? const Color(0xFF0A4196) : Colors.white,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        color: _isBlueBg ? const Color(0xFF0A4196) : Colors.white,
        child: Stack(
          children: [
            // ─── Page content ──────────────────────────────────────────
            PageView.builder(
              controller: _controller,
              onPageChanged: (index) => setState(() {
                _isLastPage = index == _onboardingData.length - 1;
                _currentPage = index;
              }),
              itemCount: _onboardingData.length,
              itemBuilder: (context, index) {
                final data = _onboardingData[index];
                final isBluePage = index % 2 == 0;
                return _OnboardingPage(
                  title: data['title'] as String,
                  description: data['description'] as String,
                  icon: data['icon'] as IconData,
                  isBlueBg: isBluePage,
                );
              },
            ),

            // ─── Back button (top-left) ────────────────────────────────
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              left: 16,
              child: AnimatedOpacity(
                opacity: _currentPage > 0 ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 250),
                child: GestureDetector(
                  onTap: _currentPage > 0
                      ? () => _controller.previousPage(
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeInOut,
                        )
                      : null,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _isBlueBg
                          ? Colors.white.withValues(alpha: 0.18)
                          : Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: _isBlueBg
                          ? []
                          : [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                    ),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: _isBlueBg ? Colors.white : const Color(0xFF0B0B0B),
                    ),
                  ),
                ),
              ),
            ),

            // ─── Skip button (top-right, first page only) ──────────────
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              right: 20,
              child: AnimatedOpacity(
                opacity: _currentPage == 0 ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 250),
                child: GestureDetector(
                  onTap: _currentPage == 0 ? _goToLogin : null,
                  child: Text(
                    'Skip',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),

            // ─── Bottom: dots + button ─────────────────────────────────
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  24,
                  0,
                  24,
                  MediaQuery.of(context).padding.bottom + 24,
                ),
                color: Colors.transparent,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Dots
                    SmoothPageIndicator(
                      controller: _controller,
                      count: _onboardingData.length,
                      effect: ExpandingDotsEffect(
                        activeDotColor: _isBlueBg
                            ? Colors.white
                            : const Color(0xFFFF6400),
                        dotColor: _isBlueBg
                            ? Colors.white38
                            : const Color(0xFFD0D5DD),
                        dotHeight: 8,
                        dotWidth: 8,
                        expansionFactor: 3,
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Full-width CTA button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (_isLastPage) {
                            await _goToLogin();
                          } else {
                            _controller.nextPage(
                              duration: const Duration(milliseconds: 450),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isBlueBg
                              ? Colors.white
                              : const Color(0xFF0A4196),
                          foregroundColor: _isBlueBg
                              ? const Color(0xFF0A4196)
                              : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          elevation: 0,
                        ),
                        child: Text(
                          _isLastPage ? 'Get Started  →' : 'Next  →',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Single onboarding page ───────────────────────────────────────────────────
class _OnboardingPage extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool isBlueBg;

  const _OnboardingPage({
    required this.title,
    required this.description,
    required this.icon,
    required this.isBlueBg,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Circle sizes — all based on screen WIDTH so they scale uniformly
    final outerRingSize = screenWidth * 0.76;
    final mainCircleSize = screenWidth * 0.64;
    final innerGlowSize = screenWidth * 0.46;
    final iconSize = screenWidth * 0.22;

    // Accent dot positions relative to main circle
    final accentDotOffset = mainCircleSize * 0.09;

    final outerRingColor = isBlueBg
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xFF0A4196).withValues(alpha: 0.06);
    final textColor = isBlueBg ? Colors.white : const Color(0xFF0A4196);
    final subColor = isBlueBg ? Colors.white70 : Colors.grey.shade500;

    // Space reserved at bottom for the overlay controls (dots + button + padding)
    final bottomReserve = screenHeight * 0.22;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Top spacer: pushes circle down towards the center ──
        SizedBox(height: screenHeight * 0.20),

        // ── Circle illustration ──────────────────────────────────
        Center(
          child: SizedBox(
            width: outerRingSize,
            height: outerRingSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer faint ring
                Container(
                  width: outerRingSize,
                  height: outerRingSize,
                  decoration: BoxDecoration(
                    color: outerRingColor,
                    shape: BoxShape.circle,
                  ),
                ),
                // Main blue circle
                Container(
                  width: mainCircleSize,
                  height: mainCircleSize,
                  decoration: BoxDecoration(
                    color: isBlueBg
                        ? Colors.white.withValues(alpha: 0.15)
                        : const Color(0xFF1A52B0),
                    shape: BoxShape.circle,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Inner glow ring
                      Container(
                        width: innerGlowSize,
                        height: innerGlowSize,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.07),
                          shape: BoxShape.circle,
                        ),
                      ),
                      // Orange accent dot (top-right)
                      Positioned(
                        top: accentDotOffset,
                        right: accentDotOffset,
                        child: Container(
                          width: 13,
                          height: 13,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF6400),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      // Small white dot (bottom-left)
                      Positioned(
                        bottom: accentDotOffset,
                        left: accentDotOffset,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.4),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      // The icon
                      Icon(icon, size: iconSize, color: Colors.white),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Flexible spacer: pushes text block towards the bottom ──
        const Expanded(child: SizedBox()),

        // ── Text block — sits just above the bottom controls ────
        Padding(
          padding: EdgeInsets.fromLTRB(28, 0, 28, bottomReserve),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                description,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  height: 1.6,
                  color: subColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

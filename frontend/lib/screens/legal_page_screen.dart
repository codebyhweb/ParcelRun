import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_html/flutter_html.dart';
import '../services/api_service.dart';

class LegalPageScreen extends StatefulWidget {
  final String pageSlug;
  final String fallbackTitle;
  const LegalPageScreen({
    super.key,
    required this.pageSlug,
    required this.fallbackTitle,
  });
  @override
  State<LegalPageScreen> createState() => _LegalPageScreenState();
}

class _LegalPageScreenState extends State<LegalPageScreen> {
  final _apiService = ApiService();
  bool _isLoading = true;
  String _title = '';
  String _content = '';
  String _error = '';

  static const _accent = Color(0xFF0A4196);
  static const _coral = Color(0xFFFF6400);

  @override
  void initState() {
    super.initState();
    _title = widget.fallbackTitle;
    _fetchPage();
  }

  void _fetchPage() async {
    try {
      final res = await _apiService.getLegalPage(widget.pageSlug);
      if (mounted) {
        if (res.data['success']) {
          setState(() {
            _title = res.data['title'] ?? widget.fallbackTitle;
            _content = res.data['content'] ?? '';
            _isLoading = false;
          });
        } else {
          setState(() {
            _error = 'Content not found.';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load content. Please check your connection.';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          _title,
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _accent))
          : _error.isNotEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                      color: Colors.black54,
                    ),
                    const SizedBox(height: 15),
                    Text(
                      _error,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(color: Colors.black87),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _isLoading = true;
                          _error = '';
                        });
                        _fetchPage();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Retry',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Html(
                data: _content,
                style: {
                  "body": Style(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: FontSize(15.0),
                    color: Colors.black87,
                    lineHeight: LineHeight.number(1.6),
                  ),
                  "h1": Style(
                    fontWeight: FontWeight.bold,
                    fontSize: FontSize(24.0),
                    color: Colors.black,
                  ),
                  "h2": Style(
                    fontWeight: FontWeight.bold,
                    fontSize: FontSize(20.0),
                    color: Colors.black,
                  ),
                  "h3": Style(
                    fontWeight: FontWeight.bold,
                    fontSize: FontSize(18.0),
                    color: Colors.black,
                  ),
                  "a": Style(color: _coral),
                },
              ),
            ),
    );
  }
}

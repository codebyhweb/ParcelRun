import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';

class ChatScreen extends StatefulWidget {
  final String rideId;
  final String? otherUserName;
  final String? otherUserPhone;

  const ChatScreen({
    super.key,
    required this.rideId,
    this.otherUserName,
    this.otherUserPhone,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<dynamic> _messages = [];
  Timer? _chatTimer;
  bool _isLoading = true;
  String? _myId;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _startChatPolling();
  }

  Future<void> _loadInitialData() async {
    try {
      final res = await _apiService.getUserProfile();
      if (res.data['success']) {
        setState(() => _myId = res.data['user']['id'].toString());
      }
      await _fetchMessages();
    } catch (e) {
      debugPrint('Chat error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  int _chatPollErrors = 0;

  void _startChatPolling() {
    _chatTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _fetchMessages();
    });
  }

  Future<void> _fetchMessages() async {
    try {
      final res = await _apiService.getChatMessages(widget.rideId);
      _chatPollErrors = 0;
      if (res.data['success'] && mounted) {
        final newMessages = res.data['messages'] as List;
        final currentLen = _messages.where((m) => m['failed'] != true).length;
        if (newMessages.length != currentLen) {
          final serverIds = newMessages.map((m) => m['id']).toSet();
          setState(() {
            _messages = [
              ..._messages.where(
                (m) => m['failed'] == true || !serverIds.contains(m['id']),
              ),
              ...newMessages,
            ];
            _scrollToBottom();
          });
        }
      }
    } catch (e) {
      debugPrint('Chat polling error: $e');
      _chatPollErrors++;
      if (_chatPollErrors > 5 && mounted) {
        _chatTimer?.cancel();
      }
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final tempMsg = {
      'message': text,
      'sender_id': _myId,
      'created_at': DateTime.now().toIso8601String(),
      'is_sending': true,
    };

    setState(() {
      _messages.add(tempMsg);
      _scrollToBottom();
    });

    _messageController.clear();
    try {
      final res = await _apiService.sendChatMessage(widget.rideId, text);
      if (mounted) {
        if (res.data['success']) {
          _fetchMessages();
        } else {
          _markFailed(tempMsg);
        }
      }
    } catch (e) {
      if (mounted) _markFailed(tempMsg);
    }
  }

  void _markFailed(Map<String, dynamic> msg) {
    setState(() {
      final idx = _messages.indexOf(msg);
      if (idx >= 0) {
        _messages[idx]['is_sending'] = false;
        _messages[idx]['failed'] = true;
      }
    });
  }

  void _retryMessage(String text) {
    _messageController.text = text;
    _sendMessage();
  }

  String _formatTime(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final diff = now.difference(date);
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inHours < 1) return '${diff.inMinutes}m ago';
      if (diff.inDays < 1) {
        return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
      }
      return '${date.month}/${date.day} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _chatTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: AppBar(
              backgroundColor: Colors.white.withAlpha(200),
              elevation: 0,
              centerTitle: false,
              title: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: const Color(0xFF0A4196).withAlpha(20),
                    child: const Icon(Icons.person, color: Color(0xFF0A4196)),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.otherUserName ?? 'User',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Online',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              foregroundColor: Colors.black87,
              actions: [
                if (widget.otherUserPhone != null)
                  IconButton(
                    onPressed: () async {
                      final uri = Uri.parse('tel:${widget.otherUserPhone}');
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri);
                      }
                    },
                    icon: const Icon(Icons.phone_rounded),
                    tooltip: 'Call ${widget.otherUserName ?? 'user'}',
                  ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(
                      top: 100,
                      left: 20,
                      right: 20,
                      bottom: 20,
                    ),
                    itemCount: _messages.length,
                    itemBuilder: (ctx, i) {
                      final msg = _messages[i];
                      final isMe = msg['sender_id'].toString() == _myId;
                      return _buildMessageBubble(
                        msg['message'] ?? '',
                        isMe,
                        msg['created_at'],
                        msg['is_sending'] ?? false,
                        msg['failed'] ?? false,
                      );
                    },
                  ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(
    String text,
    bool isMe,
    String? time,
    bool isSending,
    bool failed,
  ) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              decoration: BoxDecoration(
                gradient: isMe && !failed
                    ? const LinearGradient(
                        colors: [Color(0xFF0A4196), Color(0xFF012A54)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: failed
                    ? Colors.red.shade50
                    : isMe
                    ? null
                    : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(22),
                  topRight: const Radius.circular(22),
                  bottomLeft: Radius.circular(isMe ? 22 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 22),
                ),
                boxShadow: [
                  BoxShadow(
                    color: isMe && !failed
                        ? const Color(0xFF0A4196).withAlpha(40)
                        : Colors.black.withAlpha(10),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                text,
                style: GoogleFonts.plusJakartaSans(
                  color: failed
                      ? Colors.red.shade800
                      : (isMe ? Colors.white : Colors.black87),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (failed)
                    GestureDetector(
                      onTap: () => _retryMessage(text),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.refresh,
                            size: 12,
                            color: Colors.red,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            'Failed • Tap to retry',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.red.shade400,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    Text(
                      _formatTime(time),
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.grey[500],
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 4),
                      Icon(
                        isSending ? Icons.access_time : Icons.done_all,
                        size: 12,
                        color: isSending
                            ? Colors.grey
                            : const Color(0xFF0A4196),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 8,
        bottom: MediaQuery.of(context).padding.bottom + 12,
        top: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(30),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _messageController,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
                maxLines: null,
                style: GoogleFonts.plusJakartaSans(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: GoogleFonts.plusJakartaSans(
                    color: Colors.grey[400],
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0A4196), Color(0xFF012A54)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0A4196).withAlpha(60),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

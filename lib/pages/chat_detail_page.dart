import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../widgets/muhammadiyah_badge.dart';

class ChatDetailPage extends StatefulWidget {
  final Map<String, dynamic>? currentUserData;
  final String contactName;
  final String? contactPhone;
  final Map<String, dynamic>? tugas;

  const ChatDetailPage({
    super.key,
    this.currentUserData,
    required this.contactName,
    this.contactPhone,
    this.tugas,
  });

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;

  String get _myPhone => (widget.currentUserData?['phone'] ?? '').toString();
  String get _myName => (widget.currentUserData?['name'] ?? 'Pengguna').toString();
  String get _contactPhone => (widget.contactPhone ?? '').toString();
  String get _contactName => widget.contactName;

  String? get _taskId => widget.tugas?['id']?.toString();
  String get _taskTitle => (widget.tugas?['title'] ?? widget.tugas?['taskTitle'] ?? 'Pekerjaan JasaMu').toString();
  String get _taskPrice => (widget.tugas?['price'] ?? widget.tugas?['taskPrice'] ?? '').toString();

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    try {
      final msgs = await DbHelper().getMessages(
        user1Phone: _myPhone,
        user1Name: _myName,
        user2Phone: _contactPhone,
        user2Name: _contactName,
        taskId: _taskId,
      );
      if (mounted) {
        setState(() {
          _messages = msgs;
          _isLoading = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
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

  Future<void> _sendMessage() async {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;

    final now = DateTime.now();
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final newMsg = {
      'id': 'MSG-${now.millisecondsSinceEpoch}',
      'taskId': _taskId ?? '',
      'taskTitle': _taskTitle,
      'taskPrice': _taskPrice,
      'senderPhone': _myPhone,
      'senderName': _myName,
      'receiverPhone': _contactPhone,
      'receiverName': _contactName,
      'text': text,
      'time': timeStr,
      'createdAt': now.toIso8601String(),
    };

    _msgController.clear();
    setState(() {
      _messages.add(newMsg);
    });
    _scrollToBottom();

    await DbHelper().sendMessage(newMsg);
  }

  @override
  Widget build(BuildContext context) {
    final String initial = _contactName.isNotEmpty ? _contactName[0].toUpperCase() : 'U';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: 0.05),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Builder(builder: (context) {
          final bool isContactMuhammadiyah = DbHelper().isUserMuhammadiyahByNameOrPhone(
            name: _contactName,
            phone: _contactPhone,
          );

          return Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF2563EB),
                child: Text(
                  initial,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _contactName,
                            style: const TextStyle(
                              color: Color(0xFF0F172A),
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isContactMuhammadiyah) ...[
                          const SizedBox(width: 6),
                          const MuhammadiyahBadge(isCompact: true),
                        ],
                      ],
                    ),
                    const Text(
                      'Online • JasaMu Chat',
                      style: TextStyle(color: Color(0xFF16A34A), fontSize: 11, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
        actions: [
          IconButton(
            icon: const Icon(Icons.call_rounded, color: Color(0xFF2563EB), size: 21),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Menghubungi $_contactName...')),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Job Context Banner Header
          if (widget.tugas != null) _buildTaskBanner(),

          // Chat Message List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF2563EB)))
                : _messages.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final msg = _messages[index];
                          final senderPhone = DbHelper.normalizePhone(msg['senderPhone'] ?? '');
                          final normMyPhone = DbHelper.normalizePhone(_myPhone);

                          final isMe = (normMyPhone.isNotEmpty && senderPhone == normMyPhone) ||
                                       (msg['senderName'] == _myName);

                          return _buildBubble(
                            text: msg['text'] ?? '',
                            time: msg['time'] ?? '',
                            isMe: isMe,
                          );
                        },
                      ),
          ),

          // Input Bar
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildTaskBanner() {
    final t = widget.tugas!;
    final title = t['title'] ?? t['taskTitle'] ?? 'Pekerjaan';
    final price = t['price'] ?? t['taskPrice'] ?? '';
    final lokasi = '${t['lokasiAwal'] ?? ''} ➔ ${t['lokasiTujuan'] ?? ''}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        border: Border(bottom: BorderSide(color: const Color(0xFFDBEAFE))),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.work_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                ),
                if (lokasi.length > 5)
                  Text(
                    lokasi,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                  ),
              ],
            ),
          ),
          if (price.isNotEmpty)
            Text(
              price,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF2563EB)),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFEFF6FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFF2563EB), size: 36),
          ),
          const SizedBox(height: 12),
          Text(
            'Mulai percakapan dengan $_contactName',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tanyakan mengenai rincian tugas atau lokasi jemput.',
            style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }

  Widget _buildBubble({required String text, required String time, required bool isMe}) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFF2563EB) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: TextStyle(
                color: isMe ? Colors.white : const Color(0xFF0F172A),
                fontSize: 14,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: TextStyle(
                color: isMe ? Colors.white70 : const Color(0xFF94A3B8),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _msgController,
                  onSubmitted: (_) => _sendMessage(),
                  decoration: const InputDecoration(
                    hintText: 'Ketik pesan...',
                    hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFF2563EB),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

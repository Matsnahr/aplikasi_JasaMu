import 'package:flutter/material.dart';
import 'chat_detail_page.dart';

class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Chat',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: const Color(0xFF2563EB),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white, // Actually looks white in design, with border
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: 'Cari percakapan...',
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: Colors.grey),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildChatItem(
                  context,
                  name: 'Esmee Boutique',
                  message: 'Terima kasih ya kak 🙏',
                  time: '09.25',
                  unreadCount: 0,
                ),
                _buildChatItem(
                  context,
                  name: 'Ibu Sari',
                  message: 'Datang jam 8 ya nak',
                  time: 'Kemarin',
                  unreadCount: 0,
                ),
                _buildChatItem(
                  context,
                  name: 'Cahaya Print',
                  message: 'Oke kak desainnya dah cocok',
                  time: '',
                  unreadCount: 2,
                ),
                _buildChatItem(
                  context,
                  name: 'Resto Pojok Enak',
                  message: 'Pesanan sudah sampai',
                  time: 'Selasa',
                  unreadCount: 0,
                  avatarInitials: 'R',
                ),
                _buildChatItem(
                  context,
                  name: 'Admin SuruhinAja!',
                  message: 'Promo minggu ini! 💰',
                  time: '',
                  unreadCount: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatItem(
    BuildContext context, {
    required String name,
    required String message,
    required String time,
    required int unreadCount,
    String? avatarInitials,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatDetailPage(contactName: name),
            ),
          );
        },
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: const Color(0xFF2563EB),
          child: Text(
            avatarInitials ?? '',
            style: const TextStyle(color: Colors.white, fontSize: 20),
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          message,
          style: const TextStyle(color: Colors.grey, fontSize: 14),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (time.isNotEmpty)
              Text(
                time,
                style: TextStyle(
                  color: time.contains('.') || time.contains(':')
                      ? const Color(0xFF2563EB)
                      : Colors.grey,
                  fontSize: 12,
                ),
              ),
            if (time.isEmpty && unreadCount == 0) const SizedBox(height: 16),
            if (unreadCount > 0) ...[
              if (time.isNotEmpty) const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Color(0xFF1B4F72), // Dark blue for unread badge
                  shape: BoxShape.circle,
                ),
                child: Text(
                  unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

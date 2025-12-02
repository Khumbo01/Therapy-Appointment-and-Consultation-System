import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/App%20Screens/chat_screen.dart';

class ChatTile extends StatelessWidget {
  final String chatId;
  final String lastMessage;
  final DateTime timestamp;
  final Map<String, dynamic> receiverData;
  final String receiverId;
  final bool isTherapist;

  const ChatTile({
    super.key,
    required this.chatId,
    required this.lastMessage,
    required this.timestamp,
    required this.receiverData,
    required this.receiverId,
    required this.isTherapist,
  });

  @override
  Widget build(BuildContext context) {
    final String name = receiverData['name'] ?? "Unknown";
    final String? profileImage = receiverData['profileImage'];

    return ListTile(
      leading: CircleAvatar(
        backgroundImage:
            (profileImage != null &&
                profileImage is String &&
                profileImage.trim().isNotEmpty)
            ? (profileImage.startsWith('http')
                      ? NetworkImage(profileImage)
                      : AssetImage(profileImage))
                  as ImageProvider
            : null,
        backgroundColor: Colors.blueAccent,
        child:
            (profileImage == null ||
                profileImage is! String ||
                profileImage.trim().isEmpty)
            ? const Icon(Icons.person, color: Colors.white)
            : null,
      ),

      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(
        lastMessage.isNotEmpty ? lastMessage : "No messages yet",
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        "${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}",
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(
              chatId: chatId,
              receiverId: receiverId,
              isTherapist: isTherapist,
            ),
          ),
        );
      },
    );
  }
}

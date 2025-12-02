import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/App%20Screens/chat_provider.dart';
import 'package:flutter_firebase_project/App%20Screens/chat_screen.dart';
import 'package:flutter_firebase_project/App%20Screens/widget/chat_title.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final _auth = FirebaseAuth.instance;
  User? loggedInUser;

  @override
  void initState() {
    super.initState();
    getCurrentUser();
  }

  void getCurrentUser() {
    final user = _auth.currentUser;
    if (user != null) {
      setState(() {
        loggedInUser = user;
      });
    }
  }

  Future<Map<String, dynamic>> _fetchChatData(String chatId) async {
    final chatDoc = await FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .get();
    final chatData = chatDoc.data()!;
    final users = chatData['users'] as List<dynamic>;

    final receiverId = users.firstWhere((id) => id != loggedInUser!.uid);

    var userDoc = await FirebaseFirestore.instance
        .collection('therapists')
        .doc(receiverId)
        .get();
    bool isTherapist = true;

    if (!userDoc.exists) {
      userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(receiverId)
          .get();
      isTherapist = false;
    }

    final userData = userDoc.data() ?? {};
    return {
      'chatId': chatId,
      'lastMessage': chatData['lastMessage'] ?? '',
      'timestamp': chatData['timestamp']?.toDate() ?? DateTime.now(),
      'userData': userData,
      'receiverId': receiverId,
      'isTherapist': isTherapist,
    };
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 4,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF3876FD), Color(0xFF5690FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Text(
          "Therapy Sessions",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
      ),
      body: loggedInUser == null
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<QuerySnapshot>(
              stream: chatProvider.getChats(loggedInUser!.uid),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final chatDocs = snapshot.data!.docs;

                if (chatDocs.isEmpty) {
                  return Center(
                    child: Text(
                      "No conversations yet.",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }

                return FutureBuilder<List<Map<String, dynamic>>>(
                  future: Future.wait(
                    chatDocs.map((chatDoc) => _fetchChatData(chatDoc.id)),
                  ),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final chatDataList = snapshot.data!;
                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      itemCount: chatDataList.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final chatData = chatDataList[index];
                        final user = chatData['userData'];
                        final lastMsg = chatData['lastMessage'] ?? '';
                        final time = DateFormat(
                          'h:mm a',
                        ).format(chatData['timestamp']);

                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 5,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            leading: CircleAvatar(
                              radius: 28,
                              backgroundColor: Colors.blue[50],
                              backgroundImage: user['profileImage'] != null
                                  ? AssetImage(user['profileImage'])
                                  : const AssetImage(
                                          "images/Unknown_person.jpg",
                                        )
                                        as ImageProvider,
                            ),
                            title: Text(
                              user['name'] ?? 'Unknown',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 18,
                              ),
                            ),
                            subtitle: Text(
                              lastMsg.isEmpty ? "No messages yet" : lastMsg,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: Colors.grey[700],
                                fontSize: 15,
                              ),
                            ),
                            trailing: Text(
                              time,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: Colors.grey[500],
                              ),
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatScreen(
                                    chatId: chatData['chatId'],
                                    receiverId: chatData['receiverId'],
                                    isTherapist: chatData['isTherapist'],
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF3876FD),
        foregroundColor: Colors.white,
        label: const Text("Search"),
        icon: const Icon(Icons.search),
        onPressed: () {
          Navigator.pushNamed(context, '/search');
        },
      ),
    );
  }
}

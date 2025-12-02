import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/App%20Screens/chat_provider.dart';
import 'package:flutter_firebase_project/App%20Screens/chat_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _auth = FirebaseAuth.instance;
  User? loggedInUser;
  String searchQuery = '';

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

  void handleSearch(String query) {
    setState(() {
      searchQuery = query.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        elevation: 3,
        centerTitle: true,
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
          "Search",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
        ),
      ),
      body: Column(
        children: [
          // 🔹 Modern search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: TextField(
              onChanged: handleSearch,
              decoration: InputDecoration(
                hintText: "Search by name or email...",
                hintStyle: GoogleFonts.poppins(color: Colors.grey[500]),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF3876FD)),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color(0xFF3876FD),
                    width: 2,
                  ),
                ),
              ),
            ),
          ),

          // 🔹 Search Results
          Expanded(
            child: searchQuery.isEmpty
                ? Center(
                    child: Text(
                      "Type to search users or therapists...",
                      style: GoogleFonts.poppins(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    ),
                  )
                : FutureBuilder<List<Map<String, dynamic>>>(
                    future: _searchBothCollections(searchQuery),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return Center(
                          child: Text(
                            "No results found",
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        );
                      }

                      final results = snapshot.data!;
                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        itemCount: results.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final userData = results[index];
                          return UserTile(
                            userId: userData['uid'],
                            name: userData['name'] ?? "Unknown",
                            email: userData['email'] ?? "No email",
                            profileImage: userData['profileImage'],
                            isTherapist: userData['isTherapist'],
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// 🔹 Search both users and therapists
  Future<List<Map<String, dynamic>>> _searchBothCollections(
    String query,
  ) async {
    final usersQuery = await FirebaseFirestore.instance
        .collection('users')
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name', isLessThanOrEqualTo: query + '\uf8ff')
        .get();

    final therapistsQuery = await FirebaseFirestore.instance
        .collection('therapists')
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name', isLessThanOrEqualTo: query + '\uf8ff')
        .get();

    final users = usersQuery.docs.map((doc) {
      final data = doc.data();
      data['uid'] = doc.id;
      data['isTherapist'] = false;
      return data;
    }).toList();

    final therapists = therapistsQuery.docs.map((doc) {
      final data = doc.data();
      data['uid'] = doc.id;
      data['isTherapist'] = true;
      return data;
    }).toList();

    final results = [...users, ...therapists];
    results.removeWhere((u) => u['uid'] == loggedInUser?.uid);
    return results;
  }
}

class UserTile extends StatelessWidget {
  final String userId;
  final String name;
  final String email;
  final String? profileImage;
  final bool isTherapist;

  const UserTile({
    super.key,
    required this.userId,
    required this.name,
    required this.email,
    this.profileImage,
    required this.isTherapist,
  });

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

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
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundImage: profileImage != null
              ? AssetImage(profileImage!)
              : null,
          child: profileImage == null ? const Icon(Icons.person) : null,
        ),
        title: Text(
          name,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 17),
        ),
        subtitle: Text(
          isTherapist ? "Therapist • $email" : email,
          style: GoogleFonts.poppins(
            color: isTherapist ? Colors.blueAccent : Colors.grey[700],
            fontSize: 14,
          ),
        ),
        trailing: ElevatedButton(
          onPressed: () async {
            final chatProvider = Provider.of<ChatProvider>(
              context,
              listen: false,
            );
            final chatId =
                await chatProvider.getChatRoom(userId) ??
                await chatProvider.createChatRoom(userId);

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ChatScreen(
                  chatId: chatId,
                  receiverId: userId,
                  isTherapist: isTherapist,
                ),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF3876FD),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            "Message",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

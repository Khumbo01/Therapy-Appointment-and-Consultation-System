import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/App%20Screens/main_screen.dart';
import 'package:flutter_firebase_project/App%20Screens/welcome_screen.dart';
import 'package:flutter_firebase_project/App%20Screens/chat_provider.dart';
import 'package:flutter_firebase_project/App%20Screens/schedule_provider.dart';
import 'package:flutter_firebase_project/App%20Screens/messages_screen.dart';
import 'package:flutter_firebase_project/App%20Screens/search_screen.dart';
import 'package:flutter_firebase_project/App%20Screens/chat_screen.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyCmEYusa_Sn31ois3S176mLmKsgM0h_Jnc",
        authDomain: "flutter-project-a01a2.firebaseapp.com",
        projectId: "flutter-project-a01a2",
        storageBucket: "flutter-project-a01a2.firebasestorage.app",
        messagingSenderId: "813701095662",
        appId: "1:813701095662:web:7c0e812d5e90982a3fd3ff",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  // Force sign out every time the app starts (optional)
  await FirebaseAuth.instance.signOut();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => ScheduleProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        // 👇 Define routes here
        routes: {
          '/welcome': (context) => WelcomeScreen(),
          '/main': (context) => MainScreen2(),
          '/messages': (context) => const MessagesScreen(),
          '/search': (context) => const SearchScreen(),
          // For ChatScreen, we’ll use onGenerateRoute since it needs arguments
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/chat') {
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (context) => ChatScreen(
                chatId: args['chatId'] as String?,
                receiverId: args['receiverId'] as String,
              ),
            );
          }
          return null; // default
        },
        home: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasData) {
              return MainScreen2(); // user logged in
            } else {
              return WelcomeScreen(); // user not logged in
            }
          },
        ),
      ),
    );
  }
}

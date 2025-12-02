import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/App%20Services/jitsi_webview.dart';
import 'package:url_launcher/url_launcher.dart';

class JitsiService {
  final String baseUrl = "https://meet.jit.si";

  /// Generate a random room name
  String _generateRoomName() {
    return "Meeting-${Random().nextInt(1000000)}";
  }

  /// Join meeting with random room
  Future<void> joinGeneralMeeting(BuildContext context) async {
    final roomName = _generateRoomName();
    await joinMeeting(context, roomName);
  }

  /// Join a specific meeting
  Future<void> joinMeeting(BuildContext context, String roomName) async {
    final String url = "$baseUrl/$roomName";
    final Uri uri = Uri.parse(url);

    try {
      // First try to open in browser/app
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback to in-app WebView
        _openInWebView(context, url);
      }
    } catch (e) {
      // If error, fallback to WebView
      _openInWebView(context, url);
    }
  }

  void _openInWebView(BuildContext context, String url) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => JitsiWebView(roomUrl: url)),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class JitsiWebView extends StatefulWidget {
  final String roomUrl;
  const JitsiWebView({super.key, required this.roomUrl});

  @override
  State<JitsiWebView> createState() => _JitsiWebViewState();
}

class _JitsiWebViewState extends State<JitsiWebView> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.roomUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Vidoe Call",
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}

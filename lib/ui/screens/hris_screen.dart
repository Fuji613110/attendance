import 'dart:io';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class Trusmiverse extends StatefulWidget {
  final String url;
  final String token;
  const Trusmiverse({Key? key, required this.url, required this.token})
      : super(key: key);

  @override
  State<Trusmiverse> createState() => _TrusmiverseState();
}

class _TrusmiverseState extends State<Trusmiverse> {
  int loadingPercentage = 0;
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();

    // Buat controller
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            setState(() {
              loadingPercentage = 0;
            });
          },
          onProgress: (progress) {
            setState(() {
              loadingPercentage = progress;
            });
          },
          onPageFinished: (url) {
            setState(() {
              loadingPercentage = 100;
            });
          },
        ),
      )
      ..loadRequest(
        Uri.parse(widget.url),
        headers: {"Authorization": "Bearer ${widget.token}"},
      );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (loadingPercentage < 100)
              Container(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height,
                color: Colors.grey[100],
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: loadingPercentage / 100,
                      ),
                      const SizedBox(height: 15),
                      Text('$loadingPercentage%'),
                      const SizedBox(height: 10),
                      const Text('Loading, please wait...'),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

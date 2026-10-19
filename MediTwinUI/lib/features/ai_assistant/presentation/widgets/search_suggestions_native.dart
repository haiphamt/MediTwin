import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

class SearchSuggestions extends StatefulWidget {
  const SearchSuggestions({super.key, required this.html});
  final String html;

  @override
  State<SearchSuggestions> createState() => _SearchSuggestionsState();
}

class _SearchSuggestionsState extends State<SearchSuggestions> {
  WebViewController? _controller;

  @override
  void initState() {
    super.initState();
    if (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.disabled)
        ..setBackgroundColor(Colors.transparent)
        ..setNavigationDelegate(
          NavigationDelegate(
            onNavigationRequest: (request) {
              final uri = Uri.tryParse(request.url);
              if (uri?.scheme == 'https') {
                launchUrl(uri!, mode: LaunchMode.externalApplication);
              }
              return NavigationDecision.prevent;
            },
          ),
        )
        ..loadHtmlString(widget.html);
    }
  }

  @override
  void didUpdateWidget(SearchSuggestions oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.html != widget.html) _controller?.loadHtmlString(widget.html);
  }

  @override
  Widget build(BuildContext context) => _controller == null
      ? const Text(
          'Google Search suggestions are available on Android and Web.',
        )
      : SizedBox(
          height: 150,
          width: double.infinity,
          child: WebViewWidget(controller: _controller!),
        );
}

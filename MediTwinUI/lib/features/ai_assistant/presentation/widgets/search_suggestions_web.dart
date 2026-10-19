import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

class SearchSuggestions extends StatelessWidget {
  const SearchSuggestions({super.key, required this.html});
  final String html;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 150,
    width: double.infinity,
    child: HtmlElementView.fromTagName(
      tagName: 'iframe',
      onElementCreated: (element) {
        final frame = element as web.HTMLIFrameElement;
        frame.title = 'Google Search suggestions';
        frame.setAttribute(
          'sandbox',
          'allow-popups allow-popups-to-escape-sandbox',
        );
        frame.style.border = '0';
        frame.style.width = '100%';
        frame.style.height = '100%';
        frame.setAttribute('srcdoc', html);
      },
    ),
  );
}

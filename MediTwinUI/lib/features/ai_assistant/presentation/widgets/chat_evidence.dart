import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/models/chatbot_models.dart';
import 'search_suggestions.dart';

Future<void> openChatSource(BuildContext context, ChatSource source) async {
  final isEn = Localizations.localeOf(context).languageCode == 'en';
  final uri = Uri.tryParse(source.url ?? '');
  if (uri == null || uri.scheme != 'https') {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(source.title),
        content: SingleChildScrollView(child: SelectableText(source.excerpt)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isEn ? 'Close' : 'Đóng'),
          ),
        ],
      ),
    );
    return;
  }
  bool opened;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: SelectableText(
          isEn ? 'Could not open source: $uri' : 'Không thể mở nguồn: $uri',
        ),
      ),
    );
  }
}

class CitedReply extends StatelessWidget {
  const CitedReply({super.key, required this.text, required this.sources});
  final String text;
  final List<ChatSource> sources;

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    var offset = 0;
    for (final match in RegExp(r'\[(\d+)\]|\*\*(.+?)\*\*').allMatches(text)) {
      spans.add(TextSpan(text: text.substring(offset, match.start)));
      final source = sources
          .where((source) => source.id.toString() == match[1])
          .firstOrNull;
      if (source != null) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(32, 32),
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () => openChatSource(context, source),
              child: Text('[${source.id}]', semanticsLabel: source.title),
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: match[2] ?? match[0],
            style: match[2] == null
                ? null
                : const TextStyle(fontWeight: FontWeight.bold),
          ),
        );
      }
      offset = match.end;
    }
    spans.add(TextSpan(text: text.substring(offset)));
    return Text.rich(
      TextSpan(children: spans),
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
    );
  }
}

class ChatEvidence extends StatelessWidget {
  const ChatEvidence({
    super.key,
    required this.sources,
    required this.choices,
    this.status,
    this.searchSuggestionsHtml,
    this.imageReading,
    required this.onChoose,
  });
  final List<ChatSource> sources;
  final List<DrugChoice> choices;
  final String? status;
  final String? searchSuggestionsHtml;
  final String? imageReading;
  final ValueChanged<DrugChoice> onChoose;

  @override
  Widget build(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final labels = isEn
        ? {
            'answered': 'Answered',
            'partial': 'Partially supported',
            'insufficient_evidence': 'Insufficient evidence',
            'needs_confirmation': 'Confirmation needed',
            'unavailable': 'Lookup unavailable',
          }
        : {
            'answered': 'Đã trả lời',
            'partial': 'Có bằng chứng một phần',
            'insufficient_evidence': 'Chưa đủ bằng chứng',
            'needs_confirmation': 'Cần xác nhận',
            'unavailable': 'Tra cứu chưa khả dụng',
          };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (imageReading?.isNotEmpty == true)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: SelectableText(
              '${isEn ? 'Read from the image; compare with the original, not a verified prescription' : 'Nội dung đọc từ ảnh; hãy đối chiếu ảnh gốc, chưa phải đơn thuốc đã xác minh'}:\n$imageReading',
            ),
          ),
        if (status != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              labels[status] ?? '',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        for (final choice in choices)
          OutlinedButton(
            onPressed: () => onChoose(choice),
            child: Text(
              [
                    choice.name,
                    choice.strength,
                    choice.dosageForm,
                    choice.registrationNumber,
                  ]
                  .whereType<String>()
                  .where((value) => value.isNotEmpty)
                  .join(' · '),
            ),
          ),
        if (sources.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              isEn ? 'Sources' : 'Nguồn tham khảo',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        for (final source in sources)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(vertical: 4),
              ),
              onPressed: () => openChatSource(context, source),
              child: Text(
                '[${source.id}] ${source.title}'
                '${source.page == null ? '' : ' · ${isEn ? 'Page' : 'Trang'} ${source.page}'}'
                ' · ${source.kind == 'database'
                    ? 'Database'
                    : source.kind == 'web'
                    ? 'Web'
                    : isEn
                    ? 'Shared prescription'
                    : 'Đơn đã chia sẻ'}',
              ),
            ),
          ),
        if (searchSuggestionsHtml?.isNotEmpty == true)
          SearchSuggestions(html: searchSuggestionsHtml!),
      ],
    );
  }
}

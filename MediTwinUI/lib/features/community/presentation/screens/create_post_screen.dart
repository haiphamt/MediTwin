import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../providers/community_provider.dart';
import '../widgets/community_widgets.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});
  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _content = TextEditingController();
  String? _topicId;
  bool _submitting = false;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate() || _submitting) return;
    setState(() => _submitting = true);
    try {
      final post = await ref
          .read(communityRepositoryProvider)
          .createPost(
            title: _title.text.trim(),
            content: _content.text.trim(),
            topicId: _topicId!,
          );
      ref.invalidate(communityPostsProvider);
      if (mounted) {
        context.pushReplacement('/post-detail/${post.id}');
      }
    } catch (error) {
      if (mounted) showCommunityError(context, error.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.communityCreatePostTitle)),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l.communityPublicReminder,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              ref
                  .watch(communityTopicsProvider)
                  .when(
                    loading: () => const LinearProgressIndicator(),
                    error: (_, _) => TextButton.icon(
                      onPressed: () => ref.invalidate(communityTopicsProvider),
                      icon: const Icon(Icons.refresh),
                      label: Text(l.communityTopicsRetry),
                    ),
                    data: (topics) => topics.isEmpty
                        ? const Text(
                            'Chưa có chuyên mục. Quản trị viên cần tạo chuyên mục trước khi bạn có thể đăng bài.',
                          )
                        : DropdownButtonFormField<String>(
                            initialValue: _topicId,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: l.communitySelectCategory,
                            ),
                            items: topics
                                .map(
                                  (topic) => DropdownMenuItem(
                                    value: topic.id,
                                    child: Text(
                                      topic.name,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: _submitting
                                ? null
                                : (value) => setState(() => _topicId = value),
                            validator: (value) =>
                                value == null ? l.communityTopicRequired : null,
                          ),
                  ),
              const SizedBox(height: 20),
              TextFormField(
                key: const ValueKey('community-post-title'),
                controller: _title,
                enabled: !_submitting,
                maxLength: 200,
                minLines: 1,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l.communityPostTitleLabel,
                  alignLabelWithHint: true,
                ),
                validator: (value) => (value?.trim().length ?? 0) < 5
                    ? l.communityTitleRequired
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('community-post-content'),
                controller: _content,
                enabled: !_submitting,
                maxLength: 10000,
                minLines: 7,
                maxLines: 16,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l.communityPostContentLabel,
                  alignLabelWithHint: true,
                ),
                validator: (value) => (value?.trim().length ?? 0) < 10
                    ? l.communityContentRequired
                    : null,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed:
                    _submitting ||
                        !(ref
                                .watch(communityTopicsProvider)
                                .value
                                ?.isNotEmpty ??
                            false)
                    ? null
                    : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_outlined),
                label: Text(
                  _submitting ? l.communityPublishing : l.communityCreatePost,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../providers/community_provider.dart';
import '../widgets/community_widgets.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  const PostDetailScreen({super.key, required this.postId});
  final String postId;
  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  final _comment = TextEditingController();
  bool _sending = false;
  bool _liking = false;
  bool _deleting = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(communityPostProvider(widget.postId));
    await ref.read(communityPostProvider(widget.postId).future);
  }

  void _invalidate() {
    ref.invalidate(communityPostProvider(widget.postId));
    ref.invalidate(communityPostsProvider);
  }

  Future<void> _sendComment() async {
    final text = _comment.text.trim();
    if (text.isEmpty || text.length > 5000 || _sending) return;
    setState(() => _sending = true);
    try {
      await ref
          .read(communityRepositoryProvider)
          .addComment(widget.postId, text);
      _invalidate();
      if (mounted) _comment.clear();
    } catch (error) {
      if (mounted) showCommunityError(context, error.toString());
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _like() async {
    setState(() => _liking = true);
    try {
      await ref.read(communityRepositoryProvider).toggleLike(widget.postId);
      _invalidate();
    } catch (error) {
      if (mounted) showCommunityError(context, error.toString());
    } finally {
      if (mounted) setState(() => _liking = false);
    }
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.communityDeletePost),
        content: Text(l.communityDeletePostConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _deleting = true);
    try {
      await ref.read(communityRepositoryProvider).deletePost(widget.postId);
      ref.invalidate(communityPostsProvider);
      if (mounted) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/community');
        }
      }
    } catch (error) {
      if (mounted) showCommunityError(context, error.toString());
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Future<void> _report() async {
    final l = AppLocalizations.of(context)!;
    final sent = await showDialog<bool>(
      context: context,
      builder: (_) => _ReportPostDialog(
        onSubmit: (reason) => ref
            .read(communityRepositoryProvider)
            .reportPost(widget.postId, reason),
      ),
    );
    if (sent == true && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.communityReportThanks)));
    }
  }

  Future<void> _edit({
    required String id,
    required String content,
    String? title,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _EditContentDialog(
        title: title,
        content: content,
        onSubmit: (nextTitle, nextContent) async {
          final repository = ref.read(communityRepositoryProvider);
          if (title != null) {
            await repository.editPost(
              id,
              title: nextTitle,
              content: nextContent,
            );
          } else {
            await repository.editComment(id, nextContent);
          }
        },
      ),
    );
    if (saved == true) _invalidate();
  }

  Future<void> _commentAction(String id, String action, String content) async {
    if (action == 'edit') {
      await _edit(id: id, content: content);
      return;
    }
    if (action == 'report') {
      final sent = await showDialog<bool>(
        context: context,
        builder: (_) => _ReportPostDialog(
          title: 'Báo cáo bình luận',
          onSubmit: (reason) =>
              ref.read(communityRepositoryProvider).reportComment(id, reason),
        ),
      );
      if (sent == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.communityReportThanks),
          ),
        );
      }
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa bình luận?'),
        content: const Text('Bình luận sẽ bị xóa khỏi bài viết.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(communityRepositoryProvider).deleteComment(id);
      _invalidate();
    } catch (error) {
      if (mounted) showCommunityError(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.communityPostDetail)),
      body: ref
          .watch(communityPostProvider(widget.postId))
          .when(
            loading: () => const CommunityStatusView(loading: true),
            error: (_, _) => CommunityStatusView(
              message: l.communityPostUnavailable,
              detail: l.communityLoadError,
              onRetry: _refresh,
            ),
            data: (post) => Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      children: [
                        CommunityAuthor(
                          name: post.authorName,
                          subtitle: post.time,
                          verified: post.isVerifiedDoctor,
                          trailing: PopupMenuButton<String>(
                            tooltip: l.communityPostOptions,
                            enabled: !_deleting,
                            onSelected: (value) {
                              if (value == 'edit') {
                                _edit(
                                  id: post.id,
                                  title: post.title,
                                  content: post.content,
                                );
                              } else if (value == 'delete') {
                                _delete();
                              } else {
                                _report();
                              }
                            },
                            itemBuilder: (_) => [
                              if (post.authorId ==
                                  ref.read(currentCommunityUserIdProvider))
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Sửa bài viết'),
                                ),
                              if (post.canDelete ||
                                  post.authorId ==
                                      ref.read(currentCommunityUserIdProvider))
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text(l.communityDeletePost),
                                ),
                              PopupMenuItem(
                                value: 'report',
                                child: Text(l.communityReportPost),
                              ),
                            ],
                          ),
                        ),
                        if (_deleting) const LinearProgressIndicator(),
                        if (post.tag.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Text(
                              post.tag,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                            ),
                          ),
                        const SizedBox(height: 12),
                        Text(
                          post.title,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 16),
                        SelectableText(
                          post.content,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyLarge?.copyWith(height: 1.5),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 16,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            TextButton.icon(
                              onPressed: _liking ? null : _like,
                              icon: _liking
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(
                                      post.isLiked
                                          ? Icons.thumb_up_rounded
                                          : Icons.thumb_up_outlined,
                                    ),
                              label: Text('${post.likes} ${l.communityLike}'),
                            ),
                            Text('${post.commentCount} ${l.communityComments}'),
                          ],
                        ),
                        const Divider(height: 32),
                        Text(
                          l.communityComments,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 16),
                        if (post.comments.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(l.communityNoComments),
                          ),
                        for (final comment in post.comments)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CommunityAuthor(
                                  name: comment.authorName,
                                  subtitle: comment.time,
                                  verified: comment.isVerifiedDoctor,
                                  trailing: PopupMenuButton<String>(
                                    tooltip: 'Tùy chọn bình luận',
                                    onSelected: (action) => _commentAction(
                                      comment.id,
                                      action,
                                      comment.content,
                                    ),
                                    itemBuilder: (_) => [
                                      if (comment.authorId ==
                                          ref.read(
                                            currentCommunityUserIdProvider,
                                          )) ...[
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Text('Sửa bình luận'),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Text('Xóa bình luận'),
                                        ),
                                      ],
                                      const PopupMenuItem(
                                        value: 'report',
                                        child: Text('Báo cáo bình luận'),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SelectableText(comment.content),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                _composer(l),
              ],
            ),
          ),
    );
  }

  Widget _composer(AppLocalizations l) => Material(
    color: Theme.of(context).colorScheme.surface,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('community-comment-input'),
                controller: _comment,
                enabled: !_sending,
                minLines: 1,
                maxLines: 4,
                maxLength: 5000,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: l.communityWriteComment,
                  hintStyle: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  counterText: '',
                ),
              ),
            ),
            IconButton(
              tooltip: l.send,
              onPressed:
                  _sending ||
                      _comment.text.trim().isEmpty ||
                      _comment.text.trim().length > 5000
                  ? null
                  : _sendComment,
              icon: _sending
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ReportPostDialog extends StatefulWidget {
  const _ReportPostDialog({required this.onSubmit, this.title});
  final String? title;
  final Future<void> Function(String reason) onSubmit;
  @override
  State<_ReportPostDialog> createState() => _ReportPostDialogState();
}

class _ReportPostDialogState extends State<_ReportPostDialog> {
  final _controller = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _sending = false;
  String? _error;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.onSubmit(_controller.text.trim());
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = error.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return PopScope(
      canPop: !_sending,
      child: AlertDialog(
        title: Text(widget.title ?? l.communityReportPost),
        content: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _controller,
                  enabled: !_sending,
                  autofocus: true,
                  minLines: 3,
                  maxLines: 5,
                  maxLength: 1000,
                  decoration: InputDecoration(
                    labelText: l.communityReportReason,
                  ),
                  validator: (value) => (value?.trim().length ?? 0) < 5
                      ? l.communityReportReasonRequired
                      : null,
                ),
                if (_error != null)
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _sending ? null : () => Navigator.pop(context),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: _sending ? null : _submit,
            child: _sending
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l.send),
          ),
        ],
      ),
    );
  }
}

class _EditContentDialog extends StatefulWidget {
  const _EditContentDialog({
    this.title,
    required this.content,
    required this.onSubmit,
  });
  final String? title;
  final String content;
  final Future<void> Function(String, String) onSubmit;
  @override
  State<_EditContentDialog> createState() => _EditContentDialogState();
}

class _EditContentDialogState extends State<_EditContentDialog> {
  late final _title = TextEditingController(text: widget.title);
  late final _content = TextEditingController(text: widget.content);
  final _form = GlobalKey<FormState>();
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSubmit(_title.text.trim(), _content.text.trim());
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: AlertDialog(
      title: Text(widget.title == null ? 'Sửa bình luận' : 'Sửa bài viết'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.title != null)
                  TextFormField(
                    controller: _title,
                    enabled: !_busy,
                    maxLength: 200,
                    decoration: const InputDecoration(labelText: 'Tiêu đề'),
                    validator: (value) => (value?.trim().length ?? 0) < 5
                        ? 'Nhập tiêu đề từ 5 ký tự.'
                        : null,
                  ),
                TextFormField(
                  controller: _content,
                  enabled: !_busy,
                  minLines: 4,
                  maxLines: 12,
                  maxLength: widget.title == null ? 5000 : 10000,
                  decoration: const InputDecoration(labelText: 'Nội dung'),
                  validator: (value) =>
                      (value?.trim().isEmpty ?? true) ? 'Nhập nội dung.' : null,
                ),
                if (_error != null)
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(_busy ? 'Đang lưu…' : 'Lưu thay đổi'),
        ),
      ],
    ),
  );
}

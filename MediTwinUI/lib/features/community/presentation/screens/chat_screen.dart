import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/models/community_models.dart';
import '../providers/community_provider.dart';
import '../widgets/community_widgets.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({
    super.key,
    this.conversationId,
    this.doctorId,
    this.title = '',
    this.isGroup = false,
  });
  final String? conversationId;
  final String? doctorId;
  final String title;
  final bool isGroup;
  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _message = TextEditingController();
  final _scroll = ScrollController();
  String? _conversationId;
  bool _resolving = true;
  bool _sending = false;
  bool _responding = false;
  bool _resolveFailed = false;
  String? _lastReadMessageId;
  bool _markingRead = false;
  final _history = <String, CommunityMessage>{};
  bool _historyInitialized = false;
  bool _historyEnd = false;
  bool _loadingOlder = false;

  Future<void> _loadOlder() async {
    if (_loadingOlder || _history.isEmpty) return;
    final before = _history.values
        .map((message) => message.createdAt)
        .reduce((a, b) => a.isBefore(b) ? a : b);
    final previousExtent = _scroll.hasClients
        ? _scroll.position.maxScrollExtent
        : 0.0;
    final previousOffset = _scroll.hasClients ? _scroll.offset : 0.0;
    setState(() => _loadingOlder = true);
    try {
      final older = await ref
          .read(communityRepositoryProvider)
          .getMessages(_conversationId!, before: before);
      if (!mounted) return;
      setState(() {
        for (final message in older) {
          _history[message.id] = message;
        }
        _historyEnd = older.length < 100;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.jumpTo(
            (previousOffset + _scroll.position.maxScrollExtent - previousExtent)
                .clamp(0.0, _scroll.position.maxScrollExtent),
          );
        }
      });
    } catch (error) {
      if (mounted) showCommunityError(context, error.toString());
    } finally {
      if (mounted) setState(() => _loadingOlder = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _conversationId = widget.conversationId;
    if (_conversationId != null) {
      _resolving = false;
    } else {
      Future.microtask(_resolveConversation);
    }
  }

  Future<void> _resolveConversation() async {
    if (mounted) {
      setState(() {
        _resolving = true;
        _resolveFailed = false;
      });
    }
    try {
      if (widget.doctorId == null || widget.isGroup) {
        throw StateError('Missing private conversation');
      }
      final conversation = await ref
          .read(communityRepositoryProvider)
          .startConversation(widget.doctorId!);
      if (mounted) setState(() => _conversationId = conversation.id);
      ref.invalidate(communityConversationsProvider);
    } catch (_) {
      if (mounted) setState(() => _resolveFailed = true);
    } finally {
      if (mounted) setState(() => _resolving = false);
    }
  }

  @override
  void dispose() {
    _message.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final id = _conversationId!;
    ref.invalidate(communityConversationProvider(id));
    ref.invalidate(communityMessagesProvider(id));
    await ref.read(communityMessagesProvider(id).future);
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _markRead(List<CommunityMessage> messages) async {
    final userId = ref.read(currentCommunityUserIdProvider);
    final unread = messages.where(
      (message) => message.senderId != userId && !message.isRead,
    );
    if (unread.isEmpty ||
        _markingRead ||
        _lastReadMessageId == unread.last.id) {
      return;
    }
    _markingRead = true;
    try {
      await ref.read(communityRepositoryProvider).markRead(_conversationId!);
      _lastReadMessageId = unread.last.id;
      ref.invalidate(communityConversationsProvider);
    } catch (_) {
      // Keep the unread count until a later refresh can persist the receipt.
    } finally {
      _markingRead = false;
    }
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (_sending || text.isEmpty || text.length > 5000) return;
    setState(() => _sending = true);
    try {
      await ref
          .read(communityRepositoryProvider)
          .sendMessage(_conversationId!, text);
      if (!mounted) return;
      _message.clear();
      ref.invalidate(communityMessagesProvider(_conversationId!));
      ref.invalidate(communityConversationsProvider);
      _scrollToLatest();
    } catch (error) {
      if (mounted) showCommunityError(context, error.toString());
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _respond(bool accept) async {
    setState(() => _responding = true);
    try {
      await ref
          .read(communityRepositoryProvider)
          .respondToConversation(_conversationId!, accept);
      ref.invalidate(communityConversationProvider(_conversationId!));
      ref.invalidate(communityMessagesProvider(_conversationId!));
      ref.invalidate(communityConversationsProvider);
      if (!accept && mounted) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/community');
        }
      }
    } catch (error) {
      if (mounted) showCommunityError(context, error.toString());
    } finally {
      if (mounted) setState(() => _responding = false);
    }
  }

  Future<void> _shareAttachment() async {
    final l = AppLocalizations.of(context)!;
    final record = await showModalBottomSheet<CommunityAttachment>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _AttachmentPicker(),
    );
    if (record == null || !mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(record.title),
        content: Text(l.communityShareConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.communitySendRecord),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _sending = true);
    try {
      await ref
          .read(communityRepositoryProvider)
          .sendMessage(
            _conversationId!,
            '',
            attachmentType: record.type,
            attachmentId: record.id,
          );
      ref.invalidate(communityMessagesProvider(_conversationId!));
      ref.invalidate(communityConversationsProvider);
      _scrollToLatest();
    } catch (error) {
      if (mounted) showCommunityError(context, error.toString());
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (_resolving || _resolveFailed || _conversationId == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.title.isEmpty ? l.communityMessagesTab : widget.title,
          ),
        ),
        body: _resolving
            ? const CommunityStatusView(loading: true)
            : CommunityStatusView(
                message: l.communityLoadError,
                onRetry: _resolveConversation,
              ),
      );
    }
    final id = _conversationId!;
    ref.listen(communityMessagesProvider(id), (previous, next) {
      final messages = next.value;
      final previousMessages = previous?.value;
      final previousLastId =
          previousMessages == null || previousMessages.isEmpty
          ? null
          : previousMessages.last.id;
      if (messages != null &&
          messages.isNotEmpty &&
          previousLastId != messages.last.id &&
          (!_scroll.hasClients || _scroll.position.extentAfter < 80)) {
        _scrollToLatest();
      }
      if (messages != null) {
        if (!_historyInitialized) {
          _historyInitialized = true;
          _historyEnd = messages.length < 100;
        }
        for (final message in messages) {
          _history[message.id] = message;
        }
        _markRead(messages);
      }
    });
    return Scaffold(
      appBar: AppBar(
        title: ref
            .watch(communityConversationProvider(id))
            .when(
              data: (conversation) => Text(conversation.doctorName),
              error: (_, _) => Text(l.communityMessagesTab),
              loading: () => Text(l.communityMessagesTab),
            ),
      ),
      body: ref
          .watch(communityConversationProvider(id))
          .when(
            loading: () => const CommunityStatusView(loading: true),
            error: (_, _) => CommunityStatusView(
              message: l.communityLoadError,
              onRetry: _refresh,
            ),
            data: (conversation) => SafeArea(
              top: false,
              child: Column(
                children: [
                  if (conversation.status == 'pending')
                    _pending(conversation, l),
                  if (conversation.status == 'rejected' ||
                      conversation.status == 'closed')
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(l.communityConversationClosed),
                    ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _refresh,
                      child: _messages(id, l),
                    ),
                  ),
                  if (conversation.status == 'active') _composer(l),
                ],
              ),
            ),
          ),
    );
  }

  Widget _pending(CommunityConversation conversation, AppLocalizations l) =>
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              conversation.requestedByDoctor
                  ? l.communityIncomingRequest
                  : l.communityWaitingForDoctor,
            ),
            if (conversation.requestedByDoctor) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: _responding ? null : () => _respond(true),
                    child: _responding
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l.communityAcceptRequest),
                  ),
                  OutlinedButton(
                    onPressed: _responding ? null : () => _respond(false),
                    child: Text(l.communityRejectRequest),
                  ),
                ],
              ),
            ],
          ],
        ),
      );

  Widget _messages(String id, AppLocalizations l) => ref
      .watch(communityMessagesProvider(id))
      .when(
        loading: () => const CommunityStatusView(loading: true),
        error: (_, _) => CommunityStatusView(
          message: l.communityLoadError,
          onRetry: _refresh,
        ),
        data: (latestMessages) {
          final messagesById = {
            ..._history,
            for (final message in latestMessages) message.id: message,
          };
          final messages = messagesById.values.toList()
            ..sort((a, b) {
              final order = a.createdAt.compareTo(b.createdAt);
              return order == 0 ? a.id.compareTo(b.id) : order;
            });
          if (messages.isEmpty) {
            return CommunityStatusView(
              icon: Icons.chat_bubble_outline_rounded,
              message: l.communityNoMessages,
              detail: l.communityMessagePrivacy,
            );
          }
          final currentUser = ref.watch(currentCommunityUserIdProvider);
          return ListView.builder(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: messages.length + (_historyEnd ? 0 : 1),
            itemBuilder: (context, index) {
              if (!_historyEnd && index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: OutlinedButton(
                    onPressed: _loadingOlder ? null : _loadOlder,
                    child: _loadingOlder
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l.communityOlderMessages),
                  ),
                );
              }
              final message = messages[index - (_historyEnd ? 0 : 1)];
              final isMe = message.senderId == currentUser;
              final scheme = Theme.of(context).colorScheme;
              return Align(
                alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: .9,
                  child: Align(
                    alignment: isMe
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isMe
                            ? scheme.primary.withValues(alpha: .12)
                            : scheme.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isMe)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                message.senderName,
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ),
                          if (message.attachmentType != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _attachmentCard(message, l),
                            ),
                          if (message.content.isNotEmpty)
                            SelectableText(
                              message.content,
                              style: TextStyle(color: scheme.onSurface),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat(
                              'HH:mm · dd/MM',
                            ).format(message.createdAt.toLocal()),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );

  Widget _attachmentCard(CommunityMessage message, AppLocalizations l) {
    final snapshot = message.attachmentSnapshot ?? const <String, dynamic>{};
    final items = snapshot['items'] as List? ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.medication_outlined),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                snapshot['title'] as String? ?? l.communityPrescriptionShared,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        if (snapshot['prescriber_name'] != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(snapshot['prescriber_name'].toString()),
          ),
        if (snapshot['prescribed_on'] != null)
          Text(snapshot['prescribed_on'].toString()),
        if (snapshot['diagnosis'] != null)
          Text(snapshot['diagnosis'].toString()),
        for (final item in items.whereType<Map>())
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item['name'] ?? ''} ${item['strength'] ?? ''}'.trim(),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${item['dose_amount'] ?? ''} ${item['dose_unit'] ?? ''}'
                      .trim(),
                ),
                if (item['instructions'] != null)
                  Text(item['instructions'].toString()),
              ],
            ),
          ),
      ],
    );
  }

  Widget _composer(AppLocalizations l) => Material(
    color: Theme.of(context).colorScheme.surface,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          IconButton(
            tooltip: l.communityShareRecord,
            onPressed: _sending ? null : _shareAttachment,
            icon: const Icon(Icons.attach_file_rounded),
          ),
          Expanded(
            child: TextField(
              key: const ValueKey('community-message-input'),
              controller: _message,
              enabled: !_sending,
              minLines: 1,
              maxLines: 4,
              maxLength: 5000,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l.communityWriteMessage,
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
                    _message.text.trim().isEmpty ||
                    _message.text.trim().length > 5000
                ? null
                : _send,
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
  );
}

class _AttachmentPicker extends ConsumerWidget {
  const _AttachmentPicker();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.communityShareRecord,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(l.communityOwnedRecordsOnly),
                ],
              ),
            ),
            Expanded(
              child: ref
                  .watch(communityAttachmentsProvider)
                  .when(
                    loading: () => const CommunityStatusView(loading: true),
                    error: (_, _) => CommunityStatusView(
                      message: l.communityLoadError,
                      onRetry: () async {
                        ref.invalidate(communityAttachmentsProvider);
                        await ref.read(communityAttachmentsProvider.future);
                      },
                    ),
                    data: (records) => records.isEmpty
                        ? CommunityStatusView(
                            icon: Icons.folder_outlined,
                            message: l.communityNoShareableRecords,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            itemCount: records.length,
                            separatorBuilder: (_, _) => const Divider(),
                            itemBuilder: (_, index) => ListTile(
                              leading: const Icon(Icons.medication_outlined),
                              title: Text(records[index].title),
                              subtitle: Text(records[index].subtitle),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () =>
                                  Navigator.pop(context, records[index]),
                            ),
                          ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

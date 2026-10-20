import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/models/community_models.dart';
import '../providers/community_provider.dart';
import '../widgets/community_widgets.dart';

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});
  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  final _search = TextEditingController();
  String _query = '';
  String? _topicId;
  bool _unreadOnly = false;
  bool _showDoctors = false;
  int _section = 0;
  bool _mine = false;
  String? _startingDoctor;
  Timer? _searchDebounce;
  bool _loadingMore = false;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadPosts() => ref
      .read(communityPostsProvider.notifier)
      .loadPosts(
        query: _query,
        topicId: _topicId,
        filter: _mine ? 'mine' : 'all',
      );

  void _searchChanged(String value) {
    setState(() => _query = value.trim().toLowerCase());
    _searchDebounce?.cancel();
    if (_section == 0) {
      _searchDebounce = Timer(const Duration(milliseconds: 300), _loadPosts);
    }
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    try {
      await ref.read(communityPostsProvider.notifier).loadMore();
    } catch (error) {
      if (mounted) showCommunityError(context, error.toString());
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _refresh() async {
    if (_section == 0) {
      ref.invalidate(communityTopicsProvider);
      await _loadPosts();
    } else if (_showDoctors) {
      ref.invalidate(communityDoctorsProvider);
      await ref.read(communityDoctorsProvider.future);
    } else {
      ref.invalidate(communityConversationsProvider);
      await ref.read(communityConversationsProvider.future);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.navCommunity),
        actions: [
          IconButton(
            tooltip: 'Tài khoản',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: _sectionTabs(l),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: TextField(
                      controller: _search,
                      onChanged: _searchChanged,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintStyle: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        hintText: _section == 0
                            ? l.communitySearchPosts
                            : l.communitySearchPlaceholder,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: l.communityClearSearch,
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _search.clear();
                                  _searchChanged('');
                                },
                              ),
                      ),
                    ),
                  ),
                  if (_section == 0) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FilterChip(
                          label: const Text('Bài viết của tôi'),
                          selected: _mine,
                          onSelected: (value) {
                            setState(() => _mine = value);
                            _loadPosts();
                          },
                        ),
                      ),
                    ),
                    _topicFilters(l),
                  ] else
                    _messageFilters(l),
                ],
              ),
            ),
          ],
          body: RefreshIndicator(
            onRefresh: _refresh,
            child: _section == 0
                ? _posts(l)
                : _showDoctors
                ? _doctors(l)
                : _conversations(l),
          ),
        ),
      ),
      floatingActionButton: _section == 0
          ? FloatingActionButton(
              tooltip: l.communityCreatePostTitle,
              onPressed: () => context.push('/community/create-post'),
              child: const Icon(Icons.edit_outlined),
            )
          : null,
    );
  }

  Widget _sectionTabs(AppLocalizations l) {
    final posts = _sectionButton(
      0,
      l.communityPostsTab,
      Icons.article_outlined,
    );
    final messages = _sectionButton(
      1,
      l.communityMessagesTab,
      Icons.chat_bubble_outline_rounded,
    );
    if (MediaQuery.sizeOf(context).width < 400 &&
        MediaQuery.textScalerOf(context).scale(16) > 24) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [posts, const SizedBox(height: 8), messages],
      );
    }
    return Row(
      children: [
        Expanded(child: posts),
        const SizedBox(width: 8),
        Expanded(child: messages),
      ],
    );
  }

  Widget _sectionButton(int index, String label, IconData icon) {
    final selected = index == _section;
    return TextButton(
      onPressed: () {
        _searchDebounce?.cancel();
        setState(() {
          _section = index;
          _query = '';
          _search.clear();
        });
        if (index == 0) _loadPosts();
      },
      style: TextButton.styleFrom(
        backgroundColor: selected
            ? Theme.of(context).colorScheme.primary.withValues(alpha: .12)
            : Theme.of(context).colorScheme.surface,
        foregroundColor: selected
            ? Theme.of(context).colorScheme.onSurface
            : Theme.of(context).colorScheme.onSurfaceVariant,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [Icon(icon, size: 20), Text(label)],
      ),
    );
  }

  Widget _topicFilters(AppLocalizations l) => ref
      .watch(communityTopicsProvider)
      .when(
        loading: () => const LinearProgressIndicator(),
        error: (_, _) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextButton.icon(
            onPressed: () => ref.invalidate(communityTopicsProvider),
            icon: const Icon(Icons.refresh),
            label: Text(l.communityTopicsRetry),
          ),
        ),
        data: (topics) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: [
              ChoiceChip(
                label: Text(l.communityFilterAll),
                selected: _topicId == null,
                onSelected: (_) {
                  setState(() => _topicId = null);
                  _loadPosts();
                },
              ),
              for (final topic in topics) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(topic.name),
                  selected: _topicId == topic.id,
                  onSelected: (_) {
                    setState(() => _topicId = topic.id);
                    _loadPosts();
                  },
                ),
              ],
            ],
          ),
        ),
      );

  Widget _messageFilters(AppLocalizations l) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        ChoiceChip(
          label: Text(l.communityMessagesTab),
          selected: !_showDoctors,
          onSelected: (_) => setState(() => _showDoctors = false),
        ),
        ChoiceChip(
          label: Text(l.communityExploreDoctors),
          selected: _showDoctors,
          onSelected: (_) => setState(() => _showDoctors = true),
        ),
        if (!_showDoctors)
          FilterChip(
            label: Text(l.communityFilterUnread),
            selected: _unreadOnly,
            onSelected: (value) => setState(() => _unreadOnly = value),
          ),
      ],
    ),
  );

  Widget _posts(AppLocalizations l) => ref
      .watch(communityPostsProvider)
      .when(
        loading: () => const CommunityStatusView(loading: true),
        error: (_, _) => CommunityStatusView(
          message: l.communityLoadError,
          onRetry: _refresh,
        ),
        data: (allPosts) {
          final posts = allPosts;
          if (posts.isEmpty) {
            return CommunityStatusView(
              icon: Icons.forum_outlined,
              message: _query.isNotEmpty
                  ? l.communityNoSearchResults
                  : l.communityNoPosts,
              detail: _query.isNotEmpty
                  ? l.communityTryAnotherSearch
                  : l.communityBeFirstPost,
            );
          }
          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount:
                posts.length +
                (ref.read(communityPostsProvider.notifier).hasMore ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) => index == posts.length
                ? OutlinedButton(
                    onPressed: _loadingMore ? null : _loadMore,
                    child: _loadingMore
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l.communityLoadMore),
                  )
                : CommunityPostCard(
                    post: posts[index],
                    onTap: () =>
                        context.push('/post-detail/${posts[index].id}'),
                  ),
          );
        },
      );

  Widget _conversations(AppLocalizations l) => ref
      .watch(communityConversationsProvider)
      .when(
        loading: () => const CommunityStatusView(loading: true),
        error: (_, _) => CommunityStatusView(
          message: l.communityLoadError,
          onRetry: _refresh,
        ),
        data: (all) {
          final conversations = all
              .where(
                (item) =>
                    (!_unreadOnly || item.unreadCount > 0) &&
                    '${item.doctorName} ${item.doctorSpecialty} ${item.lastMessage}'
                        .toLowerCase()
                        .contains(_query),
              )
              .toList();
          if (conversations.isEmpty) {
            return CommunityStatusView(
              icon: Icons.chat_bubble_outline_rounded,
              message: _query.isNotEmpty || _unreadOnly
                  ? l.communityNoSearchResults
                  : l.communityNoConversations,
              detail: l.communityInboxEmptyDescription,
              actionLabel: l.communityExploreDoctors,
              onAction: () => setState(() => _showDoctors = true),
            );
          }
          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: conversations.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, index) {
              final conversation = conversations[index];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 0,
                  vertical: 10,
                ),
                leading: const CircleAvatar(
                  child: Icon(Icons.medical_services_outlined),
                ),
                title: Text(
                  conversation.doctorName,
                  style: TextStyle(
                    fontWeight: conversation.unreadCount > 0
                        ? FontWeight.w700
                        : FontWeight.w600,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    conversation.status == 'pending'
                        ? l.communityPendingRequest
                        : conversation.lastMessage.isEmpty
                        ? conversation.doctorSpecialty
                        : conversation.lastMessage,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                trailing: conversation.unreadCount > 0
                    ? Badge(label: Text('${conversation.unreadCount}'))
                    : const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/chat/${conversation.id}'),
              );
            },
          );
        },
      );

  Widget _doctors(AppLocalizations l) => ref
      .watch(communityDoctorsProvider)
      .when(
        loading: () => const CommunityStatusView(loading: true),
        error: (_, _) => CommunityStatusView(
          message: l.communityLoadError,
          onRetry: _refresh,
        ),
        data: (all) {
          final doctors = all
              .where(
                (doctor) =>
                    '${doctor.name} ${doctor.specialty} ${doctor.hospital}'
                        .toLowerCase()
                        .contains(_query),
              )
              .toList();
          if (doctors.isEmpty) {
            return CommunityStatusView(
              icon: Icons.person_search_outlined,
              message: l.communityNoSearchResults,
              detail: l.communityTryAnotherSearch,
            );
          }
          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: doctors.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, index) {
              final doctor = doctors[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CommunityAuthor(
                        name: doctor.name,
                        subtitle: doctor.specialty,
                        verified: doctor.isVerified,
                      ),
                      if (doctor.hospital.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(doctor.hospital),
                        ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: _startingDoctor != null
                              ? null
                              : () => _startConversation(doctor),
                          icon: _startingDoctor == doctor.id
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 18,
                                ),
                          label: Text(l.communityConnectDoctor),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );

  Future<void> _startConversation(CommunityDoctor doctor) async {
    setState(() => _startingDoctor = doctor.id);
    try {
      final conversation = await ref
          .read(communityRepositoryProvider)
          .startConversation(doctor.id);
      ref.invalidate(communityConversationsProvider);
      if (mounted) context.push('/chat/${conversation.id}');
    } catch (error) {
      if (mounted) showCommunityError(context, error.toString());
    } finally {
      if (mounted) setState(() => _startingDoctor = null);
    }
  }
}

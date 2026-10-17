import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/models/community_post_model.dart';

void showCommunityError(BuildContext context, [String? message]) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        message ?? AppLocalizations.of(context)!.communityActionError,
      ),
    ),
  );
}

class CommunityStatusView extends StatelessWidget {
  const CommunityStatusView({
    super.key,
    this.loading = false,
    this.icon = Icons.cloud_off_outlined,
    this.message,
    this.detail,
    this.onRetry,
    this.actionLabel,
    this.onAction,
  });
  final bool loading;
  final IconData icon;
  final String? message;
  final String? detail;
  final Future<void> Function()? onRetry;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: loading
                  ? const CircularProgressIndicator()
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          icon,
                          size: 40,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          message ?? '',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (detail != null) ...[
                          const SizedBox(height: 8),
                          Text(detail!, textAlign: TextAlign.center),
                        ],
                        if (onRetry != null) ...[
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: onRetry,
                            icon: const Icon(Icons.refresh),
                            label: Text(AppLocalizations.of(context)!.retry),
                          ),
                        ],
                        if (onAction != null) ...[
                          const SizedBox(height: 16),
                          OutlinedButton(
                            onPressed: onAction,
                            child: Text(actionLabel!),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ],
    ),
  );
}

class CommunityAuthor extends StatelessWidget {
  const CommunityAuthor({
    super.key,
    required this.name,
    required this.subtitle,
    this.verified = false,
    this.trailing,
  });
  final String name;
  final String subtitle;
  final bool verified;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Icon(
          verified
              ? Icons.medical_services_outlined
              : Icons.person_outline_rounded,
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (verified)
              Wrap(
                spacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(
                    Icons.verified_rounded,
                    size: 14,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  Text(
                    AppLocalizations.of(context)!.communityVerifiedDoctor,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            if (subtitle.isNotEmpty)
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
      ?trailing,
    ],
  );
}

class CommunityPostCard extends StatelessWidget {
  const CommunityPostCard({super.key, required this.post, required this.onTap});
  final CommunityPost post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CommunityAuthor(
              name: post.authorName,
              subtitle: post.time,
              verified: post.isVerifiedDoctor,
            ),
            if (post.tag.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  post.tag,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              post.title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(post.content, maxLines: 3, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 16),
            Wrap(
              spacing: 20,
              runSpacing: 8,
              children: [
                _Count(
                  icon: post.isLiked
                      ? Icons.thumb_up_rounded
                      : Icons.thumb_up_outlined,
                  label:
                      '${post.likes} ${AppLocalizations.of(context)!.communityLike}',
                ),
                _Count(
                  icon: Icons.chat_bubble_outline_rounded,
                  label:
                      '${post.commentCount} ${AppLocalizations.of(context)!.communityComments}',
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _Count extends StatelessWidget {
  const _Count({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        icon,
        size: 18,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      const SizedBox(width: 6),
      Flexible(
        child: Text(label, style: Theme.of(context).textTheme.bodySmall),
      ),
    ],
  );
}

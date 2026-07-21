import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Cá»™ng Ä‘á»“ng', style: TextStyle(fontWeight: FontWeight.w600)),
          centerTitle: true,
          backgroundColor: AppColors.background,
          scrolledUnderElevation: 0,
          elevation: 0,
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: theme.colorScheme.primary,
            unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
            indicatorColor: theme.colorScheme.primary,
            indicatorSize: TabBarIndicatorSize.label,
            tabs: const [
              Tab(text: 'Báº£ng tin'),
              Tab(text: 'BÃ¡c sÄ©'),
              Tab(text: 'Tin nháº¯n'),
              Tab(text: 'BÃ i viáº¿t cá»§a tÃ´i'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.search_rounded),
              onPressed: () {},
            ),
          ],
        ),
        body: TabBarView(
          children: [
            _buildFeedTab(context),
            _buildDoctorCenterTab(context),
            _buildChatsTab(context),
            _buildMyPostsTab(context),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'community_fab',
          onPressed: () {},
          icon: const Icon(Icons.edit_rounded),
          label: const Text('Táº¡o bÃ i viáº¿t'),
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
        ),
      ),
    );
  }

  Widget _buildFeedTab(BuildContext context) {
    final theme = Theme.of(context);
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      itemCount: 5,
      separatorBuilder: (context, index) => const SizedBox(height: 24),
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withAlpha(5),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: const Icon(Icons.person),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('NgÆ°á»i dÃ¹ng áº©n danh', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                        Text('2 giá» trÆ°á»›c', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'LÃ m tháº¿ nÃ o Ä‘á»ƒ giáº£m Ä‘au Ä‘áº§u nhanh chÃ³ng mÃ  khÃ´ng cáº§n dÃ¹ng thuá»‘c?',
                style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.thumb_up_outlined, size: 20, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text('24', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(width: 16),
                  Icon(Icons.chat_bubble_outline_rounded, size: 20, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text('5 tráº£ lá»i', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDoctorCenterTab(BuildContext context) {
    final theme = Theme.of(context);
    final doctors = [
      {'name': 'BS. Tráº§n VÄƒn A', 'spec': 'Ná»™i tá»•ng quÃ¡t', 'rating': '4.9 (120+)'},
      {'name': 'BS. Nguyá»…n Thá»‹ B', 'spec': 'Tim máº¡ch', 'rating': '4.8 (85+)'},
      {'name': 'BS. LÃª C', 'spec': 'Nhi khoa', 'rating': '5.0 (200+)'},
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: doctors.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final doc = doctors[index];
        return InkWell(
          onTap: () {
            context.push('/doctor-profile', extra: {
              'name': doc['name'],
              'specialty': doc['spec'],
            });
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withOpacity(0.04),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                child: Icon(Icons.medical_services_rounded, color: theme.colorScheme.primary, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(doc['name']!, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 4),
                        Icon(Icons.verified, color: theme.colorScheme.primary, size: 16),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(doc['spec']!, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.orange, size: 16),
                        const SizedBox(width: 4),
                        Text(doc['rating']!, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
                FilledButton.tonal(
                  onPressed: () {
                    context.push('/chat', extra: {
                      'title': doc['name'],
                      'isGroup': false,
                    });
                  },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: const Text('Nháº¯n tin'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChatsTab(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_rounded, size: 64, color: theme.colorScheme.outlineVariant),
          const SizedBox(height: 16),
          Text(
            'ChÆ°a cÃ³ tin nháº¯n nÃ o',
            style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildMyPostsTab(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.post_add_rounded, size: 64, color: theme.colorScheme.outlineVariant),
          const SizedBox(height: 16),
          Text(
            'Báº¡n chÆ°a táº¡o bÃ i viáº¿t nÃ o',
            style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

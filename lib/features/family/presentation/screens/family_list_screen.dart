import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/family_card.dart';

class FamilyListScreen extends StatelessWidget {
  const FamilyListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Mock data for families
    final List<Map<String, dynamic>> families = [
      {
        'id': 'f1',
        'name': 'Gia Ä‘Ã¬nh Nguyá»…n',
        'memberCount': 4,
        'role': 'Owner',
      },
      {
        'id': 'f2',
        'name': 'Gia Ä‘Ã¬nh NhÃ  ngoáº¡i',
        'memberCount': 6,
        'role': 'Member',
      },
      {
        'id': 'f3',
        'name': 'Gia Ä‘Ã¬nh Ã”ng bÃ ',
        'memberCount': 3,
        'role': 'Member',
      },
    ];

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Gia Ä‘Ã¬nh cá»§a tÃ´i', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        backgroundColor: theme.colorScheme.surface,
        scrolledUnderElevation: 0,
        elevation: 0,
      ),
      body: families.isEmpty 
          ? _buildEmptyState(context) 
          : ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: families.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final family = families[index];
                return FamilyCard(
                  id: family['id'],
                  name: family['name'],
                  memberCount: family['memberCount'],
                  role: family['role'],
                  onTap: () {
                    context.push('/family-detail/${family['id']}');
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('TÃ­nh nÄƒng táº¡o gia Ä‘Ã¬nh sáº¯p ra máº¯t')),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Táº¡o má»›i'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.family_restroom_rounded, size: 80, color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5)),
          const SizedBox(height: 24),
          Text(
            'ChÆ°a cÃ³ gia Ä‘Ã¬nh nÃ o',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'HÃ£y táº¡o gia Ä‘Ã¬nh Ä‘á»ƒ quáº£n lÃ½ sá»©c khá»e cÃ¹ng nhau.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

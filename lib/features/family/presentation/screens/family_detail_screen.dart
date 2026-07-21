import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

import '../widgets/family_member_card.dart';
import '../widgets/permission_bottom_sheet.dart';

class FamilyDetailScreen extends StatefulWidget {
  final String familyId;

  const FamilyDetailScreen({
    super.key, 
    required this.familyId,
  });

  @override
  State<FamilyDetailScreen> createState() => _FamilyDetailScreenState();
}

class _FamilyDetailScreenState extends State<FamilyDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  bool _shareMedicine = true;
  bool _shareLabResults = false;

  final List<Map<String, dynamic>> _familyMembers = [
    {
      'name': 'Nguyá»…n VÄƒn A',
      'role': 'Quáº£n lÃ½',
      'avatarColor': Colors.blue,
      'isMe': true,
    },
    {
      'name': 'Tráº§n Thá»‹ B',
      'role': 'ThÃ nh viÃªn',
      'avatarColor': Colors.pink,
      'isMe': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Mock family data based on ID
    String familyName = 'Gia Ä‘Ã¬nh Nguyá»…n';
    String role = 'Owner';
    int memberCount = 4;
    
    if (widget.familyId == 'f2') {
      familyName = 'Gia Ä‘Ã¬nh NhÃ  ngoáº¡i';
      role = 'Member';
      memberCount = 6;
    } else if (widget.familyId == 'f3') {
      familyName = 'Gia Ä‘Ã¬nh Ã”ng bÃ ';
      role = 'Member';
      memberCount = 3;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: _buildHeader(context, familyName, memberCount, role),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                TabBar(
                  controller: _tabController,
                  labelColor: theme.colorScheme.primary,
                  unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                  indicatorColor: theme.colorScheme.primary,
                  tabs: const [
                    Tab(text: 'ThÃ nh viÃªn'),
                    Tab(text: 'Tá»§ thuá»‘c chung'),
                    Tab(text: 'Quyá»n'),
                  ],
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildMembersTab(context),
            _buildSharedMedicineTab(context),
            _buildPermissionsTab(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String familyName, int memberCount, String role) {
    final theme = Theme.of(context);
    final isOwner = role.toLowerCase() == 'owner' || role.toLowerCase() == 'quáº£n lÃ½';

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(20),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary.withAlpha(50), width: 2),
            ),
            alignment: Alignment.center,
            child: Text(
              familyName.isNotEmpty ? familyName[0].toUpperCase() : 'G',
              style: theme.textTheme.headlineLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            familyName,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isOwner 
                      ? AppColors.primary.withAlpha(20) 
                      : AppColors.border,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  role,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isOwner 
                        ? AppColors.primary 
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.circle, size: 4, color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5)),
              const SizedBox(width: 12),
              Text(
                '$memberCount ThÃ nh viÃªn',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('TÃ­nh nÄƒng má»i thÃ nh viÃªn sáº¯p ra máº¯t')),
                    );
                  },
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: const Text('Má»i'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.settings_rounded),
                  label: const Text('CÃ i Ä‘áº·t'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMembersTab(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(24.0),
      itemCount: _familyMembers.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final member = _familyMembers[index];
        return FamilyMemberCard(
          member: member,
          onMoreTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Theme.of(context).colorScheme.surface,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              builder: (context) => PermissionBottomSheet(member: member),
            );
          },
        );
      },
    );
  }

  Widget _buildSharedMedicineTab(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.medical_services_outlined, size: 64, color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            'Tá»§ thuá»‘c dÃ¹ng chung',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'CÃ¡c loáº¡i thuá»‘c cáº£ gia Ä‘Ã¬nh cÃ³ thá»ƒ sá»­ dá»¥ng',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {
               ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('TÃ­nh nÄƒng thÃªm thuá»‘c chung sáº¯p ra máº¯t')),
                );
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('ThÃªm thuá»‘c'),
          )
        ],
      ),
    );
  }

  Widget _buildPermissionsTab(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CÃ i Ä‘áº·t chia sáº» cá»§a báº¡n',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Quáº£n lÃ½ dá»¯ liá»‡u sá»©c khá»e nÃ o Ä‘Æ°á»£c chia sáº» vá»›i gia Ä‘Ã¬nh nÃ y.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tá»§ thuá»‘c & ÄÆ¡n thuá»‘c', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Cho phÃ©p thÃ nh viÃªn xem cÃ¡c loáº¡i thuá»‘c báº¡n Ä‘ang dÃ¹ng'),
            value: _shareMedicine,
            onChanged: (val) => setState(() => _shareMedicine = val),
            activeColor: theme.colorScheme.primary,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Káº¿t quáº£ xÃ©t nghiá»‡m', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Cho phÃ©p thÃ nh viÃªn xem há»“ sÆ¡ xÃ©t nghiá»‡m cá»§a báº¡n'),
            value: _shareLabResults,
            onChanged: (val) => setState(() => _shareLabResults = val),
            activeColor: theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.background,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}

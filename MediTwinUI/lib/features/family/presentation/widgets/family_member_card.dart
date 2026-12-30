import 'package:flutter/material.dart';
import '../../domain/models/family_member_model.dart';

class FamilyMemberCard extends StatelessWidget {
  const FamilyMemberCard({
    super.key,
    required this.member,
    this.onRemove,
    this.onCaregiverChanged,
  });

  final FamilyMemberModel member;
  final VoidCallback? onRemove;
  final ValueChanged<bool>? onCaregiverChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person_outline)),
            title: Text(
              member.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              [
                switch (member.role) {
                  'manager' => 'Quản lý',
                  'caregiver' => 'Người chăm sóc',
                  _ => 'Thành viên',
                },
                if (member.isMe) 'Bạn',
              ].join(' · '),
            ),
            trailing: onRemove == null
                ? null
                : IconButton(
                    tooltip: 'Xóa thành viên',
                    icon: const Icon(Icons.person_remove_outlined),
                    onPressed: onRemove,
                  ),
          ),
          if (onCaregiverChanged != null)
            SwitchListTile(
              title: const Text('Báo người này khi tôi quên thuốc'),
              value: member.isMyCaregiver,
              onChanged: onCaregiverChanged,
            ),
        ],
      ),
    );
  }
}

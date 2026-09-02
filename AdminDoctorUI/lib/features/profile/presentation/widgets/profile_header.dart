import 'package:flutter/material.dart';
import '../../../../app/theme/colors.dart';

class ProfileHeader extends StatelessWidget {
  final String name;
  final String email;
  const ProfileHeader({super.key, required this.name, required this.email});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CircleAvatar(
          radius: 40,
          backgroundColor: AppColors.primary,
          child: Icon(Icons.person, size: 40, color: Colors.white),
        ),
        const SizedBox(height: 12),
        Text(
          name,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(email, style: const TextStyle(color: AppColors.textSecondary)),
      ],
    );
  }
}

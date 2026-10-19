import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_session.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/community/presentation/screens/community_screen.dart';
import '../../features/medicine/presentation/screens/add_prescription_screen.dart';
import '../../features/medicine/presentation/screens/add_medicine_screen.dart';
import '../../features/community/presentation/screens/post_detail_screen.dart';
import '../../features/community/presentation/screens/chat_screen.dart';
import '../../features/community/presentation/screens/create_post_screen.dart';
import '../../features/community/presentation/screens/doctor_profile_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/community',
    refreshListenable: authSession,
    redirect: (context, state) {
      final auth = state.uri.path == '/login' || state.uri.path == '/register';
      if (!authSession.isLoggedIn) return auth ? null : '/login';
      return auth ? '/community' : null;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/community'),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(path: '/community', builder: (_, _) => const CommunityScreen()),
      GoRoute(
        path: '/add-prescription',
        builder: (_, state) => AddPrescriptionScreen(
          familyId:
              (state.extra as Map<String, dynamic>?)?['familyId'] as String?,
        ),
      ),
      GoRoute(
        path: '/add-medicine',
        builder: (_, state) {
          final extra = state.extra;
          return AddMedicineScreen(
            isAddingToPrescription: extra is bool
                ? extra
                : extra is Map<String, dynamic>
                ? extra['isForPrescription'] as bool? ?? false
                : false,
            familyId: extra is Map<String, dynamic>
                ? extra['familyId'] as String?
                : null,
          );
        },
      ),
      GoRoute(
        path: '/community/create-post',
        builder: (_, _) => const CreatePostScreen(),
      ),
      GoRoute(
        path: '/post-detail/:id',
        builder: (_, state) =>
            PostDetailScreen(postId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/chat/:id',
        builder: (_, state) =>
            ChatScreen(conversationId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/chat',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return ChatScreen(
            doctorId: extra['doctorId'] as String?,
            title: extra['title'] as String? ?? 'Trò chuyện',
          );
        },
      ),
      GoRoute(
        path: '/doctor-profile',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return DoctorProfileScreen(
            doctorId: extra['id'] as String? ?? '',
            doctorName: extra['name'] as String? ?? 'Bác sĩ',
            specialty: extra['specialty'] as String? ?? '',
          );
        },
      ),
      GoRoute(path: '/profile', builder: (_, _) => const _AccountScreen()),
    ],
    errorBuilder: (_, _) => const Scaffold(
      body: Center(
        child: Text('Trang không khả dụng trong ứng dụng cộng đồng.'),
      ),
    ),
  );
}

class _AccountScreen extends StatelessWidget {
  const _AccountScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tài khoản')),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            authSession.user?['display_name'] as String? ?? '',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(authSession.user?['email'] as String? ?? ''),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () async {
              await authSession.logout();
            },
            icon: const Icon(Icons.logout),
            label: const Text('Đăng xuất'),
          ),
        ],
      ),
    ),
  );
}

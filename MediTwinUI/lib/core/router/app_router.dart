import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../notifications/notification_settings_screen.dart';
import '../auth/auth_session.dart';
import '../../features/auth/presentation/providers/user_provider.dart';
import '../../features/community/presentation/screens/create_post_screen.dart';

// Feature screens
import '../../features/home/presentation/screens/main_shell_screen.dart';
import '../../features/home/presentation/screens/home_dashboard_screen.dart';
import '../../features/health_profile/presentation/screens/health_screen.dart';
import '../../features/health_profile/presentation/screens/add_lab_result_screen.dart';
import '../../features/health_profile/presentation/screens/add_vaccine_screen.dart';
import '../../features/health_profile/presentation/screens/medicine_cabinet_view.dart';
import '../../features/family/presentation/screens/family_list_screen.dart';
import '../../features/family/presentation/screens/family_detail_screen.dart';
import '../../features/family/presentation/screens/shared_medicine_cabinet_screen.dart';
import '../../features/family/domain/models/family_member_model.dart';
import '../../features/community/presentation/screens/community_screen.dart';
import '../../features/community/presentation/screens/post_detail_screen.dart';
import '../../features/ai_assistant/presentation/screens/ai_assistant_screen.dart';
import '../../features/medicine/presentation/screens/add_medicine_screen.dart';
import '../../features/medicine/presentation/screens/add_prescription_screen.dart';
import '../../features/medicine/presentation/screens/schedule_create_screen.dart';
import '../../features/medicine/presentation/screens/medicine_detail_screen.dart';
import '../../features/medicine/presentation/screens/prescription_detail_screen.dart';

import '../../features/community/presentation/screens/doctor_profile_screen.dart';
import '../../features/community/presentation/screens/chat_screen.dart';
import '../../features/health_profile/presentation/screens/specialty_doctors_screen.dart';

import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _homeNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'home',
);
final GlobalKey<NavigatorState> _healthNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'health',
);
final GlobalKey<NavigatorState> _familyNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'family',
);
final GlobalKey<NavigatorState> _communityNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'community');
final GlobalKey<NavigatorState> _aiNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'ai',
);

class AppRouter {
  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: authSession,
    redirect: (context, state) {
      final path = state.uri.path;
      final public = {
        '/',
        '/splash',
        '/onboarding',
        '/login',
        '/register',
        '/forgot-password',
      }.contains(path);
      if (!authSession.isLoggedIn &&
          initialAuthenticatedUser == null &&
          !public) {
        return '/login';
      }
      if (authSession.isLoggedIn &&
          {
            '/',
            '/splash',
            '/onboarding',
            '/login',
            '/register',
          }.contains(path)) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/community/create-post',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const CreatePostScreen(),
      ),
      GoRoute(
        path: '/chat/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) =>
            ChatScreen(conversationId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/notification-settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
      GoRoute(path: '/', redirect: (context, state) => '/splash'),
      GoRoute(
        path: '/splash',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/profile',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ProfileScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Home
          StatefulShellBranch(
            navigatorKey: _homeNavigatorKey,
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeDashboardScreen(),
              ),
            ],
          ),
          // Branch 1: Health
          StatefulShellBranch(
            navigatorKey: _healthNavigatorKey,
            routes: [
              GoRoute(
                path: '/health',
                builder: (context, state) => const HealthScreen(),
              ),
            ],
          ),
          // Branch 2: Family
          StatefulShellBranch(
            navigatorKey: _familyNavigatorKey,
            routes: [
              GoRoute(
                path: '/family',
                builder: (context, state) => const FamilyListScreen(),
              ),
            ],
          ),
          // Branch 3: Community
          StatefulShellBranch(
            navigatorKey: _communityNavigatorKey,
            routes: [
              GoRoute(
                path: '/community',
                builder: (context, state) => const CommunityScreen(),
              ),
            ],
          ),
          // Branch 4: AI Assistant
          StatefulShellBranch(
            navigatorKey: _aiNavigatorKey,
            routes: [
              GoRoute(
                path: '/ai',
                builder: (context, state) => const AiAssistantScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/family-detail/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            FamilyDetailScreen(familyId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/shared-cabinet',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final member = state.extra as FamilyMemberModel?;
          final familyId = state.uri.queryParameters['familyId'] ?? '';
          return SharedMedicineCabinetScreen(
            member: member,
            familyId: familyId,
          );
        },
      ),
      GoRoute(
        path: '/medicine-cabinet',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final familyId = state.uri.queryParameters['familyId'];
          return MedicineCabinetView(familyId: familyId);
        },
      ),
      GoRoute(
        path: '/add-medicine',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra;
          bool isForPrescription = false;
          String? familyId;
          if (extra is bool) {
            isForPrescription = extra;
          } else if (extra is Map<String, dynamic>) {
            isForPrescription = extra['isForPrescription'] as bool? ?? false;
            familyId = extra['familyId'] as String?;
          }
          return AddMedicineScreen(
            isAddingToPrescription: isForPrescription,
            familyId: familyId,
          );
        },
      ),
      GoRoute(
        path: '/add-prescription',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final familyId = extra?['familyId'] as String?;
          return AddPrescriptionScreen(familyId: familyId);
        },
      ),
      GoRoute(
        path: '/create-schedule',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ScheduleCreateScreen(),
      ),
      GoRoute(
        path: '/medicine-detail/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final isReadOnly = extra?['isReadOnly'] as bool? ?? false;
          return MedicineDetailScreen(
            medicineId: state.pathParameters['id']!,
            isReadOnly: isReadOnly,
          );
        },
      ),
      GoRoute(
        path: '/prescription-detail/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final isReadOnly = extra?['isReadOnly'] as bool? ?? false;
          return PrescriptionDetailScreen(
            prescriptionId: state.pathParameters['id']!,
            isReadOnly: isReadOnly,
          );
        },
      ),
      GoRoute(
        path: '/add-lab-result',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AddLabResultScreen(),
      ),
      GoRoute(
        path: '/add-vaccine',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AddVaccineScreen(),
      ),

      GoRoute(
        path: '/specialty-doctors',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return SpecialtyDoctorsScreen(
            specialtyName: extra['specialtyName'] as String? ?? 'Chuyên khoa',
          );
        },
      ),
      GoRoute(
        path: '/doctor-profile',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return DoctorProfileScreen(
            doctorId: extra['id'] as String? ?? '',
            doctorName: extra['name'] as String? ?? 'Bác sĩ',
            specialty: extra['specialty'] as String? ?? 'Chuyên khoa',
          );
        },
      ),
      GoRoute(
        path: '/chat',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return ChatScreen(
            doctorId: extra['doctorId'] as String?,
            title: extra['title'] as String? ?? 'Trò chuyện',
          );
        },
      ),
      GoRoute(
        path: '/post-detail/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            PostDetailScreen(postId: state.pathParameters['id']!),
      ),
    ],
  );
}

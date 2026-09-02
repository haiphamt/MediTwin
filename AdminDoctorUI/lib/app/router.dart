import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_welcome_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_features_screen.dart';
import '../features/onboarding/presentation/providers/onboarding_provider.dart';
import '../features/verification/presentation/screens/verification_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/forum/presentation/screens/forum_screen.dart';
import '../features/forum/presentation/screens/forum_detail_screen.dart';
import '../features/chat/presentation/screens/chat_list_screen.dart';
import '../features/chat/presentation/screens/chat_detail_screen.dart';
import '../features/chat/presentation/screens/chat_new_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/profile/presentation/screens/personal_info_screen.dart';
import '../features/profile/presentation/screens/certificate_screen.dart';
import '../features/profile/presentation/screens/notification_settings_screen.dart';
import '../features/profile/presentation/screens/doctor_guide_screen.dart';
import '../features/doctor_patients/presentation/screens/doctor_patients_list_screen.dart';
import '../features/doctor_patients/presentation/screens/doctor_patients_detail_screen.dart';
import '../features/notification/presentation/screens/notification_screen.dart';

import '../features/admin_dashboard/presentation/screens/admin_dashboard_screen.dart';
import '../features/admin_doctor/presentation/screens/admin_doctor_screen.dart';
import '../features/admin_forum/presentation/screens/admin_forum_screen.dart';
import '../features/admin_user/presentation/screens/admin_user_screen.dart';
import '../features/admin_settings/presentation/screens/admin_settings_screen.dart';

import '../core/widgets/admin_layout.dart';
import '../core/widgets/main_shell.dart';
import '../core/utils/page_transitions.dart';
import '../shared/enums/user_role.dart';
import '../shared/enums/verification_status.dart';
import '../features/auth/presentation/providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);
  final onboardingState = ref.watch(onboardingProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isLoggedIn = authState.isLoggedIn;
      final isOnboardingRoute =
          state.uri.path == '/onboarding' ||
          state.uri.path == '/onboarding/features';
      final isAuthRoute =
          state.uri.path == '/login' || state.uri.path == '/register';

      // ─── 1. Bác sĩ lần đầu mở app -> Hiển thị Onboarding ───
      if (!onboardingState.hasCompletedOnboarding && !isLoggedIn) {
        return isOnboardingRoute ? null : '/onboarding';
      }

      if (isOnboardingRoute &&
          (onboardingState.hasCompletedOnboarding || isLoggedIn)) {
        return isLoggedIn ? '/' : '/login';
      }

      // ─── 2. Chưa đăng nhập -> Vào trang Login ───
      if (!isLoggedIn) {
        return isAuthRoute ? null : '/login';
      }

      if (isAuthRoute && isLoggedIn) {
        return '/'; // Let the default '/' redirect handle it based on role
      }

      final user = authState.user;
      final isAdmin = user?.role == UserRole.admin;

      // Logic chuyển hướng mặc định cho path '/'
      if (state.uri.path == '/') {
        if (isAdmin) {
          return '/admin/dashboard';
        } else {
          return '/home'; // Bác sĩ đã xác thực về home
        }
      }

      // === LOGIC VERIFICATION BÁC SĨ ===
      if (user?.role == UserRole.doctor) {
        final isVerified =
            user?.verificationStatus == VerificationStatus.approved;
        final isVerificationRoute = state.uri.path == '/verification';
        // Dùng startsWith để cover cả route con: /profile/personal,
        // /profile/certificates, /profile/notifications — bác sĩ pending
        // vẫn được vào chỉnh sửa hồ sơ cá nhân trước khi được duyệt.
        final isProfileRoute = state.uri.path.startsWith('/profile');

        // Bác sĩ chưa duyệt chỉ được vào trang xác minh hoặc hồ sơ cá nhân
        if (!isVerified && !isVerificationRoute && !isProfileRoute) {
          return '/verification';
        }

        // Đã duyệt xong không cần vào trang xác minh nữa
        if (isVerified && isVerificationRoute) {
          return '/home';
        }
      }

      // Admin access control
      if (isAdmin) {
        if (!state.uri.path.startsWith('/admin') &&
            state.uri.path != '/profile') {
          return '/admin/dashboard';
        }
        return null;
      }

      // Ngăn user thường vào trang admin
      if (!isAdmin && state.uri.path.startsWith('/admin')) {
        return '/home';
      }

      return null;
    },
    routes: [
      // ─── Onboarding routes ───
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingWelcomeScreen(),
      ),
      GoRoute(
        path: '/onboarding/features',
        name: 'onboarding_features',
        pageBuilder: (context, state) => buildSlideTransitionPage(
          context: context,
          state: state,
          child: const OnboardingFeaturesScreen(),
        ),
      ),

      // ─── Auth routes (không transition tùy chỉnh) ───
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        pageBuilder: (context, state) => buildSlideTransitionPage(
          context: context,
          state: state,
          child: const RegisterScreen(),
        ),
      ),

      // ─── Verification route (màn hình bắt buộc cho bác sĩ chưa xác thực) ───
      GoRoute(
        path: '/verification',
        name: 'verification',
        pageBuilder: (context, state) => buildSlideTransitionPage(
          context: context,
          state: state,
          child: const VerificationScreen(),
        ),
      ),

      // ─── Notifications (push từ AppHeader) ───
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        pageBuilder: (context, state) => buildSlideTransitionPage(
          context: context,
          state: state,
          child: const NotificationScreen(),
        ),
      ),

      // ─── Doctor Patients (push từ Home KPI card) ───
      GoRoute(
        path: '/patients',
        name: 'patients',
        pageBuilder: (context, state) => buildSlideTransitionPage(
          context: context,
          state: state,
          child: const DoctorPatientsListScreen(),
        ),
      ),
      GoRoute(
        path: '/patients/:id',
        name: 'patient_detail',
        pageBuilder: (context, state) => buildSlideTransitionPage(
          context: context,
          state: state,
          child: DoctorPatientsDetailScreen(
            patientId: state.pathParameters['id']!,
          ),
        ),
      ),

      // ─── Forum Detail (push từ ForumScreen) ───
      GoRoute(
        path: '/forum/:id',
        name: 'forum_detail',
        pageBuilder: (context, state) => buildSlideTransitionPage(
          context: context,
          state: state,
          child: ForumDetailScreen(postID: state.pathParameters['id']!),
        ),
      ),

      // ─── Chat sub-routes (push từ ChatListScreen) ───
      GoRoute(
        path: '/chat/new',
        name: 'chat_new',
        pageBuilder: (context, state) => buildSlideTransitionPage(
          context: context,
          state: state,
          child: const ChatNewScreen(),
        ),
      ),
      GoRoute(
        path: '/chat/:id',
        name: 'chat_detail',
        pageBuilder: (context, state) => buildSlideTransitionPage(
          context: context,
          state: state,
          child: ChatDetailScreen(conversationID: state.pathParameters['id']!),
        ),
      ),

      // ─── Profile sub-routes (push từ ProfileScreen) ───
      GoRoute(
        path: '/profile/personal',
        name: 'profile_personal',
        pageBuilder: (context, state) => buildSlideTransitionPage(
          context: context,
          state: state,
          child: const PersonalInfoScreen(),
        ),
      ),
      GoRoute(
        path: '/profile/certificates',
        name: 'profile_certificates',
        pageBuilder: (context, state) => buildSlideTransitionPage(
          context: context,
          state: state,
          child: const CertificateScreen(),
        ),
      ),
      GoRoute(
        path: '/profile/notifications',
        name: 'profile_notifications',
        pageBuilder: (context, state) => buildSlideTransitionPage(
          context: context,
          state: state,
          child: const NotificationSettingsScreen(),
        ),
      ),
      GoRoute(
        path: '/profile/guide',
        name: 'profile_guide',
        pageBuilder: (context, state) => buildSlideTransitionPage(
          context: context,
          state: state,
          child: const DoctorGuideScreen(),
        ),
      ),

      // ─── Main shell (StatefulShellRoute) — giữ state từng tab ───
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/forum',
                name: 'forum',
                builder: (context, state) => const ForumScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/chat',
                name: 'chat',
                builder: (context, state) => const ChatListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // ─── Admin routes using ShellRoute for layout ───
      ShellRoute(
        builder: (context, state, child) => AdminLayout(child: child),
        routes: [
          GoRoute(
            path: '/admin/dashboard',
            name: 'admin_dashboard',
            builder: (context, state) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: '/admin/doctors',
            name: 'admin_doctors',
            builder: (context, state) => const AdminDoctorScreen(),
          ),
          GoRoute(
            path: '/admin/forum',
            name: 'admin_forum',
            builder: (context, state) => const AdminForumScreen(),
          ),
          GoRoute(
            path: '/admin/users',
            name: 'admin_users',
            builder: (context, state) => const AdminUserScreen(),
          ),
          GoRoute(
            path: '/admin/settings',
            name: 'admin_settings',
            builder: (context, state) => const AdminSettingsScreen(),
          ),
        ],
      ),
    ],
  );
});

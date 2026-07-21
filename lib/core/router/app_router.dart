import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Feature screens
import '../../features/home/presentation/screens/main_shell_screen.dart';
import '../../features/home/presentation/screens/home_dashboard_screen.dart';
import '../../features/health_profile/presentation/screens/health_screen.dart';
import '../../features/family/presentation/screens/family_list_screen.dart';
import '../../features/family/presentation/screens/family_detail_screen.dart';
import '../../features/community/presentation/screens/community_screen.dart';
import '../../features/ai_assistant/presentation/screens/ai_assistant_screen.dart';
import '../../features/medicine/presentation/screens/add_medicine_screen.dart';
import '../../features/medicine/presentation/screens/add_prescription_screen.dart';
import '../../features/medicine/presentation/screens/medicine_list_screen.dart';
import '../../features/medicine/presentation/screens/medicine_detail_screen.dart';
import '../../features/health_profile/presentation/screens/lab_results_screen.dart';
import '../../features/health_profile/presentation/screens/vaccines_screen.dart';

import '../../features/community/presentation/screens/doctor_profile_screen.dart';
import '../../features/community/presentation/screens/chat_screen.dart';

import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _homeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final GlobalKey<NavigatorState> _healthNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'health');
final GlobalKey<NavigatorState> _familyNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'family');
final GlobalKey<NavigatorState> _communityNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'community');
final GlobalKey<NavigatorState> _aiNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'ai');

class AppRouter {
  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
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
        builder: (context, state) => FamilyDetailScreen(familyId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/add-medicine',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final isForPrescription = state.extra as bool? ?? false;
          return AddMedicineScreen(isAddingToPrescription: isForPrescription);
        },
      ),
      GoRoute(
        path: '/add-prescription',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AddPrescriptionScreen(),
      ),
      GoRoute(
        path: '/medicine-list',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const MedicineListScreen(),
      ),
      GoRoute(
        path: '/medicine-detail/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => MedicineDetailScreen(medicineId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/lab-results',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LabResultsScreen(),
      ),
      GoRoute(
        path: '/vaccines',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const VaccinesScreen(),
      ),
      GoRoute(
        path: '/doctor-profile',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return DoctorProfileScreen(
            doctorName: extra['name'] as String? ?? 'BÃ¡c sÄ©',
            specialty: extra['specialty'] as String? ?? 'ChuyÃªn khoa',
          );
        },
      ),
      GoRoute(
        path: '/chat',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return ChatScreen(
            title: extra['title'] as String? ?? 'TrÃ² chuyá»‡n',
            isGroup: extra['isGroup'] as bool? ?? false,
          );
        },
      ),
    ],
  );
}

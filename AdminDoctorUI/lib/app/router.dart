import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/auth/auth_session.dart';
import '../core/widgets/main_shell.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/verification/presentation/screens/verification_screen.dart';
import '../features/forum/presentation/screens/forum_screen.dart';
import '../features/forum/presentation/screens/forum_detail_screen.dart';
import '../features/chat/presentation/screens/chat_list_screen.dart';
import '../features/chat/presentation/screens/chat_detail_screen.dart';
import '../features/chat/presentation/screens/chat_new_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  ref.read(authProvider);
  final router = GoRouter(
    initialLocation: '/forum',
    refreshListenable: authSession,
    redirect: (context, state) {
      final path = state.uri.path;
      final auth = path == '/login' || path == '/register';
      if (!authSession.isLoggedIn) return auth ? null : '/login';
      final verified = authSession.user?['verification_status'] == 'approved';
      if (!verified && path != '/verification' && path != '/profile')
        return '/verification';
      if (auth || path == '/' || path == '/home') return '/forum';
      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/forum'),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/verification',
        name: 'verification',
        builder: (_, _) => const VerificationScreen(),
      ),
      GoRoute(
        path: '/forum/:id',
        name: 'forum_detail',
        builder: (_, state) =>
            ForumDetailScreen(postID: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/chat/new',
        name: 'chat_new',
        builder: (_, _) => const ChatNewScreen(),
      ),
      GoRoute(
        path: '/chat/:id',
        name: 'chat_detail',
        builder: (_, state) =>
            ChatDetailScreen(conversationID: state.pathParameters['id']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/forum',
                name: 'forum',
                builder: (_, _) => const ForumScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/chat',
                name: 'chat',
                builder: (_, _) => const ChatListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: 'profile',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

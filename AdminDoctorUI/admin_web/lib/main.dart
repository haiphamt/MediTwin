import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/presentation/admin_main_layout.dart';
import 'core/theme/app_theme.dart';
import 'core/network/admin_api.dart';
import 'features/auth/admin_login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('vi', null);

  runApp(const ProviderScope(child: AdminWebApp()));
}

class AdminWebApp extends ConsumerWidget {
  const AdminWebApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'MediTwin Admin Portal',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: ref.watch(adminApiProvider).isAuthenticated
          ? const AdminMainLayout()
          : const AdminLoginScreen(),
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:meditwin/l10n/app_localizations.dart';

import 'core/providers/app_settings_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/notifications/notification_service.dart';
import 'core/providers/user_provider.dart';
import 'features/medicine/data/repositories/mock_medicine_repository.dart';
import 'features/medicine/data/repositories/local_medicine_repository.dart';
import 'features/medicine/presentation/providers/medicine_list_provider.dart';
import 'core/notifications/firebase_session_service.dart';
import 'core/notifications/mobile_sync_service.dart';
import 'features/home/presentation/providers/adherence_provider.dart';
import 'features/home/presentation/providers/home_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('vi_VN', null);

  // Tắt dynamic HTTP font fetching tại runtime để tránh delay startup/render lag
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key, this.initializeNotifications});
  final Future<void> Function()? initializeNotifications;
  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  StreamSubscription<void>? _syncChanges;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _syncChanges = MobileSyncService.changes.stream.listen(
      (_) => _refreshAlarms(),
    );
    NotificationService.instance.onOpen = () {
      AppRouter.router.go('/home');
      ref.invalidate(medicineListProvider);
    };
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_initializeServices());
    });
  }

  Future<void> _initializeServices() async {
    try {
      await (widget.initializeNotifications?.call() ??
          NotificationService.instance.initialize());
    } catch (error) {
      debugPrint('Notification startup unavailable: ${error.runtimeType}');
    }
    if (!mounted) return;
    final restored = FirebaseSessionService.current;
    if (restored != null) {
      initialAuthenticatedUser = restored;
      ref.read(userProvider.notifier).state = restored;
      final path = AppRouter.router.routeInformationProvider.value.uri.path;
      if (path == '/splash' || path == '/onboarding') {
        AppRouter.router.go('/home');
      }
    }
    await _refreshAlarms();
  }

  Future<void> _refreshAlarms() async {
    if (!mounted || ref.read(userProvider) == null) return;
    final repository = ref.read(medicineRepositoryProvider);
    if (repository is LocalMedicineRepository) {
      await repository.expandOccurrences();
      unawaited(MobileSyncService.flush());
      await NotificationService.instance.reconcile(repository);
      ref.invalidate(medicineListProvider);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshAlarms();
      ref.invalidate(adherenceProvider);
      ref.invalidate(homeRemindersProvider);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _syncChanges?.cancel();
    NotificationService.instance.onOpen = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(userProvider, (_, next) {
      if (next != null) {
        _refreshAlarms();
      }
    });
    final textScale = ref.watch(textScaleProvider);
    final locale = ref.watch(appLocaleProvider);

    return MaterialApp.router(
      title: 'MediTwin',
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale.scale)),
          child: child,
        );
      },
    );
  }
}

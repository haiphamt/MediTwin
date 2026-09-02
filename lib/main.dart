import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/router.dart';
import 'app/theme/theme.dart';

void main() {
  runApp(const ProviderScope(child: MediTwinApp()));
}

class MediTwinApp extends ConsumerWidget {
  const MediTwinApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    
    return MaterialApp.router(
      title: 'MediTwin',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: router,
      builder: (context, child) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 414),
            child: child ?? const SizedBox(),
          ),
        );
      },
    );
  }
}

import 'dart:async';
import 'package:flutter/widgets.dart';
import '../network/community_api.dart';

/// Keep visible community screens up to date until authenticated sockets exist.
mixin CommunityPolling<T extends StatefulWidget> on State<T> {
  Timer? _communityTimer;
  AppLifecycleListener? _communityLifecycle;

  void refreshCommunity();

  void startCommunityPolling() {
    _communityLifecycle = AppLifecycleListener(
      onResume: () {
        if (mounted && TickerMode.of(context)) refreshCommunity();
      },
    );
    if (CommunityConfig.useApi) {
      _communityTimer = Timer.periodic(const Duration(seconds: 8), (_) {
        if (mounted &&
            WidgetsBinding.instance.lifecycleState ==
                AppLifecycleState.resumed &&
            TickerMode.of(context) &&
            (ModalRoute.of(context)?.isCurrent ?? true)) {
          refreshCommunity();
        }
      });
    }
  }

  void stopCommunityPolling() {
    _communityTimer?.cancel();
    _communityLifecycle?.dispose();
  }
}

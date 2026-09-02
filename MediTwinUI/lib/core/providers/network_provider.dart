import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum NetworkStatus { online, offline }

class NetworkNotifier extends Notifier<NetworkStatus> {
  @override
  NetworkStatus build() {
    _init();
    return NetworkStatus.online;
  }

  void _init() {
    Connectivity().onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) {
      if (results.contains(ConnectivityResult.none)) {
        state = NetworkStatus.offline;
      } else {
        state = NetworkStatus.online;
      }
    });

    Connectivity().checkConnectivity().then((List<ConnectivityResult> results) {
      if (results.contains(ConnectivityResult.none)) {
        state = NetworkStatus.offline;
      } else {
        state = NetworkStatus.online;
      }
    });
  }
}

final networkProvider = NotifierProvider<NetworkNotifier, NetworkStatus>(() {
  return NetworkNotifier();
});

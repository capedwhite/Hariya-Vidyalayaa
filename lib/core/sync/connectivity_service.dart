import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Raw stream of connectivity results (connectivity_plus v7 returns a List).
final connectivityStreamProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged;
});

// True when at least one interface reports a real connection.
final isOnlineProvider = Provider<bool>((ref) {
  return ref.watch(connectivityStreamProvider).when(
    data: (results) => results.any((r) => r != ConnectivityResult.none),
    loading: () => true,  // assume online until we know otherwise
    error: (_, _) => false,
  );
});

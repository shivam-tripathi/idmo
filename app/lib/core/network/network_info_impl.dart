import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import '../utils/logger.dart';
import 'network_info.dart';

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity connectivity;

  NetworkInfoImpl(this.connectivity);

  @override
  Future<bool> get isConnected async {
    // In debug mode on a simulator, we might want to be more lenient
    // but a reliable check is better.
    final result = await connectivity.checkConnectivity();
    
    // none clearly means no network interface is active
    if (result != ConnectivityResult.none) {
      return true;
    }

    // Fallback: connectivity_plus is notoriously flaky in simulators.
    // If we are in debug mode, try a real connection check.
    if (kDebugMode) {
      try {
        // Try to reach the backend directly or a well-known host
        final lookup = await InternetAddress.lookup('google.com')
            .timeout(const Duration(seconds: 3));
        if (lookup.isNotEmpty && lookup[0].rawAddress.isNotEmpty) {
          return true;
        }
      } catch (_) {
        // Fallback failed
      }
    }

    AppLogger.w('Network connectivity check: NOT CONNECTED (ConnectivityResult: $result)');
    return false;
  }
}

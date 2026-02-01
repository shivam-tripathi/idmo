import 'package:connectivity_plus/connectivity_plus.dart';
import '../utils/logger.dart';
import 'network_info.dart';

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity connectivity;

  NetworkInfoImpl(this.connectivity);

  @override
  Future<bool> get isConnected async {
    final result = await connectivity.checkConnectivity();
    final connected = result != ConnectivityResult.none;
    if (!connected) {
      AppLogger.w('Network connectivity check: NOT CONNECTED');
    }
    return connected;
  }
}

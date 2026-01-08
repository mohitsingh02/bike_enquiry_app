import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityProvider with ChangeNotifier {
  bool _isOnline = true;
  final Connectivity _connectivity = Connectivity();

  bool get isOnline => _isOnline;

  ConnectivityProvider() {
    _init();
  }

  Future<void> _init() async {
    // Check initial connectivity
    // final result = await _connectivity.checkConnectivity();
    // _updateStatus(result);
    //
    // // Listen to connectivity changes
    // _connectivity.onConnectivityChanged.listen((result) {
    //   _updateStatus(result);
    // });
  }

  void _updateStatus(List<ConnectivityResult> result) {
    _isOnline = result.any((r) => r != ConnectivityResult.none);
    notifyListeners();
  }
}


import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityProvider extends ChangeNotifier {
  bool _isOnline = false;
  bool _initialized = false;
  final Connectivity _connectivity = Connectivity();

  bool get isOnline => _isOnline;
  bool get isInitialized => _initialized;

  ConnectivityProvider() {
    _init();
  }

  void _init() async {
    final result = await _connectivity.checkConnectivity();
    _initialized = true;
    _updateStatus(result);

    _connectivity.onConnectivityChanged.listen(_updateStatus);
  }

  void _updateStatus(List<ConnectivityResult> result) {
    _isOnline = result.any((r) => r != ConnectivityResult.none);
    debugPrint('[ConnectivityProvider] Online: $_isOnline, Initialized: $_initialized');
    notifyListeners();
  }
}

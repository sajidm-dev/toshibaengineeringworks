import 'package:flutter/material.dart';
import 'package:tew/core/services/sync_service.dart';
import 'connectivity_provider.dart';
import 'auth_provider.dart';

enum SyncState { idle, initialSyncing, syncing, error }

class SyncProvider extends ChangeNotifier {
  final ConnectivityProvider _connectivity;
  final AuthProvider _auth;
  final SyncService _syncService;

  SyncProvider(this._connectivity, this._auth, this._syncService) {
    _connectivity.addListener(_onConnectivityChanged);
    _auth.addListener(_onAuthChanged);
  }

  SyncState _state = SyncState.idle;
  String? _error;
  bool _initialSyncCompleted = false;
  bool _hasEnteredHome = false;
  bool _isBusy = false;

  SyncState get state => _state;
  String? get error => _error;
  bool get isInitialSyncing => _state == SyncState.initialSyncing;
  bool get isSyncing => _state == SyncState.syncing;
  bool get isInitialSyncCompleted => _initialSyncCompleted;
  bool get hasEnteredHome => _hasEnteredHome;

  void markHomeEntered() {
    debugPrint('[SyncProvider] markHomeEntered called manually');
    if (_hasEnteredHome) return;
    _hasEnteredHome = true;

    if (!_initialSyncCompleted && _connectivity.isOnline) {
      debugPrint('[SyncProvider] Post-Home session detected online + uncompleted sync. Starting...');
      initialSync();
    }
  }

  void _onAuthChanged() {
    if (_auth.status == AuthStatus.authenticated) {
      debugPrint('Authenticated - attempting initial sync if needed.');
      _tryInitialSync();
    }
  }

  void _onConnectivityChanged() {
    if (_connectivity.isOnline) {
      if (!_initialSyncCompleted) {
        debugPrint('Connectivity restored - attempting initial sync.');
        _tryInitialSync();
      }
    }
  }

  Future<void> _tryInitialSync() async {
    if (_initialSyncCompleted || _isBusy) return;
    if (_auth.status != AuthStatus.authenticated) return;
    if (!_connectivity.isOnline) return;

    await initialSync();
  }

  Future<void> initialSync() async {
    if (_isBusy) return;
    _isBusy = true;

    // Use blocking UI (initialSyncing) if we haven't entered the interactable home state yet.
    // Use overlay UI (syncing) if we are already inside and just regaining connection.
    _state = _hasEnteredHome ? SyncState.syncing : SyncState.initialSyncing;
    
    debugPrint('[SyncProvider] Starting sync. Selected state: $_state (hasEnteredHome: $_hasEnteredHome)');
    _error = null;
    notifyListeners();

    try {
      await _syncService.refreshAllData();
      debugPrint('[SyncProvider] Sync completed successfully.');
      _initialSyncCompleted = true;
      _hasEnteredHome = true; // Once sync completes, we are definitely in "entered" state
      _state = SyncState.idle;
    } catch (e) {
      debugPrint('[SyncProvider] Sync FAILED: $e');
      _error = e.toString();
      _state = SyncState.error;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}

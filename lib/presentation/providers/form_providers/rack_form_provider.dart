import 'package:flutter/material.dart';
import 'package:tew/core/utils/form_status.dart';
import 'package:tew/domain/repositories/rack_repository.dart';
import 'package:tew/domain/entities/rack_with_buckets.dart';
import 'package:tew/presentation/providers/connectivity_provider.dart';

class RackFormProvider extends ChangeNotifier {
  final RackRepository _repo;
  final ConnectivityProvider _connectivity;

  RackFormProvider(this._repo, this._connectivity);

  FormStatus status = FormStatus.idle;
  FormError? error;

  int bucketCount = 1;

  void setBucketCount(int count) {
    bucketCount = count;
  }

  void reset() {
    bucketCount = 1;
    status = FormStatus.idle;
    error = null;
    notifyListeners();
  }

  bool _isOffline() {
    if (!_connectivity.isOnline) {
      status = FormStatus.error;
      error = FormError(
        'You are offline. Please reconnect to perform actions.',
      );
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<RackWithBuckets?> submitCreate() async {
    if (_isOffline()) {
      status = FormStatus.error;
      error = FormError(
        'You are offline. Please reconnect to perform actions.',
      );
      notifyListeners();
      return null;
    }
    status = FormStatus.submitting;
    error = null;
    notifyListeners();

    try {
      final created = await _repo.create(bucketCount);
      status = FormStatus.success;
      notifyListeners();
      return created;
    } catch (e) {
      status = FormStatus.error;
      error = FormError('Failed to create rack', e);
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteRack(String id) async {
    if (_isOffline()) {
      status = FormStatus.error;
      error = FormError(
        'You are offline. Please reconnect to perform actions.',
      );
      notifyListeners();
      return false;
    }
    status = FormStatus.submitting;
    error = null;
    notifyListeners();

    try {
      await _repo.deleteRack(id);
      status = FormStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      status = FormStatus.error;
      error = FormError(
        'Failed to delete rack. It might contain buckets in use.',
        e,
      );
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteBucket(String id) async {
    if (_isOffline()) {
      status = FormStatus.error;
      error = FormError(
        'You are offline. Please reconnect to perform actions.',
      );
      notifyListeners();
      return false;
    }
    status = FormStatus.submitting;
    error = null;
    notifyListeners();

    try {
      await _repo.deleteBucket(id);
      status = FormStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      status = FormStatus.error;
      error = FormError(
        'Failed to delete bucket. It might have parts assigned.',
        e,
      );
      notifyListeners();
      return false;
    }
  }

  Future<bool> addBucket(String rackId) async {
    if (_isOffline()) {
      status = FormStatus.error;
      error = FormError(
        'You are offline. Please reconnect to perform actions.',
      );
      notifyListeners();
      return false;
    }
    status = FormStatus.submitting;
    error = null;
    notifyListeners();

    try {
      await _repo.addBucket(rackId);
      status = FormStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      status = FormStatus.error;
      error = FormError('Failed to add bucket', e);
      notifyListeners();
      return false;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:tew/core/utils/form_status.dart';
import 'package:tew/domain/entities/supplier.dart';
import 'package:tew/domain/repositories/supplier_repository.dart';
import 'package:tew/presentation/providers/connectivity_provider.dart';
import 'package:uuid/uuid.dart';

class SupplierFormProvider extends ChangeNotifier {
  final SupplierRepository _repo;
  final ConnectivityProvider _connectivity;

  SupplierFormProvider(this._repo, this._connectivity);

  FormStatus status = FormStatus.idle;
  FormError? error;

  String? name;
  String? contact;

  void setName(String v) {
    name = v;
  }

  void setContact(String v) {
    contact = v;
  }

  void initForUpdate(Supplier supplier) {
    name = supplier.name;
    contact = supplier.contact;
    status = FormStatus.idle;
    error = null;
    notifyListeners();
  }

  void reset() {
    name = null;
    contact = null;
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

  Future<Supplier?> submitCreate() async {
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
      final uuid = Uuid();
      final supplier = Supplier(id: uuid.v4(), name: name, contact: contact);

      final created = await _repo.create(supplier);
      status = FormStatus.success;
      notifyListeners();
      return created;
    } catch (e) {
      status = FormStatus.error;
      error = FormError('Failed to create supplier', e);
      notifyListeners();
      return null;
    }
  }

  Future<Supplier?> submitUpdate(String id) async {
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
      final supplier = Supplier(id: id, name: name, contact: contact);

      final updated = await _repo.update(supplier);
      status = FormStatus.success;
      notifyListeners();
      return updated;
    } catch (e) {
      status = FormStatus.error;
      error = FormError('Failed to update supplier', e);
      notifyListeners();
      return null;
    }
  }

  Future<bool> delete(String id) async {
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
      await _repo.delete(id);
      status = FormStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      status = FormStatus.error;
      error = FormError('Failed to delete supplier. Data might be in use.', e);
      notifyListeners();
      return false;
    }
  }
}

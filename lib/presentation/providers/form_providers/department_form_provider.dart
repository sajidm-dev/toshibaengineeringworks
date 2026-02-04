import 'package:flutter/material.dart';
import 'package:tew/core/utils/form_status.dart';
import 'package:tew/domain/entities/department.dart';
import 'package:tew/domain/repositories/department_repository.dart';
import 'package:tew/presentation/providers/connectivity_provider.dart';
import 'package:uuid/uuid.dart';

class DepartmentFormProvider extends ChangeNotifier {
  final DepartmentRepository _repo;
  final ConnectivityProvider _connectivity;

  DepartmentFormProvider(this._repo, this._connectivity);

  FormStatus status = FormStatus.idle;
  FormError? error;

  String? name;
  String? description;
  String? headName;
  String? contact;

  void setName(String v) {
    name = v;
  }

  void setDescription(String v) {
    description = v;
  }

  void setHeadName(String v) {
    headName = v;
  }

  void setContact(String v) {
    contact = v;
  }

  void initForUpdate(Department department) {
    name = department.name;
    description = department.description;
    headName = department.headName;
    contact = department.contact;
    status = FormStatus.idle;
    error = null;
    notifyListeners();
  }

  void reset() {
    name = null;
    description = null;
    headName = null;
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

  Future<Department?> submitCreate() async {
    if (_isOffline()) {
      status = FormStatus.error;
      error = FormError(
        'You are offline. Please reconnect to perform actions.',
      );
      notifyListeners();
      return null;
    }

    if (name == null || headName == null || contact == null) {
      status = FormStatus.error;
      error = FormError('Please fill all required fields');
      notifyListeners();
      return null;
    }

    status = FormStatus.submitting;
    error = null;
    notifyListeners();

    try {
      final uuid = Uuid();
      final dept = Department(
        id: uuid.v4(),
        name: name,
        description: description,
        headName: headName,
        contact: contact,
      );

      final created = await _repo.create(dept);
      status = FormStatus.success;
      notifyListeners();
      return created;
    } catch (e) {
      status = FormStatus.error;
      error = FormError('Failed to create department', e);
      notifyListeners();
      return null;
    }
  }

  Future<Department?> submitUpdate(String id) async {
    if (_isOffline()) {
      status = FormStatus.error;
      error = FormError(
        'You are offline. Please reconnect to perform actions.',
      );
      notifyListeners();
      return null;
    }
    if (name == null || headName == null || contact == null) {
      status = FormStatus.error;
      error = FormError('Please fill all required fields');
      notifyListeners();
      return null;
    }
    status = FormStatus.submitting;
    error = null;
    notifyListeners();

    try {
      final dept = Department(
        id: id,
        name: name,
        description: description,
        headName: headName,
        contact: contact,
      );

      final updated = await _repo.update(dept);
      status = FormStatus.success;
      notifyListeners();
      return updated;
    } catch (e) {
      status = FormStatus.error;
      error = FormError('Failed to update department', e);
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
      error = FormError(
        'Failed to delete department. Data might be in use.',
        e,
      );
      notifyListeners();
      return false;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:tew/core/utils/form_status.dart';
import 'package:tew/domain/entities/machine.dart';
import 'package:tew/domain/repositories/machine_repository.dart';
import 'package:tew/presentation/providers/connectivity_provider.dart';
import 'package:uuid/uuid.dart';

class MachineFormProvider extends ChangeNotifier {
  final MachineRepository _repo;
  final ConnectivityProvider _connectivity;

  MachineFormProvider(this._repo, this._connectivity);

  FormStatus status = FormStatus.idle;
  FormError? error;

  String? name;
  String? description;

  void setName(String v) {
    name = v;
  }

  void setDescription(String v) {
    description = v;
  }

  void initForUpdate(Machine machine) {
    name = machine.name;
    description = machine.description;
    status = FormStatus.idle;
    error = null;
    notifyListeners();
  }

  void reset() {
    name = null;
    description = null;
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

  Future<Machine?> submitCreate() async {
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
      final machine = Machine(
        id: uuid.v4(),
        name: name,
        description: description,
      );

      final created = await _repo.create(machine);
      status = FormStatus.success;
      notifyListeners();
      return created;
    } catch (e) {
      status = FormStatus.error;
      error = FormError('Failed to create machine', e);
      notifyListeners();
      return null;
    }
  }

  Future<Machine?> submitUpdate(String id) async {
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
      final machine = Machine(id: id, name: name, description: description);

      final updated = await _repo.update(machine);
      status = FormStatus.success;
      notifyListeners();
      return updated;
    } catch (e) {
      status = FormStatus.error;
      error = FormError('Failed to update machine', e);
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
      error = FormError('Failed to delete machine. Data might be in use.', e);
      notifyListeners();
      return false;
    }
  }
}

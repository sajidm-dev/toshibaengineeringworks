import 'package:flutter/material.dart';
import 'package:tew/core/utils/form_status.dart';
import 'package:tew/domain/entities/department.dart';
import 'package:tew/domain/entities/issuance.dart';
import 'package:tew/domain/entities/issuance_details.dart';
import 'package:tew/domain/entities/issuance_item_details.dart';
import 'package:tew/domain/entities/machine.dart';
import 'package:tew/domain/entities/spare_part.dart';
import 'package:tew/domain/repositories/issuance_repository.dart';
import 'package:tew/presentation/providers/connectivity_provider.dart';
import 'package:uuid/uuid.dart';

class IssuanceFormProvider extends ChangeNotifier {
  final IssuanceRepository _repo;
  final ConnectivityProvider _connectivity;

  IssuanceFormProvider(this._repo, this._connectivity);

  FormStatus status = FormStatus.idle;
  FormError? error;

  IssuanceTargetType targetType = IssuanceTargetType.machine;
  dynamic selectedTarget; // Macnine or Department
  final List<IssuanceItemDetails> _items = [];

  List<IssuanceItemDetails> get items => _items;

  void setTargetType(IssuanceTargetType type) {
    targetType = type;
    selectedTarget = null;
    notifyListeners();
  }

  void setTarget(dynamic target) {
    selectedTarget = target;
    notifyListeners();
  }

  void addItem(SparePart part, int quantity) {
    final index = _items.indexWhere((item) => item.sparePart.id == part.id);
    if (index != -1) {
      final existing = _items[index];
      _items[index] = IssuanceItemDetails(
        sparePart: part,
        quantity: existing.quantity + quantity,
      );
    } else {
      _items.add(IssuanceItemDetails(sparePart: part, quantity: quantity));
    }
    notifyListeners();
  }

  void removeItem(String partId) {
    _items.removeWhere((item) => item.sparePart.id == partId);
    notifyListeners();
  }

  void reset() {
    targetType = IssuanceTargetType.machine;
    selectedTarget = null;
    _items.clear();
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

  Future<IssuanceDetails?> submit() async {
    if (_isOffline()) {
      status = FormStatus.error;
      error = FormError(
        'You are offline. Please reconnect to perform actions.',
      );
      notifyListeners();
      return null;
    }
    if (selectedTarget == null) {
      status = FormStatus.error;
      error = FormError('Please select a target (${targetType.name})');
      notifyListeners();
      return null;
    }

    if (_items.isEmpty) {
      status = FormStatus.error;
      error = FormError('Please add at least one item');
      notifyListeners();
      return null;
    }

    status = FormStatus.submitting;
    error = null;
    notifyListeners();

    try {
      String targetId = '';
      if (selectedTarget is Machine) targetId = (selectedTarget as Machine).id;
      if (selectedTarget is Department) {
        targetId = (selectedTarget as Department).id;
      }
      final uuid = Uuid();
      final details = IssuanceDetails(
        issuance: Issuance(
          id: uuid.v4(),
          targetType: targetType,
          targetId: targetId,
        ),
        targetType: targetType,
        target: selectedTarget,
        items: _items,
      );

      final created = await _repo.create(details);
      status = FormStatus.success;
      notifyListeners();
      return created;
    } catch (e) {
      status = FormStatus.error;
      error = FormError('Failed to create issuance', e);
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
      error = FormError('Failed to delete issuance', e);
      notifyListeners();
      return false;
    }
  }
}

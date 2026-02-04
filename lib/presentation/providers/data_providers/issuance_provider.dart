import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tew/domain/entities/issuance_details.dart';
import 'package:tew/domain/entities/spare_part.dart';
import 'package:tew/domain/repositories/issuance_repository.dart';

class IssuanceProvider extends ChangeNotifier {
  final IssuanceRepository repository;
  StreamSubscription? _sub;

  IssuanceProvider(this.repository) {
    _init();
  }

  List<IssuanceDetails> _issuances = [];
  bool _isLoading = true;

  // Filter State
  dynamic _selectedTarget; // Machine or Department
  SparePart? _selectedPart;
  DateTime? _selectedDate;

  dynamic get selectedTarget => _selectedTarget;
  SparePart? get selectedPart => _selectedPart;
  DateTime? get selectedDate => _selectedDate;

  List<IssuanceDetails> get issuances => _issuances;
  bool get isLoading => _isLoading;

  List<IssuanceDetails> get filteredIssuances {
    return _issuances.where((iss) {
      // Target Filter
      if (_selectedTarget != null && iss.issuance.targetId != _selectedTarget.id) {
        return false;
      }

      // Date Filter
      if (_selectedDate != null) {
        final date = iss.issuance.insertedAt;
        if (date == null) return false;
        if (date.year != _selectedDate!.year ||
            date.month != _selectedDate!.month ||
            date.day != _selectedDate!.day) {
          return false;
        }
      }

      // Part Filter
      if (_selectedPart != null) {
        final matches = iss.items.any((item) => item.sparePart.id == _selectedPart!.id);
        if (!matches) return false;
      }

      return true;
    }).toList();
  }

  void setTarget(dynamic t) {
    _selectedTarget = t;
    notifyListeners();
  }

  void setPart(SparePart? p) {
    _selectedPart = p;
    notifyListeners();
  }

  void setDate(DateTime? d) {
    _selectedDate = d;
    notifyListeners();
  }

  void clearFilters() {
    _selectedTarget = null;
    _selectedPart = null;
    _selectedDate = null;
    notifyListeners();
  }

  void _init() {
    _sub = repository.watchAll().listen((data) {
      _issuances = data;
      _isLoading = false;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

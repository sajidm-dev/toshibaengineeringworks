import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tew/domain/entities/machine.dart';
import 'package:tew/domain/repositories/machine_repository.dart';

class MachineProvider extends ChangeNotifier {
  final MachineRepository repository;
  StreamSubscription? _sub;

  MachineProvider(this.repository) {
    _init();
  }

  List<Machine> _machines = [];
  bool _isLoading = true;
  String _searchQuery = '';

  List<Machine> get machines => _machines;
  bool get isLoading => _isLoading;

  List<Machine> get filteredMachines {
    if (_searchQuery.isEmpty) return _machines;
    return _machines.where((m) {
      return m.name?.toLowerCase().contains(_searchQuery) ?? false;
    }).toList();
  }

  void setSearch(String query) {
    _searchQuery = query.toLowerCase();
    notifyListeners();
  }

  void _init() {
    _sub = repository.watchAll().listen((data) {
      _machines = data;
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

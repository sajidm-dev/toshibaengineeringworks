import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tew/domain/entities/dashboard_stats.dart';
import 'package:tew/domain/entities/spare_part_with_stock.dart';
import 'package:tew/domain/repositories/dashboard_repository.dart';
import 'package:tew/presentation/providers/data_providers/spare_part_provider.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardRepository repository;
  final SparePartProvider sparePartProvider;
  StreamSubscription? _sub;

  DashboardProvider({
    required this.repository,
    required this.sparePartProvider,
  }) {
    _init();
    sparePartProvider.addListener(notifyListeners);
  }

  DashboardStats _stats = DashboardStats.empty();
  bool _isLoading = true;
  bool _isLowStockSummaryHidden = false;
  final Set<String> _dismissedAlerts = {};

  DashboardStats get stats => _stats;
  bool get isLoading => _isLoading;
  bool get isLowStockSummaryHidden => _isLowStockSummaryHidden;

  List<SparePartWithStock> get lowStockParts {
    return sparePartProvider.parts
        .where((p) => p.quantity <= p.sparePart.lowLimit)
        .where((p) => !_dismissedAlerts.contains(p.sparePart.id))
        .toList();
  }

  void dismissAlert(String partId) {
    _dismissedAlerts.add(partId);
    notifyListeners();
  }

  void hideLowStockSummary() {
    _isLowStockSummaryHidden = true;
    notifyListeners();
  }

  void _init() {
    _sub = repository.watchStats().listen((data) {
      _stats = data;
      _isLoading = false;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    sparePartProvider.removeListener(notifyListeners);
    super.dispose();
  }
}

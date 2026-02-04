import 'package:isar/isar.dart';
import 'package:intl/intl.dart';
import 'package:async/async.dart';
import 'package:tew/core/utils/data_source.dart';
import 'package:tew/data/models/invoice_model.dart';
import 'package:tew/data/models/invoice_item_model.dart';
import 'package:tew/data/models/issuance_model.dart';
import 'package:tew/data/models/issuance_item_model.dart';
import 'package:tew/data/models/spare_part_model.dart';
import 'package:tew/domain/entities/dashboard_stats.dart';
import 'package:tew/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final _isar = DataSource.isar;

  @override
  Future<DashboardStats> getStats() async {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final monthStart = DateTime(now.year, now.month, 1);

    final invoices = await _isar.invoiceModels.where().findAll();
    final invoiceItems = await _isar.invoiceItemModels.where().findAll();
    final issuances = await _isar.issuanceModels.where().findAll();
    final issuanceItems = await _isar.issuanceItemModels.where().findAll();
    final spareParts = await _isar.sparePartModels.where().findAll();

    // Map IDs to Dates for faster lookup
    final invoiceDates = {for (var i in invoices) i.remoteId: i.insertedAt};
    final issuanceDates = {for (var i in issuances) i.remoteId: i.insertedAt};

    double totalPurchased = 0;
    double purchasedThisMonth = 0;
    double purchasedToday = 0;

    for (var item in invoiceItems) {
      final date = invoiceDates[item.invoiceId];
      if (date == null) continue;

      final qty = item.quantity.toDouble();
      totalPurchased += qty;
      if (date.isAfter(monthStart) || date.isAtSameMomentAs(monthStart)) {
        purchasedThisMonth += qty;
      }
      if (date.isAfter(todayStart) || date.isAtSameMomentAs(todayStart)) {
        purchasedToday += qty;
      }
    }

    double totalIssued = 0;
    double issuedThisMonth = 0;
    double issuedToday = 0;

    // Track top parts
    final Map<String, double> partIssuanceMap = {};

    for (var item in issuanceItems) {
      final date = issuanceDates[item.issuanceId];
      if (date == null) continue;

      final qty = item.quantity.toDouble();
      totalIssued += qty;
      if (date.isAfter(monthStart) || date.isAtSameMomentAs(monthStart)) {
        issuedThisMonth += qty;
        partIssuanceMap[item.sparePartId] = (partIssuanceMap[item.sparePartId] ?? 0) + qty;
      }
      if (date.isAfter(todayStart) || date.isAtSameMomentAs(todayStart)) {
        issuedToday += qty;
      }
    }

    // Top Parts
    final topParts = partIssuanceMap.entries
        .map((e) {
          final part = spareParts.firstWhere((p) => p.remoteId == e.key, orElse: () => SparePartModel()..name = 'Unknown');
          return TopPart(partName: part.name ?? 'Unknown', totalIssuedQty: e.value);
        })
        .toList()
      ..sort((a, b) => b.totalIssuedQty.compareTo(a.totalIssuedQty));

    // Daily Activity last 7 days
    final List<DailyActivity> recentActivity = [];
    for (int i = 6; i >= 0; i--) {
      final day = todayStart.subtract(Duration(days: i));
      final nextDay = day.add(const Duration(days: 1));

      double dPurchased = 0;
      for (var item in invoiceItems) {
        final date = invoiceDates[item.invoiceId];
        if (date != null && date.isAfter(day.subtract(const Duration(milliseconds: 1))) && date.isBefore(nextDay)) {
          dPurchased += item.quantity;
        }
      }

      double dIssued = 0;
      for (var item in issuanceItems) {
        final date = issuanceDates[item.issuanceId];
        if (date != null && date.isAfter(day.subtract(const Duration(milliseconds: 1))) && date.isBefore(nextDay)) {
          dIssued += item.quantity;
        }
      }

      recentActivity.add(DailyActivity(date: day, purchasedQty: dPurchased, issuedQty: dIssued));
    }

    return DashboardStats(
      totalPurchasedQty: totalPurchased,
      purchasedThisMonthQty: purchasedThisMonth,
      purchasedTodayQty: purchasedToday,
      totalIssuedQty: totalIssued,
      issuedThisMonthQty: issuedThisMonth,
      issuedTodayQty: issuedToday,
      monthName: DateFormat('MMMM').format(now),
      recentActivity: recentActivity,
      topParts: topParts.take(5).toList(),
    );
  }

  @override
  Stream<DashboardStats> watchStats() {
    return StreamGroup.merge([
      Stream.value(null),
      _isar.invoiceModels.watchLazy(),
      _isar.invoiceItemModels.watchLazy(),
      _isar.issuanceModels.watchLazy(),
      _isar.issuanceItemModels.watchLazy(),
    ]).asyncMap((_) => getStats());
  }
}

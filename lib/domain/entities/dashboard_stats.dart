class DashboardStats {
  final double totalPurchasedQty;
  final double purchasedThisMonthQty;
  final double purchasedTodayQty;
  final double totalIssuedQty;
  final double issuedThisMonthQty;
  final double issuedTodayQty;
  final String monthName;
  final List<DailyActivity> recentActivity;
  final List<TopPart> topParts;

  const DashboardStats({
    required this.totalPurchasedQty,
    required this.purchasedThisMonthQty,
    required this.purchasedTodayQty,
    required this.totalIssuedQty,
    required this.issuedThisMonthQty,
    required this.issuedTodayQty,
    required this.monthName,
    required this.recentActivity,
    required this.topParts,
  });

  factory DashboardStats.empty() {
    final now = DateTime.now();
    final monthName = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ][now.month - 1];
    
    return DashboardStats(
      totalPurchasedQty: 0,
      purchasedThisMonthQty: 0,
      purchasedTodayQty: 0,
      totalIssuedQty: 0,
      issuedThisMonthQty: 0,
      issuedTodayQty: 0,
      monthName: monthName,
      recentActivity: [],
      topParts: [],
    );
  }
}

class DailyActivity {
  final DateTime date;
  final double purchasedQty;
  final double issuedQty;

  const DailyActivity({
    required this.date,
    required this.purchasedQty,
    required this.issuedQty,
  });
}

class TopPart {
  final String partName;
  final double totalIssuedQty;

  const TopPart({
    required this.partName,
    required this.totalIssuedQty,
  });
}

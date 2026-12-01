/// Port of `Feature1/lib/projection.ts` — pure math, no UI.
class ProjectionInputs {
  const ProjectionInputs({
    required this.growthRate,
    required this.startingMRR,
    required this.churnRate,
    required this.cogsPercent,
    required this.marketingSpend,
    required this.payroll,
    required this.forecastMonths,
  });
  final double growthRate, startingMRR, churnRate, cogsPercent, marketingSpend, payroll;
  final int forecastMonths;
}

class MonthRow {
  const MonthRow({
    required this.month,
    required this.revenue,
    required this.expenses,
    required this.grossMargin,
    required this.netProfit,
  });
  final int month;
  final double revenue, expenses, grossMargin, netProfit;
}

List<MonthRow> calcMonthlyData(ProjectionInputs i) {
  final rows = <MonthRow>[];
  var prevMRR = i.startingMRR;
  for (var m = 1; m <= i.forecastMonths; m++) {
    final mrr = prevMRR * (1 + i.growthRate / 100) * (1 - i.churnRate / 100);
    final revenue = mrr;
    final cogs = revenue * (i.cogsPercent / 100);
    final expenses = cogs + i.marketingSpend + i.payroll;
    final grossMargin = revenue > 0 ? ((revenue - cogs) / revenue) * 100 : 0.0;
    rows.add(MonthRow(
      month: m,
      revenue: revenue,
      expenses: expenses,
      grossMargin: grossMargin,
      netProfit: revenue - expenses,
    ));
    prevMRR = mrr;
  }
  return rows;
}

int? calcBreakeven(ProjectionInputs i) {
  for (final r in calcMonthlyData(i)) {
    if (r.netProfit >= 0) return r.month;
  }
  return null;
}

double calcARR(ProjectionInputs i) {
  final rows = calcMonthlyData(i);
  return rows.isEmpty ? 0 : rows.last.revenue * 12;
}

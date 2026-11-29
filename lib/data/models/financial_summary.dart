class FinancialSummary {
  final int totalIncome;
  final int totalExpense;

  const FinancialSummary({
    this.totalIncome = 0,
    this.totalExpense = 0,
  });

  int get balance => totalIncome - totalExpense;
}

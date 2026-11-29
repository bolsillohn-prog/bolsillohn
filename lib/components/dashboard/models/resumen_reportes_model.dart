class ResumenReportesModel {
  final double income;
  final double expense;
  final double balance;
  final int transactionsCount;
  final String periodLabel;

  ResumenReportesModel({
    required this.income,
    required this.expense,
    required this.balance,
    required this.transactionsCount,
    required this.periodLabel,
  });

  factory ResumenReportesModel.fromJson(Map<String, dynamic> json) {
    final periodo = json['period'];
    return ResumenReportesModel(
      income: double.tryParse(json['income']?.toString() ?? '') ?? 0,
      expense: double.tryParse(json['expense']?.toString() ?? '') ?? 0,
      balance: double.tryParse(json['balance']?.toString() ?? '') ?? 0,
      transactionsCount: json['transactions_count'] is int ? json['transactions_count'] : 0,
      periodLabel: periodo is Map ? (periodo['label']?.toString() ?? '') : '',
    );
  }
}

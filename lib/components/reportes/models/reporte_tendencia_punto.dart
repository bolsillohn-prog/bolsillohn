// Forma de GET /reports/trend/: una lista directa (sin envoltorio), cada
// punto con fecha de inicio/fin del periodo.
// [ { "label": "...", "start": "2026-12-01", "end": "2026-12-31",
//     "income": "...", "expense": "...", "balance": "..." } ]
class ReporteTendenciaPunto {
  final DateTime mes;
  final double income;
  final double expense;

  ReporteTendenciaPunto({
    required this.mes,
    required this.income,
    required this.expense,
  });

  factory ReporteTendenciaPunto.fromJson(Map<String, dynamic> json) {
    final inicio = DateTime.tryParse(json['start']?.toString() ?? '');
    return ReporteTendenciaPunto(
      mes: inicio ?? DateTime.now(),
      income: double.tryParse(json['income']?.toString() ?? '') ?? 0,
      expense: double.tryParse(json['expense']?.toString() ?? '') ?? 0,
    );
  }
}

List<ReporteTendenciaPunto> listaTendenciaDesde(dynamic data) {
  if (data is! List) return [];
  return data
      .whereType<Map<String, dynamic>>()
      .map(ReporteTendenciaPunto.fromJson)
      .toList();
}

String? _idDe(dynamic valor) {
  if (valor == null) return null;
  if (valor is Map) return valor['id']?.toString();
  return valor.toString();
}

class PresupuestoModel {
  final String id;
  final String? categoryId;
  final String? categoryName;
  final double amountLimit;
  final double spent;
  final double remaining;
  final double percent;
  final String status; // ok | warning | exceeded
  final DateTime? periodStart;
  final DateTime? periodEnd;

  PresupuestoModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.amountLimit,
    required this.spent,
    required this.remaining,
    required this.percent,
    required this.status,
    this.periodStart,
    this.periodEnd,
  });

  factory PresupuestoModel.fromJson(Map<String, dynamic> json) => PresupuestoModel(
        id: json['id']?.toString() ?? '',
        categoryId: _idDe(json['category']),
        categoryName: json['category_name']?.toString(),
        amountLimit: double.tryParse(json['amount_limit']?.toString() ?? '') ?? 0,
        spent: double.tryParse(json['spent']?.toString() ?? '') ?? 0,
        remaining: double.tryParse(json['remaining']?.toString() ?? '') ?? 0,
        percent: double.tryParse(json['percent']?.toString() ?? '') ?? 0,
        status: json['status']?.toString() ?? 'ok',
        periodStart: DateTime.tryParse(json['period_start']?.toString() ?? ''),
        periodEnd: DateTime.tryParse(json['period_end']?.toString() ?? ''),
      );

  // El presupuesto total es el que no tiene categoria asociada.
  bool get esTotal => categoryId == null;
}

class PresupuestoModel {
  final String id;
  final String? categoryName;
  final double amountLimit;
  final double spent;
  final double remaining;
  final double percent;
  final String status; // ok | warning | exceeded

  PresupuestoModel({
    required this.id,
    required this.categoryName,
    required this.amountLimit,
    required this.spent,
    required this.remaining,
    required this.percent,
    required this.status,
  });

  factory PresupuestoModel.fromJson(Map<String, dynamic> json) => PresupuestoModel(
        id: json['id']?.toString() ?? '',
        categoryName: json['category_name']?.toString(),
        amountLimit: double.tryParse(json['amount_limit']?.toString() ?? '') ?? 0,
        spent: double.tryParse(json['spent']?.toString() ?? '') ?? 0,
        remaining: double.tryParse(json['remaining']?.toString() ?? '') ?? 0,
        percent: double.tryParse(json['percent']?.toString() ?? '') ?? 0,
        status: json['status']?.toString() ?? 'ok',
      );

  // El presupuesto total es el que no tiene categoria asociada.
  bool get esTotal => categoryName == null;
}

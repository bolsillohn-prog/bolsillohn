String? _idDe(dynamic valor) {
  if (valor == null) return null;
  if (valor is Map) return valor['id']?.toString();
  return valor.toString();
}

class PagoRecurrenteModel {
  final String id;
  final String name;
  final String type; // expense | income
  final double amount;
  final String accountId;
  final String? categoryId;
  final String frequency; // weekly | biweekly | monthly | quarterly | yearly
  final DateTime? nextDueDate;
  final int remindDaysBefore;
  final bool autoRegister;

  PagoRecurrenteModel({
    required this.id,
    required this.name,
    required this.type,
    required this.amount,
    required this.accountId,
    this.categoryId,
    required this.frequency,
    this.nextDueDate,
    this.remindDaysBefore = 0,
    this.autoRegister = false,
  });

  factory PagoRecurrenteModel.fromJson(Map<String, dynamic> json) => PagoRecurrenteModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        type: json['type']?.toString() ?? 'expense',
        amount: double.tryParse(json['amount']?.toString() ?? '') ?? 0,
        accountId: _idDe(json['account']) ?? '',
        categoryId: _idDe(json['category']),
        frequency: json['frequency']?.toString() ?? 'monthly',
        nextDueDate: DateTime.tryParse(json['next_due_date']?.toString() ?? ''),
        remindDaysBefore: json['remind_days_before'] is int ? json['remind_days_before'] : 0,
        autoRegister: json['auto_register'] == true,
      );

  static const Map<String, String> etiquetasFrecuencia = {
    'weekly': 'Semanal',
    'biweekly': 'Quincenal',
    'monthly': 'Mensual',
    'quarterly': 'Trimestral',
    'yearly': 'Anual',
  };

  String get frecuenciaEtiqueta => etiquetasFrecuencia[frequency] ?? frequency;
}

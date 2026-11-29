// Extrae un id tanto si el backend devuelve el campo plano (un string/uuid)
// como si devuelve el objeto anidado (por ejemplo {"id": "...", "name": "..."}).
String? _idDe(dynamic valor) {
  if (valor == null) return null;
  if (valor is Map) return valor['id']?.toString();
  return valor.toString();
}

class TransaccionModel {
  final String id;
  final String type; // expense | income | transfer
  final double amount;
  final DateTime date;
  final String accountId;
  final String? toAccountId;
  final String? categoryId;
  final String? note;
  final DateTime? createdAt;

  TransaccionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.accountId,
    this.toAccountId,
    this.categoryId,
    this.note,
    this.createdAt,
  });

  factory TransaccionModel.fromJson(Map<String, dynamic> json) => TransaccionModel(
        id: json['id']?.toString() ?? '',
        type: json['type']?.toString() ?? 'expense',
        amount: double.tryParse(json['amount']?.toString() ?? '') ?? 0,
        date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
        accountId: _idDe(json['account']) ?? '',
        toAccountId: _idDe(json['to_account']),
        categoryId: _idDe(json['category']),
        note: json['note']?.toString(),
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      );

  bool get esGasto => type == 'expense';
  bool get esIngreso => type == 'income';
  bool get esTransferencia => type == 'transfer';
}

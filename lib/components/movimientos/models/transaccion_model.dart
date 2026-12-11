// Extrae un id tanto si el backend devuelve el campo plano (un string/uuid)
// como si devuelve el objeto anidado (por ejemplo {"id": "...", "name": "..."}).
String? _idDe(dynamic valor) {
  if (valor == null) return null;
  if (valor is Map) return valor['id']?.toString();
  return valor.toString();
}

// El JSON trae el nombre/color/icono de la categoria y el nombre de la
// cuenta ya incluidos, para no depender de que esa categoria o cuenta sigan
// activas.
class TransaccionModel {
  final String id;
  final String type; // expense | income | transfer
  final double amount;
  final DateTime date;
  final String accountId;
  final String? accountName;
  final String? toAccountId;
  final String? toAccountName;
  final String? categoryId;
  final String? categoryName;
  final String? categoryColor;
  final String? categoryIcon;
  final String? note;
  final bool hasReceipt;
  final DateTime? createdAt;

  TransaccionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.accountId,
    this.accountName,
    this.toAccountId,
    this.toAccountName,
    this.categoryId,
    this.categoryName,
    this.categoryColor,
    this.categoryIcon,
    this.note,
    this.hasReceipt = false,
    this.createdAt,
  });

  factory TransaccionModel.fromJson(Map<String, dynamic> json) =>
      TransaccionModel(
        id: json['id']?.toString() ?? '',
        type: json['type']?.toString() ?? 'expense',
        amount: double.tryParse(json['amount']?.toString() ?? '') ?? 0,
        date:
            DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
        accountId: _idDe(json['account']) ?? '',
        accountName: json['account_name']?.toString(),
        toAccountId: _idDe(json['to_account']),
        toAccountName: json['to_account_name']?.toString(),
        categoryId: _idDe(json['category']),
        categoryName: json['category_name']?.toString(),
        categoryColor: json['category_color']?.toString(),
        categoryIcon: json['category_icon']?.toString(),
        note: json['note']?.toString(),
        hasReceipt: json['has_receipt'] == true,
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      );

  bool get esGasto => type == 'expense';
  bool get esIngreso => type == 'income';
  bool get esTransferencia => type == 'transfer';
}

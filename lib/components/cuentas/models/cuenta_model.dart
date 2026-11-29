class CuentaModel {
  final String id;
  final String name;
  final String type; // cash | bank | card | savings
  final double initialBalance;
  final double currentBalance;
  final bool isArchived;
  final bool includeInTotal;
  final String color;
  final String icon;

  CuentaModel({
    required this.id,
    required this.name,
    required this.type,
    required this.initialBalance,
    required this.currentBalance,
    required this.isArchived,
    required this.includeInTotal,
    required this.color,
    required this.icon,
  });

  factory CuentaModel.fromJson(Map<String, dynamic> json) => CuentaModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        type: json['type']?.toString() ?? 'cash',
        initialBalance: double.tryParse(json['initial_balance']?.toString() ?? '') ?? 0,
        currentBalance: double.tryParse(json['current_balance']?.toString() ?? '') ?? 0,
        isArchived: json['is_archived'] == true,
        includeInTotal: json['include_in_total'] != false,
        color: json['color']?.toString() ?? '#334155',
        icon: json['icon']?.toString() ?? 'wallet',
      );

  static String iconoPorTipo(String type) {
    switch (type) {
      case 'bank':
        return 'bank';
      case 'card':
        return 'card';
      case 'savings':
        return 'dollar';
      default:
        return 'cash';
    }
  }

  static String etiquetaTipo(String type) {
    switch (type) {
      case 'bank':
        return 'Cuenta bancaria';
      case 'card':
        return 'Tarjeta de crédito';
      case 'savings':
        return 'Cuenta de ahorros';
      default:
        return 'Efectivo';
    }
  }
}

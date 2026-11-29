class ResumenCuentasModel {
  final double totalBalance;
  final Map<String, double> byType;
  final int accountsCount;
  final String currency;

  ResumenCuentasModel({
    required this.totalBalance,
    required this.byType,
    required this.accountsCount,
    required this.currency,
  });

  factory ResumenCuentasModel.fromJson(Map<String, dynamic> json) {
    final porTipo = <String, double>{};
    final mapa = json['by_type'];
    if (mapa is Map) {
      mapa.forEach((k, v) {
        porTipo[k.toString()] = double.tryParse(v.toString()) ?? 0;
      });
    }
    return ResumenCuentasModel(
      totalBalance: double.tryParse(json['total_balance']?.toString() ?? '') ?? 0,
      byType: porTipo,
      accountsCount: json['accounts_count'] is int ? json['accounts_count'] : 0,
      currency: json['currency']?.toString() ?? 'HNL',
    );
  }
}

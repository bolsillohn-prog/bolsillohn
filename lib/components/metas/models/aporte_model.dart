class AporteModel {
  final String id;
  final double amount;
  final DateTime date;
  final String? note;

  AporteModel({
    required this.id,
    required this.amount,
    required this.date,
    this.note,
  });

  factory AporteModel.fromJson(Map<String, dynamic> json) => AporteModel(
        id: json['id']?.toString() ?? '',
        amount: double.tryParse(json['amount']?.toString() ?? '') ?? 0,
        date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
        note: json['note']?.toString(),
      );
}

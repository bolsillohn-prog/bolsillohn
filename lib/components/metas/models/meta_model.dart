class MetaModel {
  final String id;
  final String name;
  final double targetAmount;
  final DateTime? targetDate;
  final double savedAmount;
  final double remaining;
  final double percent;
  final bool isCompleted;

  MetaModel({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.targetDate,
    required this.savedAmount,
    required this.remaining,
    required this.percent,
    required this.isCompleted,
  });

  factory MetaModel.fromJson(Map<String, dynamic> json) => MetaModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        targetAmount: double.tryParse(json['target_amount']?.toString() ?? '') ?? 0,
        targetDate: DateTime.tryParse(json['target_date']?.toString() ?? ''),
        savedAmount: double.tryParse(json['saved_amount']?.toString() ?? '') ?? 0,
        remaining: double.tryParse(json['remaining']?.toString() ?? '') ?? 0,
        percent: double.tryParse(json['percent']?.toString() ?? '') ?? 0,
        isCompleted: json['is_completed'] == true,
      );
}

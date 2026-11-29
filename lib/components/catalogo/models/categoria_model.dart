class CategoriaModel {
  final String id;
  final String name;
  final String kind; // expense | income
  final String icon;
  final String color;
  final bool isDefault;

  CategoriaModel({
    required this.id,
    required this.name,
    required this.kind,
    required this.icon,
    required this.color,
    required this.isDefault,
  });

  factory CategoriaModel.fromJson(Map<String, dynamic> json) => CategoriaModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        kind: json['kind']?.toString() ?? 'expense',
        icon: json['icon']?.toString() ?? 'tag',
        color: json['color']?.toString() ?? '#334155',
        isDefault: json['is_default'] == true,
      );
}

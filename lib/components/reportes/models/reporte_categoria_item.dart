// Forma de GET /reports/by-category/:
// { "period": {...}, "total": "...", "items": [
//     { "category": "<uuid>", "name": "...", "color": "...", "icon": "...", "total": "...", "percent": ... }
// ] }
class ReporteCategoriaItem {
  final String? categoryId;
  final String categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final double amount;
  final double percent;

  ReporteCategoriaItem({
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    required this.amount,
    required this.percent,
  });

  factory ReporteCategoriaItem.fromJson(Map<String, dynamic> json) =>
      ReporteCategoriaItem(
        categoryId: json['category']?.toString(),
        categoryName: json['name']?.toString() ?? 'Sin categoría',
        categoryIcon: json['icon']?.toString(),
        categoryColor: json['color']?.toString(),
        amount: double.tryParse(json['total']?.toString() ?? '') ?? 0,
        percent: double.tryParse(json['percent']?.toString() ?? '') ?? 0,
      );
}

class ReporteCategorias {
  final double total;
  final List<ReporteCategoriaItem> items;

  ReporteCategorias({required this.total, required this.items});

  factory ReporteCategorias.fromJson(Map<String, dynamic> json) =>
      ReporteCategorias(
        total: double.tryParse(json['total']?.toString() ?? '') ?? 0,
        items: (json['items'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(ReporteCategoriaItem.fromJson)
            .toList(),
      );
}

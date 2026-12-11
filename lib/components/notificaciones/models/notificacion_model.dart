class NotificacionModel {
  final String id;
  final String kind;
  final String title;
  final String body;
  final bool isRead;
  final DateTime createdAt;

  NotificacionModel({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificacionModel.fromJson(Map<String, dynamic> json) => NotificacionModel(
        id: json['id']?.toString() ?? '',
        kind: json['kind']?.toString() ?? 'broadcast',
        title: json['title']?.toString() ?? '',
        body: json['body']?.toString() ?? '',
        isRead: json['is_read'] == true,
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      );
}

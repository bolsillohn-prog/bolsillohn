class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String authProvider;
  final bool isEmailVerified;
  final int cutoffDay;
  final String theme;
  final bool notificationsEnabled;
  final bool weeklySummaryEnabled;
  final String currency;
  final bool hasPassword;

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.authProvider,
    required this.isEmailVerified,
    required this.cutoffDay,
    required this.theme,
    required this.notificationsEnabled,
    required this.weeklySummaryEnabled,
    required this.currency,
    required this.hasPassword,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        fullName: json['full_name']?.toString() ?? '',
        authProvider: json['auth_provider']?.toString() ?? 'email',
        isEmailVerified: json['is_email_verified'] == true,
        cutoffDay: json['cutoff_day'] is int ? json['cutoff_day'] : 1,
        theme: json['theme']?.toString() ?? 'system',
        notificationsEnabled: json['notifications_enabled'] != false,
        weeklySummaryEnabled: json['weekly_summary_enabled'] != false,
        currency: json['currency']?.toString() ?? 'HNL',
        hasPassword: json['has_password'] != false,
      );

  bool get loginWithGoogle => authProvider == 'google';
}

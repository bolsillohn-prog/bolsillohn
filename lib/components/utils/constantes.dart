// Configuracion de la API 
String hostApi = 'api.runforce.space';
String apiPrefix = '/api/v1';

// Autenticacion
String endpointRegister = '$apiPrefix/auth/register/';
String endpointVerifyEmail = '$apiPrefix/auth/verify-email/';
String endpointResendOtp = '$apiPrefix/auth/resend-otp/';
String endpointLogin = '$apiPrefix/auth/login/';
String endpointGoogle = '$apiPrefix/auth/google/';
String endpointTokenRefresh = '$apiPrefix/auth/token/refresh/';
String endpointLogout = '$apiPrefix/auth/logout/';
String endpointLogoutAll = '$apiPrefix/auth/logout-all/';
String endpointPasswordForgot = '$apiPrefix/auth/password/forgot/';
String endpointPasswordReset = '$apiPrefix/auth/password/reset/';
String endpointPasswordChange = '$apiPrefix/auth/password/change/';

// Perfil
String endpointMe = '$apiPrefix/me/';
String endpointMeExport = '$apiPrefix/me/export/';
String endpointMeDevices = '$apiPrefix/me/devices/';

// Catalogo
String endpointCategories = '$apiPrefix/categories/';
String endpointCategoryDetail(String id) => '$apiPrefix/categories/$id/';
String endpointLegal = '$apiPrefix/legal/';
String endpointLegalDoc(String doc) => '$apiPrefix/legal/$doc/';

// Cuentas
String endpointAccounts = '$apiPrefix/accounts/';
String endpointAccountDetail(String id) => '$apiPrefix/accounts/$id/';
String endpointAccountArchive(String id) => '$apiPrefix/accounts/$id/archive/';
String endpointAccountUnarchive(String id) =>
    '$apiPrefix/accounts/$id/unarchive/';
String endpointAccountsSummary = '$apiPrefix/accounts/summary/';

// Movimientos
String endpointTransactions = '$apiPrefix/transactions/';
String endpointTransactionDetail(String id) =>
    '$apiPrefix/transactions/$id/';
String endpointTransactionReceipt(String id) =>
    '$apiPrefix/transactions/$id/receipt/';

// Presupuestos
String endpointBudgets = '$apiPrefix/budgets/';
String endpointBudgetDetail(String id) => '$apiPrefix/budgets/$id/';

// Metas de ahorro
String endpointGoals = '$apiPrefix/goals/';
String endpointGoalDetail(String id) => '$apiPrefix/goals/$id/';
String endpointGoalContributions(String id) =>
    '$apiPrefix/goals/$id/contributions/';
String endpointGoalContributionDetail(String id, String cid) =>
    '$apiPrefix/goals/$id/contributions/$cid/';

// Pagos recurrentes
String endpointRecurringPayments = '$apiPrefix/recurring-payments/';
String endpointRecurringPaymentDetail(String id) =>
    '$apiPrefix/recurring-payments/$id/';
String endpointRecurringPaymentRegister(String id) =>
    '$apiPrefix/recurring-payments/$id/register/';
String endpointRecurringPaymentSkip(String id) =>
    '$apiPrefix/recurring-payments/$id/skip/';

// Reportes
String endpointReportsSummary = '$apiPrefix/reports/summary/';
String endpointReportsByCategory = '$apiPrefix/reports/by-category/';
String endpointReportsTrend = '$apiPrefix/reports/trend/';
String endpointReportsExport = '$apiPrefix/reports/export/';

// Notificaciones
String endpointNotifications = '$apiPrefix/notifications/';
String endpointNotificationsUnreadCount =
    '$apiPrefix/notifications/unread-count/';
String endpointNotificationRead(String id) =>
    '$apiPrefix/notifications/$id/read/';
String endpointNotificationsReadAll = '$apiPrefix/notifications/read-all/';

// Estado del servicio (fuera de /api/v1)
String endpointHealth = '/health/';

// Preferencias locales (SharedPreferences)
String prefOnboardingSeen = 'onboarding_seen';
String prefThemeMode = 'theme_mode';

// Almacenamiento seguro (tokens)
String storageAccessToken = 'access_token';
String storageRefreshToken = 'refresh_token';

class AppConfig {
  // API Configuration
  // TODO: Update this to your backend URL
  // For local testing: 'https://localhost:7228/api' (Backend running on 7228)
  // For production: 'https://your-backend.azurewebsites.net/api'
  static const String baseUrl = 'https://localhost:7228/api';
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // JWT Configuration
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';
  
  // BUITEMS Configuration
  static const String allowedEmailDomain = '@student.buitms.edu.pk';
  static const String universityName = 'BUITEMS Medical Center';
  
  // App Configuration
  static const String appName = 'Medi-AI';
  static const String appVersion = '1.0.0';
  
  // Cache Configuration
  static const Duration cacheMaxAge = Duration(minutes: 5);
  
  // Notification Configuration
  static const String fcmTopicAll = 'all_users';
  static const String fcmTopicStudents = 'students';
  static const String fcmTopicDoctors = 'doctors';
  
  // Backend Integration Status
  static const bool useRealBackend = true; // Set to false for mock data
}

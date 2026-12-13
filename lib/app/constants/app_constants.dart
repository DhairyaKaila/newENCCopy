class AppConstants {
  static const String appName = 'ENC';
  static const String defaultAvatar = 'assets/images/img1.jpg';
  static const int minPasswordLength = 6;
  
  // API Base URL
  // For Android Emulator: use 'http://10.0.2.2:5250'
  // For Real Device: use 'http://YOUR_PC_IP:5250' (e.g., 'http://192.168.1.100:5250')
  // For Web/Desktop: use 'http://localhost:5250'
  static const String apiBaseUrl = 'http://10.72.96.3:5217/api';
  
  // Storage Keys
  static const String userIdKey = 'user_id';
  static const String userNameKey = 'user_name';
  static const String userEmailKey = 'user_email';
  static const String userMobileKey = 'user_mobile';
  static const String userUsernameKey = 'user_username';
  static const String userIdStoredAtKey = 'user_id_stored_at';
  static const String userRoleKey = 'user_role';
  static const String userIsActiveKey = 'user_is_active';
  static const String userCreatedDateKey = 'user_created_date';
  static const String userModifiedDateKey = 'user_modified_date';
  static const String authTokenKey = 'auth_token';
}

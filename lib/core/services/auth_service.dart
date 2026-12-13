import 'package:enc/app/constants/app_constants.dart';
import 'package:enc/core/services/storage_service.dart';

class AuthService {
  static AuthService? _instance;
  
  AuthService._();
  
  static Future<AuthService> getInstance() async {
    _instance ??= AuthService._();
    return _instance!;
  }
  
  Future<bool> isLoggedIn() async {
    final storageService = await StorageService.getInstance();
    final token = storageService.getString(AppConstants.authTokenKey);
    return token != null && token.isNotEmpty;
  }
  
  Future<void> logout() async {
    final storageService = await StorageService.getInstance();
    await storageService.clear();
  }
}

import 'package:get/get.dart';
import 'package:enc/core/services/storage_service.dart';
import 'package:enc/core/services/auth_service.dart';
import 'package:enc/app/constants/app_constants.dart';

class ProfileController extends GetxController {
  // Reactive variables
  var userName = ''.obs;
  var userEmail = ''.obs;
  var userMobile = ''.obs;
  var userUsername = ''.obs;
  var userRole = ''.obs;
  var userIsActive = true.obs;
  var userCreatedDate = ''.obs;
  var userModifiedDate = ''.obs;
  var userId = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final storageService = await StorageService.getInstance();
    userName.value = storageService.getString(AppConstants.userNameKey) ?? '';
    userEmail.value = storageService.getString(AppConstants.userEmailKey) ?? '';
    userMobile.value = storageService.getString(AppConstants.userMobileKey) ?? '';
    userUsername.value = storageService.getString(AppConstants.userUsernameKey) ?? '';
    userRole.value = storageService.getString(AppConstants.userRoleKey) ?? 'User';
    userIsActive.value = storageService.getBool(AppConstants.userIsActiveKey) ?? true;
    userCreatedDate.value = storageService.getString(AppConstants.userCreatedDateKey) ?? '';
    userModifiedDate.value = storageService.getString(AppConstants.userModifiedDateKey) ?? '';
    userId.value = storageService.getInt(AppConstants.userIdKey) ?? 0;
  }

  Future<void> logout() async {
    final authService = await AuthService.getInstance();
    await authService.logout();
    Get.offAllNamed('/login');
  }
}

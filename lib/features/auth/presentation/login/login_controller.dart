import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:enc/core/services/storage_service.dart';
import 'package:enc/core/utils/validators.dart';
import 'package:enc/app/constants/app_constants.dart';

class LoginController extends GetxController {

  // Reactive variables
  var obscurePassword = true.obs;
  var isLoading = false.obs;
  
  // Login method
  Future<void> login({
    required String username,
    required String password,
  }) async {
    username = username.trim();
    
    // Validation
    if (!Validators.isNotEmpty(username)) {
      Get.snackbar(
        'Error',
        'Please enter your username',
        backgroundColor: Colors.red[400],
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    
    if (!Validators.isNotEmpty(password)) {
      Get.snackbar(
        'Error',
        'Please enter your password',
        backgroundColor: Colors.red[400],
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    
    if (!Validators.isPasswordValid(password)) {
      Get.snackbar(
        'Error',
        'Password must be at least ${AppConstants.minPasswordLength} characters long',
        backgroundColor: Colors.red[400],
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    
    // Start loading
    isLoading.value = true;

    bool shouldNavigate = false;

    try {
      // API call to signin endpoint
      final url = Uri.parse('${AppConstants.apiBaseUrl}/auth/signin');
      final requestBody = jsonEncode({
        'loginIdentifier': username,
        'password': password,
      });
      
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: requestBody,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Connection timeout. Server not responding.');
        },
      );
      
      final responseData = jsonDecode(response.body);
      if (responseData['success'] == true) {
        final data = responseData['data'] ?? {};
        final token = data['accessToken'] ?? '';
        final userData = data['user'] ?? {};

        // Store token and user data in SharedPreferences
        final storageService = await StorageService.getInstance();

        // Save token
        await storageService.setString(AppConstants.authTokenKey, token);

        // Save user data
        await storageService.setInt(AppConstants.userIdKey, userData['userId'] ?? 0);
        await storageService.setString(AppConstants.userNameKey, userData['fullName'] ?? userData['username'] ?? '');
        await storageService.setString(AppConstants.userUsernameKey, userData['username'] ?? '');
        await storageService.setString(AppConstants.userEmailKey, userData['email'] ?? '');
        await storageService.setString(AppConstants.userMobileKey, userData['mobile'] ?? '');
        await storageService.setString(AppConstants.userRoleKey, userData['role']?.toString() ?? 'User');
        await storageService.setBool(AppConstants.userIsActiveKey, userData['isActive'] ?? true);
        await storageService.setString(AppConstants.userCreatedDateKey, userData['createdDate'] ?? '');
        await storageService.setString(AppConstants.userModifiedDateKey, userData['modifiedDate'] ?? '');
        await storageService.setString(AppConstants.userIdStoredAtKey, DateTime.now().toIso8601String());

        Get.snackbar(
          'Success',
          'Login successful!',
          backgroundColor: Colors.green[400],
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );

        shouldNavigate = true;
      } else {
        // Handle error response
        final errorMessage = responseData['message'] ?? 'Login failed';
        throw Exception(errorMessage);
      }
    } catch (e) {
      String errorMessage = 'Login failed. Please try again.';
      if (e.toString().contains('Connection timeout')) {
        errorMessage = 'Connection timeout. Server not responding. Please check if the backend server is running.';
      } else if (e.toString().contains('Connection refused')) {
        errorMessage = 'Connection refused. Server may not be running or URL is incorrect.';
      } else if (e.toString().contains('Exception')) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      }
      
      Get.snackbar(
        'Error',
        errorMessage,
        backgroundColor: Colors.red[400],
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );
    } finally {
      // Only update isLoading if not navigating
      if (!shouldNavigate) {
        isLoading.value = false;
      }
    }

    // Navigate after finally block
    if (shouldNavigate) {
      Get.offAllNamed('/home');
    }
  }
  
  // Toggle password visibility
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }
  
  // Navigate to signup
  void goToSignup() {
    Get.delete<LoginController>();
    Get.toNamed('/signup');
  }
}

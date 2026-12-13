import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:enc/core/services/storage_service.dart';
import 'package:enc/core/utils/validators.dart';
import 'package:enc/app/constants/app_constants.dart';

class SignupController extends GetxController {
  
  // Reactive variables
  var obscurePassword = true.obs;
  var isLoading = false.obs;
  
  // Signup method
  Future<void> signup({
    required String username,
    required String name,
    required String email,
    required String mobile,
    required String password,
  }) async {
    username = username.trim();
    name = name.trim();
    email = email.trim();
    mobile = mobile.trim();
    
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

    if (!Validators.isNotEmpty(name)) {
      Get.snackbar(
        'Error',
        'Please enter your name',
        backgroundColor: Colors.red[400],
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    
    if (!Validators.isNotEmpty(email)) {
      Get.snackbar(
        'Error',
        'Please enter your email address',
        backgroundColor: Colors.red[400],
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    
    if (!Validators.isValidEmail(email)) {
      Get.snackbar(
        'Error',
        'Please enter a valid email address',
        backgroundColor: Colors.red[400],
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (!Validators.isNotEmpty(mobile)) {
      Get.snackbar(
        'Error',
        'Please enter your mobile number',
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
      // API call to signup endpoint
      final url = Uri.parse('${AppConstants.apiBaseUrl}/auth/signup');
      final requestBody = jsonEncode({
        'username': username,
        'password': password,
        'fullName': name,
        'email': email,
        'mobile': mobile,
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

      // Print response to console
      print('Signup Response Status Code: ${response.statusCode}');
      print('Signup Response Body: ${response.body}');

      final responseData = jsonDecode(response.body);
      if (responseData['success'] == true) {
        final data = responseData['data'] ?? {};
        final token = data['accessToken'] ?? '';
        final userData = data['user'] ?? {};

        if (token.isNotEmpty) {
          // Store token and user data in SharedPreferences
          final storageService = await StorageService.getInstance();

          // Save token
          await storageService.setString(AppConstants.authTokenKey, token);

          // Save user data from API response
          await storageService.setInt(AppConstants.userIdKey, userData['userId'] ?? 0);
          await storageService.setString(AppConstants.userNameKey, userData['fullName'] ?? name);
          await storageService.setString(AppConstants.userUsernameKey, userData['username'] ?? username);
          await storageService.setString(AppConstants.userEmailKey, userData['email'] ?? email);
          await storageService.setString(AppConstants.userMobileKey, userData['mobile'] ?? mobile);
          await storageService.setString(AppConstants.userRoleKey, userData['role']?.toString() ?? 'User');
          await storageService.setBool(AppConstants.userIsActiveKey, userData['isActive'] ?? true);
          await storageService.setString(AppConstants.userCreatedDateKey, userData['createdDate'] ?? '');
          await storageService.setString(AppConstants.userModifiedDateKey, userData['modifiedDate'] ?? '');
          await storageService.setString(AppConstants.userIdStoredAtKey, DateTime.now().toIso8601String());

          Get.snackbar(
            'Success',
            'Account created successfully!',
            backgroundColor: Colors.green[400],
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );

          shouldNavigate = true;
        } else {
          // Signup succeeded but no token returned — go to login
          Get.snackbar(
            'Success',
            responseData['message'] ?? 'Account created! Please login.',
            backgroundColor: Colors.green[400],
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
          goToLogin();
        }
      } else {
        final errorMessage = responseData['message'] ?? 'Registration failed';
        throw Exception(errorMessage);
      }
    } catch (e) {
      String errorMessage = 'Registration failed. Please try again.';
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
      // Only update isLoading if not navigating (to avoid updating disposed widgets)
      if (!shouldNavigate) {
        isLoading.value = false;
      }
    }
    
    // Navigate after finally block to avoid updating disposed widgets
    if (shouldNavigate) {
      Get.offAllNamed('/home');
    }
  }
  
  // Toggle password visibility
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }
  
  // Toggle confirm password visibility
  // Navigate to login
  void goToLogin() {
    Get.delete<SignupController>();
    Get.toNamed('/login');
  }
}

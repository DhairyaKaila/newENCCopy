import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:enc/core/services/storage_service.dart';
import 'package:enc/app/constants/app_constants.dart';
import '../unit_master/unit_master_controller.dart';

class AddUnitController extends GetxController {
  var isLoading = false.obs;

  void _showSnackBar(String message) {
    final context = Get.context;
    if (context == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<Unit?> updateUnit({
    required int unitID,
    required String unitName,
    required String unitSymbol,
    required String description,
    required bool isActive,
  }) async {

    // Validation
    if (unitID <= 0) {
      _showSnackBar('Invalid unit ID. Please try again.');
      return null;
    }

    if (unitName.trim().isEmpty) {
      _showSnackBar('Please enter unit name');
      return null;
    }

    if (unitSymbol.trim().isEmpty) {
      _showSnackBar('Please enter unit symbol');
      return null;
    }

    isLoading.value = true;

    try {
      // Get token and userId from SharedPreferences
      final storageService = await StorageService.getInstance();
      final token = storageService.getString(AppConstants.authTokenKey);

      if (token == null || token.isEmpty) {
        throw Exception('Authentication token not found. Please login again.');
      }

      // API call to update unit
      final url = Uri.parse('${AppConstants.apiBaseUrl}/units/$unitID');
      final requestBody = jsonEncode({
        'unitName': unitName,
        'unitSymbol': unitSymbol,
        'description': description,
        'isActive': isActive,
      });

      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: requestBody,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Connection timeout. Server not responding.');
        },
      );


      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responseData = jsonDecode(response.body);
        final unitData = responseData is Map<String, dynamic> &&
                responseData['data'] is Map<String, dynamic>
            ? (responseData['data']['data'] ?? responseData['data'])
            : responseData;

        final now = DateTime.now().toIso8601String();
        final updatedUnit = Unit(
          unitID: unitID,
          unitName: unitName.trim(),
          unitSymbol: unitSymbol.trim(),
          description: description.trim(),
          isActive: isActive,
          createdDate: unitData is Map ? (unitData['createdDate'] ?? '') : '',
          modifiedDate: unitData is Map ? (unitData['modifiedDate'] ?? now) : now,
        );
        await Future.delayed(const Duration(milliseconds: 500));
        Navigator.of(Get.context!).pop(updatedUnit);
        return updatedUnit;
      } else {
        final errorMessage = response.body.isNotEmpty
            ? (jsonDecode(response.body)['Message'] ?? jsonDecode(response.body)['message'] ?? 'Failed to update unit')
            : 'Failed to update unit';
        throw Exception(errorMessage);
      }
    } catch (e) {

      String errorMessage = 'Failed to update unit. Please try again.';
      if (e.toString().contains('Connection timeout')) {
        errorMessage = 'Connection timeout. Server not responding.';
      } else if (e.toString().contains('Connection refused')) {
        errorMessage = 'Connection refused. Server may not be running.';
      } else if (e.toString().contains('Authentication token')) {
        errorMessage = 'Authentication failed. Please login again.';
      } else if (e.toString().contains('Exception')) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      }

      _showSnackBar(errorMessage);
    } finally {
      isLoading.value = false;
    }
  }

  Future<Unit?> addUnit({
    required String unitName,
    required String unitSymbol,
    required String description,
    bool isActive = true,
  }) async {
    // Validation
    if (unitName.trim().isEmpty) {
      _showSnackBar('Please enter unit name');
      return null;
    }

    if (unitSymbol.trim().isEmpty) {
      _showSnackBar('Please enter unit symbol');
      return null;
    }

    isLoading.value = true;

    try {
      // Get token and userId from SharedPreferences
      final storageService = await StorageService.getInstance();
      final token = storageService.getString(AppConstants.authTokenKey);

      if (token == null || token.isEmpty) {
        throw Exception('Authentication token not found. Please login again.');
      }

      // API call to add unit
      final url = Uri.parse('${AppConstants.apiBaseUrl}/units');
      final requestBody = jsonEncode({
        'unitName': unitName,
        'unitSymbol': unitSymbol,
        'description': description,
        'isActive': isActive,
      });

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: requestBody,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Connection timeout. Server not responding.');
        },
      );


      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responseData = jsonDecode(response.body);
        final unitData = responseData is Map<String, dynamic> &&
                responseData['data'] is Map<String, dynamic>
            ? (responseData['data']['data'] ?? responseData['data'])
            : responseData;
        final serverUnitID = unitData is Map
            ? (unitData['unitID'] ?? unitData['UnitID'])
            : null;

        final now = DateTime.now().toIso8601String();
        final newUnit = Unit(
          unitID: serverUnitID ?? -DateTime.now().microsecondsSinceEpoch,
          unitName: unitName.trim(),
          unitSymbol: unitSymbol.trim(),
          description: description.trim(),
          isActive: isActive,
          createdDate: unitData is Map ? (unitData['createdDate'] ?? now) : now,
          modifiedDate: unitData is Map ? (unitData['modifiedDate'] ?? now) : now,
        );
        await Future.delayed(const Duration(milliseconds: 500));
        Navigator.of(Get.context!).pop(newUnit);
        return newUnit;
      } else {
        final errorMessage = response.body.isNotEmpty
            ? (jsonDecode(response.body)['Message'] ?? jsonDecode(response.body)['message'] ?? 'Failed to add unit')
            : 'Failed to add unit';
        throw Exception(errorMessage);
      }
    } catch (e) {

      String errorMessage = 'Failed to add unit. Please try again.';
      if (e.toString().contains('Connection timeout')) {
        errorMessage = 'Connection timeout. Server not responding.';
      } else if (e.toString().contains('Connection refused')) {
        errorMessage = 'Connection refused. Server may not be running.';
      } else if (e.toString().contains('Authentication token')) {
        errorMessage = 'Authentication failed. Please login again.';
      } else if (e.toString().contains('Exception')) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      }

      _showSnackBar(errorMessage);
    } finally {
      isLoading.value = false;
    }
  }
}

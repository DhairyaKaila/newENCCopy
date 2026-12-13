import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../../../../app/constants/app_constants.dart';
import '../../../../core/services/storage_service.dart';

class FileUploadRemoteDataSource {
  final http.Client client;

  FileUploadRemoteDataSource({required this.client});

  Future<String> uploadMaterialReceiptImage(File imageFile) async {
    try {
      final uri = Uri.parse('${AppConstants.apiBaseUrl}/api/FileUpload/material-receipt');
      
      // Get token from StorageService
      final storageService = await StorageService.getInstance();
      final token = storageService.getString(AppConstants.authTokenKey);

      if (token == null || token.isEmpty) {
        throw Exception('Authentication token not found. Please login again.');
      }

      final request = http.MultipartRequest('POST', uri);
      
      // Add Authorization header
      request.headers['Authorization'] = 'Bearer $token';
      
      // Add file to request
      final fileStream = http.ByteStream(imageFile.openRead());
      final fileLength = await imageFile.length();
      
      final multipartFile = http.MultipartFile(
        'file',
        fileStream,
        fileLength,
        filename: imageFile.path.split('/').last,
        contentType: MediaType('image', 'jpeg'),
      );
      
      request.files.add(multipartFile);
      
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Upload timeout');
        },
      );
      
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        // Parse JSON response
        final responseData = jsonDecode(response.body);
        final filePath = responseData['filePath'] as String?;
        
        if (filePath == null || filePath.isEmpty) {
          throw Exception('filePath not found in upload response');
        }
        
        return filePath;
      } else if (response.statusCode == 400) {
        throw Exception('Bad request. Please check your input.');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else if (response.statusCode == 403) {
        throw Exception('Forbidden. You do not have permission.');
      } else if (response.statusCode == 500) {
        throw Exception('Server error. Please try again later.');
      } else {
        throw Exception('Failed to upload image. Status code: ${response.statusCode}');
      }
    } on http.ClientException catch (e) {
      throw Exception('Network error. Please check your internet connection.');
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }
}

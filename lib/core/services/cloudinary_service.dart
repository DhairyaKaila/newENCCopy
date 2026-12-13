import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

class CloudinaryService {
  static const String _cloudName = 'dsgdlxkwj';
  static const String _uploadPreset = 'flutter_upload';
  static const String _uploadEndpoint = 'https://api.cloudinary.com/v1_1/$_cloudName/image/upload';

  /// Uploads an image to Cloudinary using unsigned upload
  /// 
  /// Returns the secure_url if upload succeeds, null otherwise
  static Future<String?> uploadImage(File image) async {
    try {
      // Check if file exists
      if (!image.existsSync()) {
        print('Image file does not exist: ${image.path}');
        return null;
      }

      final uri = Uri.parse(_uploadEndpoint);
      final request = http.MultipartRequest('POST', uri);

      // Add the file
      final file = await http.MultipartFile.fromPath('file', image.path);
      request.files.add(file);
      
      // Add upload preset for unsigned upload
      request.fields['upload_preset'] = _uploadPreset;
      
      // Print complete request details for debugging
      print('=== Cloudinary Upload Request ===');
      print('URL: $uri');
      print('Method: POST');
      print('Headers: ${request.headers}');
      print('Fields: ${request.fields}');
      print('Files: ${request.files.map((f) => f.field + ' -> ' + (f.filename ?? 'unknown')).toList()}');
      print('Upload preset: $_uploadPreset');
      print('Cloud Name: $_cloudName');
      print('Image path: ${image.path}');
      print('=== End Request Details ===');
      
      // Send the request with timeout
      final response = await request.send().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Upload timeout after 30 seconds');
        },
      );
      
      print('=== Cloudinary Upload Response ===');
      print('Response status: ${response.statusCode}');
      
      // Check response
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseBody = await response.stream.bytesToString();
        print('Response body: $responseBody');
        final Map<String, dynamic> data = _parseJson(responseBody);
        
        // Return secure_url
        final secureUrl = data['secure_url'] as String?;
        print('Secure URL: $secureUrl');
        print('=== End Response Details ===');
        return secureUrl;
      } else {
        // Log error response
        final errorResponseBody = await response.stream.bytesToString();
        print('Error response body: $errorResponseBody');
        print('=== End Error Details ===');
        return null;
      }
    } catch (e) {
      print('Cloudinary upload exception: $e');
      print('Exception type: ${e.runtimeType}');
      print('=== End Exception Details ===');
      return null;
    }
  }

  /// Parses JSON response safely
  static Map<String, dynamic> _parseJson(String jsonString) {
    try {
      return json.decode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      return <String, dynamic>{};
    }
  }
}

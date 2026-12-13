import 'dart:io';

abstract class FileUploadRepository {
  Future<String> uploadMaterialReceiptImage(File imageFile);
}

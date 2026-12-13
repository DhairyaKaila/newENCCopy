import 'dart:io';
import '../../domain/repositories/file_upload_repository.dart';
import '../datasources/file_upload_remote_data_source.dart';

class FileUploadRepositoryImpl implements FileUploadRepository {
  final FileUploadRemoteDataSource remoteDataSource;

  FileUploadRepositoryImpl({required this.remoteDataSource});

  @override
  Future<String> uploadMaterialReceiptImage(File imageFile) async {
    return await remoteDataSource.uploadMaterialReceiptImage(imageFile);
  }
}

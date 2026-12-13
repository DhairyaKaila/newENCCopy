import '../../domain/entities/work_type.dart';
import '../../domain/repositories/work_type_repository.dart';
import '../../domain/utils/work_type_code_generator.dart';
import '../datasources/work_type_remote_data_source.dart';

class WorkTypeRepositoryImpl implements WorkTypeRepository {
  const WorkTypeRepositoryImpl({
    required WorkTypeRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final WorkTypeRemoteDataSource _remoteDataSource;

  @override
  Future<List<WorkType>> getWorkTypes() {
    return _remoteDataSource.getWorkTypes();
  }

  @override
  Future<void> addWorkType({
    required String workTypeName,
    required String description,
    String? workTypeCode,
  }) {
    final resolvedCode = _resolveWorkTypeCode(
      incomingCode: workTypeCode,
      workTypeName: workTypeName,
    );

    return _remoteDataSource.addWorkType(
      workTypeCode: resolvedCode,
      workTypeName: workTypeName,
      description: description,
    );
  }

  @override
  Future<void> updateWorkType({
    required int workTypeID,
    required String workTypeName,
    required String description,
    required bool isActive,
    String? workTypeCode,
  }) {
    final resolvedCode = _resolveWorkTypeCode(
      incomingCode: workTypeCode,
      workTypeName: workTypeName,
    );

    return _remoteDataSource.updateWorkType(
      workTypeID: workTypeID,
      workTypeCode: resolvedCode,
      workTypeName: workTypeName,
      description: description,
      isActive: isActive,
    );
  }

  @override
  Future<void> deleteWorkType(int workTypeID) {
    return _remoteDataSource.deleteWorkType(workTypeID);
  }

  String _resolveWorkTypeCode({
    required String? incomingCode,
    required String workTypeName,
  }) {
    final trimmed = incomingCode?.trim() ?? '';
    if (trimmed.isNotEmpty) {
      return trimmed;
    }
    return WorkTypeCodeGenerator.generate(workTypeName);
  }
}

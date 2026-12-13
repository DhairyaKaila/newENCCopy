import '../entities/work_type.dart';

abstract class WorkTypeRepository {
  Future<List<WorkType>> getWorkTypes();

  Future<void> addWorkType({
    required String workTypeName,
    required String description,
    String? workTypeCode,
  });

  Future<void> updateWorkType({
    required int workTypeID,
    required String workTypeName,
    required String description,
    required bool isActive,
    String? workTypeCode,
  });

  Future<void> deleteWorkType(int workTypeID);
}

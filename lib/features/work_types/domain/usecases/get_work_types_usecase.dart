import '../entities/work_type.dart';
import '../repositories/work_type_repository.dart';

class GetWorkTypesUseCase {
  const GetWorkTypesUseCase(this._repository);

  final WorkTypeRepository _repository;

  Future<List<WorkType>> call() {
    return _repository.getWorkTypes();
  }
}

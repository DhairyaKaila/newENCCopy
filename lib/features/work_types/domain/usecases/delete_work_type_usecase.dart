import '../repositories/work_type_repository.dart';

class DeleteWorkTypeUseCase {
  const DeleteWorkTypeUseCase(this._repository);

  final WorkTypeRepository _repository;

  Future<void> call(int workTypeID) {
    return _repository.deleteWorkType(workTypeID);
  }
}

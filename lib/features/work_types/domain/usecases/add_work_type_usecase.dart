import 'package:equatable/equatable.dart';

import '../repositories/work_type_repository.dart';

class AddWorkTypeParams extends Equatable {
  const AddWorkTypeParams({
    required this.workTypeName,
    required this.description,
    this.workTypeCode,
  });

  final String workTypeName;
  final String description;
  final String? workTypeCode;

  @override
  List<Object?> get props => <Object?>[workTypeName, description, workTypeCode];
}

class AddWorkTypeUseCase {
  const AddWorkTypeUseCase(this._repository);

  final WorkTypeRepository _repository;

  Future<void> call(AddWorkTypeParams params) {
    return _repository.addWorkType(
      workTypeName: params.workTypeName,
      description: params.description,
      workTypeCode: params.workTypeCode,
    );
  }
}

import 'package:equatable/equatable.dart';

import '../repositories/work_type_repository.dart';

class UpdateWorkTypeParams extends Equatable {
  const UpdateWorkTypeParams({
    required this.workTypeID,
    required this.workTypeName,
    required this.description,
    required this.isActive,
    this.workTypeCode,
  });

  final int workTypeID;
  final String workTypeName;
  final String description;
  final bool isActive;
  final String? workTypeCode;

  @override
  List<Object?> get props => <Object?>[
    workTypeID,
    workTypeName,
    description,
    isActive,
    workTypeCode,
  ];
}

class UpdateWorkTypeUseCase {
  const UpdateWorkTypeUseCase(this._repository);

  final WorkTypeRepository _repository;

  Future<void> call(UpdateWorkTypeParams params) {
    return _repository.updateWorkType(
      workTypeID: params.workTypeID,
      workTypeName: params.workTypeName,
      description: params.description,
      isActive: params.isActive,
      workTypeCode: params.workTypeCode,
    );
  }
}

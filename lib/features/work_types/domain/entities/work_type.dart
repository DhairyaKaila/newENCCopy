import 'package:equatable/equatable.dart';

class WorkType extends Equatable {
  const WorkType({
    required this.workTypeID,
    required this.workTypeCode,
    required this.workTypeName,
    required this.description,
    required this.isActive,
    required this.createdDate,
    required this.modifiedDate,
  });

  final int workTypeID;
  final String workTypeCode;
  final String workTypeName;
  final String description;
  final bool isActive;
  final String createdDate;
  final String modifiedDate;

  WorkType copyWith({
    int? workTypeID,
    String? workTypeCode,
    String? workTypeName,
    String? description,
    bool? isActive,
    String? createdDate,
    String? modifiedDate,
  }) {
    return WorkType(
      workTypeID: workTypeID ?? this.workTypeID,
      workTypeCode: workTypeCode ?? this.workTypeCode,
      workTypeName: workTypeName ?? this.workTypeName,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdDate: createdDate ?? this.createdDate,
      modifiedDate: modifiedDate ?? this.modifiedDate,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    workTypeID,
    workTypeCode,
    workTypeName,
    description,
    isActive,
    createdDate,
    modifiedDate,
  ];
}

import '../../domain/entities/work_type.dart';

class WorkTypeModel extends WorkType {
  const WorkTypeModel({
    required super.workTypeID,
    required super.workTypeCode,
    required super.workTypeName,
    required super.description,
    required super.isActive,
    required super.createdDate,
    required super.modifiedDate,
  });

  factory WorkTypeModel.fromJson(Map<String, dynamic> json) {
    return WorkTypeModel(
      workTypeID: _parseInt(
        json['workTypeID'] ?? json['workTypeId'] ?? json['id'],
      ),
      workTypeCode: (json['workTypeCode'] ?? json['worktypeCode'] ?? '')
          .toString(),
      workTypeName: (json['workTypeName'] ?? json['worktypeName'] ?? '')
          .toString(),
      description:
          (json['description'] ?? json['remarks'] ?? json['remark'] ?? '')
              .toString(),
      isActive: _parseBool(json['isActive'] ?? json['active']),
      createdDate: (json['createdDate'] ?? '').toString(),
      modifiedDate: (json['modifiedDate'] ?? '').toString(),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    if (value is String) {
      final normalized = value.toLowerCase();
      return normalized == 'true' || normalized == '1' || normalized == 'yes';
    }
    return false;
  }
}

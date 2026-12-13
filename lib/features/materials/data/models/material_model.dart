import '../../domain/entities/material.dart';

class MaterialModel {
  final int materialID;
  final String materialName;
  final String materialCode;
  final String description;
  final int unitID;
  final String unitName;
  final String category;
  final bool isActive;
  final String createdDate;
  final String modifiedDate;

  MaterialModel({
    required this.materialID,
    required this.materialName,
    required this.materialCode,
    required this.description,
    required this.unitID,
    required this.unitName,
    required this.category,
    required this.isActive,
    required this.createdDate,
    required this.modifiedDate,
  });

  factory MaterialModel.fromJson(Map<String, dynamic> json) {
    return MaterialModel(
      materialID: json['materialID'] ?? json['MaterialID'] ?? 0,
      materialName: json['materialName'] ?? json['MaterialName'] ?? '',
      materialCode: json['materialCode'] ?? json['MaterialCode'] ?? '',
      description: json['description'] ?? json['Description'] ?? json['remark'] ?? json['Remark'] ?? '',
      unitID: json['unitID'] ?? json['UnitID'] ?? 0,
      unitName: json['unitName'] ?? json['UnitName'] ?? '',
      category: json['category'] ?? json['Category'] ?? '',
      isActive: json['isActive'] ?? json['IsActive'] ?? true,
      createdDate: json['createdDate'] ?? json['CreatedDate'] ?? '',
      modifiedDate: json['modifiedDate'] ?? json['ModifiedDate'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'materialID': materialID,
      'materialName': materialName,
      'materialCode': materialCode,
      'description': description,
      'category': category,
      'isActive': isActive,
      'createdDate': createdDate,
      'modifiedDate': modifiedDate,
    };
  }

  Material toEntity() {
    return Material(
      materialID: materialID,
      materialName: materialName,
      materialCode: materialCode,
      description: description,
      unitID: unitID,
      unitName: unitName,
      category: category,
      isActive: isActive,
      createdDate: createdDate,
      modifiedDate: modifiedDate,
    );
  }
}

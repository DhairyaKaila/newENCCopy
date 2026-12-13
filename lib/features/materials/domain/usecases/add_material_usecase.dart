import '../entities/material.dart';
import '../repositories/material_repository.dart';

class AddMaterialParams {
  final String materialName;
  final String materialCode;
  final String description;
  final String category;
  final bool isActive;
  final int createdByUserID;
  final int modifiedByUserID;

  AddMaterialParams({
    required this.materialName,
    required this.materialCode,
    required this.description,
    required this.category,
    required this.isActive,
    required this.createdByUserID,
    required this.modifiedByUserID,
  });
}

class AddMaterialUseCase {
  final MaterialRepository repository;

  AddMaterialUseCase({required this.repository});

  Future<Material> call(AddMaterialParams params) async {
    return await repository.addMaterial(
      materialName: params.materialName,
      materialCode: params.materialCode,
      description: params.description,
      category: params.category,
      isActive: params.isActive,
      createdByUserID: params.createdByUserID,
      modifiedByUserID: params.modifiedByUserID,
    );
  }
}

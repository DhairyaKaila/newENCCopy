import '../entities/material.dart';
import '../repositories/material_repository.dart';

class UpdateMaterialParams {
  final int materialID;
  final String materialName;
  final String materialCode;
  final String description;
  final String category;
  final bool isActive;
  final int modifiedByUserID;

  UpdateMaterialParams({
    required this.materialID,
    required this.materialName,
    required this.materialCode,
    required this.description,
    required this.category,
    required this.isActive,
    required this.modifiedByUserID,
  });
}

class UpdateMaterialUseCase {
  final MaterialRepository repository;

  UpdateMaterialUseCase({required this.repository});

  Future<Material> call(UpdateMaterialParams params) async {
    return await repository.updateMaterial(
      materialID: params.materialID,
      materialName: params.materialName,
      materialCode: params.materialCode,
      description: params.description,
      category: params.category,
      isActive: params.isActive,
      modifiedByUserID: params.modifiedByUserID,
    );
  }
}

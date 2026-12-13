import '../repositories/material_repository.dart';

class DeleteMaterialUseCase {
  final MaterialRepository repository;

  DeleteMaterialUseCase({required this.repository});

  Future<void> call(int materialID) async {
    await repository.deleteMaterial(materialID);
  }
}

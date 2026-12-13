import '../entities/material.dart';
import '../../../units/presentation/unit_master/unit_master_controller.dart';
import '../../../work_types/domain/entities/work_type.dart';

class MaterialPage {
  final List<Material> items;
  final bool hasNextPage;

  const MaterialPage({required this.items, required this.hasNextPage});
}

abstract class MaterialRepository {
  Future<Material> addMaterial({
    required String materialName,
    required String materialCode,
    required String description,
    required String category,
    required bool isActive,
    required int createdByUserID,
    required int modifiedByUserID,
  });

  Future<List<Material>> getMaterials();
  Future<MaterialPage> getMaterialsPage({required int pageNumber});
  Future<MaterialPage> searchMaterialsPage({
    required String searchText,
    required int pageNumber,
  });
  Future<Material> updateMaterial({
    required int materialID,
    required String materialName,
    required String materialCode,
    required String description,
    required String category,
    required bool isActive,
    required int modifiedByUserID,
  });
  Future<void> deleteMaterial(int materialID);

  Future<List<Unit>> getUnits();
  Future<List<WorkType>> getWorkTypes();

  Future<List<Map<String, dynamic>>> getMaterialList({String? searchText});
  Future<List<Map<String, dynamic>>> getUnitList({String? searchText});
  Future<({List<Map<String, dynamic>> items, bool hasNextPage})>
  getMaterialListPage({String? searchText, required int pageNumber});
  Future<({List<Map<String, dynamic>> items, bool hasNextPage})>
  getUnitListPage({String? searchText, required int pageNumber});
}

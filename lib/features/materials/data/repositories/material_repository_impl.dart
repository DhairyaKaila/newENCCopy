import '../../domain/entities/material.dart';
import '../../domain/repositories/material_repository.dart';
import '../datasources/material_remote_data_source.dart';
import '../../../units/presentation/unit_master/unit_master_controller.dart';
import '../../../work_types/domain/entities/work_type.dart';

class MaterialRepositoryImpl implements MaterialRepository {
  final MaterialRemoteDataSource remoteDataSource;

  MaterialRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Material> addMaterial({
    required String materialName,
    required String materialCode,
    required String description,
    required String category,
    required bool isActive,
    required int createdByUserID,
    required int modifiedByUserID,
  }) async {
    final materialModel = await remoteDataSource.addMaterial(
      materialName: materialName,
      materialCode: materialCode,
      description: description,
      category: category,
      isActive: isActive,
      createdByUserID: createdByUserID,
      modifiedByUserID: modifiedByUserID,
    );
    return materialModel.toEntity();
  }

  @override
  Future<List<Material>> getMaterials() async {
    final materialModels = await remoteDataSource.getMaterials();
    return materialModels.map((model) => model.toEntity()).toList();
  }

  @override
  Future<MaterialPage> getMaterialsPage({required int pageNumber}) async {
    final page = await remoteDataSource.getMaterialsPage(
      pageNumber: pageNumber,
    );
    return MaterialPage(
      items: page.items.map((model) => model.toEntity()).toList(),
      hasNextPage: page.hasNextPage,
    );
  }

  @override
  Future<MaterialPage> searchMaterialsPage({
    required String searchText,
    required int pageNumber,
  }) async {
    final page = await remoteDataSource.searchMaterialsPage(
      searchText: searchText,
      pageNumber: pageNumber,
    );
    return MaterialPage(
      items: page.items.map((model) => model.toEntity()).toList(),
      hasNextPage: page.hasNextPage,
    );
  }

  @override
  Future<Material> updateMaterial({
    required int materialID,
    required String materialName,
    required String materialCode,
    required String description,
    required String category,
    required bool isActive,
    required int modifiedByUserID,
  }) async {
    final materialModel = await remoteDataSource.updateMaterial(
      materialID: materialID,
      materialName: materialName,
      materialCode: materialCode,
      description: description,
      category: category,
      isActive: isActive,
      modifiedByUserID: modifiedByUserID,
    );
    return materialModel.toEntity();
  }

  @override
  Future<void> deleteMaterial(int materialID) async {
    await remoteDataSource.deleteMaterial(materialID);
  }

  @override
  Future<List<Unit>> getUnits() async {
    return await remoteDataSource.getUnits();
  }

  @override
  Future<List<WorkType>> getWorkTypes() async {
    final workTypeModels = await remoteDataSource.getWorkTypes();
    return workTypeModels;
  }

  @override
  Future<List<Map<String, dynamic>>> getMaterialList({String? searchText}) {
    return remoteDataSource.getMaterialList(searchText: searchText);
  }

  @override
  Future<List<Map<String, dynamic>>> getUnitList({String? searchText}) {
    return remoteDataSource.getUnitList(searchText: searchText);
  }

  @override
  Future<({List<Map<String, dynamic>> items, bool hasNextPage})>
  getMaterialListPage({String? searchText, required int pageNumber}) {
    return remoteDataSource.getMaterialListPage(
      searchText: searchText,
      pageNumber: pageNumber,
    );
  }

  @override
  Future<({List<Map<String, dynamic>> items, bool hasNextPage})>
  getUnitListPage({String? searchText, required int pageNumber}) {
    return remoteDataSource.getUnitListPage(
      searchText: searchText,
      pageNumber: pageNumber,
    );
  }
}

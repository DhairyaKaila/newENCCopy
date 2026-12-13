import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/material.dart' as mat;
import '../../domain/usecases/get_materials_usecase.dart';
import '../../domain/usecases/delete_material_usecase.dart';
import 'material_master_state.dart';

class MaterialMasterCubit extends Cubit<MaterialMasterState> {
  final GetMaterialsUseCase getMaterialsUseCase;
  final DeleteMaterialUseCase deleteMaterialUseCase;

  MaterialMasterCubit({
    required this.getMaterialsUseCase,
    required this.deleteMaterialUseCase,
  }) : super(const MaterialMasterState());

  int _currentPage = 0;
  String _searchText = '';

  Future<void> loadMaterials() async {
    _currentPage = 0;
    emit(state.copyWith(
      status: MaterialMasterStatus.loading,
      hasNextPage: false,
      isLoadingMore: false,
      clearErrorMessage: true,
      clearSuccessMessage: true,
    ));

    try {
      final page = await getMaterialsUseCase(pageNumber: 1, searchText: _searchText);
      _currentPage = 1;

      emit(state.copyWith(
        status: MaterialMasterStatus.success,
        materials: page.items,
        filteredMaterials: page.items,
        hasNextPage: page.hasNextPage,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MaterialMasterStatus.failure,
        errorMessage: _normalizeError(e),
      ));
    }
  }

  Future<void> loadMoreMaterials() async {
    if (state.isLoadingMore || !state.hasNextPage) return;

    emit(state.copyWith(isLoadingMore: true));

    try {
      final nextPage = _currentPage + 1;
      final page = await getMaterialsUseCase(pageNumber: nextPage, searchText: _searchText);
      _currentPage = nextPage;

      final updatedMaterials = [...state.materials, ...page.items];

      emit(state.copyWith(
        materials: updatedMaterials,
        filteredMaterials: updatedMaterials,
        hasNextPage: page.hasNextPage,
        isLoadingMore: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: _normalizeError(e),
        isLoadingMore: false,
      ));
    }
  }

  Future<void> searchMaterials(String query) async {
    _searchText = query.trim();
    _currentPage = 0;

    emit(state.copyWith(
      status: MaterialMasterStatus.loading,
      searchQuery: query,
      materials: const [],
      filteredMaterials: const [],
      hasNextPage: false,
      isLoadingMore: false,
      clearErrorMessage: true,
      clearSuccessMessage: true,
    ));

    try {
      final page = await getMaterialsUseCase(pageNumber: 1, searchText: _searchText);
      _currentPage = 1;

      emit(state.copyWith(
        status: MaterialMasterStatus.success,
        materials: page.items,
        filteredMaterials: page.items,
        hasNextPage: page.hasNextPage,
        isLoadingMore: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MaterialMasterStatus.failure,
        errorMessage: _normalizeError(e),
        isLoadingMore: false,
      ));
    }
  }

  Future<void> deleteMaterial(int materialID) async {
    emit(state.copyWith(
      isDeleting: true,
      clearErrorMessage: true,
      clearSuccessMessage: true,
    ));

    try {
      await deleteMaterialUseCase(materialID);

      final updatedMaterials = state.materials.where((m) => m.materialID != materialID).toList();
      final updatedFiltered = state.filteredMaterials.where((m) => m.materialID != materialID).toList();

      emit(state.copyWith(
        status: MaterialMasterStatus.success,
        materials: updatedMaterials,
        filteredMaterials: updatedFiltered,
        isDeleting: false,
        successMessage: 'Material deleted successfully',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MaterialMasterStatus.failure,
        errorMessage: _normalizeError(e),
        isDeleting: false,
      ));
    }
  }

  void upsertMaterial(mat.Material material, {bool insertAtTop = true}) {
    final existingIndex = state.materials.indexWhere((m) => m.materialID == material.materialID);
    List<mat.Material> updatedMaterials;
    
    if (existingIndex != -1) {
      // Update existing material
      updatedMaterials = List.from(state.materials);
      updatedMaterials[existingIndex] = material;
    } else {
      // Add new material
      if (insertAtTop) {
        updatedMaterials = [material, ...state.materials];
      } else {
        updatedMaterials = [...state.materials, material];
      }
    }
    
    // Update filtered materials as well
    final existingFilteredIndex = state.filteredMaterials.indexWhere((m) => m.materialID == material.materialID);
    List<mat.Material> updatedFiltered;
    
    if (existingFilteredIndex != -1) {
      updatedFiltered = List.from(state.filteredMaterials);
      updatedFiltered[existingFilteredIndex] = material;
    } else {
      if (insertAtTop) {
        updatedFiltered = [material, ...state.filteredMaterials];
      } else {
        updatedFiltered = [...state.filteredMaterials, material];
      }
    }
    
    emit(state.copyWith(
      materials: updatedMaterials,
      filteredMaterials: updatedFiltered,
    ));
  }

  void clearFeedback({bool resetStatus = false}) {
    emit(state.copyWith(
      status: resetStatus ? MaterialMasterStatus.initial : null,
      clearErrorMessage: true,
      clearSuccessMessage: true,
    ));
  }

  String _normalizeError(Object error) {
    final raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw.trim().isNotEmpty
        ? raw.trim()
        : 'Something went wrong. Please try again.';
  }
}

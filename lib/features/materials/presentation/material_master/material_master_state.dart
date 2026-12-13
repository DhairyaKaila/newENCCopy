import '../../domain/entities/material.dart' as mat;

enum MaterialMasterStatus { initial, loading, success, failure, deleting }

class MaterialMasterState {
  final MaterialMasterStatus status;
  final String? errorMessage;
  final String? successMessage;
  final List<mat.Material> materials;
  final List<mat.Material> filteredMaterials;
  final String searchQuery;
  final bool isDeleting;
  final bool hasNextPage;
  final bool isLoadingMore;

  const MaterialMasterState({
    this.status = MaterialMasterStatus.initial,
    this.errorMessage,
    this.successMessage,
    this.materials = const [],
    this.filteredMaterials = const [],
    this.searchQuery = '',
    this.isDeleting = false,
    this.hasNextPage = false,
    this.isLoadingMore = false,
  });

  MaterialMasterState copyWith({
    MaterialMasterStatus? status,
    String? errorMessage,
    String? successMessage,
    List<mat.Material>? materials,
    List<mat.Material>? filteredMaterials,
    String? searchQuery,
    bool? isDeleting,
    bool? hasNextPage,
    bool? isLoadingMore,
    bool clearErrorMessage = false,
    bool clearSuccessMessage = false,
  }) {
    return MaterialMasterState(
      status: status ?? this.status,
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccessMessage ? null : (successMessage ?? this.successMessage),
      materials: materials ?? this.materials,
      filteredMaterials: filteredMaterials ?? this.filteredMaterials,
      searchQuery: searchQuery ?? this.searchQuery,
      isDeleting: isDeleting ?? this.isDeleting,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

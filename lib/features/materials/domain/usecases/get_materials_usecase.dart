import '../repositories/material_repository.dart';

class GetMaterialsUseCase {
  final MaterialRepository repository;

  GetMaterialsUseCase({required this.repository});

  Future<MaterialPage> call({int pageNumber = 1, String searchText = ''}) async {
    final trimmedSearch = searchText.trim();
    if (trimmedSearch.isEmpty) {
      return await repository.getMaterialsPage(pageNumber: pageNumber);
    }
    return await repository.searchMaterialsPage(
      searchText: trimmedSearch,
      pageNumber: pageNumber,
    );
  }
}

import '../repositories/vendor_repository.dart';

class GetVendorsUseCase {
  GetVendorsUseCase(this._repository);

  final VendorRepository _repository;

  Future<VendorPage> call({int pageNumber = 1, String searchText = ''}) async {
    final trimmedSearch = searchText.trim();
    if (trimmedSearch.isEmpty) {
      return await _repository.getVendorsPage(pageNumber: pageNumber);
    }
    return await _repository.searchVendorsPage(
      searchText: trimmedSearch,
      pageNumber: pageNumber,
    );
  }
}

import '../repositories/vendor_repository.dart';

class DeleteVendorUseCase {
  DeleteVendorUseCase(this._repository);

  final VendorRepository _repository;

  Future<void> call(int vendorID) async {
    await _repository.deleteVendor(vendorID);
  }
}

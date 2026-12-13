import '../entities/vendor.dart';
import '../repositories/vendor_repository.dart';

class GetVendorByIdUseCase {
  GetVendorByIdUseCase(this._repository);

  final VendorRepository _repository;

  Future<Vendor> call(int vendorID) async {
    return await _repository.getVendorById(vendorID);
  }
}

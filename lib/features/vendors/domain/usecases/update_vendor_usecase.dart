import '../entities/vendor.dart';
import '../repositories/vendor_repository.dart';

class UpdateVendorParams {
  const UpdateVendorParams({
    required this.vendorID,
    required this.vendorName,
    required this.vendorCode,
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    required this.gstNumber,
    required this.panNumber,
    required this.contactPerson,
    required this.contactNumber,
    required this.email,
    this.remarks = '',
    required this.isActive,
    required this.modifiedByUserID,
  });

  final int vendorID;
  final String vendorName;
  final String vendorCode;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final String gstNumber;
  final String panNumber;
  final String contactPerson;
  final String contactNumber;
  final String email;
  final String remarks;
  final bool isActive;
  final int modifiedByUserID;
}

class UpdateVendorUseCase {
  UpdateVendorUseCase(this._repository);

  final VendorRepository _repository;

  Future<Vendor> call(UpdateVendorParams params) async {
    final vendor = Vendor(
      vendorID: params.vendorID,
      vendorName: params.vendorName,
      vendorCode: params.vendorCode,
      address: params.address,
      city: params.city,
      state: params.state,
      pincode: params.pincode,
      gstNumber: params.gstNumber,
      panNumber: params.panNumber,
      contactPerson: params.contactPerson,
      contactNumber: params.contactNumber,
      email: params.email,
      remarks: params.remarks,
      isActive: params.isActive,
      createdDate: '', // Will be preserved by API
      modifiedDate: DateTime.now().toIso8601String(),
      modifiedByUserID: params.modifiedByUserID,
    );

    await _repository.updateVendor(vendor);
    return vendor;
  }
}

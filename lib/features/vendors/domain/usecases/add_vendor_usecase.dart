import '../entities/vendor.dart';
import '../repositories/vendor_repository.dart';

class AddVendorParams {
  const AddVendorParams({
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
    required this.createdByUserID,
    required this.modifiedByUserID,
  });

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
  final int createdByUserID;
  final int modifiedByUserID;
}

class AddVendorUseCase {
  AddVendorUseCase(this._repository);

  final VendorRepository _repository;

  Future<void> call(AddVendorParams params) async {
    final vendor = Vendor(
      vendorID: 0,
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
      createdDate: DateTime.now().toIso8601String(),
      modifiedDate: DateTime.now().toIso8601String(),
      createdByUserID: params.createdByUserID,
      modifiedByUserID: params.modifiedByUserID,
    );

    await _repository.addVendor(vendor);
  }
}

import '../../domain/entities/vendor.dart';

class VendorModel extends Vendor {
  const VendorModel({
    required super.vendorID,
    required super.vendorName,
    required super.vendorCode,
    required super.address,
    required super.city,
    required super.state,
    required super.pincode,
    required super.gstNumber,
    required super.panNumber,
    required super.contactPerson,
    required super.contactNumber,
    required super.email,
    super.remarks = '',
    required super.isActive,
    required super.createdDate,
    required super.modifiedDate,
    super.createdByUserID,
    super.modifiedByUserID,
  });

  factory VendorModel.fromJson(Map<String, dynamic> json) {
    return VendorModel(
      vendorID: json['vendorID'] ?? 0,
      vendorName: json['vendorName'] ?? '',
      vendorCode: json['vendorCode'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      pincode: json['pincode'] ?? '',
      gstNumber: json['gstNumber'] ?? '',
      panNumber: json['panNumber'] ?? '',
      contactPerson: json['contactPerson'] ?? '',
      contactNumber: json['contactNumber'] ?? '',
      email: json['email'] ?? '',
      remarks: json['remarks'] ?? '',
      isActive: json['isActive'] ?? true,
      createdDate: json['createdDate'] ?? '',
      modifiedDate: json['modifiedDate'] ?? '',
      createdByUserID: json['createdByUserID'],
      modifiedByUserID: json['modifiedByUserID'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vendorID': vendorID,
      'vendorName': vendorName,
      'vendorCode': vendorCode,
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
      'gstNumber': gstNumber,
      'panNumber': panNumber,
      'contactPerson': contactPerson,
      'contactNumber': contactNumber,
      'email': email,
      'remarks': remarks,
      'isActive': isActive,
      'createdDate': createdDate,
      'modifiedDate': modifiedDate,
      'createdByUserID': createdByUserID,
      'modifiedByUserID': modifiedByUserID,
    };
  }

  Vendor toDomain() {
    return Vendor(
      vendorID: vendorID,
      vendorName: vendorName,
      vendorCode: vendorCode,
      address: address,
      city: city,
      state: state,
      pincode: pincode,
      gstNumber: gstNumber,
      panNumber: panNumber,
      contactPerson: contactPerson,
      contactNumber: contactNumber,
      email: email,
      remarks: remarks,
      isActive: isActive,
      createdDate: createdDate,
      modifiedDate: modifiedDate,
      createdByUserID: createdByUserID,
      modifiedByUserID: modifiedByUserID,
    );
  }
}

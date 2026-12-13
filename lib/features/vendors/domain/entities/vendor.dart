import 'package:equatable/equatable.dart';

class Vendor extends Equatable {
  const Vendor({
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
    required this.createdDate,
    required this.modifiedDate,
    this.createdByUserID,
    this.modifiedByUserID,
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
  final String createdDate;
  final String modifiedDate;
  final int? createdByUserID;
  final int? modifiedByUserID;

  Vendor copyWith({
    int? vendorID,
    String? vendorName,
    String? vendorCode,
    String? address,
    String? city,
    String? state,
    String? pincode,
    String? gstNumber,
    String? panNumber,
    String? contactPerson,
    String? contactNumber,
    String? email,
    String? remarks,
    bool? isActive,
    String? createdDate,
    String? modifiedDate,
    int? createdByUserID,
    int? modifiedByUserID,
  }) {
    return Vendor(
      vendorID: vendorID ?? this.vendorID,
      vendorName: vendorName ?? this.vendorName,
      vendorCode: vendorCode ?? this.vendorCode,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      gstNumber: gstNumber ?? this.gstNumber,
      panNumber: panNumber ?? this.panNumber,
      contactPerson: contactPerson ?? this.contactPerson,
      contactNumber: contactNumber ?? this.contactNumber,
      email: email ?? this.email,
      remarks: remarks ?? this.remarks,
      isActive: isActive ?? this.isActive,
      createdDate: createdDate ?? this.createdDate,
      modifiedDate: modifiedDate ?? this.modifiedDate,
      createdByUserID: createdByUserID ?? this.createdByUserID,
      modifiedByUserID: modifiedByUserID ?? this.modifiedByUserID,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        vendorID,
        vendorName,
        vendorCode,
        address,
        city,
        state,
        pincode,
        gstNumber,
        panNumber,
        contactPerson,
        contactNumber,
        email,
        remarks,
        isActive,
        createdDate,
        modifiedDate,
        createdByUserID,
        modifiedByUserID,
      ];
}

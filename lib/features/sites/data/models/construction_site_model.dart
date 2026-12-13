/// ConstructionSiteModel - Data layer model for construction site
/// This model represents the API response structure for a single construction site
class ConstructionSiteModel {
  final int siteID;
  final String siteName;
  final String siteCode;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final String contactPerson;
  final String contactNumber;
  final String remarks;
  final bool isActive;
  final String createdDate;
  final String modifiedDate;

  ConstructionSiteModel({
    required this.siteID,
    required this.siteName,
    required this.siteCode,
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    required this.contactPerson,
    required this.contactNumber,
    this.remarks = '',
    required this.isActive,
    required this.createdDate,
    required this.modifiedDate,
  });

  /// Creates a ConstructionSiteModel from JSON data
  factory ConstructionSiteModel.fromJson(Map<String, dynamic> json) {
    return ConstructionSiteModel(
      siteID: json['siteID'] ?? 0,
      siteName: json['siteName'] ?? '',
      siteCode: json['siteCode'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      pincode: json['pincode'] ?? '',
      contactPerson: json['contactPerson'] ?? '',
      contactNumber: json['contactNumber'] ?? '',
      remarks: json['remarks'] ?? '',
      isActive: json['isActive'] ?? true,
      createdDate: json['createdDate'] ?? '',
      modifiedDate: json['modifiedDate'] ?? '',
    );
  }

  /// Converts the model to JSON
  Map<String, dynamic> toJson() {
    return {
      'siteID': siteID,
      'siteName': siteName,
      'siteCode': siteCode,
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
      'contactPerson': contactPerson,
      'contactNumber': contactNumber,
      'remarks': remarks,
      'isActive': isActive,
      'createdDate': createdDate,
      'modifiedDate': modifiedDate,
    };
  }

  /// Converts to the existing SiteData model used in the UI
  /// This maps API fields to the UI model fields
  Map<String, dynamic> toSiteDataMap() {
    return {
      'name': siteName,
      'location': '$address, $city',
      'status': isActive ? 'Active' : 'Inactive',
      'remarks': remarks.isNotEmpty ? remarks : 'Contact: $contactPerson ($contactNumber)',
      'progress': 0.0, // API doesn't provide progress, default to 0
      'image': 'assets/images/default_site.jpg',
      'materials': 0, // API doesn't provide materials count
      'equipment': 0, // API doesn't provide equipment count
      'createdDate': DateTime.tryParse(createdDate) ?? DateTime.now(),
    };
  }
}

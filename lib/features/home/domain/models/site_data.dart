class SiteData {
  final int siteID;
  final String name;
  final String siteCode;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final String contactPerson;
  final String contactNumber;
  final bool isActive;
  final String location;
  final String status;
  final String remarks;
  final double progress;
  final String image;
  final int materials;
  final int equipment;
  final DateTime createdDate;

  SiteData({
    required this.siteID,
    required this.name,
    required this.siteCode,
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    required this.contactPerson,
    required this.contactNumber,
    required this.isActive,
    required this.location,
    required this.status,
    required this.remarks,
    required this.progress,
    required this.image,
    required this.materials,
    required this.equipment,
    DateTime? createdDate,
  }) : createdDate = createdDate ?? DateTime.now();
}

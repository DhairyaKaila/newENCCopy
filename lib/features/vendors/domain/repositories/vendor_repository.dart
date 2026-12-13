import '../entities/vendor.dart';

class VendorPage {
  final List<Vendor> items;
  final bool hasNextPage;

  const VendorPage({required this.items, required this.hasNextPage});
}

abstract class VendorRepository {
  Future<List<Vendor>> getVendors();
  Future<VendorPage> getVendorsPage({required int pageNumber});
  Future<VendorPage> searchVendorsPage({
    required String searchText,
    required int pageNumber,
  });

  Future<Vendor> getVendorById(int vendorID);

  Future<void> addVendor(Vendor vendor);

  Future<void> updateVendor(Vendor vendor);

  Future<void> deleteVendor(int vendorID);

  Future<List<Map<String, dynamic>>> getVendorList({String? searchText});
  Future<({List<Map<String, dynamic>> items, bool hasNextPage})>
  getVendorListPage({String? searchText, required int pageNumber});
}

import '../../domain/entities/vendor.dart';
import '../../domain/repositories/vendor_repository.dart';
import '../datasources/vendor_remote_data_source.dart';

class VendorRepositoryImpl implements VendorRepository {
  VendorRepositoryImpl(this._remoteDataSource);

  final VendorRemoteDataSource _remoteDataSource;

  @override
  Future<List<Vendor>> getVendors() async {
    final vendorModels = await _remoteDataSource.getVendors();
    return vendorModels.map((model) => model.toDomain()).toList();
  }

  @override
  Future<VendorPage> getVendorsPage({required int pageNumber}) async {
    final page = await _remoteDataSource.getVendorsPage(pageNumber: pageNumber);
    return VendorPage(
      items: page.items.map((model) => model.toDomain()).toList(),
      hasNextPage: page.hasNextPage,
    );
  }

  @override
  Future<VendorPage> searchVendorsPage({
    required String searchText,
    required int pageNumber,
  }) async {
    final page = await _remoteDataSource.searchVendorsPage(
      searchText: searchText,
      pageNumber: pageNumber,
    );
    return VendorPage(
      items: page.items.map((model) => model.toDomain()).toList(),
      hasNextPage: page.hasNextPage,
    );
  }

  @override
  Future<Vendor> getVendorById(int vendorID) async {
    final vendorModel = await _remoteDataSource.getVendorById(vendorID);
    return vendorModel.toDomain();
  }

  @override
  Future<void> addVendor(Vendor vendor) async {
    await _remoteDataSource.addVendor(
      vendorName: vendor.vendorName,
      address: vendor.address,
      city: vendor.city,
      state: vendor.state,
      pincode: vendor.pincode,
      gstNumber: vendor.gstNumber,
      panNumber: vendor.panNumber,
      contactPerson: vendor.contactPerson,
      contactNumber: vendor.contactNumber,
      email: vendor.email,
      remarks: vendor.remarks,
      isActive: vendor.isActive,
    );
  }

  @override
  Future<void> updateVendor(Vendor vendor) async {
    await _remoteDataSource.updateVendor(
      vendorID: vendor.vendorID,
      vendorName: vendor.vendorName,
      address: vendor.address,
      city: vendor.city,
      state: vendor.state,
      pincode: vendor.pincode,
      gstNumber: vendor.gstNumber,
      panNumber: vendor.panNumber,
      contactPerson: vendor.contactPerson,
      contactNumber: vendor.contactNumber,
      email: vendor.email,
      remarks: vendor.remarks,
      isActive: vendor.isActive,
    );
  }

  @override
  Future<void> deleteVendor(int vendorID) async {
    await _remoteDataSource.deleteVendor(vendorID);
  }

  @override
  Future<List<Map<String, dynamic>>> getVendorList({String? searchText}) {
    return _remoteDataSource.getVendorList(searchText: searchText);
  }

  @override
  Future<({List<Map<String, dynamic>> items, bool hasNextPage})>
  getVendorListPage({String? searchText, required int pageNumber}) {
    return _remoteDataSource.getVendorListPage(
      searchText: searchText,
      pageNumber: pageNumber,
    );
  }
}

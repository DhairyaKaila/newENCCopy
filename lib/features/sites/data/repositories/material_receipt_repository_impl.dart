import '../../domain/repositories/material_receipt_repository.dart';
import '../models/material_receipt_model.dart';
import '../models/paginated_material_receipt_response.dart';
import '../models/material_receipt_detail_model.dart';
import '../models/update_material_receipt_dto.dart';
import '../models/site_vendor_total_model.dart';
import '../models/vendor_material_total_model.dart';
import '../datasources/material_receipt_remote_data_source.dart';

class MaterialReceiptRepositoryImpl implements MaterialReceiptRepository {
  final MaterialReceiptRemoteDataSource remoteDataSource;

  MaterialReceiptRepositoryImpl({required this.remoteDataSource});

  @override
  Future<PaginatedMaterialReceiptResponse> getMaterialReceipts({
    required int pageNumber,
    required int pageSize,
    int? siteID,
    String? vendorName,
    String? materialName,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return await remoteDataSource.getMaterialReceipts(
      pageNumber: pageNumber,
      pageSize: pageSize,
      siteID: siteID,
      vendorName: vendorName,
      materialName: materialName,
      startDate: startDate,
      endDate: endDate,
    );
  }

  @override
  Future<void> createMaterialReceipt(Map<String, dynamic> receiptData) async {
    return await remoteDataSource.createMaterialReceipt(receiptData);
  }

  @override
  Future<void> deleteMaterialReceipt(int id, {int? siteId}) async {
    return await remoteDataSource.deleteMaterialReceipt(id, siteId: siteId);
  }

  @override
  Future<MaterialReceiptDetailModel> getMaterialReceiptById(int id, {int? siteId}) async {
    return await remoteDataSource.getMaterialReceiptById(id, siteId: siteId);
  }

  @override
  Future<void> updateMaterialReceipt(int id, UpdateMaterialReceiptDto dto) async {
    return await remoteDataSource.updateMaterialReceipt(id, dto);
  }

  @override
  Future<PaginatedMaterialReceiptResponse> searchMaterialReceipts({
    required String keyword,
    required int pageNumber,
    required int pageSize,
    int? siteId,
  }) async {
    return await remoteDataSource.searchMaterialReceipts(
      keyword: keyword,
      pageNumber: pageNumber,
      pageSize: pageSize,
      siteId: siteId,
    );
  }

  @override
  Future<List<MaterialReceiptDetailModel>> getMaterialReceiptAnalysis({
    int? vendorID,
    required int siteId,
    int? materialID,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return await remoteDataSource.getMaterialReceiptAnalysis(
      vendorID: vendorID,
      siteId: siteId,
      materialID: materialID,
      startDate: startDate,
      endDate: endDate,
    );
  }

  @override
  Future<double> getSiteTotalAmount({required int siteId}) async {
    return await remoteDataSource.getSiteTotalAmount(siteId: siteId);
  }

  @override
  Future<PaginatedSiteVendorTotalResponse> getSiteVendorTotals({
    required int siteId,
    int? materialId,
    String? searchText,
    DateTime? startDate,
    DateTime? endDate,
    required int pageNumber,
  }) async {
    return await remoteDataSource.getSiteVendorTotals(
      siteId: siteId,
      materialId: materialId,
      searchText: searchText,
      startDate: startDate,
      endDate: endDate,
      pageNumber: pageNumber,
    );
  }

  @override
  Future<VendorMaterialTotalsResponse> getVendorMaterialTotals({
    required int vendorId,
    required int siteId,
    DateTime? startDate,
    DateTime? endDate,
    int? materialId,
  }) async {
    return await remoteDataSource.getVendorMaterialTotals(
      vendorId: vendorId,
      siteId: siteId,
      startDate: startDate,
      endDate: endDate,
      materialId: materialId,
    );
  }
}

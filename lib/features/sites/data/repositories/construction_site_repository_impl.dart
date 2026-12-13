import '../models/construction_site_model.dart';
import '../models/paginated_construction_site_response.dart';
import '../../domain/repositories/construction_site_repository.dart';
import '../datasources/construction_site_remote_data_source.dart';

/// Implementation of ConstructionSiteRepository
/// This class bridges the data layer (remote data source) with the domain layer
/// It handles the transformation of data models if needed
class ConstructionSiteRepositoryImpl implements ConstructionSiteRepository {
  ConstructionSiteRepositoryImpl(this._remoteDataSource);

  final ConstructionSiteRemoteDataSource _remoteDataSource;

  @override
  Future<PaginatedConstructionSiteResponse> getSites({
    required int pageNumber,
    required int pageSize,
  }) async {
    // Fetch data from the remote data source
    final response = await _remoteDataSource.getSites(
      pageNumber: pageNumber,
      pageSize: pageSize,
    );

    // In this case, we don't need to transform the data
    // The data models can be used directly in the presentation layer
    // If transformation was needed, we would do it here
    
    return response;
  }

  @override
  Future<PaginatedConstructionSiteResponse> searchSites({
    required String keyword,
    required int pageNumber,
    required int pageSize,
  }) async {
    // Fetch data from the remote data source
    final response = await _remoteDataSource.searchSites(
      keyword: keyword,
      pageNumber: pageNumber,
      pageSize: pageSize,
    );

    // In this case, we don't need to transform the data
    // The data models can be used directly in the presentation layer
    // If transformation was needed, we would do it here
    
    return response;
  }

  @override
  Future<ConstructionSiteModel> createSite({
    required ConstructionSiteModel site,
    required int createdByUserID,
  }) async {
    return await _remoteDataSource.createSite(
      site: site,
      createdByUserID: createdByUserID,
    );
  }

  @override
  Future<ConstructionSiteModel> updateSite({
    required int id,
    required ConstructionSiteModel site,
    required int modifiedByUserID,
  }) async {
    return await _remoteDataSource.updateSite(
      id: id,
      site: site,
      modifiedByUserID: modifiedByUserID,
    );
  }

  @override
  Future<bool> deleteSite({
    required int id,
  }) async {
    return await _remoteDataSource.deleteSite(id: id);
  }

  @override
  Future<List<Map<String, dynamic>>> getSimpleSites() async {
    return await _remoteDataSource.getSimpleSites();
  }
}

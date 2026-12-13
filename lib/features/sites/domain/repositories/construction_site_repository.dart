import '../../data/models/construction_site_model.dart';
import '../../data/models/paginated_construction_site_response.dart';

/// Abstract repository interface for construction sites
/// This defines the contract for data operations related to construction sites
/// Following clean architecture principles, the domain layer defines the interface
/// and the data layer provides the implementation
abstract class ConstructionSiteRepository {
  /// Fetches paginated construction sites
  /// 
  /// Parameters:
  /// - [pageNumber]: The page number to fetch (1-based)
  /// - [pageSize]: The number of items per page
  /// 
  /// Returns a [PaginatedConstructionSiteResponse] containing the sites and pagination metadata
  Future<PaginatedConstructionSiteResponse> getSites({
    required int pageNumber,
    required int pageSize,
  });

  /// Searches construction sites by keyword
  /// 
  /// Parameters:
  /// - [keyword]: The search keyword
  /// - [pageNumber]: The page number to fetch (1-based)
  /// - [pageSize]: The number of items per page
  /// 
  /// Returns a [PaginatedConstructionSiteResponse] containing the sites and pagination metadata
  Future<PaginatedConstructionSiteResponse> searchSites({
    required String keyword,
    required int pageNumber,
    required int pageSize,
  });

  /// Creates a new construction site
  /// 
  /// Parameters:
  /// - [site]: The construction site data to create
  /// - [createdByUserID]: The ID of the user creating the site
  /// 
  /// Returns the created [ConstructionSiteModel]
  Future<ConstructionSiteModel> createSite({
    required ConstructionSiteModel site,
    required int createdByUserID,
  });

  /// Updates an existing construction site
  /// 
  /// Parameters:
  /// - [id]: The ID of the site to update
  /// - [site]: The updated construction site data
  /// - [modifiedByUserID]: The ID of the user modifying the site
  /// 
  /// Returns the updated [ConstructionSiteModel]
  Future<ConstructionSiteModel> updateSite({
    required int id,
    required ConstructionSiteModel site,
    required int modifiedByUserID,
  });

  /// Deletes a construction site
  /// 
  /// Parameters:
  /// - [id]: The ID of the site to delete
  /// 
  /// Returns true if deletion was successful
  Future<bool> deleteSite({
    required int id,
  });

  /// Fetches simple construction sites (siteID and siteName only)
  /// 
  /// Returns a list of simple site data with siteID and siteName
  Future<List<Map<String, dynamic>>> getSimpleSites();
}

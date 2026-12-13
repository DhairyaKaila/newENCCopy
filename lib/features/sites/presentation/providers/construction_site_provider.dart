import 'package:flutter/foundation.dart';
import 'package:enc/features/sites/data/models/construction_site_model.dart';
import 'package:enc/features/sites/data/models/paginated_construction_site_response.dart';
import 'package:enc/features/sites/domain/repositories/construction_site_repository.dart';

/// ConstructionSiteProvider - State management for construction sites using ChangeNotifier
/// 
/// This provider manages the state for infinite scroll pagination of construction sites.
/// It handles loading initial data, loading more data on scroll, and refresh functionality.
/// 
/// State includes:
/// - List of loaded sites
/// - Loading states (initial load, loading more)
/// - Pagination metadata (current page, total pages, has more)
/// - Error state
class ConstructionSiteProvider extends ChangeNotifier {
  ConstructionSiteProvider(this._repository);

  final ConstructionSiteRepository _repository;

  // State variables
  List<ConstructionSiteModel> _sites = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isDeleting = false;
  int _currentPage = 1;
  int _totalPages = 0;
  bool _hasMore = true;
  String? _errorMessage;
  String? _currentSearchKeyword;

  // Page size for pagination
  static const int _pageSize = 5;

  // Flag to prevent duplicate requests
  bool _isLoadingMoreLocked = false;

  // Getters for state
  List<ConstructionSiteModel> get sites => _sites;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isDeleting => _isDeleting;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get hasMore => _hasMore;
  String? get errorMessage => _errorMessage;

  /// Loads the initial page of construction sites
  /// 
  /// This method is called when the HomeContent first loads.
  /// It fetches the first page (pageNumber=1) with pageSize=5.
  /// 
  /// Sets isLoading to true during the request and false after completion.
  /// Updates the sites list with the fetched data.
  Future<void> loadInitialSites() async {
    // Reset state for fresh load
    _currentPage = 1;
    _totalPages = 0;
    _hasMore = true;
    _errorMessage = null;
    _isLoadingMoreLocked = false;
    _currentSearchKeyword = null;
    
    _isLoading = true;
    _sites = [];
    notifyListeners();

    try {
      final response = await _repository.getSites(
        pageNumber: _currentPage,
        pageSize: _pageSize,
      );

      _sites = response.data;
      _totalPages = response.totalPages;
      _hasMore = response.hasNextPage;
    } catch (e) {
      _errorMessage = _normalizeError(e);
      _hasMore = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Loads the next page of construction sites
  /// 
  /// This method is called when the user scrolls near the bottom of the list.
  /// It fetches the next page (currentPage + 1) and appends the new sites to the existing list.
  /// 
  /// Only loads more if:
  /// - Not already loading more
  /// - Has more pages available
  /// - Not at the end of the list
  /// 
  /// Sets isLoadingMore to true during the request and false after completion.
  Future<void> loadMoreSites() async {
    // Prevent duplicate requests
    if (_isLoadingMoreLocked) {
      return;
    }

    // Check if there are more pages to load
    if (!_hasMore || _currentPage >= _totalPages) {
      return;
    }

    // Check if already loading
    if (_isLoadingMore) {
      return;
    }

    // If we're in search mode, use loadMoreSearchSites
    if (_currentSearchKeyword != null && _currentSearchKeyword!.trim().isNotEmpty) {
      await loadMoreSearchSites();
      return;
    }

    _isLoadingMore = true;
    _isLoadingMoreLocked = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;

      final response = await _repository.getSites(
        pageNumber: nextPage,
        pageSize: _pageSize,
      );

      // Append new sites to existing list
      _sites.addAll(response.data);
      _currentPage = response.pageNumber;
      _totalPages = response.totalPages;
      _hasMore = response.hasNextPage;
    } catch (e) {
      _errorMessage = _normalizeError(e);
      // Don't set hasMore to false on error, allow retry
    } finally {
      _isLoadingMore = false;
      _isLoadingMoreLocked = false;
      notifyListeners();
    }
  }

  /// Refreshes the construction sites list
  /// 
  /// This method is called when the user performs a pull-to-refresh.
  /// It clears the existing sites, resets pagination to page 1, and fetches the first page again.
  /// 
  /// Similar to loadInitialSites but specifically for refresh action.
  Future<void> refreshSites() async {
    // Reset state
    _currentPage = 1;
    _totalPages = 0;
    _hasMore = true;
    _errorMessage = null;
    _isLoadingMoreLocked = false;
    _currentSearchKeyword = null;
    
    _isLoading = true;
    _sites = [];
    notifyListeners();

    try {
      final response = await _repository.getSites(
        pageNumber: _currentPage,
        pageSize: _pageSize,
      );

      _sites = response.data;
      _totalPages = response.totalPages;
      _hasMore = response.hasNextPage;
    } catch (e) {
      _errorMessage = _normalizeError(e);
      _hasMore = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Searches construction sites by keyword
  /// 
  /// This method is called when the user types in the search field.
  /// It fetches the first page of search results.
  /// 
  /// Parameters:
  /// - [keyword]: The search keyword
  Future<void> searchSites(String keyword) async {
    // If keyword is empty, load normal sites
    if (keyword.trim().isEmpty) {
      await loadInitialSites();
      return;
    }
    
    // Reset state for search
    _currentPage = 1;
    _totalPages = 0;
    _hasMore = true;
    _errorMessage = null;
    _isLoadingMoreLocked = false;
    _currentSearchKeyword = keyword;
    
    _isLoading = true;
    _sites = [];
    notifyListeners();

    try {
      final response = await _repository.searchSites(
        keyword: keyword,
        pageNumber: _currentPage,
        pageSize: _pageSize,
      );

      _sites = response.data;
      _totalPages = response.totalPages;
      _hasMore = response.hasNextPage;
    } catch (e) {
      _errorMessage = _normalizeError(e);
      _hasMore = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Loads more search results
  /// 
  /// This method is called when the user scrolls near the bottom during search.
  /// It fetches the next page of search results and appends them to the existing list.
  Future<void> loadMoreSearchSites() async {
    // Prevent duplicate requests
    if (_isLoadingMoreLocked) {
      return;
    }

    // Check if there are more pages to load
    if (!_hasMore || _currentPage >= _totalPages) {
      return;
    }

    // Check if already loading
    if (_isLoadingMore) {
      return;
    }

    // Check if we have a search keyword
    if (_currentSearchKeyword == null || _currentSearchKeyword!.trim().isEmpty) {
      return;
    }

    _isLoadingMore = true;
    _isLoadingMoreLocked = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;

      final response = await _repository.searchSites(
        keyword: _currentSearchKeyword!,
        pageNumber: nextPage,
        pageSize: _pageSize,
      );

      // Append new sites to existing list
      _sites.addAll(response.data);
      _currentPage = response.pageNumber;
      _totalPages = response.totalPages;
      _hasMore = response.hasNextPage;
    } catch (e) {
      _errorMessage = _normalizeError(e);
      // Don't set hasMore to false on error, allow retry
    } finally {
      _isLoadingMore = false;
      _isLoadingMoreLocked = false;
      notifyListeners();
    }
  }

  /// Clears the error message
  /// 
  /// Call this after displaying the error to the user
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Normalizes error messages for user-friendly display
  /// 
  /// Extracts meaningful error messages from various exception types
  String _normalizeError(Object error) {
    final raw = error.toString();
    
    // Remove 'Exception: ' prefix if present
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    
    // Return the error message if not empty, otherwise return a default message
    return raw.trim().isNotEmpty
        ? raw.trim()
        : 'Something went wrong. Please try again.';
  }

  /// Resets the provider state
  /// 
  /// Useful for testing or when completely resetting the state
  void reset() {
    _sites = [];
    _isLoading = false;
    _isLoadingMore = false;
    _currentPage = 1;
    _totalPages = 0;
    _hasMore = true;
    _errorMessage = null;
    _isLoadingMoreLocked = false;
    notifyListeners();
  }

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
  }) async {
    try {
      final createdSite = await _repository.createSite(
        site: site,
        createdByUserID: createdByUserID,
      );
      
      // Add the new site to the beginning of the list
      _sites.insert(0, createdSite);
      notifyListeners();
      
      return createdSite;
    } catch (e) {
      _errorMessage = _normalizeError(e);
      notifyListeners();
      rethrow;
    }
  }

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
  }) async {
    try {
      final updatedSite = await _repository.updateSite(
        id: id,
        site: site,
        modifiedByUserID: modifiedByUserID,
      );
      
      // Update the site in the list
      final index = _sites.indexWhere((s) => s.siteID == id);
      if (index != -1) {
        _sites[index] = updatedSite;
        notifyListeners();
      }
      
      return updatedSite;
    } catch (e) {
      _errorMessage = _normalizeError(e);
      notifyListeners();
      rethrow;
    }
  }

  /// Deletes a construction site
  /// 
  /// Parameters:
  /// - [id]: The ID of the site to delete
  /// 
  /// Returns true if deletion was successful
  Future<bool> deleteSite({
    required int id,
  }) async {
    _isDeleting = true;
    notifyListeners();
    
    try {
      final success = await _repository.deleteSite(id: id);
      
      if (success) {
        // Remove the site from the list
        _sites.removeWhere((s) => s.siteID == id);
        notifyListeners();
      }
      
      return success;
    } catch (e) {
      _errorMessage = _normalizeError(e);
      notifyListeners();
      rethrow;
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }
}

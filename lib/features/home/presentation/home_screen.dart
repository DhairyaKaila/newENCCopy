import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconly/iconly.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:enc/app/constants/app_constants.dart';
import 'package:enc/core/services/storage_service.dart';
import 'package:enc/features/home/domain/models/site_data.dart';
import 'package:enc/features/master_data/presentation/manage_master_data/manage_master_data_screen.dart';
import 'package:enc/features/materials/presentation/add_material_receipt/add_material_receipt_screen.dart';
import 'package:enc/features/sites/data/datasources/construction_site_remote_data_source.dart';
import 'package:enc/features/sites/data/models/construction_site_model.dart';
import 'package:enc/features/sites/data/repositories/construction_site_repository_impl.dart';
import 'package:enc/features/sites/domain/repositories/construction_site_repository.dart';
import 'package:enc/features/sites/presentation/providers/construction_site_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  late final ConstructionSiteProvider _siteProvider;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _siteProvider = ConstructionSiteProvider(
      ConstructionSiteRepositoryImpl(
        ConstructionSiteRemoteDataSourceImpl(),
      ),
    );
    _siteProvider.loadInitialSites();
    _screens = [
      HomeContent(siteProvider: _siteProvider),
      const ManageMasterDataScreen(),
    ];
  }

  late List<Widget> _screens;

  @override
  void dispose() {
    _pageController.dispose();
    _siteProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Colors.black,
      extendBody: true,
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: _screens,
        // Add PageStorageKey to help with state preservation
        key: const PageStorageKey('home_page_view'),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(80, 0, 80, 15),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(1000),
          child: Container(
            height: 75,
            decoration: BoxDecoration(
              color: const Color(0xFF333333),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildFloatingNavItem(IconlyBold.home, 0),
                _buildFloatingNavItem(Icons.add, 1),
                _buildFloatingNavItem(IconlyBold.category, 2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingNavItem(IconData icon, int index) {
    final isSelected = _currentIndex == index || (index == 2 && _currentIndex == 1);
    final isAddIcon = index == 1;
    
    return GestureDetector(
      onTap: () {
        if (isAddIcon) {
          Get.toNamed('/add-site');
        } else {
          _pageController.animateToPage(
            index == 2 ? 1 : index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      },
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: isAddIcon ? Colors.white : Colors.transparent,
          border: isAddIcon ? null : Border.all(color: Colors.white.withOpacity(0.3), width: 2),
          borderRadius: BorderRadius.circular(1000),
        ),
        child: Icon(
          icon,
          color: isAddIcon
              ? Colors.black
              : (isSelected
                  ? const Color(0xFFF07832)
                  : Colors.white.withOpacity(0.6)),
          size: isAddIcon ? 32 : 24,
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData lightIcon, IconData boldIcon, String label, int index) {
    final isSelected = _currentIndex == index;
    
    return GestureDetector(
      onTap: () {
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? boldIcon : lightIcon,
              color: isSelected ? const Color(0xFF14110E) : Colors.grey[600],
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.aBeeZee(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? const Color(0xFF14110E) : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeContent extends StatefulWidget {
  final ConstructionSiteProvider siteProvider;
  const HomeContent({super.key, required this.siteProvider});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  late final ScrollController _scrollController;
  final GlobalKey<_SitesListState> _sitesListKey = GlobalKey();
  bool _isDeleteDialogShown = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(begin: const Offset(0, 0.02), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
    
    // Initialize scroll controller for infinite scroll
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  /// Scroll listener for infinite scroll pagination
  /// Loads more sites when user scrolls near the bottom
  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      widget.siteProvider.loadMoreSites();
    }
  }

  /// Handles pull-to-refresh action
  Future<void> _handleRefresh() async {
    await widget.siteProvider.refreshSites();
  }

  void _showAddSiteDialog() {
    final nameController = TextEditingController();
    final locationController = TextEditingController();
    
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.3),
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.96,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD700).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.add_location_alt,
                              color: Color(0xFFFFD700),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Text(
                              'Add New Site',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF14110E),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // Input Fields
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                          ),
                        ),
                        child: TextField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Site Name',
                            labelStyle: TextStyle(
                              color: Color(0xFF14110E),
                              fontWeight: FontWeight.w600,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(16),
                            hintText: 'Enter site name',
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF14110E),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                          ),
                        ),
                        child: TextField(
                          controller: locationController,
                          decoration: const InputDecoration(
                            labelText: 'Location',
                            labelStyle: TextStyle(
                              color: Color(0xFF14110E),
                              fontWeight: FontWeight.w600,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(16),
                            hintText: 'Enter location',
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF14110E),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Buttons
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.grey.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              height: 50,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFD700),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: TextButton(
                                onPressed: () {
                                  if (nameController.text.isNotEmpty && locationController.text.isNotEmpty) {
                                    _sitesListKey.currentState?._addNewSite(
                                      nameController.text,
                                      locationController.text,
                                    );
                                    Navigator.pop(context);
                                  }
                                },
                                child: const Text(
                                  'Add Site',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF14110E),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.siteProvider,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            color: Color(0xFFECE8E7),
          ),
          child: SafeArea(
            top: true,
            bottom: false,
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: Consumer<ConstructionSiteProvider>(
                  builder: (context, provider, child) {
                    // Show error snackbar if there's an error
                    if (provider.errorMessage != null) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        Get.snackbar(
                          'Error',
                          provider.errorMessage!,
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: Colors.red.withValues(alpha: 0.85),
                          colorText: Colors.white,
                          margin: const EdgeInsets.only(top: 10, left: 16, right: 16),
                        );
                        provider.clearError();
                      });
                    }
                    
                    // Show loading popup during deletion
                    if (provider.isDeleting && !_isDeleteDialogShown) {
                      _isDeleteDialogShown = true;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) => const _DeleteLoadingDialog(),
                        );
                      });
                    }
                    
                    // Close dialog when deletion completes
                    if (!provider.isDeleting && _isDeleteDialogShown) {
                      _isDeleteDialogShown = false;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        Navigator.of(context).pop();
                      });
                    }
                    
                    return RefreshIndicator(
                      onRefresh: _handleRefresh,
                      color: const Color(0xFFFFD700),
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: 16,
                            right: 16,
                            top: 10,
                            bottom: 28,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _HeaderRow(),
                              const SizedBox(height: 14),
                              _SearchBar(onFilterTap: () => _sitesListKey.currentState?._showFilterBottomSheet(), provider: provider),
                              const SizedBox(height: 18),
                              _SectionHeader(title: 'Your Sites', onSeeAll: () {}, showAddButton: true, onAddTap: () {
                                Get.toNamed('/add-site');
                              }),
                              const SizedBox(height: 12),
                              
                              // Show loading indicator for initial load
                              if (provider.isLoading)
                                Column(
                                  children: [
                                    const _SkeletonCard(),
                                    const SizedBox(height: 16),
                                    const _SkeletonCard(),
                                    const SizedBox(height: 16),
                                    const _SkeletonCard(),
                                  ],
                                ),
                              
                              // Show sites list or empty state
                              if (!provider.isLoading)
                                _SitesList(
                                  key: _sitesListKey,
                                  provider: provider,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(
          child: Text(
            'Hello\nWelcome!',
            style: TextStyle(
              height: 1.05,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Color(0xFF14110E),
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () {
            Get.toNamed('/profile');
          },
          child: const _ProfileAvatar(),
        ),
      ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.80),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/img1.jpg',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const DecoratedBox(
            decoration: BoxDecoration(color: Color(0xFFEDE6D0)),
            child: Icon(IconlyLight.profile, size: 24, color: Color(0xFF14110E)),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.onSeeAll, this.showAddButton = false, this.onAddTap});

  final String title;
  final VoidCallback onSeeAll;
  final bool showAddButton;
  final VoidCallback? onAddTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF14110E),
          ),
        ),
        const Spacer(),
        if (showAddButton)
          GestureDetector(
            onTap: onAddTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF07832),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, size: 16, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(
                    'Add Site',
                    style: GoogleFonts.aBeeZee(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _SearchBar extends StatefulWidget {
  const _SearchBar({required this.onFilterTap, required this.provider});

  final VoidCallback onFilterTap;
  final ConstructionSiteProvider provider;

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    // Cancel previous timer
    _debounceTimer?.cancel();

    // Set new timer with 500ms debounce
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      widget.provider.searchSites(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F4F3),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 14,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(IconlyLight.search, size: 20, color: Color(0xFF14110E)),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: 'Search Sites...',
                    hintStyle: TextStyle(
                      color: Colors.black45,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onChanged: _onSearchChanged,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SitesList extends StatefulWidget {
  const _SitesList({super.key, required this.provider});

  final ConstructionSiteProvider provider;

  @override
  State<_SitesList> createState() => _SitesListState();
}

class _SitesListState extends State<_SitesList> {
  void _addNewSite(String name, String location) {
    // This method is kept for the add site dialog
    // In a real implementation, this would call an API to add the site
    // and then refresh the list
    widget.provider.refreshSites();
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Filter Sites',
                style: GoogleFonts.aBeeZee(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF14110E),
                ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sites = widget.provider.sites;
    final isLoadingMore = widget.provider.isLoadingMore;
    final hasMore = widget.provider.hasMore;
    
    // Show empty state if no sites
    if (sites.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.location_off,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'No sites found',
                style: GoogleFonts.aBeeZee(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    return Column(
      children: [
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: sites.length,
          itemBuilder: (context, index) {
            // Convert ConstructionSiteModel to SiteData
            final siteData = _convertToSiteData(sites[index]);
            return _SiteCard(site: siteData);
          },
        ),
        
        // Show loading indicator at bottom when loading more
        if (isLoadingMore)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: _SkeletonCard(),
          ),
        
        // Show "No more sites" message when at end of list
        if (!hasMore && sites.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                'No more sites available',
                style: GoogleFonts.aBeeZee(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[500],
                ),
              ),
            ),
          ),
      ],
    );
  }
  
  /// Converts ConstructionSiteModel to SiteData for existing UI
  SiteData _convertToSiteData(dynamic siteModel) {
    // If it's already a SiteData, return it
    if (siteModel is SiteData) {
      return siteModel;
    }
    
    // Otherwise, convert from ConstructionSiteModel
    // This is a simplified conversion - in production you might want more sophisticated mapping
    return SiteData(
      siteID: siteModel.siteID ?? 0,
      name: siteModel.siteName ?? 'Unknown Site',
      siteCode: siteModel.siteCode ?? '',
      address: siteModel.address ?? '',
      city: siteModel.city ?? '',
      state: siteModel.state ?? '',
      pincode: siteModel.pincode ?? '',
      contactPerson: siteModel.contactPerson ?? '',
      contactNumber: siteModel.contactNumber ?? '',
      isActive: siteModel.isActive ?? true,
      location: '${siteModel.address}, ${siteModel.city}',
      status: siteModel.isActive ? 'Active' : 'Inactive',
      remarks: siteModel.remarks ?? '',
      progress: 0.0, // API doesn't provide progress
      image: 'assets/images/default_site.jpg',
      materials: 0, // API doesn't provide materials count
      equipment: 0, // API doesn't provide equipment count
      createdDate: DateTime.tryParse(siteModel.createdDate) ?? DateTime.now(),
    );
  }
}

class _SiteCard extends StatefulWidget {
  final SiteData site;

  const _SiteCard({required this.site});

  @override
  State<_SiteCard> createState() => _SiteCardState();
}

class _SiteCardState extends State<_SiteCard> {
  void _handleEdit() {
    Get.toNamed('/add-site', arguments: {'site': widget.site, 'isEdit': true});
  }

  void _handleDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          'Delete Site?',
          style: GoogleFonts.aBeeZee(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF14110E),
          ),
        ),
        content: Text(
          'Are you sure you want to delete this site?',
          style: GoogleFonts.aBeeZee(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF14110E),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.aBeeZee(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteSite();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(
              'Delete',
              style: GoogleFonts.aBeeZee(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteSite() async {
    try {
      final provider = Provider.of<ConstructionSiteProvider>(context, listen: false);
      await provider.deleteSite(id: widget.site.siteID);
      
      if (mounted) {
        Get.snackbar(
          'Success',
          'Site deleted successfully!',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green.withValues(alpha: 0.85),
          colorText: Colors.white,
          margin: const EdgeInsets.only(top: 10, left: 16, right: 16),
        );
      }
    } catch (e) {
      if (mounted) {
        Get.snackbar(
          'Error',
          'Failed to delete site',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red.withValues(alpha: 0.85),
          colorText: Colors.white,
          margin: const EdgeInsets.only(top: 10, left: 16, right: 16),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.toNamed('/site-entries', arguments: widget.site);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F4F3),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Stack(
              children: [
                _GlassCard(site: widget.site),
                Positioned(
                  top: 12,
                  right: 12,
                  child: PopupMenuButton<String>(
                    color: const Color(0xFFF7F3F2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECE8E7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.more_vert,
                        size: 20,
                        color: Color(0xFF14110E),
                      ),
                    ),
                    onSelected: (value) {
                      if (value == 'edit') {
                        _handleEdit();
                      } else if (value == 'delete') {
                        _handleDelete();
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit, size: 20, color: Color(0xFF14110E)),
                            const SizedBox(width: 12),
                            Text(
                              'Edit',
                              style: GoogleFonts.aBeeZee(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF14110E),
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(Icons.delete, size: 20, color: Colors.red),
                            const SizedBox(width: 12),
                            Text(
                              'Delete',
                              style: GoogleFonts.aBeeZee(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF8F4F3),
            const Color(0xFFF8F4F3).withValues(alpha: 0.98),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header skeleton
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 24,
                width: 150,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 80,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  Container(
                    width: 50,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  Container(
                    width: 50,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Divider skeleton
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.06),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          // Info items skeleton
          _buildSkeletonInfoItem(),
          const SizedBox(height: 16),
          _buildSkeletonInfoItem(),
          const SizedBox(height: 16),
          _buildSkeletonInfoItem(),
          const SizedBox(height: 20),
          
          // Created date skeleton
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 80,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 100,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonInfoItem() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 60,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DeleteLoadingDialog extends StatelessWidget {
  const _DeleteLoadingDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFFD700)),
            ),
            SizedBox(height: 16),
            Text(
              'Deleting site...',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF14110E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final SiteData site;

  const _GlassCard({required this.site});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF8F4F3),
            const Color(0xFFF8F4F3).withValues(alpha: 0.98),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with name and site code
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                site.name,
                style: GoogleFonts.aBeeZee(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF14110E),
                ),
              ),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECE8E7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        site.isActive ? 'Active' : 'Inactive',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF757575),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECE8E7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${site.city}, ${site.state}',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF757575),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Divider
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.06),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          // Info Grid
          _buildInfoGrid(),
          const SizedBox(height: 20),
          
          // Created Date
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFF07832).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: Color(0xFFF07832),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Created Date',
                    style: GoogleFonts.aBeeZee(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF757575),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatDate(site.createdDate),
                    style: GoogleFonts.aBeeZee(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF14110E),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoGrid() {
    return Column(
      children: [
        _buildInfoItem(
          icon: Icons.location_on_outlined,
          label: 'Address',
          value: '${site.address}, ${site.city}',
        ),
        const SizedBox(height: 16),
        _buildInfoItem(
          icon: Icons.person_outline,
          label: 'Contact Person',
          value: site.contactPerson,
        ),
        const SizedBox(height: 16),
        _buildInfoItem(
          icon: Icons.phone_outlined,
          label: 'Contact Number',
          value: site.contactNumber,
        ),
        if (site.remarks.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildInfoItem(
            icon: Icons.note_outlined,
            label: 'Remarks',
            value: site.remarks,
          ),
        ],
      ],
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFECE8E7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 20,
            color: const Color(0xFF757575),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.aBeeZee(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF757575),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: GoogleFonts.aBeeZee(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF14110E),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  void _showEditDialog(BuildContext context) async {
    final nameController = TextEditingController(text: site.name);
    final addressController = TextEditingController(text: site.address);
    final cityController = TextEditingController(text: site.city);
    final stateController = TextEditingController(text: site.state);
    final pincodeController = TextEditingController(text: site.pincode);
    final contactPersonController = TextEditingController(text: site.contactPerson);
    final contactNumberController = TextEditingController(text: site.contactNumber);
    final remarksController = TextEditingController(text: site.remarks);
    bool isActive = site.isActive;

    // Get user ID from storage
    final storageService = await StorageService.getInstance();
    final userId = storageService.getInt(AppConstants.userIdKey) ?? 0;

    if (!context.mounted) return;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.3),
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.zero,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.96,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Header
                          Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFD700).withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  color: Color(0xFFFFD700),
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              const Expanded(
                                child: Text(
                                  'Edit Site',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF14110E),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          
                          // Input Fields
                          _buildTextField(nameController, 'Site Name'),
                          const SizedBox(height: 12),
                          _buildTextField(addressController, 'Address'),
                          const SizedBox(height: 12),
                          _buildTextField(cityController, 'City'),
                          const SizedBox(height: 12),
                          _buildTextField(stateController, 'State'),
                          const SizedBox(height: 12),
                          _buildTextField(pincodeController, 'Pincode'),
                          const SizedBox(height: 12),
                          _buildTextField(contactPersonController, 'Contact Person'),
                          const SizedBox(height: 12),
                          _buildTextField(contactNumberController, 'Contact Number'),
                          const SizedBox(height: 12),
                          _buildTextField(remarksController, 'Remarks'),
                          const SizedBox(height: 16),
                          
                          // Active Toggle
                          Row(
                            children: [
                              const Text(
                                'Active Status',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF14110E),
                                ),
                              ),
                              const Spacer(),
                              Switch(
                                value: isActive,
                                onChanged: (value) {
                                  setState(() {
                                    isActive = value;
                                  });
                                },
                                activeColor: const Color(0xFFFFD700),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          
                          // Buttons
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text(
                                      'Cancel',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFD700),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: TextButton(
                                    onPressed: () async {
                                      // Get the provider from context
                                      final provider = context.read<ConstructionSiteProvider>();
                                      
                                      // Create updated site model
                                      final updatedSite = ConstructionSiteModel(
                                        siteID: site.siteID,
                                        siteName: nameController.text,
                                        siteCode: site.siteCode,
                                        address: addressController.text,
                                        city: cityController.text,
                                        state: stateController.text,
                                        pincode: pincodeController.text,
                                        contactPerson: contactPersonController.text,
                                        contactNumber: contactNumberController.text,
                                        remarks: remarksController.text,
                                        isActive: isActive,
                                        createdDate: site.createdDate.toIso8601String(),
                                        modifiedDate: DateTime.now().toIso8601String(),
                                      );
                                      
                                      try {
                                        await provider.updateSite(
                                          id: site.siteID,
                                          site: updatedSite,
                                          modifiedByUserID: userId,
                                        );
                                        
                                        if (context.mounted) {
                                          Navigator.pop(context);
                                          Get.snackbar(
                                            'Success',
                                            'Site updated successfully',
                                            snackPosition: SnackPosition.TOP,
                                            backgroundColor: Colors.green.withValues(alpha: 0.85),
                                            colorText: Colors.white,
                                            margin: const EdgeInsets.only(top: 10, left: 16, right: 16),
                                          );
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          Get.snackbar(
                                            'Error',
                                            'Failed to update site: $e',
                                            snackPosition: SnackPosition.TOP,
                                            backgroundColor: Colors.red.withValues(alpha: 0.85),
                                            colorText: Colors.white,
                                            margin: const EdgeInsets.only(top: 10, left: 16, right: 16),
                                          );
                                        }
                                      }
                                    },
                                    child: const Text(
                                      'Update',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF14110E),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFFD700).withValues(alpha: 0.3),
        ),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: Color(0xFF14110E),
            fontWeight: FontWeight.w600,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Color(0xFF14110E),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.3),
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.85,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Delete Site',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF14110E),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Are you sure you want to delete "${site.name}"?',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.aBeeZee(
                          fontSize: 14,
                          color: const Color(0xFF757575),
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Buttons
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.grey.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.red.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: TextButton(
                                onPressed: () async {
                                  // Get the provider from context
                                  final provider = context.read<ConstructionSiteProvider>();
                                  
                                  try {
                                    await provider.deleteSite(id: site.siteID);
                                    
                                    if (context.mounted) {
                                      Navigator.pop(context);
                                      Get.snackbar(
                                        'Success',
                                        'Site deleted successfully',
                                        snackPosition: SnackPosition.TOP,
                                        backgroundColor: Colors.green.withValues(alpha: 0.85),
                                        colorText: Colors.white,
                                        margin: const EdgeInsets.only(top: 10, left: 16, right: 16),
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      Navigator.pop(context);
                                      Get.snackbar(
                                        'Error',
                                        'Failed to delete site: $e',
                                        snackPosition: SnackPosition.TOP,
                                        backgroundColor: Colors.red.withValues(alpha: 0.85),
                                        colorText: Colors.white,
                                        margin: const EdgeInsets.only(top: 10, left: 16, right: 16),
                                      );
                                    }
                                  }
                                },
                                child: const Text(
                                  'Delete',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 18,
              color: Colors.black,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.aBeeZee(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF757575),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.aBeeZee(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF14110E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'in progress':
        return Colors.blue;
      case 'new':
        return Colors.orange;
      case 'completed':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shows a searchable, paginated selection bottom sheet.
///
/// [loader] is called with the current search query and page number and must
/// return the items for that page plus whether another page exists.
/// [headerBuilder] optionally renders a widget (e.g. an "All" option) between
/// the search field and the results list. It receives the sheet's context so
/// it can pop the sheet with a custom result.
Future<T?> showSearchSelectionSheet<T>(
  BuildContext context, {
  required String title,
  required Future<({List<T> items, bool hasNextPage})> Function(
    String query,
    int pageNumber,
  )
  loader,
  required String Function(T) labelBuilder,
  String? selectedLabel,
  Widget Function(BuildContext sheetContext)? headerBuilder,
}) async {
  final searchController = TextEditingController();
  final scrollController = ScrollController();
  Timer? debounce;

  final result = await showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      List<T> items = <T>[];
      bool isLoading = true;
      bool hasLoaded = false;
      bool fetchStarted = false;
      bool isLoadingMore = false;
      bool hasNextPage = true;
      int pageNumber = 1;
      String? loadError;
      String query = '';

      return StatefulBuilder(
        builder: (context, setSheetState) {
          final mediaQuery = MediaQuery.of(context);
          final sheetHeight = mediaQuery.size.height * 0.7;

          late void Function() maybeAutoLoadMore;

          Future<void> fetch(String q) async {
            if (!sheetContext.mounted) return;
            try {
              final result = await loader(q, 1);
              if (!sheetContext.mounted) return;
              setSheetState(() {
                items = List<T>.from(result.items);
                hasNextPage = result.hasNextPage;
                pageNumber = 1;
                isLoading = false;
                hasLoaded = true;
                loadError = null;
              });
              maybeAutoLoadMore();
            } catch (e) {
              if (!sheetContext.mounted) return;
              setSheetState(() {
                isLoading = false;
                hasLoaded = true;
                loadError = 'Failed to load. Please try again.';
              });
            }
          }

          Future<void> loadMore() async {
            if (isLoadingMore || !hasNextPage || isLoading) return;
            setSheetState(() => isLoadingMore = true);
            try {
              final result = await loader(query, pageNumber + 1);
              if (!sheetContext.mounted) return;
              setSheetState(() {
                items = [...items, ...result.items];
                hasNextPage = result.hasNextPage;
                pageNumber += 1;
                isLoadingMore = false;
              });
              maybeAutoLoadMore();
            } catch (_) {
              if (!sheetContext.mounted) return;
              setSheetState(() => isLoadingMore = false);
            }
          }

          maybeAutoLoadMore = () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!sheetContext.mounted) return;
              if (hasNextPage &&
                  !isLoadingMore &&
                  !isLoading &&
                  scrollController.hasClients &&
                  scrollController.position.maxScrollExtent <= 0) {
                loadMore();
              }
            });
          };

          if (!fetchStarted) {
            fetchStarted = true;
            WidgetsBinding.instance.addPostFrameCallback((_) => fetch(''));
          }

          return SizedBox(
            height: sheetHeight < 200 ? 200 : sheetHeight,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.aBeeZee(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1F2937),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(
                          Icons.close,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: searchController,
                    onChanged: (v) {
                      query = v;
                      debounce?.cancel();
                      debounce = Timer(const Duration(milliseconds: 400), () {
                        if (!sheetContext.mounted) return;
                        setSheetState(() => isLoading = true);
                        fetch(query);
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search...',
                      hintStyle: GoogleFonts.aBeeZee(
                        fontSize: 14,
                        color: const Color(0xFF9CA3AF),
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF9CA3AF),
                        size: 20,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF3F4F6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                      ),
                    ),
                    style: GoogleFonts.aBeeZee(fontSize: 14),
                  ),
                ),
                const SizedBox(height: 8),
                if (headerBuilder != null) headerBuilder(sheetContext),
                Expanded(
                  child: isLoading && !hasLoaded
                      ? const Center(child: CircularProgressIndicator())
                      : loadError != null
                      ? Center(
                          child: Text(
                            loadError!,
                            style: GoogleFonts.aBeeZee(
                              fontSize: 14,
                              color: const Color(0xFF9CA3AF),
                            ),
                          ),
                        )
                      : items.isEmpty
                      ? Center(
                          child: Text(
                            'No results found',
                            style: GoogleFonts.aBeeZee(
                              fontSize: 14,
                              color: const Color(0xFF9CA3AF),
                            ),
                          ),
                        )
                      : NotificationListener<ScrollNotification>(
                          onNotification: (notification) {
                            if (notification.metrics.pixels >=
                                notification.metrics.maxScrollExtent - 200) {
                              loadMore();
                            }
                            return false;
                          },
                          child: ListView.separated(
                            controller: scrollController,
                            itemCount:
                                items.length + (isLoadingMore ? 1 : 0),
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              if (index >= items.length) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: Center(
                                    child: SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ),
                                );
                              }
                              final item = items[index];
                              final label = labelBuilder(item);
                              return ListTile(
                                title: Text(
                                  label,
                                  style: GoogleFonts.aBeeZee(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF1F2937),
                                  ),
                                ),
                                trailing: label == selectedLabel
                                    ? const Icon(
                                        Icons.check,
                                        color: Color(0xFF3B82F6),
                                        size: 20,
                                      )
                                    : null,
                                onTap: () =>
                                    Navigator.pop(sheetContext, item),
                              );
                            },
                          ),
                        ),
                ),
                if (isLoading && hasLoaded)
                  const LinearProgressIndicator(minHeight: 2),
              ],
            ),
          );
        },
      );
    },
  );

  debounce?.cancel();
  // Dispose after the sheet's dismiss animation finishes to avoid
  // "TextEditingController was used after being disposed" errors.
  Future.delayed(const Duration(milliseconds: 500), () {
    searchController.dispose();
    scrollController.dispose();
  });
  return result;
}

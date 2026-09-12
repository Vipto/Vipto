import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'category_filter.dart';
import 'home_motion.dart';
import 'home_search_bar.dart';

/// Sticky search + category section pinned below the home header matching vipto_home_v3.html.
class HomePinnedHeader extends StatelessWidget {
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback? onSearchClear;
  final ValueChanged<bool>? onSearchFocusChanged;

  const HomePinnedHeader({
    super.key,
    required this.searchController,
    required this.searchFocusNode,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    this.onSearchSubmitted,
    this.onSearchClear,
    this.onSearchFocusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColorPalette.canvas,
      padding: const EdgeInsets.fromLTRB(
        0,
        10,
        0,
        8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: HomeSearchBar(
              controller: searchController,
              focusNode: searchFocusNode,
              onQuerySubmitted: onSearchSubmitted,
              onClear: onSearchClear,
              onFocusChanged: onSearchFocusChanged,
            ),
          ),
          const SizedBox(height: 8),
          CategoryFilter(
            categories: categories,
            selected: selectedCategory,
            onSelected: onCategorySelected,
          ),
        ],
      ),
    );
  }
}

/// Sliver delegate that keeps search and categories visible while scrolling.
class HomePinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback? onSearchClear;
  final ValueChanged<bool>? onSearchFocusChanged;

  HomePinnedHeaderDelegate({
    required this.searchController,
    required this.searchFocusNode,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    this.onSearchSubmitted,
    this.onSearchClear,
    this.onSearchFocusChanged,
  });

  @override
  double get minExtent => 138.0;

  @override
  double get maxExtent => 138.0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    assert(minExtent <= maxExtent);
    return SizedBox(
      height: maxExtent,
      child: Material(
        elevation: overlapsContent ? 2 : 0,
        shadowColor: AppShadows.level2.first.color,
        color: AppColorPalette.canvas,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: HomeMotion.emphasized,
          decoration: BoxDecoration(
            color: AppColorPalette.canvas,
            border: Border(
              bottom: BorderSide(
                color: overlapsContent
                    ? AppColorPalette.line
                    : AppColorPalette.canvas,
              ),
            ),
          ),
          child: HomePinnedHeader(
            searchController: searchController,
            searchFocusNode: searchFocusNode,
            categories: categories,
            selectedCategory: selectedCategory,
            onCategorySelected: onCategorySelected,
            onSearchSubmitted: onSearchSubmitted,
            onSearchClear: onSearchClear,
            onSearchFocusChanged: onSearchFocusChanged,
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant HomePinnedHeaderDelegate oldDelegate) {
    return oldDelegate.selectedCategory != selectedCategory ||
        oldDelegate.categories != categories;
  }
}

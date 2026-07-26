import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'category_filter.dart';
import 'home_motion.dart';
import 'home_search_bar.dart';

/// Sticky search + category section pinned below the home header.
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
      color: AppColorPalette.neutral50,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HomeSearchBar(
            controller: searchController,
            focusNode: searchFocusNode,
            onQuerySubmitted: onSearchSubmitted,
            onClear: onSearchClear,
            onFocusChanged: onSearchFocusChanged,
          ),
          const SizedBox(height: AppSpacing.md),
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
  double get minExtent => 144;

  @override
  double get maxExtent => 144;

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
        color: AppColorPalette.neutral50,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: HomeMotion.emphasized,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: overlapsContent
                    ? AppColorPalette.neutral200
                    : AppColorPalette.neutral50,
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

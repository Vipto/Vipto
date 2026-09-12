import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/tokens.dart';

/// Category metadata with real photography URLs matching vipto_home_v3.html.
class CategoryItem {
  final String label;
  final IconData icon;
  final String photoUrl;

  const CategoryItem({
    required this.label,
    required this.icon,
    this.photoUrl = '',
  });
}

/// Category items matching vipto_home_v3.html reference.
/// NOTE: Replace placeholder seeded URLs with actual backend assets when CDN is connected.
const List<CategoryItem> kHomeCategories = [
  CategoryItem(
    label: 'All',
    icon: Icons.grid_view_rounded,
    photoUrl: '', // 'All' uses plain icon on navy
  ),
  CategoryItem(
    label: 'Electronics',
    icon: Icons.devices_rounded,
    // Real asset placeholder seed - swap with cloud storage category thumbnail
    photoUrl: 'https://picsum.photos/seed/vipto-electronics/80/80',
  ),
  CategoryItem(
    label: 'Fashion',
    icon: Icons.checkroom_rounded,
    // Real asset placeholder seed - swap with cloud storage category thumbnail
    photoUrl: 'https://picsum.photos/seed/vipto-fashion/80/80',
  ),
  CategoryItem(
    label: 'Grocery',
    icon: Icons.shopping_basket_rounded,
    // Real asset placeholder seed - swap with cloud storage category thumbnail
    photoUrl: 'https://picsum.photos/seed/vipto-grocery/80/80',
  ),
  CategoryItem(
    label: 'Home',
    icon: Icons.chair_rounded,
    // Real asset placeholder seed - swap with cloud storage category thumbnail
    photoUrl: 'https://picsum.photos/seed/vipto-home/80/80',
  ),
  CategoryItem(
    label: 'Beauty',
    icon: Icons.auto_awesome_rounded,
    // Real asset placeholder seed - swap with cloud storage category thumbnail
    photoUrl: 'https://picsum.photos/seed/vipto-beauty/80/80',
  ),
];

CategoryItem categoryItemFor(String label) {
  return kHomeCategories.firstWhere(
    (item) => item.label.toLowerCase() == label.toLowerCase(),
    orElse: () => CategoryItem(
      label: label,
      icon: Icons.category_rounded,
      photoUrl: 'https://picsum.photos/seed/vipto-${label.toLowerCase()}/80/80',
    ),
  );
}

/// Horizontal scrollable category filter matching vipto_home_v3.html cat-row.
class CategoryFilter extends StatelessWidget {
  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  const CategoryFilter({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (_, index) {
          final category = categories[index];
          final item = categoryItemFor(category);
          final isSelected = category.toLowerCase() == selected.toLowerCase();

          return _CategoryPill(
            item: item,
            isSelected: isSelected,
            onTap: () {
              HapticFeedback.selectionClick();
              onSelected(category);
            },
          );
        },
      ),
    );
  }
}

class _CategoryPill extends StatefulWidget {
  final CategoryItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryPill({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_CategoryPill> createState() => _CategoryPillState();
}

class _CategoryPillState extends State<_CategoryPill> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isSelected = widget.isSelected;
    final isAll = item.label.toLowerCase() == 'all';

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.fromLTRB(8, 5, 14, 5),
          decoration: BoxDecoration(
            color: isSelected ? AppColorPalette.navy800 : AppColorPalette.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: isSelected ? AppColorPalette.navy800 : AppColorPalette.line,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColorPalette.navy800.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                      spreadRadius: -4,
                    ),
                  ]
                : AppShadows.none,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Thumbnail / Icon (26x26 circular)
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? AppColorPalette.surface.withValues(alpha: 0.18)
                      : (isAll ? AppColorPalette.navy800 : AppColorPalette.canvas),
                ),
                clipBehavior: Clip.antiAlias,
                child: isAll || item.photoUrl.isEmpty
                    ? Icon(
                        item.icon,
                        size: 14,
                        color: isSelected || isAll ? Colors.white : AppColorPalette.inkSoft,
                      )
                    : CachedNetworkImage(
                        imageUrl: item.photoUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppColorPalette.neutral100,
                          child: const Icon(Icons.photo, size: 12, color: AppColorPalette.inkSoft),
                        ),
                        errorWidget: (context, url, error) => Icon(
                          item.icon,
                          size: 14,
                          color: isSelected ? Colors.white : AppColorPalette.inkSoft,
                        ),
                      ),
              ),
              const SizedBox(width: 8),
              Text(
                item.label,
                style: AppTypography.labelLarge.copyWith(
                  color: isSelected ? Colors.white : AppColorPalette.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

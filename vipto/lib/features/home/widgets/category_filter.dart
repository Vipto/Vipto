import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Category metadata with rich, apprehensible visual identity.
class CategoryItem {
  final String label;
  final IconData icon;
  final IconData? accentIcon;
  final Color iconColor;
  final Color bgStart;
  final Color bgEnd;
  final Color borderColor;
  final Color shadowColor;

  const CategoryItem({
    required this.label,
    required this.icon,
    this.accentIcon,
    required this.iconColor,
    required this.bgStart,
    required this.bgEnd,
    required this.borderColor,
    required this.shadowColor,
  });

  /// Backwards-compatibility getter
  Color get iconBgColor => bgStart;
}

/// Category items with highly recognizable, intuitive badges inspired by Zepto & Swiggy.
const List<CategoryItem> kHomeCategories = [
  CategoryItem(
    label: 'All',
    icon: Icons.dashboard_rounded,
    accentIcon: Icons.auto_awesome_rounded,
    iconColor: Color(0xFF10B981),
    bgStart: Color(0xFFF0FDF4),
    bgEnd: Color(0xFFDCFCE7),
    borderColor: Color(0xFF86EFAC),
    shadowColor: Color(0x2810B981),
  ),
  CategoryItem(
    label: 'Electronics',
    icon: Icons.devices_rounded,
    accentIcon: Icons.bolt_rounded,
    iconColor: Color(0xFF2563EB),
    bgStart: Color(0xFFEFF6FF),
    bgEnd: Color(0xFFDBEAFE),
    borderColor: Color(0xFF93C5FD),
    shadowColor: Color(0x302563EB),
  ),
  CategoryItem(
    label: 'Fashion',
    icon: Icons.checkroom_rounded,
    accentIcon: Icons.shopping_bag_rounded,
    iconColor: Color(0xFFE11D48),
    bgStart: Color(0xFFFFF1F2),
    bgEnd: Color(0xFFFFE4E6),
    borderColor: Color(0xFFFDA4AF),
    shadowColor: Color(0x30E11D48),
  ),
  CategoryItem(
    label: 'Home',
    icon: Icons.weekend_rounded,
    accentIcon: Icons.lightbulb_rounded,
    iconColor: Color(0xFFD97706),
    bgStart: Color(0xFFFFFBEB),
    bgEnd: Color(0xFFFEF3C7),
    borderColor: Color(0xFFFCD34D),
    shadowColor: Color(0x30D97706),
  ),
  CategoryItem(
    label: 'Sports',
    icon: Icons.fitness_center_rounded,
    accentIcon: Icons.directions_run_rounded,
    iconColor: Color(0xFF0284C7),
    bgStart: Color(0xFFF0F9FF),
    bgEnd: Color(0xFFE0F2FE),
    borderColor: Color(0xFF7DD3FC),
    shadowColor: Color(0x300284C7),
  ),
  CategoryItem(
    label: 'Beauty',
    icon: Icons.spa_rounded,
    accentIcon: Icons.auto_awesome_rounded,
    iconColor: Color(0xFF9333EA),
    bgStart: Color(0xFFFAF5FF),
    bgEnd: Color(0xFFF3E8FF),
    borderColor: Color(0xFFD8B4FE),
    shadowColor: Color(0x309333EA),
  ),
  CategoryItem(
    label: 'Grocery',
    icon: Icons.shopping_basket_rounded,
    accentIcon: Icons.eco_rounded,
    iconColor: Color(0xFFEA580C),
    bgStart: Color(0xFFFFF7ED),
    bgEnd: Color(0xFFFFEDD5),
    borderColor: Color(0xFFFDBA74),
    shadowColor: Color(0x30EA580C),
  ),
];

CategoryItem categoryItemFor(String label) {
  final lower = label.toLowerCase();
  for (final item in kHomeCategories) {
    if (item.label.toLowerCase() == lower) return item;
  }

  // Fallbacks for secondary categories
  if (lower.contains('book')) {
    return const CategoryItem(
      label: 'Books',
      icon: Icons.menu_book_rounded,
      accentIcon: Icons.bookmark_rounded,
      iconColor: Color(0xFFD97706),
      bgStart: Color(0xFFFEFCE8),
      bgEnd: Color(0xFFFEF08A),
      borderColor: Color(0xFFFDE047),
      shadowColor: Color(0x30D97706),
    );
  } else if (lower.contains('pharma') || lower.contains('medic') || lower.contains('health')) {
    return const CategoryItem(
      label: 'Pharmacy',
      icon: Icons.local_hospital_rounded,
      accentIcon: Icons.add_rounded,
      iconColor: Color(0xFF059669),
      bgStart: Color(0xFFECFDF5),
      bgEnd: Color(0xFFA7F3D0),
      borderColor: Color(0xFF6EE7B7),
      shadowColor: Color(0x30059669),
    );
  } else if (lower.contains('auto') || lower.contains('car')) {
    return const CategoryItem(
      label: 'Automotive',
      icon: Icons.directions_car_rounded,
      accentIcon: Icons.build_rounded,
      iconColor: Color(0xFF4F46E5),
      bgStart: Color(0xFFEEF2FF),
      bgEnd: Color(0xFFC7D2FE),
      borderColor: Color(0xFFA5B4FC),
      shadowColor: Color(0x304F46E5),
    );
  }

  return CategoryItem(
    label: label,
    icon: Icons.category_rounded,
    accentIcon: Icons.star_rounded,
    iconColor: const Color(0xFF2563EB),
    bgStart: const Color(0xFFEFF6FF),
    bgEnd: const Color(0xFFDBEAFE),
    borderColor: const Color(0xFFBFDBFE),
    shadowColor: const Color(0x282563EB),
  );
}

/// Horizontal scrollable category filter matching the Zepto/Swiggy inspired cards.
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
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (_, index) {
          final category = categories[index];
          final item = categoryItemFor(category);
          final isSelected = category.toLowerCase() == selected.toLowerCase();

          return _CategoryCard(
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

class _CategoryCard extends StatefulWidget {
  final CategoryItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isSelected = widget.isSelected;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 68,
          height: 74,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? const Color(0xFF13B981) : const Color(0xFFE2E8F0),
              width: isSelected ? 2.0 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? const Color(0xFF13B981).withValues(alpha: 0.16)
                    : Colors.black.withValues(alpha: 0.03),
                blurRadius: isSelected ? 8 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Rich Apprehensible Category Emblem
              _buildCategoryEmblem(item, isSelected),
              const SizedBox(height: 5),
              // Category Label
              Text(
                item.label,
                style: TextStyle(
                  color: isSelected ? const Color(0xFF071743) : const Color(0xFF475569),
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  letterSpacing: -0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryEmblem(CategoryItem item, bool isSelected) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [item.bgStart, item.bgEnd],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? const Color(0xFF13B981) : item.borderColor,
          width: isSelected ? 1.4 : 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: item.shadowColor,
            blurRadius: isSelected ? 8 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Primary High-Recognition Icon
          Icon(
            item.icon,
            size: 21,
            color: item.iconColor,
          ),

          // Micro Accent Badge (Enhances Instant Comprehension)
          if (item.accentIcon != null)
            Positioned(
              right: 1.5,
              top: 1.5,
              child: Container(
                padding: const EdgeInsets.all(1.5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Icon(
                  item.accentIcon!,
                  size: 8,
                  color: item.iconColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

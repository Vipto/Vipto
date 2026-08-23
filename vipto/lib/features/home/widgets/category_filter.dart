import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/tokens.dart';
import 'home_motion.dart';

/// Category metadata used by the home feed filter chips.
class CategoryItem {
  final String label;
  final IconData icon;

  const CategoryItem({required this.label, required this.icon});
}

/// Default categories shown on the home discovery feed.
const List<CategoryItem> kHomeCategories = [
  CategoryItem(label: 'All', icon: Icons.apps_rounded),
  CategoryItem(label: 'Electronics', icon: Icons.devices_rounded),
  CategoryItem(label: 'Clothing', icon: Icons.checkroom_rounded),
  CategoryItem(label: 'Grocery', icon: Icons.shopping_basket_rounded),
  CategoryItem(label: 'Furniture', icon: Icons.chair_rounded),
  CategoryItem(label: 'Mobile', icon: Icons.smartphone_rounded),
  CategoryItem(label: 'Other', icon: Icons.category_rounded),
];

IconData categoryIconFor(String label) {
  return kHomeCategories
      .firstWhere(
        (item) => item.label.toLowerCase() == label.toLowerCase(),
        orElse: () => kHomeCategories.last,
      )
      .icon;
}

/// Horizontal scrollable category filter with animated chips.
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
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: categories.length,
        separatorBuilder: (_, index) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, index) {
          final category = categories[index];
          return _CategoryChip(
            label: category,
            icon: categoryIconFor(category),
            isSelected: category == selected,
            index: index,
            onTap: () {
              HapticFeedback.lightImpact();
              onSelected(category);
            },
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final int index;

  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    required this.index,
  });

  @override
  State<_CategoryChip> createState() => _CategoryChipState();
}

class _CategoryChipState extends State<_CategoryChip>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppAnimations.normal,
      vsync: this,
      value: widget.isSelected ? 1 : 0,
    );
    _scaleAnimation = Tween<double>(
      begin: 1,
      end: 1.045,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
  }

  @override
  void didUpdateWidget(_CategoryChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected != oldWidget.isSelected) {
      if (widget.isSelected) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = _categoryAccent(widget.label);
    final active = widget.isSelected;
    final interactiveScale = _isPressed ? 0.97 : (_isHovered ? 1.02 : 1.0);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 260 + (widget.index * 28)),
      curve: HomeMotion.entrance,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 8),
            child: child,
          ),
        );
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedScale(
          scale: interactiveScale,
          duration: const Duration(milliseconds: 170),
          curve: HomeMotion.press,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Semantics(
            button: true,
            selected: active,
            label: '${widget.label} category',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                onTapDown: (_) => setState(() => _isPressed = true),
                onTapUp: (_) => setState(() => _isPressed = false),
                onTapCancel: () => setState(() => _isPressed = false),
                borderRadius: BorderRadius.circular(AppRadius.full),
                child: AnimatedContainer(
                  duration: AppAnimations.normal,
                  curve: HomeMotion.emphasized,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.sm,
                    AppSpacing.xs,
                    AppSpacing.lg,
                    AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    gradient: active
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              accent,
                              Color.lerp(
                                    accent,
                                    AppColorPalette.primaryDark,
                                    0.35,
                                  ) ??
                                  accent,
                            ],
                          )
                        : null,
                    color: active ? null : AppColorPalette.surface,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(
                      color: active
                          ? Colors.white.withValues(alpha: 0.12)
                          : (_isHovered
                                ? AppColorPalette.primary100
                                : AppColorPalette.neutral200),
                    ),
                    boxShadow: active
                        ? [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.24),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ]
                        : (_isHovered ? AppShadows.level1 : AppShadows.none),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: AppAnimations.fast,
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColorPalette.textInverse.withValues(
                                  alpha: 0.18,
                                )
                              : _categoryTint(accent),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: active
                                ? AppColorPalette.textInverse.withValues(
                                    alpha: 0.22,
                                  )
                                : accent.withValues(alpha: 0.12),
                          ),
                        ),
                        child: Icon(
                          widget.icon,
                          size: 17,
                          color: active
                              ? AppColorPalette.textInverse
                              : Color.lerp(
                                      accent,
                                      AppColorPalette.primaryDark,
                                      0.16,
                                    ) ??
                                    accent,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        widget.label,
                        style: AppTypography.label.copyWith(
                          color: active
                              ? AppColorPalette.textInverse
                              : AppColorPalette.textPrimary,
                          fontWeight: active
                              ? FontWeight.w800
                              : FontWeight.w700,
                        ),
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 190),
                        curve: HomeMotion.emphasized,
                        child: active
                            ? Padding(
                                padding: const EdgeInsets.only(
                                  left: AppSpacing.sm,
                                ),
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: AppColorPalette.textInverse,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColorPalette.textInverse
                                            .withValues(alpha: 0.45),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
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
    );
  }

  Color _categoryAccent(String label) {
    switch (label.toLowerCase()) {
      case 'electronics':
        return const Color(0xFF2563EB);
      case 'clothing':
        return const Color(0xFFDB2777);
      case 'grocery':
        return const Color(0xFF10B981);
      case 'furniture':
        return const Color(0xFF7C3AED);
      case 'mobile':
        return const Color(0xFF0891B2);
      case 'other':
        return const Color(0xFF475569);
      default:
        return const Color(0xFF111827);
    }
  }

  Color _categoryTint(Color accent) {
    return Color.lerp(accent, AppColorPalette.surface, 0.9) ??
        AppColorPalette.neutral50;
  }
}

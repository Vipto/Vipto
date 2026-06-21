import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Summary row showing result count and active filters on the home feed.
class HomeResultsBar extends StatelessWidget {
  final int resultCount;
  final String selectedCategory;
  final bool hasSearchQuery;
  final VoidCallback? onClearCategory;
  final VoidCallback? onClearSearch;

  const HomeResultsBar({
    super.key,
    required this.resultCount,
    required this.selectedCategory,
    required this.hasSearchQuery,
    this.onClearCategory,
    this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    final hasActiveCategory = selectedCategory != 'All';
    final hasActiveFilters = hasActiveCategory || hasSearchQuery;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  resultCount == 1
                      ? '1 product near you'
                      : '$resultCount products near you',
                  style: AppTypography.title.copyWith(
                    color: AppColorPalette.textPrimary,
                    fontSize: 17,
                  ),
                ),
              ),
              if (hasActiveFilters)
                Text(
                  'Filtered',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColorPalette.primary500,
                  ),
                ),
            ],
          ),
          if (hasActiveFilters) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                if (hasActiveCategory)
                  _FilterChip(
                    label: selectedCategory,
                    onClear: onClearCategory,
                  ),
                if (hasSearchQuery)
                  _FilterChip(
                    label: 'Search active',
                    onClear: onClearSearch,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback? onClear;

  const _FilterChip({
    required this.label,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColorPalette.primary50,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColorPalette.primary100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColorPalette.primaryDark,
            ),
          ),
          if (onClear != null) ...[
            const SizedBox(width: AppSpacing.xs),
            GestureDetector(
              onTap: onClear,
              child: Icon(
                Icons.close_rounded,
                size: 14,
                color: AppColorPalette.primaryDark,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

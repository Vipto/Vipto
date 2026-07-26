import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/tokens.dart';
import 'home_motion.dart';
import 'search_history_store.dart';

/// Premium search field with clear action for the home feed.
class HomeSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String>? onQuerySubmitted;
  final VoidCallback? onClear;
  final ValueChanged<bool>? onFocusChanged;

  const HomeSearchBar({
    super.key,
    required this.controller,
    required this.focusNode,
    this.onQuerySubmitted,
    this.onClear,
    this.onFocusChanged,
  });

  @override
  State<HomeSearchBar> createState() => _HomeSearchBarState();
}

class _HomeSearchBarState extends State<HomeSearchBar> {
  static const List<String> _placeholders = [
    'Search iPhone nearby',
    'Search groceries near you',
    'Search laptops in local stores',
    'Search shoes around you',
  ];

  Timer? _placeholderTimer;
  int _placeholderIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onQueryChanged);
    widget.focusNode.addListener(_onFocusChanged);
    _placeholderTimer = Timer.periodic(const Duration(milliseconds: 2300), (_) {
      if (!mounted || widget.controller.text.isNotEmpty) return;
      setState(() {
        _placeholderIndex = (_placeholderIndex + 1) % _placeholders.length;
      });
    });
  }

  @override
  void dispose() {
    _placeholderTimer?.cancel();
    widget.controller.removeListener(_onQueryChanged);
    widget.focusNode.removeListener(_onFocusChanged);
    super.dispose();
  }

  void _onQueryChanged() {
    setState(() {});
  }

  void _onFocusChanged() {
    widget.onFocusChanged?.call(widget.focusNode.hasFocus);
    setState(() {});
  }

  Future<void> _submitSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    widget.controller.text = trimmed;
    widget.controller.selection = TextSelection.collapsed(
      offset: trimmed.length,
    );

    HapticFeedback.selectionClick();
    await SearchHistoryStore.add(trimmed);
    widget.focusNode.unfocus();
    widget.onQuerySubmitted?.call(trimmed);
  }

  void _clearQuery() {
    HapticFeedback.selectionClick();
    widget.controller.clear();
    widget.onClear?.call();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final hasQuery = widget.controller.text.isNotEmpty;
    final isFocused = widget.focusNode.hasFocus;

    return AnimatedContainer(
      duration: AppAnimations.normal,
      curve: HomeMotion.emphasized,
      transform: Matrix4.identity()
        ..scaleByDouble(isFocused ? 1.012 : 1.0, isFocused ? 1.012 : 1.0, 1, 1),
      decoration: BoxDecoration(
        color: AppColorPalette.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: isFocused
              ? AppColorPalette.primary400
              : AppColorPalette.neutral200,
          width: isFocused ? 1.5 : 1,
        ),
        boxShadow: isFocused
            ? [
                BoxShadow(
                  color: AppColorPalette.primary500.withValues(alpha: 0.18),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
                ...AppShadows.level2,
              ]
            : AppShadows.level1,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Stack(
          children: [
            if (isFocused)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColorPalette.primary50.withValues(alpha: 0.7),
                        AppColorPalette.surface,
                      ],
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: AnimatedContainer(
                duration: AppAnimations.fast,
                curve: HomeMotion.emphasized,
                width: isFocused ? 4 : 0,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColorPalette.primary500,
                      AppColorPalette.success500,
                    ],
                  ),
                ),
              ),
            ),
            TextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              style: AppTypography.body.copyWith(
                color: AppColorPalette.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: _submitSearch,
              decoration: InputDecoration(
                hint: AnimatedSwitcher(
                  duration: AppAnimations.normal,
                  switchInCurve: HomeMotion.entrance,
                  switchOutCurve: AppAnimations.curveDismissal,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.25),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: Text(
                    _placeholders[_placeholderIndex],
                    key: ValueKey(_placeholderIndex),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body.copyWith(
                      color: AppColorPalette.textTertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                prefixIcon: AnimatedContainer(
                  duration: AppAnimations.fast,
                  curve: HomeMotion.emphasized,
                  margin: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: isFocused
                        ? AppColorPalette.primary500
                        : AppColorPalette.neutral100,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: isFocused
                        ? AppColorPalette.textInverse
                        : AppColorPalette.textSecondary,
                  ),
                ),
                suffixIcon: AnimatedSwitcher(
                  duration: AppAnimations.fast,
                  switchInCurve: HomeMotion.entrance,
                  switchOutCurve: AppAnimations.curveDismissal,
                  child: hasQuery
                      ? _SearchClearButton(
                          key: const ValueKey('clear'),
                          onClear: _clearQuery,
                        )
                      : Padding(
                          key: const ValueKey('signal'),
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: _SearchSignal(isActive: isFocused),
                        ),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.lg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchSignal extends StatelessWidget {
  final bool isActive;

  const _SearchSignal({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Center(
      widthFactor: 1,
      child: AnimatedContainer(
        duration: AppAnimations.fast,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: isActive
              ? AppColorPalette.success100
              : AppColorPalette.neutral100,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: isActive
                ? AppColorPalette.success500.withValues(alpha: 0.28)
                : AppColorPalette.neutral200,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.near_me_rounded,
              size: 12,
              color: isActive
                  ? AppColorPalette.successDark
                  : AppColorPalette.textSecondary,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              'Nearby',
              style: AppTypography.labelSmall.copyWith(
                color: isActive
                    ? AppColorPalette.successDark
                    : AppColorPalette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchClearButton extends StatefulWidget {
  final VoidCallback onClear;

  const _SearchClearButton({super.key, required this.onClear});

  @override
  State<_SearchClearButton> createState() => _SearchClearButtonState();
}

class _SearchClearButtonState extends State<_SearchClearButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.9 : 1,
      duration: AppAnimations.ultraFast,
      curve: HomeMotion.press,
      child: IconButton(
        onPressed: widget.onClear,
       // onHighlightChanged: (value) => setState(() => _pressed = value),
        icon: const Icon(Icons.close_rounded, size: 18),
        color: AppColorPalette.textSecondary,
        tooltip: 'Clear search',
      ),
    );
  }
}

/// Recent search suggestions shown below the pinned header.
class HomeRecentSearchesSection extends StatefulWidget {
  final ValueChanged<String> onSelect;
  final VoidCallback? onHistoryChanged;

  const HomeRecentSearchesSection({
    super.key,
    required this.onSelect,
    this.onHistoryChanged,
  });

  @override
  State<HomeRecentSearchesSection> createState() =>
      _HomeRecentSearchesSectionState();
}

class _HomeRecentSearchesSectionState extends State<HomeRecentSearchesSection> {
  static const List<_SuggestionItem> _trendingSearches = [
    _SuggestionItem('iPhone', Icons.smartphone_rounded),
    _SuggestionItem('Groceries', Icons.shopping_basket_rounded),
    _SuggestionItem('Shoes', Icons.checkroom_rounded),
    _SuggestionItem('Laptop', Icons.devices_rounded),
  ];

  List<String> _recentSearches = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final history = await SearchHistoryStore.load();
    if (mounted) {
      setState(() => _recentSearches = history);
      widget.onHistoryChanged?.call();
    }
  }

  Future<void> _clearHistory() async {
    await SearchHistoryStore.clear();
    await _loadHistory();
  }

  Future<void> _removeHistoryItem(String query) async {
    await SearchHistoryStore.remove(query);
    await _loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColorPalette.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColorPalette.neutral200),
          boxShadow: [
            BoxShadow(
              color: AppColorPalette.primary500.withValues(alpha: 0.08),
              blurRadius: 28,
              offset: const Offset(0, 14),
            ),
            ...AppShadows.level2,
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColorPalette.primary50,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    size: 17,
                    color: AppColorPalette.primary500,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  'Search faster',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColorPalette.textPrimary,
                  ),
                ),
                const Spacer(),
                if (_recentSearches.isNotEmpty)
                  TextButton(
                    onPressed: _clearHistory,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Clear',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColorPalette.primary500,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Trending nearby',
              style: AppTypography.labelSmall.copyWith(
                color: AppColorPalette.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _trendingSearches
                  .asMap()
                  .entries
                  .map(
                    (entry) => _SuggestionChip(
                      index: entry.key,
                      item: entry.value,
                      onTap: () => widget.onSelect(entry.value.label),
                    ),
                  )
                  .toList(),
            ),
            if (_recentSearches.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Text(
                    'Recent searches',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColorPalette.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Container(
                      height: 1,
                      color: AppColorPalette.neutral200,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ..._recentSearches.map(
                (query) => _RecentSearchTile(
                  query: query,
                  onTap: () => widget.onSelect(query),
                  onRemove: () => _removeHistoryItem(query),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SuggestionItem {
  final String label;
  final IconData icon;

  const _SuggestionItem(this.label, this.icon);
}

class _SuggestionChip extends StatefulWidget {
  final _SuggestionItem item;
  final VoidCallback onTap;
  final int index;

  const _SuggestionChip({
    required this.item,
    required this.onTap,
    required this.index,
  });

  @override
  State<_SuggestionChip> createState() => _SuggestionChipState();
}

class _SuggestionChipState extends State<_SuggestionChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
      ).animate(
      CurvedAnimation(parent: _controller, curve: HomeMotion.entrance),
    );
    Future<void>.delayed(Duration(milliseconds: 45 * widget.index), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1,
          duration: const Duration(milliseconds: 170),
          curve: HomeMotion.press,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                widget.onTap();
              },
              onTapDown: (_) => setState(() => _pressed = true),
              onTapUp: (_) => setState(() => _pressed = false),
              onTapCancel: () => setState(() => _pressed = false),
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: Ink(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColorPalette.neutral50,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(color: AppColorPalette.neutral200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.item.icon,
                      size: 15,
                      color: AppColorPalette.primary500,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      widget.item.label,
                      style: AppTypography.label.copyWith(
                        color: AppColorPalette.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentSearchTile extends StatelessWidget {
  final String query;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _RecentSearchTile({
    required this.query,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(
                Icons.history_rounded,
                size: 16,
                color: AppColorPalette.textTertiary,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  query,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColorPalette.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded, size: 16),
                color: AppColorPalette.textTertiary,
                tooltip: 'Remove',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

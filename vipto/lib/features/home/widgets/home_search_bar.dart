import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/tokens.dart';
import 'search_history_store.dart';

/// Search input bar with rotating placeholder and search suggestion chips matching vipto_home_v3.html.
class HomeSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String>? onQuerySubmitted;
  final VoidCallback? onClear;
  final ValueChanged<bool>? onFocusChanged;
  final ValueChanged<String>? onSuggestionSelected;
  final VoidCallback? onTap;

  const HomeSearchBar({
    super.key,
    required this.controller,
    required this.focusNode,
    this.onQuerySubmitted,
    this.onClear,
    this.onFocusChanged,
    this.onSuggestionSelected,
    this.onTap,
  });

  @override
  State<HomeSearchBar> createState() => _HomeSearchBarState();
}

class _HomeSearchBarState extends State<HomeSearchBar> {
  static const List<String> _placeholders = [
    'Search laptops…',
    'Wireless earbuds…',
    'Products near you…',
    'Search fresh produce…',
    'Search stores & brands…',
  ];

  Timer? _placeholderTimer;
  int _placeholderIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onQueryChanged);
    widget.focusNode.addListener(_onFocusChanged);
    _startTimer();
  }

  void _startTimer() {
    _placeholderTimer?.cancel();
    _placeholderTimer = Timer.periodic(const Duration(milliseconds: 2500), (_) {
      if (!mounted) return;
      if (widget.focusNode.hasFocus || widget.controller.text.isNotEmpty) {
        _stopTimer();
        return;
      }
      setState(() {
        _placeholderIndex = (_placeholderIndex + 1) % _placeholders.length;
      });
    });
  }

  void _stopTimer() {
    _placeholderTimer?.cancel();
    _placeholderTimer = null;
  }

  @override
  void dispose() {
    _stopTimer();
    widget.controller.removeListener(_onQueryChanged);
    widget.focusNode.removeListener(_onFocusChanged);
    super.dispose();
  }

  void _onQueryChanged() {
    if (widget.controller.text.isNotEmpty) {
      _stopTimer();
    }
    setState(() {});
  }

  void _onFocusChanged() {
    if (widget.focusNode.hasFocus) {
      _stopTimer();
    } else {
      if (widget.controller.text.isEmpty) {
        _startTimer();
      }
    }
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

  void _handleTap() {
    HapticFeedback.lightImpact();
    if (widget.onTap != null) {
      widget.onTap!();
    } else {
      Navigator.pushNamed(context, AppRoutes.search);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasQuery = widget.controller.text.isNotEmpty;
    final isFocused = widget.focusNode.hasFocus;

    return InkWell(
      onTap: _handleTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFE2E8F0),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            TextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              readOnly: true,
              showCursor: false,
              onTap: _handleTap,
              style: AppTypography.body.copyWith(
                color: AppColorPalette.ink,
                fontSize: 14.0,
                fontWeight: FontWeight.w600,
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: _submitSearch,
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 12, right: 8),
                  child: GestureDetector(
                    onTap: _handleTap,
                    child: const Icon(
                      Icons.search_rounded,
                      size: 22,
                      color: Color(0xFF10B981),
                    ),
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 42,
                  minHeight: 24,
                ),
                hintText: null,
                suffixIconConstraints: const BoxConstraints(
                  minWidth: 44,
                  minHeight: 40,
                ),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (hasQuery)
                      _SearchClearButton(
                        key: const ValueKey('clear'),
                        onClear: _clearQuery,
                      ),
                    Container(
                      height: 22,
                      width: 1,
                      color: const Color(0xFFE2E8F0),
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Tooltip(
                        message: 'Scan barcode or QR',
                        child: InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                content: const Row(
                                  children: [
                                    Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 20),
                                    SizedBox(width: 10),
                                    Text('Barcode & QR scanner ready to scan stores.'),
                                  ],
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(
                              Icons.qr_code_scanner_rounded,
                              size: 20,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          if (!hasQuery && !isFocused)
            Positioned(
              left: 44,
              right: 52,
              top: 0,
              bottom: 0,
              child: Align(
                alignment: Alignment.centerLeft,
                child: IgnorePointer(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.0, 0.45),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          )),
                          child: child,
                        ),
                      );
                    },
                    child: Text(
                      _placeholders[_placeholderIndex],
                      key: ValueKey<String>(_placeholders[_placeholderIndex]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
}

class _SearchClearButton extends StatelessWidget {
  final VoidCallback onClear;

  const _SearchClearButton({super.key, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        HapticFeedback.lightImpact();
        onClear();
      },
      icon: const Icon(Icons.close_rounded, size: 18),
      color: AppColorPalette.inkSoft,
      tooltip: 'Clear search',
    );
  }
}

/// Horizontal ghost suggestion chips row matching search-suggest in vipto_home_v3.html.
class HomeSearchSuggestChips extends StatelessWidget {
  final ValueChanged<String> onSelect;

  const HomeSearchSuggestChips({super.key, required this.onSelect});

  static const List<String> _suggestions = [
    'Laptop charger',
    'Running shoes, size 9',
    'Wireless earbuds',
    'Skincare',
    'Vintage film camera',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        itemCount: _suggestions.length,
        separatorBuilder: (context, index) => const SizedBox(width: 7),
        itemBuilder: (context, index) {
          final query = _suggestions[index];
          final isDemo = query == 'Vintage film camera';

          return InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              onSelect(query);
            },
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
              decoration: BoxDecoration(
                color: isDemo ? const Color(0xFFEEF0FB) : AppColorPalette.surface,
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(
                  color: isDemo ? const Color(0xFFD7DAF0) : AppColorPalette.line,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                query,
                style: AppTypography.labelSmall.copyWith(
                  color: isDemo ? AppColorPalette.navy700 : AppColorPalette.inkSoft,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Recent search suggestions shown below the pinned header when search is focused.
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
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.md,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColorPalette.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColorPalette.line),
          boxShadow: AppShadows.level2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.history_rounded,
                  size: 18,
                  color: AppColorPalette.inkSoft,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Recent Searches',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColorPalette.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (_recentSearches.isNotEmpty)
                  InkWell(
                    onTap: _clearHistory,
                    child: Text(
                      'Clear all',
                      style: AppTypography.captionSmall.copyWith(
                        color: AppColorPalette.coral,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (_recentSearches.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Text(
                  'No recent searches. Tap any category or suggestion to begin.',
                  style: AppTypography.caption.copyWith(
                    color: AppColorPalette.inkSoft,
                  ),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _recentSearches.map((query) {
                  return Chip(
                    label: Text(
                      query,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColorPalette.ink,
                      ),
                    ),
                    backgroundColor: AppColorPalette.canvas,
                    side: const BorderSide(color: AppColorPalette.line),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    deleteIcon: const Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: AppColorPalette.inkSoft,
                    ),
                    onDeleted: () => _removeHistoryItem(query),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

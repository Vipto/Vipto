import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/tokens.dart';

/// Filter criteria model matching Screen 9 (Filters Bottom Sheet).
class ProductFilterOptions {
  String distance; // '500m', '1km', '2km', '5km'
  double minPrice;
  double maxPrice;
  bool inStockOnly;
  String sortBy; // 'nearest', 'rating', 'price_asc', 'price_desc'

  ProductFilterOptions({
    this.distance = '2km',
    this.minPrice = 0,
    this.maxPrice = 50000,
    this.inStockOnly = true,
    this.sortBy = 'nearest',
  });

  ProductFilterOptions copy() {
    return ProductFilterOptions(
      distance: distance,
      minPrice: minPrice,
      maxPrice: maxPrice,
      inStockOnly: inStockOnly,
      sortBy: sortBy,
    );
  }

  int get activeFilterCount {
    int count = 0;
    if (distance != '2km') count++;
    if (minPrice > 0 || maxPrice < 50000) count++;
    if (inStockOnly) count++;
    if (sortBy != 'nearest') count++;
    return count;
  }
}

/// Modal bottom sheet matching Screen 9 in the design reference.
Future<ProductFilterOptions?> showViptoFilterSheet(
  BuildContext context, {
  required ProductFilterOptions initialFilters,
}) {
  HapticFeedback.lightImpact();
  return showModalBottomSheet<ProductFilterOptions>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _FilterBottomSheet(initialFilters: initialFilters),
  );
}

class _FilterBottomSheet extends StatefulWidget {
  final ProductFilterOptions initialFilters;

  const _FilterBottomSheet({required this.initialFilters});

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  late ProductFilterOptions _filters;
  late RangeValues _priceRange;

  @override
  void initState() {
    super.initState();
    _filters = widget.initialFilters.copy();
    _priceRange = RangeValues(_filters.minPrice, _filters.maxPrice);
  }

  void _clearAll() {
    HapticFeedback.mediumImpact();
    setState(() {
      _filters = ProductFilterOptions(
        distance: '2km',
        minPrice: 0,
        maxPrice: 50000,
        inStockOnly: false,
        sortBy: 'nearest',
      );
      _priceRange = const RangeValues(0, 50000);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).padding.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header: Title & Close
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Filters',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 22, color: Color(0xFF64748B)),
                  splashRadius: 20,
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Distance Section
                  const Text(
                    'Distance',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildDistanceChip('Within 500 m', '500m'),
                      const SizedBox(width: 8),
                      _buildDistanceChip('Within 1 km', '1km'),
                      const SizedBox(width: 8),
                      _buildDistanceChip('Within 2 km', '2km'),
                      const SizedBox(width: 8),
                      _buildDistanceChip('Within 5 km', '5km'),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 2. Price Range Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Price Range',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        '₹${_priceRange.start.toInt()} - ₹${_priceRange.end.toInt()}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF13B981),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  RangeSlider(
                    values: _priceRange,
                    min: 0,
                    max: 50000,
                    divisions: 50,
                    activeColor: const Color(0xFF13B981),
                    inactiveColor: const Color(0xFFE2E8F0),
                    onChanged: (values) {
                      setState(() {
                        _priceRange = values;
                        _filters.minPrice = values.start;
                        _filters.maxPrice = values.end;
                      });
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('₹0', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                      Text('₹50,000', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 3. Availability Section
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Availability',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'In stock only',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Switch.adaptive(
                          value: _filters.inStockOnly,
                          activeThumbColor: const Color(0xFF13B981),
                          activeTrackColor: const Color(0xFFD1FAE5),
                          onChanged: (val) {
                            HapticFeedback.selectionClick();
                            setState(() => _filters.inStockOnly = val);
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 4. Sort By Section
                  const Text(
                    'Sort By',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildSortChip('⚡ Nearest First', 'nearest'),
                      _buildSortChip('★ Top Rated', 'rating'),
                      _buildSortChip('Price: Low to High', 'price_asc'),
                      _buildSortChip('Price: High to Low', 'price_desc'),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Actions: Clear all & Apply Filters
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: OutlinedButton(
                    onPressed: _clearAll,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF475569),
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Clear all',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: ElevatedButton(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      Navigator.pop(context, _filters);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF071743),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Apply Filters',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDistanceChip(String label, String value) {
    final isSelected = _filters.distance == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _filters.distance = value);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF13B981) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? const Color(0xFF13B981) : const Color(0xFFE2E8F0),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label.replaceAll('Within ', ''),
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? Colors.white : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSortChip(String label, String value) {
    final isSelected = _filters.sortBy == value;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _filters.sortBy = value);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF071743) : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: isSelected ? const Color(0xFF071743) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }
}

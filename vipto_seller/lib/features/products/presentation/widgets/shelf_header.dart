import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class ShelfHeader extends StatefulWidget {
  final int totalCount;
  final int inStockCount;
  final VoidCallback onAddItem;

  const ShelfHeader({
    super.key,
    required this.totalCount,
    required this.inStockCount,
    required this.onAddItem,
  });

  @override
  State<ShelfHeader> createState() => _ShelfHeaderState();
}

class _ShelfHeaderState extends State<ShelfHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _btnCtrl;

  @override
  void initState() {
    super.initState();
    _btnCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.94,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _btnCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int percent = widget.totalCount > 0
        ? ((widget.inStockCount / widget.totalCount) * 100).round()
        : 100;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Active Shelf',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0B1B4A),
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 2),
              RichText(
                text: TextSpan(
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6B7290),
                  ),
                  children: [
                    TextSpan(
                      text:
                          '${widget.totalCount} ${widget.totalCount == 1 ? 'item' : 'items'} live • ',
                    ),
                    TextSpan(
                      text: '$percent% In Stock',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2FD9A0),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ─── + ADD ITEM PRIMARY BUTTON ───
          GestureDetector(
            onTapDown: (_) => _btnCtrl.reverse(),
            onTapUp: (_) {
              _btnCtrl.forward();
              HapticFeedback.lightImpact();
              widget.onAddItem();
            },
            onTapCancel: () => _btnCtrl.forward(),
            child: ScaleTransition(
              scale: _btnCtrl,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A4FD6),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x402A4FD6),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.add_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Add Item',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

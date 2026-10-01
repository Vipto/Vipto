import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:vipto_seller/features/inquiries/domain/inquiry_model.dart';

class InquiryCard extends StatelessWidget {
  final InquiryModel inquiry;
  final bool isUpdating;
  final VoidCallback onConfirmInStock;
  final VoidCallback onDecline;
  final VoidCallback? onMarkCompleted;

  const InquiryCard({
    super.key,
    required this.inquiry,
    this.isUpdating = false,
    required this.onConfirmInStock,
    required this.onDecline,
    this.onMarkCompleted,
  });

  static const List<_AvatarPalette> _palettes = [
    _AvatarPalette(bg: Color(0xFFFFE4E6), text: Color(0xFFE11D48)), // Rose
    _AvatarPalette(bg: Color(0xFFEDE9FE), text: Color(0xFF7C3AED)), // Purple
    _AvatarPalette(bg: Color(0xFFE0F2FE), text: Color(0xFF0284C7)), // Sky
    _AvatarPalette(bg: Color(0xFFFEF3C7), text: Color(0xFFD97706)), // Amber
    _AvatarPalette(bg: Color(0xFFD1FAE5), text: Color(0xFF059669)), // Mint
  ];

  _AvatarPalette get _palette {
    final hash = inquiry.buyerName.codeUnits.fold(0, (acc, c) => acc + c);
    return _palettes[hash % _palettes.length];
  }

  @override
  Widget build(BuildContext context) {
    final isPending = inquiry.status == InquiryStatus.pending;
    final isConfirmed = inquiry.status == InquiryStatus.confirmed;
    final isCompleted = inquiry.status == InquiryStatus.completed;

    return Opacity(
      opacity: isCompleted ? 0.85 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isPending
                ? const Color(0xFFFDE68A)
                : const Color(0xFFF1F3F9),
            width: isPending ? 1.2 : 1.0,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D12162E),
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
            BoxShadow(
              color: Color(0x0512162E),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── CUSTOMER ROW ───
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _palette.bg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  inquiry.initials,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _palette.text,
                    letterSpacing: -0.01 * 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Name & Relative Time / Distance
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inquiry.buyerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0B1B4A),
                        letterSpacing: -0.01 * 13,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      inquiry.metaSubtitle,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6B7290),
                      ),
                    ),
                  ],
                ),
              ),

              // Status Badge
              _buildStatusBadge(),
            ],
          ),

          // ─── ITEM PREVIEW BOX ───
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            margin: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        inquiry.productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0B1B4A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        inquiry.note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6B7290),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  inquiry.formattedPrice,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0B1B4A),
                    letterSpacing: -0.02 * 15,
                  ),
                ),
              ],
            ),
          ),

          // ─── ACTION BUTTONS ───
          if (isPending) ...[
            const SizedBox(height: 2),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: isUpdating
                        ? null
                        : () {
                            HapticFeedback.lightImpact();
                            onConfirmInStock();
                          },
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A4FD6),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x332A4FD6),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: isUpdating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              '✓ Confirm In-Stock',
                              style: GoogleFonts.spaceGrotesk(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: isUpdating
                      ? null
                      : () {
                          HapticFeedback.lightImpact();
                          onDecline();
                        },
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F6FA),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Decline',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6B7290),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ] else if (isConfirmed && onMarkCompleted != null) ...[
            GestureDetector(
              onTap: isUpdating
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onMarkCompleted?.call();
                    },
              child: Container(
                height: 34,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFFE2E8F0),
                    width: 0.8,
                  ),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 15,
                      color: Color(0xFF065F46),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Mark as Picked Up / Completed',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF065F46),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

  Widget _buildStatusBadge() {
    Color bg;
    Color textColor;
    String label = inquiry.statusLabel;

    switch (inquiry.status) {
      case InquiryStatus.pending:
        bg = const Color(0xFFFEF3C7);
        textColor = const Color(0xFF92400E);
        break;
      case InquiryStatus.confirmed:
        bg = const Color(0xFFEAFBF5);
        textColor = const Color(0xFF065F46);
        break;
      case InquiryStatus.completed:
        bg = const Color(0xFFEEF2FF);
        textColor = const Color(0xFF2A4FD6);
        break;
      case InquiryStatus.rejected:
        bg = const Color(0xFFFEE2E2);
        textColor = const Color(0xFF991B1B);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.spaceGrotesk(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: textColor,
          letterSpacing: -0.01 * 10,
        ),
      ),
    );
  }
}

class _AvatarPalette {
  final Color bg;
  final Color text;

  const _AvatarPalette({required this.bg, required this.text});
}

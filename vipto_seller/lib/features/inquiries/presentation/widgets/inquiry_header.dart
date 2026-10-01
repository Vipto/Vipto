import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class InquiryHeader extends StatelessWidget {
  final int totalCount;
  final int pendingCount;

  const InquiryHeader({
    super.key,
    required this.totalCount,
    required this.pendingCount,
  });

  @override
  Widget build(BuildContext context) {
    final requestText = '$totalCount customer request${totalCount == 1 ? '' : 's'}';
    final pendingText = '$pendingCount pending action${pendingCount == 1 ? '' : 's'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customer Inquiries',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0B1B4A),
            letterSpacing: -0.02 * 21,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 3),
        RichText(
          text: TextSpan(
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6B7290),
            ),
            children: [
              TextSpan(text: '$requestText • '),
              TextSpan(
                text: pendingText,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: pendingCount > 0
                      ? const Color(0xFFD97706)
                      : const Color(0xFF6B7290),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

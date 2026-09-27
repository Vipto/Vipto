import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SummaryMetricsGrid extends StatelessWidget {
  final String inquiriesCount;
  final String activeShelfCount;
  final String reachCount;

  const SummaryMetricsGrid({
    super.key,
    required this.inquiriesCount,
    required this.activeShelfCount,
    required this.reachCount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: _SummaryMetricCard(
              title: 'Inquiries',
              value: inquiriesCount,
              badgeText: 'Active',
              badgeColor: const Color(0xFFEAFBF5),
              badgeTextColor: const Color(0xFF065F46),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _SummaryMetricCard(
              title: 'Active Shelf',
              value: activeShelfCount,
              badgeText: '100% Live',
              badgeColor: const Color(0xFF2A4FD6).withValues(alpha: 0.08),
              badgeTextColor: const Color(0xFF2A4FD6),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _SummaryMetricCard(
              title: 'Reach',
              value: reachCount,
              badgeText: 'Est.',
              badgeColor: const Color(0xFFEAFBF5),
              badgeTextColor: const Color(0xFF065F46),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String badgeText;
  final Color badgeColor;
  final Color badgeTextColor;

  const _SummaryMetricCard({
    required this.title,
    required this.value,
    required this.badgeText,
    required this.badgeColor,
    required this.badgeTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F3F9)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F12162E),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6B7290),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0B1B4A),
              height: 1.0,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              badgeText,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: badgeTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';

enum DemandPeriod {
  days7('Last 7 Days'),
  month1('Last 1 Month'),
  month3('Last 3 Months'),
  month6('Last 6 Months'),
  year1('Last 1 Year');

  final String label;
  const DemandPeriod(this.label);
}

class StoreDemandCard extends StatefulWidget {
  const StoreDemandCard({super.key});

  @override
  State<StoreDemandCard> createState() => _StoreDemandCardState();
}

class _StoreDemandCardState extends State<StoreDemandCard> {
  DemandPeriod _selectedPeriod = DemandPeriod.days7;

  Map<DemandPeriod, List<FlSpot>> get _periodData => {
        DemandPeriod.days7: [
          const FlSpot(0, 4),
          const FlSpot(1, 5),
          const FlSpot(2, 5),
          const FlSpot(3, 8),
          const FlSpot(4, 3),
          const FlSpot(5, 11),
          const FlSpot(6, 7),
        ],
        DemandPeriod.month1: [
          const FlSpot(0, 15),
          const FlSpot(1, 22),
          const FlSpot(2, 18),
          const FlSpot(3, 30),
        ],
        DemandPeriod.month3: [
          const FlSpot(0, 40),
          const FlSpot(1, 65),
          const FlSpot(2, 85),
        ],
        DemandPeriod.month6: [
          const FlSpot(0, 50),
          const FlSpot(1, 40),
          const FlSpot(2, 65),
          const FlSpot(3, 85),
          const FlSpot(4, 75),
          const FlSpot(5, 110),
        ],
        DemandPeriod.year1: [
          const FlSpot(0, 100),
          const FlSpot(1, 120),
          const FlSpot(2, 110),
          const FlSpot(3, 150),
          const FlSpot(4, 180),
          const FlSpot(5, 170),
          const FlSpot(6, 210),
          const FlSpot(7, 190),
          const FlSpot(8, 230),
          const FlSpot(9, 250),
          const FlSpot(10, 240),
          const FlSpot(11, 290),
        ],
      };

  Map<DemandPeriod, List<String>> get _periodLabels => {
        DemandPeriod.days7: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
        DemandPeriod.month1: ['W1', 'W2', 'W3', 'W4'],
        DemandPeriod.month3: ['Jul', 'Aug', 'Sep'],
        DemandPeriod.month6: ['Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep'],
        DemandPeriod.year1: ['Oct', 'Nov', 'Dec', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep'],
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Store Demand',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0B1B4A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Customer inquiries ${_selectedPeriod.label.toLowerCase()}',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF6B7290),
                    ),
                  ),
                ],
              ),
              PopupMenuButton<DemandPeriod>(
                initialValue: _selectedPeriod,
                onSelected: (period) => setState(() => _selectedPeriod = period),
                position: PopupMenuPosition.under,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0xFFF1F3F9)),
                ),
                itemBuilder: (context) => DemandPeriod.values.map((period) {
                  return PopupMenuItem(
                    value: period,
                    height: 40,
                    child: Row(
                      children: [
                        if (_selectedPeriod == period)
                          const Icon(Icons.check_rounded, size: 16, color: Color(0xFF2A4FD6))
                        else
                          const SizedBox(width: 16),
                        const SizedBox(width: 8),
                        Text(
                          period.label,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: _selectedPeriod == period ? FontWeight.w600 : FontWeight.w500,
                            color: _selectedPeriod == period ? const Color(0xFF2A4FD6) : const Color(0xFF0B1B4A),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A4FD6).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _selectedPeriod.label,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2A4FD6),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Color(0xFF2A4FD6),
                        size: 14,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Chart
          SizedBox(
            height: 110,
            width: double.infinity,
            child: _buildChart(_selectedPeriod),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(DemandPeriod period) {
    final data = _periodData[period]!;
    final labels = _periodLabels[period]!;

    double interval = 5;
    if (period == DemandPeriod.month1) interval = 10;
    if (period == DemandPeriod.month3 || period == DemandPeriod.month6) interval = 20;
    if (period == DemandPeriod.year1) interval = 50;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: interval,
          getDrawingHorizontalLine: (value) => FlLine(
            color: const Color(0xFFF1F3F9),
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= labels.length) return const SizedBox();
                // Skip some labels if there are too many (like 12 months)
                if (period == DemandPeriod.year1 && index % 2 != 0) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    labels[index],
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF6B7290),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: data.length - 1.0,
        minY: 0,
        lineBarsData: [
          LineChartBarData(
            spots: data,
            isCurved: true,
            color: const Color(0xFF2A4FD6),
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                if (index == data.length - 1) {
                  return FlDotCirclePainter(
                    radius: 4,
                    color: const Color(0xFF2A4FD6),
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  );
                }
                return FlDotCirclePainter(radius: 0, color: Colors.transparent, strokeWidth: 0);
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF2A4FD6).withValues(alpha: 0.2),
                  const Color(0xFF2A4FD6).withValues(alpha: 0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                return LineTooltipItem(
                  '${spot.y.toInt()}',
                  GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
}

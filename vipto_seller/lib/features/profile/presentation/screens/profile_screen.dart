import 'package:flutter/material.dart';
import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/core/widgets/vipto_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.vGray,
      body: Column(
        children: [
          _ProfileTopBar(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _ProfileAvatarZone(),
                  _StoreDetailsCard(),
                  _MapZone(),
                  _PerformanceCard(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.vBlue,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 4,
        left: 16,
        right: 16,
        bottom: 12,
      ),
      child: Row(
        children: [
          const Text(
            'Store profile',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Edit',
                style: TextStyle(color: AppColors.white, fontSize: 11),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatarZone extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.vBlue,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.2),
              border: Border.all(color: Colors.white.withOpacity(0.4), width: 2),
            ),
            child: const Center(
              child: Text(
                'R',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Raj Electronics',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Sector 17, Pune  ·  Member since Jan 2024',
            style: TextStyle(color: AppColors.white.withOpacity(0.7), fontSize: 11),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _BadgePill('Electronics'),
              const SizedBox(width: 8),
              _BadgePill('● Verified'),
            ],
          ),
        ],
      ),
    );
  }
}

class _BadgePill extends StatelessWidget {
  final String label;
  const _BadgePill(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(label, style: const TextStyle(color: AppColors.white, fontSize: 10)),
    );
  }
}

class _StoreDetailsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 10, 10, 0),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.vBorderLight, width: 0.5),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Row(
              children: [
                const Text(
                  'Store details',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.vText,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {},
                  child: const Text(
                    'Edit',
                    style: TextStyle(fontSize: 12, color: AppColors.vMid),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 0.5, thickness: 0.5, color: AppColors.vBorderLight),
          _ProfileRow(
            icon: Icons.location_on_rounded,
            label: 'Address',
            value: 'Shop 14, Market Rd, Pune',
          ),
          const Divider(height: 0.5, thickness: 0.5, color: Color(0xFFF1F5F9), indent: 14),
          _ProfileRow(
            icon: Icons.phone_rounded,
            label: 'Phone',
            value: '+91 99876 54321',
          ),
          const Divider(height: 0.5, thickness: 0.5, color: Color(0xFFF1F5F9), indent: 14),
          _ProfileRow(
            icon: Icons.access_time_rounded,
            label: 'Open hours',
            value: '10 AM – 8 PM',
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.vLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.vBlue, size: 14),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.vSub),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.vText,
            ),
          ),
        ],
      ),
    );
  }
}

class _MapZone extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 8, 10, 0),
      height: 80,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CustomPaint(
              size: const Size(double.infinity, 80),
              painter: _SimpleMapPainter(),
            ),
          ),
          const Center(
            child: Icon(
              Icons.location_on_rounded,
              color: AppColors.vRed,
              size: 28,
            ),
          ),
          Positioned(
            bottom: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Sector 17, Pune',
                style: TextStyle(fontSize: 9, color: AppColors.vSub),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SimpleMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD1D5DB)
      ..strokeWidth = 0.5;
    for (int i = 0; i < 5; i++) {
      canvas.drawLine(Offset(0, i * 20.0), Offset(size.width, i * 20.0), paint);
      canvas.drawLine(Offset(i * 60.0, 0), Offset(i * 60.0, size.height), paint);
    }
    final roadPaint = Paint()..color = const Color(0xFFE9EBE4)..strokeWidth = 10;
    canvas.drawLine(Offset(0, size.height * 0.5), Offset(size.width, size.height * 0.5), roadPaint);
    canvas.drawLine(Offset(size.width * 0.45, 0), Offset(size.width * 0.45, size.height), roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PerformanceCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 8, 10, 0),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.vBorderLight, width: 0.5),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Text(
                  'Performance',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.vText,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 0.5, thickness: 0.5, color: AppColors.vBorderLight),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Expanded(child: _PerfStat('47', 'Products', AppColors.vBlue)),
                Container(width: 0.5, height: 40, color: AppColors.vBorderLight),
                Expanded(child: _PerfStat('31', 'Confirmed', AppColors.vGreen)),
                Container(width: 0.5, height: 40, color: AppColors.vBorderLight),
                Expanded(child: _PerfStat('4.8', 'Rating', AppColors.vAmber)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PerfStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _PerfStat(this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 9, color: AppColors.vSub),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/core/constants/app_constants.dart';
import 'package:vipto_seller/core/widgets/vipto_button.dart';
import 'package:vipto_seller/core/widgets/vipto_widgets.dart';

class StoreSetupScreen extends StatefulWidget {
  const StoreSetupScreen({super.key});

  @override
  State<StoreSetupScreen> createState() => _StoreSetupScreenState();
}

class _StoreSetupScreenState extends State<StoreSetupScreen> {
  final TextEditingController _nameController = TextEditingController();
  String? _selectedCategory;
  bool _isLoading = false;

  final List<String> _categories = [
    'Electronics',
    'Clothing',
    'Footwear',
    'Grocery',
    'Furniture',
    'Sports',
    'Books',
    'Others',
  ];

  void _continue() async {
    if (_nameController.text.trim().isEmpty) {
      ViptoSnackbar.show(context, message: 'Please enter your store name', isError: true);
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    setState(() => _isLoading = false);
    if (mounted) {
      Navigator.pushNamed(context, AppRoutes.storeLocation);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.vLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.store_rounded, color: AppColors.vBlue, size: 28),
              ),
              const SizedBox(height: 20),
              const OnboardingHeader(
                title: 'Setup Your Store',
                subtitle: 'Tell us a bit about your shop so nearby\nbuyers can find you easily.',
              ),
              const SizedBox(height: 32),
              _fieldLabel('STORE NAME'),
              const SizedBox(height: 8),
              _textField(_nameController, 'e.g. Raj Electronics'),
              const SizedBox(height: 20),
              _fieldLabel('CATEGORY (OPTIONAL)'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedCategory = isSelected ? null : cat;
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.vBlue : AppColors.white,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: isSelected ? AppColors.vBlue : AppColors.vBorderLight,
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? AppColors.white : AppColors.vSub,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 36),
              SizedBox(
                width: double.infinity,
                child: ViptoButton(
                  label: 'Continue',
                  onTap: _continue,
                  isLoading: _isLoading,
                  height: 50,
                  fontSize: 15,
                  borderRadius: 12,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.vSub,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _textField(TextEditingController controller, String hint) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.vGray,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.vBorderLight, width: 0.5),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(fontSize: 14, color: AppColors.vText),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.vSub, fontSize: 14),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

class StoreLocationScreen extends StatelessWidget {
  const StoreLocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.arrow_back, color: AppColors.vText),
              ),
              const SizedBox(height: 24),
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.vLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.location_on_rounded, color: AppColors.vBlue, size: 28),
              ),
              const SizedBox(height: 20),
              const OnboardingHeader(
                title: 'Store Location',
                subtitle: 'Allow location access so buyers near you\ncan discover your products.',
              ),
              const SizedBox(height: 24),
              Container(
                height: 220,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CustomPaint(
                        size: const Size(double.infinity, 220),
                        painter: _MapPlaceholderPainter(),
                      ),
                    ),
                    const Center(
                      child: Icon(
                        Icons.location_on_rounded,
                        color: AppColors.vRed,
                        size: 40,
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6)
                          ],
                        ),
                        child: const Text(
                          'Sector 17, Pune',
                          style: TextStyle(fontSize: 11, color: AppColors.vSub),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.vLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.vBorder, width: 0.5),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.location_searching_rounded, color: AppColors.vMid, size: 18),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Shop 14, Market Road, Sector 17, Pune',
                        style: TextStyle(fontSize: 13, color: AppColors.vText),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ViptoButton(
                  label: 'Use This Location',
                  icon: Icons.location_on_rounded,
                  onTap: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.main,
                      (route) => false,
                    );
                  },
                  height: 50,
                  fontSize: 15,
                  borderRadius: 12,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapPlaceholderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFD1D5DB);
    for (int i = 0; i < 8; i++) {
      canvas.drawLine(
        Offset(0, i * 30.0),
        Offset(size.width, i * 30.0),
        paint..strokeWidth = 0.5,
      );
      canvas.drawLine(
        Offset(i * 45.0, 0),
        Offset(i * 45.0, size.height),
        paint,
      );
    }
    final roadPaint = Paint()
      ..color = const Color(0xFFE9EBE4)
      ..strokeWidth = 12;
    canvas.drawLine(Offset(0, size.height * 0.5), Offset(size.width, size.height * 0.5), roadPaint);
    canvas.drawLine(Offset(size.width * 0.45, 0), Offset(size.width * 0.45, size.height), roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

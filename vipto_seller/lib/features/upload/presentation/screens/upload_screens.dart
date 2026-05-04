import 'package:flutter/material.dart';
import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/core/constants/app_constants.dart';
import 'package:vipto_seller/core/widgets/vipto_button.dart';
import 'package:vipto_seller/core/widgets/vipto_widgets.dart';

class UploadStep1Screen extends StatefulWidget {
  const UploadStep1Screen({super.key});

  @override
  State<UploadStep1Screen> createState() => _UploadStep1ScreenState();
}

class _UploadStep1ScreenState extends State<UploadStep1Screen> {
  int _selectedCount = 3;

  final List<bool> _selected = [true, false, false];

  void _addImage() {
    setState(() => _selectedCount = (_selectedCount + 1).clamp(0, 10));
  }

  void _removeImage(int index) {
    setState(() {
      if (_selected[index]) _selectedCount--;
      _selected[index] = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          ViptoTopBar(
            title: 'Upload product',
            showBack: true,
            actions: [
              Text(
                'Step 1 of 3',
                style: TextStyle(
                  color: AppColors.white.withOpacity(0.7),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          _StepBar(currentStep: 1),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _CameraZone(),
                  const SizedBox(height: 10),
                  _CamActionButtons(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                    child: Row(
                      children: [
                        Text(
                          'Selected images ($_selectedCount/10)',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _ThumbStrip(
                    count: _selectedCount,
                    onRemove: _removeImage,
                    onAdd: _addImage,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.vLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_rounded, color: AppColors.vMid, size: 16),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Tip: Add multiple angles for better buyer interest',
                              style: TextStyle(fontSize: 11, color: AppColors.vBlueDark),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: ViptoButton(
                      label: 'Continue — add details',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.uploadStep2),
                      width: double.infinity,
                      height: 46,
                      variant: ViptoButtonVariant.primary,
                      borderRadius: 10,
                    ),
                  ),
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

class _StepBar extends StatelessWidget {
  final int currentStep;
  const _StepBar({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final labels = ['Capture', 'Details', 'Review'];
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.vBorderLight, width: 0.5)),
      ),
      child: Column(
        children: [
          Row(
            children: List.generate(5, (i) {
              if (i % 2 == 0) {
                final stepNum = i ~/ 2 + 1;
                final isDone = stepNum < currentStep;
                final isActive = stepNum == currentStep;
                return _StepDot(number: stepNum, isDone: isDone, isActive: isActive);
              } else {
                final lineIndex = i ~/ 2;
                return Expanded(
                  child: Container(
                    height: 1.5,
                    color: lineIndex < currentStep - 1
                        ? AppColors.vMid
                        : AppColors.vBorderLight,
                  ),
                );
              }
            }),
          ),
          const SizedBox(height: 5),
          Row(
            children: labels.asMap().entries.map((entry) {
              final isActive = entry.key + 1 == currentStep;
              return Expanded(
                child: Text(
                  entry.value,
                  textAlign: entry.key == 0
                      ? TextAlign.left
                      : entry.key == 2
                          ? TextAlign.right
                          : TextAlign.center,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                    color: isActive ? AppColors.vBlue : const Color(0xFF94A3B8),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  final int number;
  final bool isDone;
  final bool isActive;

  const _StepDot({required this.number, required this.isDone, required this.isActive});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color textColor;
    Border? border;

    if (isDone) {
      bg = AppColors.vBlue;
      textColor = AppColors.white;
    } else if (isActive) {
      bg = AppColors.vDark;
      textColor = AppColors.white;
      border = Border.all(color: AppColors.vMid, width: 2);
    } else {
      bg = AppColors.vBorderLight;
      textColor = const Color(0xFF94A3B8);
    }

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: border,
      ),
      child: Center(
        child: Text(
          '$number',
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: textColor),
        ),
      ),
    );
  }
}

class _CameraZone extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
      ),
      height: 180,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.camera_alt_rounded, color: Color(0xFF475569), size: 32),
          const SizedBox(height: 8),
          const Text(
            'Tap to open camera',
            style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'or pick from gallery',
              style: TextStyle(color: AppColors.vMid, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _CamActionButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.vBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.camera_alt_rounded, color: AppColors.white, size: 14),
                    SizedBox(width: 6),
                    Text(
                      'Camera',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.vBorderLight, width: 0.5),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.image_rounded, color: AppColors.vText, size: 14),
                    SizedBox(width: 6),
                    Text(
                      'Gallery',
                      style: TextStyle(
                        color: AppColors.vText,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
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

class _ThumbStrip extends StatelessWidget {
  final int count;
  final Function(int) onRemove;
  final VoidCallback onAdd;

  const _ThumbStrip({
    required this.count,
    required this.onRemove,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 62,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          ...List.generate(count, (i) => _Thumb(isSelected: i == 0, onRemove: () => onRemove(i))),
          GestureDetector(
            onTap: onAdd,
            child: Container(
              width: 48,
              height: 48,
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(
                color: AppColors.vLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.vBorder, width: 1.5, style: BorderStyle.solid),
              ),
              child: const Icon(Icons.add_rounded, color: AppColors.vMid, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onRemove;

  const _Thumb({required this.isSelected, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 48,
          height: 48,
          margin: const EdgeInsets.only(right: 6, top: 4),
          decoration: BoxDecoration(
            color: AppColors.vSlate,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.vBlue : AppColors.vBorderLight,
              width: isSelected ? 2 : 0.5,
            ),
          ),
          child: const Icon(Icons.image_rounded, color: Color(0xFF94A3B8), size: 16),
        ),
        Positioned(
          top: 0,
          right: 2,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: AppColors.vRed,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close_rounded, color: AppColors.white, size: 9),
            ),
          ),
        ),
      ],
    );
  }
}

// ---- Step 2: Details ----
class UploadStep2Screen extends StatefulWidget {
  const UploadStep2Screen({super.key});

  @override
  State<UploadStep2Screen> createState() => _UploadStep2ScreenState();
}

class _UploadStep2ScreenState extends State<UploadStep2Screen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  String? _selectedCategory;

  final List<String> _categories = ['Electronics', 'Clothing', 'Footwear', 'Furniture', 'Sports'];

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          ViptoTopBar(
            title: 'Upload product',
            showBack: true,
            actions: [
              Text(
                'Step 2 of 3',
                style: TextStyle(color: AppColors.white.withOpacity(0.7), fontSize: 11),
              ),
            ],
          ),
          _StepBar(currentStep: 2),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Label('PRODUCT NAME'),
                  const SizedBox(height: 8),
                  _Input(_nameController, 'e.g. Samsung 55" Smart TV'),
                  const SizedBox(height: 16),
                  _Label('PRICE (OPTIONAL)'),
                  const SizedBox(height: 8),
                  _Input(_priceController, 'e.g. ₹45,000', prefix: '₹'),
                  const SizedBox(height: 16),
                  _Label('CATEGORY'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _categories.map((cat) {
                      final isOn = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = isOn ? null : cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: isOn ? AppColors.vBlue : AppColors.white,
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              color: isOn ? AppColors.vBlue : AppColors.vBorderLight,
                              width: 0.5,
                            ),
                          ),
                          child: Text(
                            cat,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isOn ? AppColors.white : AppColors.vSub,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 28),
                  ViptoButton(
                    label: 'Continue — review',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.uploadStep3),
                    width: double.infinity,
                    height: 46,
                    borderRadius: 10,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _Label(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.vSub,
          letterSpacing: 0.6,
        ),
      );

  Widget _Input(TextEditingController c, String hint, {String? prefix}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.vGray,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.vBorderLight, width: 0.5),
      ),
      child: Row(
        children: [
          if (prefix != null)
            Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Text(prefix, style: const TextStyle(fontSize: 14, color: AppColors.vSub)),
            ),
          Expanded(
            child: TextField(
              controller: c,
              style: const TextStyle(fontSize: 13, color: AppColors.vText),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hint,
                hintStyle: const TextStyle(color: AppColors.vSub, fontSize: 13),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---- Step 3: Review ----
class UploadStep3Screen extends StatelessWidget {
  const UploadStep3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          ViptoTopBar(
            title: 'Upload product',
            showBack: true,
            actions: [
              Text(
                'Step 3 of 3',
                style: TextStyle(color: AppColors.white.withOpacity(0.7), fontSize: 11),
              ),
            ],
          ),
          _StepBar(currentStep: 3),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Review & Publish',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.vText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Check your product before going live',
                    style: TextStyle(fontSize: 13, color: AppColors.vSub),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: List.generate(3, (i) => Container(
                      width: 72,
                      height: 72,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: AppColors.vSlate,
                        borderRadius: BorderRadius.circular(10),
                        border: i == 0
                            ? Border.all(color: AppColors.vBlue, width: 2)
                            : Border.all(color: AppColors.vBorderLight, width: 0.5),
                      ),
                      child: const Icon(Icons.image_rounded, color: Color(0xFF94A3B8), size: 24),
                    )),
                  ),
                  const SizedBox(height: 20),
                  _ReviewRow(label: 'Product name', value: 'Samsung 55" Smart TV'),
                  _ReviewRow(label: 'Category', value: 'Electronics'),
                  _ReviewRow(label: 'Price', value: '₹45,000'),
                  _ReviewRow(label: 'Store', value: 'Raj Electronics'),
                  const Spacer(),
                  ViptoButton(
                    label: 'Publish Product',
                    icon: Icons.check_circle_rounded,
                    onTap: () {
                      ViptoSnackbar.show(
                        context,
                        message: 'Product published successfully!',
                        isSuccess: true,
                      );
                      Navigator.popUntil(context, (r) => r.isFirst);
                    },
                    width: double.infinity,
                    height: 50,
                    fontSize: 15,
                    borderRadius: 12,
                  ),
                  const SizedBox(height: 12),
                  ViptoButton(
                    label: 'Save as Draft',
                    onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
                    variant: ViptoButtonVariant.secondary,
                    width: double.infinity,
                    height: 46,
                    borderRadius: 12,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  final String label;
  final String value;
  const _ReviewRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      margin: const EdgeInsets.only(bottom: 1),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.vBorderLight, width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.vSub)),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.vText),
          ),
        ],
      ),
    );
  }
}

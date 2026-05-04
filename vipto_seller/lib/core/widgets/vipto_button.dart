import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum ViptoButtonVariant { primary, secondary, danger }

class ViptoButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final ViptoButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final double? width;
  final double height;
  final double fontSize;
  final double borderRadius;

  const ViptoButton({
    super.key,
    required this.label,
    this.onTap,
    this.variant = ViptoButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.width,
    this.height = 46,
    this.fontSize = 14,
    this.borderRadius = 10,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    Color? borderColor;

    switch (variant) {
      case ViptoButtonVariant.primary:
        bgColor = AppColors.vBlue;
        textColor = AppColors.white;
        borderColor = null;
        break;
      case ViptoButtonVariant.secondary:
        bgColor = AppColors.white;
        textColor = AppColors.vText;
        borderColor = AppColors.vBorderLight;
        break;
      case ViptoButtonVariant.danger:
        bgColor = AppColors.vGray;
        textColor = AppColors.vSub;
        borderColor = AppColors.vBorderLight;
        break;
    }

    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(borderRadius),
          border: borderColor != null
              ? Border.all(color: borderColor, width: 0.5)
              : null,
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: textColor,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: textColor, size: fontSize + 2),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        color: textColor,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/theme/tokens.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorPalette.neutral50,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              color: AppColorPalette.surface,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColorPalette.textPrimary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'Privacy Policy',
                    style: AppTypography.title.copyWith(
                      color: AppColorPalette.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColorPalette.neutral200),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                physics: const BouncingScrollPhysics(),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColorPalette.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColorPalette.neutral200),
                    boxShadow: AppShadows.level1,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '1. Introduction',
                        style: AppTypography.title.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Vipto ("we", "us", "our") is a hyperlocal physical product discovery platform that helps shoppers find products at nearby brick-and-mortar stores and confirm real-time availability. This Privacy Policy outlines what information we process and how your privacy is protected.',
                        style: AppTypography.body.copyWith(
                          fontSize: 13,
                          color: AppColorPalette.textSecondary,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      Text(
                        '2. Information We Collect',
                        style: AppTypography.title.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _PolicyBullet(
                        title: 'Account Information',
                        content: 'When you sign in via phone number, we store your name and verified phone number so merchants can respond to your stock inquiries.',
                      ),
                      _PolicyBullet(
                        title: 'Location Data',
                        content: 'With your explicit permission, device coordinates are used exclusively to sort nearby retail stores and compute walking or driving distances. Your exact GPS coordinates are never sold or broadcast publicly.',
                      ),
                      _PolicyBullet(
                        title: 'Inquiry History',
                        content: 'Availability requests sent to merchants are retained to allow you to track responses and navigate to stores.',
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      Text(
                        '3. How We Use Information',
                        style: AppTypography.title.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '• Deliver real-time stock inquiry notifications to physical retail store owners.\n'
                        '• Display nearby retail inventory with accurate distance markers.\n'
                        '• Prevent fraudulent activity and protect community integrity.',
                        style: AppTypography.body.copyWith(
                          fontSize: 13,
                          color: AppColorPalette.textSecondary,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      Text(
                        '4. Contact Us',
                        style: AppTypography.title.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'For questions or data deletion requests, contact us at support@vipto.app',
                        style: AppTypography.body.copyWith(
                          fontSize: 13,
                          color: AppColorPalette.primary500,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        'Effective Date: June 2026 · Vipto Inc.',
                        style: AppTypography.caption.copyWith(
                          color: AppColorPalette.textTertiary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PolicyBullet extends StatelessWidget {
  final String title;
  final String content;

  const _PolicyBullet({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: RichText(
        text: TextSpan(
          style: AppTypography.body.copyWith(
            fontSize: 13,
            color: AppColorPalette.textSecondary,
            height: 1.5,
          ),
          children: [
            TextSpan(
              text: '• $title: ',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColorPalette.textPrimary,
              ),
            ),
            TextSpan(text: content),
          ],
        ),
      ),
    );
  }
}



import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
	return Scaffold(
	  backgroundColor: AppColors.vGray,
	  body: Column(
		children: [
		  Container(
			color: AppColors.vBlue,
			padding: EdgeInsets.only(
			  top: MediaQuery.of(context).padding.top + 6,
			  left: 16,
			  right: 16,
			  bottom: 14,
			),
			child: Row(
			  children: [
				GestureDetector(
				  onTap: () => Navigator.pop(context),
				  child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
				),
				const SizedBox(width: 12),
				const Text(
				  'Privacy Policy',
				  style: TextStyle(
					  color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
				),
			  ],
			),
		  ),
		  Expanded(
			child: SingleChildScrollView(
			  padding: const EdgeInsets.all(16),
			  child: Container(
				width: double.infinity,
				padding: const EdgeInsets.all(16),
				decoration: BoxDecoration(
				  color: Colors.white,
				  borderRadius: BorderRadius.circular(14),
				  border: Border.all(color: AppColors.vBorderLight, width: 0.5),
				),
				child: Column(
				  crossAxisAlignment: CrossAxisAlignment.start,
				  children: const [
					Text('Introduction', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.vText)),
					SizedBox(height: 8),
					Text(
					  'Vipto ("we", "us", "our") is a hyperlocal product discovery platform that helps users find products at nearby stores and check availability. This Privacy Policy explains what information we collect, how we use it, and the choices you have.',
					  style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6),
					),

					SizedBox(height: 14),
					Text('Information We Collect', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.vText)),
					SizedBox(height: 8),
					Text('1. Account Information: When you register or sign in via phone/OTP we store your phone number and name.', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),
					Text('2. Location Data: With your permission we collect your device location to show nearby stores and calculate distances.', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),
					Text('3. Product Images & Store Data: Sellers may upload photos and product details. These are stored to display in the app.', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),
					Text('4. Usage & Device Data: We collect analytics and diagnostics (app usage, device model, OS version) to improve the service.', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),

					SizedBox(height: 14),
					Text('How We Use Information', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.vText)),
					SizedBox(height: 8),
					Text('• Provide and operate the app features (search, feed, availability requests).', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),
					Text('• Send notifications and availability requests to sellers (via Firebase Cloud Messaging).', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),
					Text('• Improve and personalize the service, and for security and fraud prevention.', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),

					SizedBox(height: 14),
					Text('Sharing & Disclosure', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.vText)),
					SizedBox(height: 8),
					Text('• We share product images and store information publicly within the app so nearby users can discover items.', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),
					Text('• We do not sell your personal information. We may share information with service providers (e.g., cloud storage, push notification providers) under contractual obligations to protect your data.', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),
					Text('• We may disclose information to comply with legal obligations or to protect rights and safety.', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),

					SizedBox(height: 14),
					Text('Security', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.vText)),
					SizedBox(height: 8),
					Text('We use industry standard security measures to protect data in transit and at rest (for example HTTPS, Firebase security). However, no method of transmission or storage is 100% secure. We continuously review our practices to improve security.', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),

					SizedBox(height: 14),
					Text('Data Retention', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.vText)),
					SizedBox(height: 8),
					Text('We retain personal data only as long as necessary to provide the service and for legitimate business or legal purposes. If you delete your account we will remove personal identifiers from active systems, though copies may remain in backups for a limited period.', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),

					SizedBox(height: 14),
					Text('Your Choices', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.vText)),
					SizedBox(height: 8),
					Text('• Location: You may grant or revoke location permission in your device settings. Without location permission the app will still work but with limited nearby discovery.', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),
					Text('• Notifications: You can disable push notifications in device settings. This will stop availability alerts.', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),

					SizedBox(height: 14),
					Text('Children’s Privacy', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.vText)),
					SizedBox(height: 8),
					Text('The app is not intended for children under 13. We do not knowingly collect personal information from children. If you believe a child provided personal information, contact us to request deletion.', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),

					SizedBox(height: 14),
					Text('Changes to this Policy', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.vText)),
					SizedBox(height: 8),
					Text('We may update this policy from time to time. We will post the updated policy with a revised effective date. Continued use of the app after changes constitutes acceptance of the new policy.', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),

					SizedBox(height: 14),
					Text('Contact Us', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.vText)),
					SizedBox(height: 8),
					Text('If you have questions about this Privacy Policy or wish to exercise your rights, contact us at privacy@vipto.com', style: TextStyle(fontSize: 13, color: AppColors.vSub, height: 1.6)),

					SizedBox(height: 20),
					Text('Effective Date: June 21, 2026', style: TextStyle(fontSize: 12, color: AppColors.vSub)),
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



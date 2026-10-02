import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Color(0xFF0B1B4A)),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Privacy Policy',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0B1B4A),
          ),
        ),
        centerTitle: true,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFF1F3F9)),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Banner Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0B1B4A), Color(0xFF1E3A8A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A0B1B4A),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.security_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'VIPTO SELLER',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            'PRIVACY POLICY',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF93C5FD),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Last Updated: July 2026',
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Welcome to Vipto Seller. Your privacy is important to us. This Privacy Policy explains what information we collect, how we use it, how we protect it, and the choices you have when using the Vipto Seller application.\n\nVipto Seller is designed to help local shop owners upload products, receive customer availability requests, and manage their stores digitally. By using the application, you agree to the practices described in this Privacy Policy.',
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      height: 1.5,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Section 1
            _buildSectionCard(
              number: '1',
              title: 'ABOUT VIPTO SELLER',
              content:
                  'Vipto Seller is a marketplace application developed to connect local businesses with nearby customers.\n\nThe application allows sellers to:\n\n• Create a store profile\n• Upload product images\n• Manage product listings\n• Respond to customer availability requests\n\nAt this stage, Vipto Seller is an MVP (Minimum Viable Product). Some features may change or expand in future updates.',
            ),

            // Section 2
            _buildSectionCard(
              number: '2',
              title: 'INFORMATION WE COLLECT',
              content:
                  'To provide our services, Vipto Seller collects only the information necessary for operating the application.\n\n'
                  'SELLER INFORMATION\nWhen you register as a seller, we may collect:\n• Store owner\'s name\n• Mobile phone number\n• Store name\n• Store category\n• Store address\n• Geographic location (latitude and longitude)\n• Store verification status\n• Account creation date\n\nThis information is stored securely in Firebase Firestore.\n\n'
                  'PRODUCT INFORMATION\nWhen uploading products, we collect:\n• Product images\n• Product name\n• Product category\n• Product price\n• Upload timestamp\n• Store identifier\n\nImages uploaded through the application are securely stored using Cloudinary.\n\n'
                  'AVAILABILITY REQUESTS\nWhen customers request product availability, we store:\n• Customer phone number\n• Product ID\n• Shop ID\n• Request status\n• Request creation time\n• Response time\n\nThese requests help sellers respond whether a product is available.',
            ),

            // Section 3
            _buildSectionCard(
              number: '3',
              title: 'LOCATION INFORMATION',
              content:
                  'Vipto Seller requests your device location during store setup.\n\nYour location is used only to:\n• Register your shop location\n• Help customers discover nearby stores\n• Improve local product visibility\n• Support future map-based features\n\nWe do not continuously track your location in the background.\n\nLocation is collected only when required for store registration or when you choose to update your store location.',
            ),

            // Section 4
            _buildSectionCard(
              number: '4',
              title: 'CAMERA AND GALLERY ACCESS',
              content:
                  'The application requests permission to access your camera and photo gallery.\n\nThese permissions are used only for:\n• Capturing product images\n• Selecting existing product photos\n• Uploading products to your store\n\nImages are uploaded only after you choose to upload them.\n\nThe application never captures photos or videos without your knowledge.',
            ),

            // Section 5
            _buildSectionCard(
              number: '5',
              title: 'STORAGE OF IMAGES',
              content:
                  'Product images uploaded by sellers are stored using Cloudinary, a secure cloud image hosting service.\n\nCloudinary stores only the images you choose to upload.\n\nImages are displayed inside the application so customers can browse products.',
            ),

            // Section 6
            _buildSectionCard(
              number: '6',
              title: 'HOW WE USE YOUR INFORMATION',
              content:
                  'The information collected is used for the following purposes:\n\n• Creating your seller account\n• Displaying your store profile\n• Publishing your products\n• Allowing customers to discover your shop\n• Processing availability requests\n• Improving application performance\n• Providing customer support\n• Preventing misuse of the platform\n\nWe do not sell your personal information.',
            ),

            // Section 7
            _buildSectionCard(
              number: '7',
              title: 'FIREBASE SERVICES',
              content:
                  'Vipto Seller uses Google Firebase services including:\n\n• Cloud Firestore\n• Firebase Core\n\nFirebase securely stores application data and helps synchronize information across devices.\n\nFirebase may process data according to Google\'s Privacy Policy.',
            ),

            // Section 8
            _buildSectionCard(
              number: '8',
              title: 'THIRD-PARTY SERVICES',
              content:
                  'The application currently uses the following third-party services:\n\n• Google Firebase\n• Cloudinary\n\nThese services process information only to provide application functionality.\n\nEach service has its own privacy policy and security practices.',
            ),

            // Section 9
            _buildSectionCard(
              number: '9',
              title: 'DATA SECURITY',
              content:
                  'We take reasonable technical and administrative measures to protect your information.\n\nThese include:\n• Secure cloud databases\n• HTTPS encrypted communication\n• Restricted database access\n• Secure image hosting\n\nWhile we strive to protect your data, no online service can guarantee absolute security.',
            ),

            // Section 10
            _buildSectionCard(
              number: '10',
              title: 'DATA RETENTION',
              content:
                  'Your information is stored while your account remains active.\n\nIf you stop using Vipto Seller, your data may continue to be stored for operational, legal, or security purposes unless you request deletion where applicable.',
            ),

            // Section 11
            _buildSectionCard(
              number: '11',
              title: 'CHILDREN\'S PRIVACY',
              content:
                  'Vipto Seller is intended for individuals who are legally allowed to operate a business.\n\nThe application is not designed for children under the age of 13.\n\nWe do not knowingly collect personal information from children.',
            ),

            // Section 12
            _buildSectionCard(
              number: '12',
              title: 'PERMISSIONS USED',
              content:
                  'The application may request the following permissions:\n\n• Camera\n• Photo Gallery\n• Location\n• Internet Access\n\nEach permission is requested only when required for application functionality.',
            ),

            // Section 13
            _buildSectionCard(
              number: '13',
              title: 'FUTURE FEATURES',
              content:
                  'As Vipto Seller continues to grow, additional features such as analytics, notifications, payment integration, inventory management, and customer messaging may be introduced.\n\nIf these features require additional data collection, this Privacy Policy will be updated accordingly.',
            ),

            // Section 14
            _buildSectionCard(
              number: '14',
              title: 'YOUR RIGHTS',
              content:
                  'You may request to:\n\n• Update your seller information\n• Correct inaccurate information\n• Remove uploaded products\n• Request account deletion\n• Contact us regarding privacy concerns\n\nRequests will be reviewed and processed where applicable.',
            ),

            // Section 15
            _buildSectionCard(
              number: '15',
              title: 'CHANGES TO THIS PRIVACY POLICY',
              content:
                  'We may update this Privacy Policy periodically to reflect improvements, legal requirements, or new application features.\n\nThe latest version will always be available through our official channels.\n\nYour continued use of Vipto Seller after changes indicates your acceptance of the updated Privacy Policy.',
            ),

            // Section 16
            _buildSectionCard(
              number: '16',
              title: 'CONTACT US',
              content:
                  'If you have any questions regarding this Privacy Policy or how your information is handled, please contact us:\n\nVipto Seller Team\nEmail: vipto.app@gmail.com\n\nWe will make reasonable efforts to respond to privacy-related inquiries as quickly as possible.',
            ),

            const SizedBox(height: 8),

            // Notice Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Column(
                children: [
                  Text(
                    'NOTICE',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E3A8A),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'By using Vipto Seller, you acknowledge that you have read, understood, and agree to this Privacy Policy.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF334155),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Center(
              child: Text(
                '© Vipto Seller',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF94A3B8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String number,
    required String title,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F3F9)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0612162E),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: const Color(0xFFDBEAFE)),
                ),
                alignment: Alignment.center,
                child: Text(
                  number,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E3A8A),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0B1B4A),
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: GoogleFonts.inter(
              fontSize: 12.5,
              height: 1.5,
              color: const Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }
}

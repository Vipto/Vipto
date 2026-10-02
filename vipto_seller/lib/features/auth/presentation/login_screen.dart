import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/core/constants/app_constants.dart';
import 'package:vipto_seller/core/widgets/vipto_button.dart';
import 'package:vipto_seller/core/widgets/vipto_widgets.dart';
import 'package:vipto_seller/core/services/auth_storage.dart';
import 'package:vipto_seller/core/services/seller_profile_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController =
      TextEditingController();

  bool _isLoading = false;

  Future<void> _saveLogin(String phone) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('phone', phone);
    await AuthStorage.saveLogin(phone);
    await SellerProfileService.getProfile(forceRefresh: true);
  }

  void _sendOtp() async {
    if (_phoneController.text.length < 10) {
      ViptoSnackbar.show(
        context,
        message: 'Enter valid 10-digit number',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final phone = '+91${_phoneController.text}';

      final userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(phone);

      final existingUser = await userRef.get();

      // USER EXISTS
      if (existingUser.exists) {
        await _saveLogin(phone);

        if (!mounted) return;
        setState(() => _isLoading = false);

        ViptoSnackbar.show(
          context,
          message: 'Welcome Back!',
          isSuccess: true,
        );

        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.main,
          (route) => false,
          arguments: phone,
        );

        return;
      }

      // CREATE NEW USER
      await userRef.set({
        'name': '',
        'phone': phone,
        'role': 'seller',
        'category': '',
        'address': '',
        'createdAt': DateTime.now().toString(),
        'location': {
          'lat': '',
          'lng': '',
        },
      });

      await _saveLogin(phone);

      if (!mounted) return;
      setState(() => _isLoading = false);

      ViptoSnackbar.show(
        context,
        message: 'Account Created',
        isSuccess: true,
      );

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.main,
        (route) => false,
        arguments: phone,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      ViptoSnackbar.show(
        context,
        message: 'Firebase Error: $e',
        isError: true,
      );
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),

              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.vLight,
                  borderRadius:
                      BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: AppColors.vBlue,
                  size: 30,
                ),
              ),

              const SizedBox(height: 24),

              const OnboardingHeader(
                title: 'Seller Login',
                subtitle:
                    'Enter your mobile number to continue using Vipto Seller.',
              ),

              const SizedBox(height: 36),

              const Text(
                'MOBILE NUMBER',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.vSub,
                  letterSpacing: 0.8,
                ),
              ),

              const SizedBox(height: 8),

              Container(
                decoration: BoxDecoration(
                  color: AppColors.vGray,
                  borderRadius:
                      BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.vBorderLight,
                    width: 0.5,
                  ),
                ),
                child: Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 14),
                      child: Text(
                        '+91',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.vText,
                        ),
                      ),
                    ),

                    Container(
                      width: 0.5,
                      height: 24,
                      color: AppColors.vBorderLight,
                    ),

                    Expanded(
                      child: TextField(
                        controller:
                            _phoneController,
                        keyboardType:
                            TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter
                              .digitsOnly,
                          LengthLimitingTextInputFormatter(
                              10),
                        ],
                        decoration:
                            const InputDecoration(
                          border: InputBorder.none,
                          hintText: '9876543210',
                          contentPadding:
                              EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ViptoButton(
                  label: 'Continue',
                  onTap: _sendOtp,
                  isLoading: _isLoading,
                  height: 50,
                  fontSize: 15,
                  borderRadius: 12,
                ),
              ),

              const Spacer(),

              const Center(
                child: Text(
                  'By continuing, you agree to our Terms & Privacy Policy',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.vSub,
                  ),
                  textAlign: TextAlign.center,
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
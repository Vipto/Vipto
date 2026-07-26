import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/vipto_widgets.dart';

import '../../../services/firestore_service.dart';
import '../../../services/session_service.dart';
import '../../../services/location_service.dart';

/// Premium login form presented in a bottom sheet
class LoginBottomSheet extends StatefulWidget {
  final VoidCallback onSuccess;

  const LoginBottomSheet({super.key, required this.onSuccess});

  @override
  State<LoginBottomSheet> createState() => _LoginBottomSheetState();
}

class _LoginBottomSheetState extends State<LoginBottomSheet> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) return;

    setState(() => _loading = true);

    try {
      final pos = LocationService.instance.lastPosition;
      final lat = pos?.latitude.toString() ?? '0';
      final lng = pos?.longitude.toString() ?? '0';

      final userId = await FirestoreService.instance.createOrFetchUser(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        lat: lat,
        lng: lng,
      );

      await SessionService.instance.saveSession(
        userId: userId,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
      );

      if (mounted) {
        Navigator.pop(context);
        widget.onSuccess();
      }
    } catch (e) {
      if (mounted) {
        ViptoSnackbar.show(
          context,
          message: 'Something went wrong. Try again.',
          isError: true,
        );
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColorPalette.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          AppSpacing.lg,
          AppSpacing.xxl,
          AppSpacing.xxxl,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColorPalette.neutral200,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Heading
              Text(
                'Quick sign in',
                style: AppTypography.h3.copyWith(
                  color: AppColorPalette.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Subtitle
              Text(
                'We need your info to process the request.',
                style: AppTypography.body.copyWith(
                  color: AppColorPalette.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Name field
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                style: AppTypography.body,
                decoration: InputDecoration(
                  hintText: 'Your name',
                  prefixIcon: const Icon(
                    Icons.person_rounded,
                    size: 20,
                  ),
                  filled: true,
                  fillColor: AppColorPalette.neutral50,
                ),
                validator: (v) {
                  if (v == null || v.trim().length < 2) {
                    return 'Enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              // Phone field
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: 10,
                style: AppTypography.body,
                decoration: InputDecoration(
                  hintText: 'Phone number (10 digits)',
                  prefixIcon: const Icon(
                    Icons.phone_rounded,
                    size: 20,
                  ),
                  prefixText: '+91 ',
                  counterText: '',
                  filled: true,
                  fillColor: AppColorPalette.neutral50,
                ),
                validator: (v) {
                  if (v == null || v.trim().length != 10) {
                    return 'Enter valid 10-digit number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.xxl),

              // CTA button
              ViptoPrimaryButton(
                label: _loading ? 'Signing in...' : 'Continue',
                isLoading: _loading,
                onTap: _loading ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Show login bottom sheet
Future<void> showLoginBottomSheet(
  BuildContext context, {
  required VoidCallback onSuccess,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => LoginBottomSheet(onSuccess: onSuccess),
  );
}

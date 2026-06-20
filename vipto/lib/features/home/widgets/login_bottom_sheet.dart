import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/vipto_widgets.dart';

import '../../../services/firestore_service.dart';
import '../../../services/session_service.dart';
import '../../../services/location_service.dart';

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
    if (!_formKey.currentState!.validate()) return;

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
        ViptoSnackbar.show(context, message: 'Something went wrong. Try again.', isError: true);
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.vBorderLight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Quick sign in',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.vText),
              ),
              const SizedBox(height: 4),
              const Text(
                'We need your info to process the request.',
                style: TextStyle(fontSize: 12, color: AppColors.vSub),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Your name',
                  prefixIcon: Icon(Icons.person_rounded, size: 18, color: AppColors.vSub),
                ),
                validator: (v) {
                  if (v == null || v.trim().length < 2) return 'Enter your name';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: 10,
                decoration: const InputDecoration(
                  hintText: 'Phone number (10 digits)',
                  prefixIcon: Icon(Icons.phone_rounded, size: 18, color: AppColors.vSub),
                  prefixText: '+91 ',
                  counterText: '',
                ),
                validator: (v) {
                  if (v == null || v.trim().length != 10) return 'Enter valid 10-digit number';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ViptoPrimaryButton(
                label: 'Continue',
                isLoading: _loading,
                onTap: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showLoginBottomSheet(BuildContext context, {required VoidCallback onSuccess}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => LoginBottomSheet(onSuccess: onSuccess),
  );
}

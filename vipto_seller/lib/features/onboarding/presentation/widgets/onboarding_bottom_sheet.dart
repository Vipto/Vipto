import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import 'package:vipto_seller/core/widgets/vipto_widgets.dart';
import 'package:vipto_seller/core/services/seller_profile_service.dart';

class OnboardingBottomSheet extends StatefulWidget {
  final SellerProfile initialProfile;
  final ValueChanged<SellerProfile> onComplete;

  const OnboardingBottomSheet({
    super.key,
    required this.initialProfile,
    required this.onComplete,
  });

  /// Static helper to display the sheet modal
  static Future<bool> show(
    BuildContext context, {
    required SellerProfile profile,
    required ValueChanged<SellerProfile> onComplete,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: false,
      builder: (ctx) => OnboardingBottomSheet(
        initialProfile: profile,
        onComplete: onComplete,
      ),
    );
    return result ?? false;
  }

  @override
  State<OnboardingBottomSheet> createState() => _OnboardingBottomSheetState();
}

class _OnboardingBottomSheetState extends State<OnboardingBottomSheet> {
  late final List<ProfileFieldType> _stepsToCollect;
  int _currentStepIdx = 0;

  // Form State
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _storeNameCtrl;
  late final TextEditingController _addressCtrl;
  String _selectedCategory = '';
  double? _lat;
  double? _lng;

  bool _isFetchingLocation = false;
  bool _isSaving = false;
  String? _locationStatusMessage;

  final List<Map<String, String>> _categories = [
    {'name': 'Electronics', 'icon': '⚡'},
    {'name': 'Clothing & Fashion', 'icon': '👕'},
    {'name': 'Grocery & Mart', 'icon': '🛒'},
    {'name': 'Footwear', 'icon': '👟'},
    {'name': 'Beauty & Care', 'icon': '💄'},
    {'name': 'Furniture & Home', 'icon': '🛋️'},
    {'name': 'Mobile & Gadgets', 'icon': '📱'},
    {'name': 'General Store', 'icon': '🏬'},
    {'name': 'Others', 'icon': '📦'},
  ];

  @override
  void initState() {
    super.initState();
    final missing = widget.initialProfile.missingFields;
    _stepsToCollect = missing.isNotEmpty
        ? missing
        : [
            ProfileFieldType.phone,
            ProfileFieldType.storeName,
            ProfileFieldType.category,
            ProfileFieldType.location,
          ];

    _phoneCtrl = TextEditingController(text: widget.initialProfile.phone);
    _storeNameCtrl =
        TextEditingController(text: widget.initialProfile.storeName);
    _addressCtrl = TextEditingController(text: widget.initialProfile.address);
    _selectedCategory = widget.initialProfile.category;
    _lat = widget.initialProfile.lat;
    _lng = widget.initialProfile.lng;

    // If category already exists and matches list, retain it
    if (_selectedCategory.isEmpty && _categories.isNotEmpty) {
      _selectedCategory = _categories[0]['name']!;
    }
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _storeNameCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  ProfileFieldType get _currentField =>
      _stepsToCollect.isNotEmpty ? _stepsToCollect[_currentStepIdx] : ProfileFieldType.phone;

  bool get _isLastStep =>
      _stepsToCollect.isEmpty || _currentStepIdx == _stepsToCollect.length - 1;

  Future<void> _handleNextStep() async {
    HapticFeedback.lightImpact();

    // Validate current field
    switch (_currentField) {
      case ProfileFieldType.phone:
        final rawDigits = _phoneCtrl.text.trim().replaceAll(RegExp(r'\D'), '');
        if (rawDigits.length < 10) {
          ViptoSnackbar.show(
            context,
            message: 'Please enter a valid 10-digit mobile number',
            isError: true,
          );
          return;
        }

        final fullPhone = rawDigits.length == 10 ? '+91$rawDigits' : '+$rawDigits';
        try {
          final doc = await FirebaseFirestore.instance.collection('users').doc(fullPhone).get();
          if (doc.exists) {
            final data = doc.data() ?? {};
            if (_storeNameCtrl.text.isEmpty && data['name'] != null && data['name'].toString().isNotEmpty) {
              _storeNameCtrl.text = data['name'].toString();
            }
            if (_selectedCategory.isEmpty && data['category'] != null && data['category'].toString().isNotEmpty) {
              _selectedCategory = data['category'].toString();
            }
            if (_addressCtrl.text.isEmpty && data['address'] != null && data['address'].toString().isNotEmpty) {
              _addressCtrl.text = data['address'].toString();
            }
            if (_lat == null && data['location'] is Map) {
              final loc = data['location'] as Map;
              _lat = double.tryParse(loc['lat']?.toString() ?? '');
              _lng = double.tryParse(loc['lng']?.toString() ?? '');
            }
          }
        } catch (e) {
          debugPrint('User profile prefill error: $e');
        }
        break;

      case ProfileFieldType.storeName:
        if (_storeNameCtrl.text.trim().isEmpty) {
          ViptoSnackbar.show(
            context,
            message: 'Please enter your store name',
            isError: true,
          );
          return;
        }
        break;

      case ProfileFieldType.category:
        if (_selectedCategory.trim().isEmpty) {
          ViptoSnackbar.show(
            context,
            message: 'Please select a store category',
            isError: true,
          );
          return;
        }
        break;

      case ProfileFieldType.location:
        if (_addressCtrl.text.trim().isEmpty && (_lat == null || _lng == null)) {
          ViptoSnackbar.show(
            context,
            message: 'Please fetch location or enter your store address',
            isError: true,
          );
          return;
        }
        break;
    }

    if (!_isLastStep) {
      setState(() => _currentStepIdx++);
    } else {
      await _finishOnboarding();
    }
  }

  Future<void> _fetchCurrentLocation() async {
    HapticFeedback.selectionClick();
    setState(() {
      _isFetchingLocation = true;
      _locationStatusMessage = 'Detecting your store GPS...';
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _isFetchingLocation = false;
          _locationStatusMessage = 'Location services disabled on device.';
        });
        if (mounted) {
          ViptoSnackbar.show(
            context,
            message: 'Please enable Location in your device settings',
            isError: true,
          );
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          _isFetchingLocation = false;
          _locationStatusMessage =
              'Location permission denied. Please enter address manually below.';
        });
        return;
      }

      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 8),
      );

      _lat = position.latitude;
      _lng = position.longitude;

      String formattedAddress = '';
      try {
        final List<Placemark> placemarks =
            await placemarkFromCoordinates(_lat!, _lng!);
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          final parts = [
            place.street,
            place.subLocality,
            place.locality,
            place.postalCode,
          ].where((p) => p != null && p.trim().isNotEmpty).toList();
          formattedAddress = parts.join(', ');
        }
      } catch (_) {
        formattedAddress = 'Location (${_lat!.toStringAsFixed(4)}, ${_lng!.toStringAsFixed(4)})';
      }

      if (mounted) {
        setState(() {
          _addressCtrl.text = formattedAddress.isNotEmpty
              ? formattedAddress
              : 'Near Current Location';
          _isFetchingLocation = false;
          _locationStatusMessage = 'Location detected successfully!';
        });
      }
    } catch (e) {
      debugPrint('Location error: $e');
      if (mounted) {
        setState(() {
          _isFetchingLocation = false;
          _locationStatusMessage =
              'Could not auto-fetch location. Please type address below.';
        });
      }
    }
  }

  Future<void> _finishOnboarding() async {
    setState(() => _isSaving = true);

    try {
      String rawDigits = _phoneCtrl.text.trim().replaceAll(RegExp(r'\D'), '');
      String phone = rawDigits;
      if (rawDigits.length == 10) {
        phone = '+91$rawDigits';
      } else if (rawDigits.length > 10 && !rawDigits.startsWith('+')) {
        phone = '+$rawDigits';
      }

      final storeName = _storeNameCtrl.text.trim();
      final category = _selectedCategory.trim();
      final address = _addressCtrl.text.trim();

      final updatedProfile = await SellerProfileService.saveProfile(
        phone: phone.isNotEmpty ? phone : null,
        storeName: storeName.isNotEmpty ? storeName : null,
        category: category.isNotEmpty ? category : null,
        address: address.isNotEmpty ? address : null,
        lat: _lat,
        lng: _lng,
      );

      if (!mounted) return;
      setState(() => _isSaving = false);

      Navigator.pop(context, true);
      widget.onComplete(updatedProfile);
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ViptoSnackbar.show(
          context,
          message: 'Error saving details: $e',
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final totalSteps = _stepsToCollect.length;
    final stepNumber = _currentStepIdx + 1;
    final progress = totalSteps > 0 ? (stepNumber / totalSteps) : 1.0;

    return AnimatedPadding(
      padding: EdgeInsets.only(bottom: bottomInset),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 30,
              offset: Offset(0, -6),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle Bar
            Center(
              child: Container(
                width: 40,
                height: 4.5,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Top Header & Step Progress Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.storefront_rounded,
                        color: Color(0xFF2563EB),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Almost Ready!',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0B1B4A),
                          ),
                        ),
                        Text(
                          'Quick store details to list your items',
                          style: GoogleFonts.inter(
                            fontSize: 11.5,
                            color: const Color(0xFF6B7290),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    'Step $stepNumber of $totalSteps',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Animated Progress Indicator Line
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                tween: Tween<double>(begin: 0.0, end: progress),
                builder: (context, val, child) => LinearProgressIndicator(
                  value: val,
                  minHeight: 4,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Dynamic Step Content
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.05, 0),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey(_currentField),
                child: _buildCurrentStepWidget(),
              ),
            ),

            const SizedBox(height: 22),

            // Action Buttons Row (Back + Continue / Finish)
            Row(
              children: [
                if (_currentStepIdx > 0) ...[
                  IconButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      setState(() => _currentStepIdx--);
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFF1F5F9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(12),
                    ),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: Color(0xFF475569),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: ElevatedButton(
                    onPressed: (_isSaving || _isFetchingLocation)
                        ? null
                        : _handleNextStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _isLastStep
                                    ? 'Finish & Publish Product'
                                    : 'Continue',
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                _isLastStep
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.arrow_forward_rounded,
                                size: 18,
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStepWidget() {
    switch (_currentField) {
      case ProfileFieldType.phone:
        return _buildPhoneStep();
      case ProfileFieldType.storeName:
        return _buildStoreNameStep();
      case ProfileFieldType.category:
        return _buildCategoryStep();
      case ProfileFieldType.location:
        return _buildLocationStep();
    }
  }

  // ─── STEP 1: PHONE NUMBER ───
  Widget _buildPhoneStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "What's your mobile number?",
          style: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0B1B4A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Buyers and nearby shoppers will reach your store with this number',
          style: GoogleFonts.inter(
            fontSize: 12.5,
            color: const Color(0xFF6B7290),
          ),
        ),
        const SizedBox(height: 14),

        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Row(
            children: [
              // +91 Flag Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Text('🇮🇳 ', style: TextStyle(fontSize: 16)),
                    Text(
                      '+91',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E3A8A),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  autofocus: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0B1B4A),
                    letterSpacing: 1.5,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: '98765 43210',
                    hintStyle: GoogleFonts.spaceGrotesk(
                      color: const Color(0xFF94A3B8),
                      fontSize: 17,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── STEP 2: STORE NAME ───
  Widget _buildStoreNameStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "What's your store name?",
          style: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0B1B4A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Enter your official shop, showroom, or business name',
          style: GoogleFonts.inter(
            fontSize: 12.5,
            color: const Color(0xFF6B7290),
          ),
        ),
        const SizedBox(height: 14),

        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              const Icon(
                Icons.storefront_rounded,
                color: Color(0xFF2563EB),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _storeNameCtrl,
                  textCapitalization: TextCapitalization.words,
                  autofocus: true,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0B1B4A),
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'e.g. Apex Electronics & Gadgets',
                    hintStyle: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── STEP 3: CATEGORY ───
  Widget _buildCategoryStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'What do you sell?',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0B1B4A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Select your primary business category',
          style: GoogleFonts.inter(
            fontSize: 12.5,
            color: const Color(0xFF6B7290),
          ),
        ),
        const SizedBox(height: 14),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _categories.map((cat) {
            final name = cat['name']!;
            final icon = cat['icon']!;
            final isSelected = _selectedCategory == name;

            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedCategory = name);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF2563EB)
                        : const Color(0xFFE2E8F0),
                    width: isSelected ? 1.8 : 1.0,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(icon, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Text(
                      name,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? const Color(0xFF1E3A8A)
                            : const Color(0xFF334155),
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF2563EB),
                        size: 14,
                      ),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ─── STEP 4: LOCATION ───
  Widget _buildLocationStep() {
    final hasAddress = _addressCtrl.text.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Where is your store located?',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0B1B4A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Helps customers within 5-10 km discover your products',
          style: GoogleFonts.inter(
            fontSize: 12.5,
            color: const Color(0xFF6B7290),
          ),
        ),
        const SizedBox(height: 14),

        // Primary 1-Tap "Use Current Location" Button
        ElevatedButton.icon(
          onPressed: _isFetchingLocation ? null : _fetchCurrentLocation,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFEFF6FF),
            foregroundColor: const Color(0xFF1D4ED8),
            side: const BorderSide(color: Color(0xFFBFDBFE), width: 1.2),
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: _isFetchingLocation
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF2563EB),
                  ),
                )
              : const Icon(Icons.my_location_rounded, size: 18),
          label: Text(
            _isFetchingLocation ? 'Detecting GPS...' : '📍 Use Current Location',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),

        if (_locationStatusMessage != null) ...[
          const SizedBox(height: 8),
          Text(
            _locationStatusMessage!,
            style: GoogleFonts.inter(
              fontSize: 11.5,
              color: _locationStatusMessage!.contains('success')
                  ? const Color(0xFF059669)
                  : const Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],

        const SizedBox(height: 14),

        // Address Field (Populated automatically or manually editable)
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasAddress
                  ? const Color(0xFF93C5FD)
                  : const Color(0xFFE2E8F0),
              width: 1.2,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: Color(0xFF2563EB),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _addressCtrl,
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF0B1B4A),
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Or enter street, area, city...',
                    hintStyle: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

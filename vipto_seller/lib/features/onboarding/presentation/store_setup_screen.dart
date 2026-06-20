import 'package:flutter/material.dart';
import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/core/constants/app_constants.dart';
import 'package:vipto_seller/core/widgets/vipto_button.dart';
import 'package:vipto_seller/core/widgets/vipto_widgets.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class StoreSetupScreen extends StatefulWidget {
  const StoreSetupScreen({super.key});

  @override
  State<StoreSetupScreen> createState() =>
      _StoreSetupScreenState();
}

class _StoreSetupScreenState
    extends State<StoreSetupScreen> {
  final TextEditingController _nameController =
      TextEditingController();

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

  Future<void> _continue() async {
    if (_nameController.text.trim().isEmpty) {
      ViptoSnackbar.show(
        context,
        message: 'Please enter your store name',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final phone =
          ModalRoute.of(context)!.settings.arguments
              as String;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(phone)
          .update({
        'name': _nameController.text.trim(),
        'category': _selectedCategory ?? '',
      });

      setState(() => _isLoading = false);

      if (mounted) {
        Navigator.pushNamed(
          context,
          AppRoutes.storeLocation,
          arguments: phone,
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);

      ViptoSnackbar.show(
        context,
        message: 'Error: $e',
        isError: true,
      );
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
          padding:
              const EdgeInsets.symmetric(horizontal: 24),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              const SizedBox(height: 32),

              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.vLight,
                  borderRadius:
                      BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.store_rounded,
                  color: AppColors.vBlue,
                  size: 28,
                ),
              ),

              const SizedBox(height: 20),

              const OnboardingHeader(
                title: 'Setup Your Store',
                subtitle:
                    'Tell us a bit about your shop so nearby buyers can find you easily.',
              ),

              const SizedBox(height: 32),

              _fieldLabel('STORE NAME'),

              const SizedBox(height: 8),

              _textField(
                _nameController,
                'e.g. Raj Electronics',
              ),

              const SizedBox(height: 20),

              _fieldLabel('CATEGORY (OPTIONAL)'),

              const SizedBox(height: 10),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((cat) {
                  final isSelected =
                      _selectedCategory == cat;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory =
                            isSelected ? null : cat;
                      });
                    },
                    child: AnimatedContainer(
                      duration:
                          const Duration(milliseconds: 200),

                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),

                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.vBlue
                            : AppColors.white,

                        borderRadius:
                            BorderRadius.circular(100),

                        border: Border.all(
                          color: isSelected
                              ? AppColors.vBlue
                              : AppColors.vBorderLight,

                          width: 0.5,
                        ),
                      ),

                      child: Text(
                        cat,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              FontWeight.w500,

                          color: isSelected
                              ? AppColors.white
                              : AppColors.vSub,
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

  Widget _textField(
    TextEditingController controller,
    String hint,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.vGray,
        borderRadius: BorderRadius.circular(12),

        border: Border.all(
          color: AppColors.vBorderLight,
          width: 0.5,
        ),
      ),

      child: TextField(
        controller: controller,

        style: const TextStyle(
          fontSize: 14,
          color: AppColors.vText,
        ),

        decoration: InputDecoration(
          border: InputBorder.none,

          hintText: hint,

          hintStyle: const TextStyle(
            color: AppColors.vSub,
            fontSize: 14,
          ),

          contentPadding:
              const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}
class StoreLocationScreen extends StatefulWidget {
  const StoreLocationScreen({super.key});

  @override
  State<StoreLocationScreen> createState() =>
      _StoreLocationScreenState();
}

class _StoreLocationScreenState
    extends State<StoreLocationScreen> {
  bool _isLoading = false;
  bool _isFetching = false;

  final TextEditingController _addressController =
      TextEditingController();

  double? _lat;
  double? _lng;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    setState(() => _isFetching = true);

    try {
      bool serviceEnabled =
          await Geolocator
              .isLocationServiceEnabled();

      if (!serviceEnabled) {
        ViptoSnackbar.show(
          context,
          message:
              'Please enable location service',
          isError: true,
        );

        setState(() => _isFetching = false);
        return;
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission ==
          LocationPermission.denied) {
        permission =
            await Geolocator.requestPermission();
      }

      if (permission ==
          LocationPermission.deniedForever) {
        ViptoSnackbar.show(
          context,
          message:
              'Location permission denied',
          isError: true,
        );

        setState(() => _isFetching = false);
        return;
      }

      Position position =
          await Geolocator.getCurrentPosition(
        desiredAccuracy:
            LocationAccuracy.high,
      );

      _lat = position.latitude;
      _lng = position.longitude;

      List<Placemark> placemarks =
          await placemarkFromCoordinates(
        _lat!,
        _lng!,
      );

      Placemark place = placemarks.first;

      String address =
          '${place.street}, ${place.locality}, ${place.administrativeArea}';

      setState(() {
        _addressController.text = address;
      });
    } catch (e) {
      ViptoSnackbar.show(
        context,
        message: 'Location Error: $e',
        isError: true,
      );
    }

    setState(() => _isFetching = false);
  }

  Future<void> _saveLocation() async {
    if (_lat == null || _lng == null) {
      ViptoSnackbar.show(
        context,
        message: 'Location not fetched',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final phone =
          ModalRoute.of(context)!
              .settings
              .arguments as String;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(phone)
          .update({
        'address':
            _addressController.text.trim(),

        'location': {
          'lat': _lat.toString(),
          'lng': _lng.toString(),
        },
      });

      setState(() => _isLoading = false);

      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.main,
          (route) => false,
           arguments: phone,
        );

        ViptoSnackbar.show(
          context,
          message:
              'Store setup completed',
          isSuccess: true,
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);

      ViptoSnackbar.show(
        context,
        message:
            'Error saving location',
        isError: true,
      );
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      body: SafeArea(
        child: SingleChildScrollView(
          physics:
              const BouncingScrollPhysics(),

          padding:
              const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              /// BACK BUTTON
              GestureDetector(
                onTap: () =>
                    Navigator.pop(context),

                child: Container(
                  width: 42,
                  height: 42,

                  decoration: BoxDecoration(
                    color: AppColors.vGray,
                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),
                  ),

                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18,
                    color: AppColors.vText,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              /// TOP ICON
              Container(
                width: 60,
                height: 60,

                decoration: BoxDecoration(
                  color: AppColors.vLight,
                  borderRadius:
                      BorderRadius.circular(
                    18,
                  ),
                ),

                child: const Icon(
                  Icons.location_on_rounded,
                  color: AppColors.vBlue,
                  size: 30,
                ),
              ),

              const SizedBox(height: 22),

              /// HEADER
              const OnboardingHeader(
                title: 'Store Location',
                subtitle:
                    'Allow location access so nearby buyers can discover your products easily.',
              ),

              const SizedBox(height: 34),

              /// FETCH BUTTON
              SizedBox(
                width: double.infinity,

                child: OutlinedButton.icon(
                  onPressed:
                      _isFetching
                          ? null
                          : _fetchLocation,

                  icon: _isFetching
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.gps_fixed_rounded,
                          size: 18,
                        ),

                  label: Text(
                    _isFetching
                        ? 'Fetching Location...'
                        : 'Fetch Current Location',
                  ),

                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                        AppColors.vBlue,

                    side: const BorderSide(
                      color: AppColors.vBlue,
                      width: 1,
                    ),

                    padding:
                        const EdgeInsets.symmetric(
                      vertical: 15,
                    ),

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        14,
                      ),
                    ),

                    textStyle:
                        const TextStyle(
                      fontSize: 14,
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              /// LABEL
              const Text(
                'STORE ADDRESS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.vSub,
                  letterSpacing: 0.8,
                ),
              ),

              const SizedBox(height: 8),

              /// ADDRESS FIELD
              Container(
                decoration: BoxDecoration(
                  color: AppColors.vGray,

                  borderRadius:
                      BorderRadius.circular(
                    16,
                  ),

                  border: Border.all(
                    color:
                        AppColors.vBorderLight,
                    width: 0.5,
                  ),
                ),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    TextField(
                      controller:
                          _addressController,

                      maxLines: 3,

                      style: const TextStyle(
                        fontSize: 14,
                        color:
                            AppColors.vText,
                        height: 1.5,
                      ),

                      decoration:
                          const InputDecoration(
                        border: InputBorder.none,

                        hintText:
                            'Fetching address...',

                        hintStyle:
                            TextStyle(
                          color:
                              AppColors.vSub,
                          fontSize: 14,
                        ),

                        contentPadding:
                            EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),

                    Padding(
                      padding:
                          const EdgeInsets.only(
                        left: 16,
                        right: 16,
                        bottom: 14,
                      ),

                      child: Row(
                        children: const [
                          Icon(
                            Icons.edit_rounded,
                            size: 12,
                            color:
                                AppColors.vSub,
                          ),

                          SizedBox(width: 4),

                          Text(
                            'You can edit this',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight:
                                  FontWeight.w500,
                              color:
                                  AppColors.vSub,
                              fontStyle:
                                  FontStyle
                                      .italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 42),

              /// SAVE BUTTON
              SizedBox(
                width: double.infinity,

                child: ViptoButton(
                  label:
                      'Use This Location',
                  icon:
                      Icons.check_circle_rounded,
                  onTap: _saveLocation,
                  isLoading: _isLoading,
                  height: 52,
                  fontSize: 15,
                  borderRadius: 14,
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
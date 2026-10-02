import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/core/constants/app_constants.dart';
import 'package:vipto_seller/core/widgets/vipto_widgets.dart';
import 'package:vipto_seller/core/services/pending_upload_service.dart';
import 'package:vipto_seller/core/services/seller_profile_service.dart';
import 'package:vipto_seller/features/onboarding/presentation/widgets/onboarding_bottom_sheet.dart';
import 'package:vipto_seller/features/upload/presentation/screens/product_details_screen.dart';

class UploadProductScreen extends StatefulWidget {
  final String phone;
  final bool autoLaunchCamera;

  const UploadProductScreen({
    super.key,
    required this.phone,
    this.autoLaunchCamera = true,
  });

  @override
  State<UploadProductScreen> createState() => _UploadProductScreenState();
}

class _UploadProductScreenState extends State<UploadProductScreen>
    with WidgetsBindingObserver {
  // In-app Camera state
  CameraController? _cameraController;
  List<CameraDescription> _availableCameras = [];
  int _selectedCameraIndex = 0;
  bool _isCameraInitialized = false;
  bool _isCameraInitializing = true;
  String? _cameraErrorMessage;
  FlashMode _flashMode = FlashMode.off;

  // Multiple photos state
  final List<XFile> _capturedImages = [];
  bool _isCapturing = false;

  final ImagePicker _imagePicker = ImagePicker();
  final ScrollController _thumbScrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initInAppCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      controller.dispose();
    } else if (state == AppLifecycleState.resumed) {
      if (_availableCameras.isNotEmpty) {
        _setupCameraController(_availableCameras[_selectedCameraIndex]);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _thumbScrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _initInAppCamera() async {
    setState(() {
      _isCameraInitializing = true;
      _cameraErrorMessage = null;
    });

    try {
      _availableCameras = await availableCameras();

      if (_availableCameras.isEmpty) {
        setState(() {
          _isCameraInitializing = false;
          _cameraErrorMessage = 'No camera found on this device.';
        });
        return;
      }

      // Default to back camera
      final backIdx = _availableCameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
      _selectedCameraIndex = backIdx != -1 ? backIdx : 0;

      await _setupCameraController(_availableCameras[_selectedCameraIndex]);
    } catch (e) {
      debugPrint('Camera init error: $e');
      if (mounted) {
        setState(() {
          _isCameraInitializing = false;
          _cameraErrorMessage = 'Unable to access camera: $e';
        });
      }
    }
  }

  Future<void> _setupCameraController(CameraDescription description) async {
    final oldController = _cameraController;
    if (oldController != null) {
      _cameraController = null;
      await oldController.dispose();
    }

    final controller = CameraController(
      description,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await controller.initialize();
      await controller.setFlashMode(_flashMode);

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _cameraController = controller;
        _isCameraInitialized = true;
        _isCameraInitializing = false;
      });
    } catch (e) {
      debugPrint('Camera controller error: $e');
      if (mounted) {
        setState(() {
          _isCameraInitialized = false;
          _isCameraInitializing = false;
          _cameraErrorMessage = 'Camera permission or device error: $e';
        });
      }
    }
  }

  Future<void> _toggleCameraLens() async {
    if (_availableCameras.length < 2) return;
    HapticFeedback.lightImpact();

    setState(() => _isCameraInitialized = false);
    _selectedCameraIndex =
        (_selectedCameraIndex + 1) % _availableCameras.length;
    await _setupCameraController(_availableCameras[_selectedCameraIndex]);
  }

  Future<void> _toggleFlash() async {
    final controller = _cameraController;
    if (controller == null || !_isCameraInitialized) return;

    HapticFeedback.selectionClick();
    final FlashMode nextMode;
    switch (_flashMode) {
      case FlashMode.off:
        nextMode = FlashMode.auto;
        break;
      case FlashMode.auto:
        nextMode = FlashMode.always;
        break;
      case FlashMode.always:
      default:
        nextMode = FlashMode.off;
        break;
    }

    try {
      await controller.setFlashMode(nextMode);
      setState(() => _flashMode = nextMode);
    } catch (e) {
      debugPrint('Flash mode error: $e');
    }
  }

  /// Take picture: captures photo, adds to thumbnail list, and keeps camera LIVE!
  Future<void> _takePicture() async {
    final controller = _cameraController;
    if (controller == null ||
        !_isCameraInitialized ||
        controller.value.isTakingPicture ||
        _isCapturing) {
      return;
    }

    if (_capturedImages.length >= 10) {
      ViptoSnackbar.show(
        context,
        message: 'Maximum 10 photos reached for this product',
      );
      return;
    }

    setState(() => _isCapturing = true);

    try {
      HapticFeedback.mediumImpact();
      final xFile = await controller.takePicture();

      if (mounted) {
        setState(() {
          _capturedImages.add(xFile);
          _isCapturing = false;
        });

        // Scroll to the newest thumbnail smoothly
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_thumbScrollCtrl.hasClients) {
            _thumbScrollCtrl.animateTo(
              _thumbScrollCtrl.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
    } catch (e) {
      debugPrint('Take picture error: $e');
      if (mounted) {
        setState(() => _isCapturing = false);
        ViptoSnackbar.show(
          context,
          message: 'Failed to capture photo. Please try again.',
          isError: true,
        );
      }
    }
  }

  /// Pick from gallery fallback (supports single & multi-select)
  Future<void> _pickFromGallery() async {
    try {
      final imgs = await _imagePicker.pickMultiImage(imageQuality: 85);
      if (imgs.isNotEmpty && mounted) {
        HapticFeedback.lightImpact();
        setState(() {
          final remaining = 10 - _capturedImages.length;
          if (remaining > 0) {
            _capturedImages.addAll(imgs.take(remaining));
          }
        });

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_thumbScrollCtrl.hasClients) {
            _thumbScrollCtrl.animateTo(
              _thumbScrollCtrl.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
    } catch (e) {
      debugPrint('Gallery picker error: $e');
    }
  }

  void _removePhoto(int index) {
    HapticFeedback.lightImpact();
    setState(() {
      _capturedImages.removeAt(index);
    });
  }

  void _openImagePreview(int index) {
    HapticFeedback.lightImpact();
    final img = _capturedImages[index];

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF090D16),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Photo ${index + 1} of ${_capturedImages.length}',
                    style: GoogleFonts.spaceGrotesk(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded, color: Colors.white70),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.5,
                  ),
                  child: Image.file(
                    File(img.path),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _removePhoto(index);
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFEF4444),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(
                      'Delete Photo',
                      style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Keep Photo'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Instant optimistic submission:
  /// - If returning user (all store info present): immediately uploads in background and redirects.
  /// - If new user / missing info: presents contextual OnboardingBottomSheet, collects missing fields, and completes.
  Future<void> _submitProductDirectly() async {
    if (_capturedImages.isEmpty) {
      ViptoSnackbar.show(
        context,
        message: 'Please capture at least 1 photo before submitting',
        isError: true,
      );
      return;
    }

    final localPaths = _capturedImages.map((img) => img.path).toList();

    // Check existing profile completeness
    final profile = await SellerProfileService.getProfile();

    if (!mounted) return;

    if (profile.isComplete) {
      _executeInstantSubmit(profile.phone, localPaths);
    } else {
      // Open smooth contextual onboarding bottom sheet on top of camera screen
      await OnboardingBottomSheet.show(
        context,
        profile: profile,
        onComplete: (updatedProfile) {
          _executeInstantSubmit(updatedProfile.phone, localPaths);
        },
      );
    }
  }

  void _executeInstantSubmit(String shopPhone, List<String> localPaths) {
    // 1. Instantly enqueue background upload tasks for each separate image
    PendingUploadManager.instance.enqueueUploads(
      shopId: shopPhone,
      localImagePaths: localPaths,
    );

    // 2. Redirect immediately to Product Section (Tab Index 1) with ZERO blocking delay
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.main,
      (route) => false,
      arguments: {
        'phone': shopPhone,
        'initialIndex': 1, // Redirects straight to Products section!
      },
    );

    ViptoSnackbar.show(
      context,
      message: localPaths.length == 1
          ? 'Product added! Uploading in background...'
          : '${localPaths.length} products added! Uploading in background...',
      isSuccess: true,
    );
  }

  Future<void> _openDetailsForm() async {
    if (_capturedImages.isEmpty) {
      ViptoSnackbar.show(
        context,
        message: 'Please capture at least 1 photo first',
        isError: true,
      );
      return;
    }

    final profile = await SellerProfileService.getProfile();
    final effectiveShopId =
        profile.phone.isNotEmpty ? profile.phone : widget.phone;

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(
          shopId: effectiveShopId,
          imageUrl: '',
          initialLocalImages: _capturedImages,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Live Camera Viewfinder
            if (_isCameraInitialized && _cameraController != null)
              Center(
                child: CameraPreview(_cameraController!),
              )
            else if (_isCameraInitializing)
              const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Opening Camera...',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              )
            else
              _buildCameraErrorState(),

            // Framing Brackets
            if (_isCameraInitialized)
              const IgnorePointer(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 80),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 20,
                        left: 20,
                        child: _CornerBracket(corner: Corner.topLeft),
                      ),
                      Positioned(
                        top: 20,
                        right: 20,
                        child: _CornerBracket(corner: Corner.topRight),
                      ),
                      Positioned(
                        bottom: 120,
                        left: 20,
                        child: _CornerBracket(corner: Corner.bottomLeft),
                      ),
                      Positioned(
                        bottom: 120,
                        right: 20,
                        child: _CornerBracket(corner: Corner.bottomRight),
                      ),
                    ],
                  ),
                ),
              ),

            // Top Camera Controls (Flash, Close, Lens Toggle, Count)
            SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: _buildTopBar(),
              ),
            ),

            // Bottom Section (Thumbnails, Shutter, Action Buttons)
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: _buildBottomControlsArea(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Close button
          _glassIconButton(
            icon: Icons.close_rounded,
            onTap: () => Navigator.pop(context),
          ),

          // Captured count indicator
          if (_capturedImages.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1E3A8A).withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.photo_library_rounded, color: Colors.white, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    '${_capturedImages.length} photo${_capturedImages.length == 1 ? '' : 's'}',
                    style: GoogleFonts.spaceGrotesk(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Flash Toggle
              _glassIconButton(
                icon: _flashMode == FlashMode.off
                    ? Icons.flash_off_rounded
                    : _flashMode == FlashMode.auto
                        ? Icons.flash_auto_rounded
                        : Icons.flash_on_rounded,
                onTap: _toggleFlash,
              ),
              const SizedBox(width: 8),

              // Flip camera lens
              if (_availableCameras.length > 1)
                _glassIconButton(
                  icon: Icons.flip_camera_ios_rounded,
                  onTap: _toggleCameraLens,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControlsArea() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.black.withValues(alpha: 0.95),
            Colors.black.withValues(alpha: 0.75),
            Colors.transparent,
          ],
          stops: const [0.0, 0.7, 1.0],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ─── 1. CAPTURED THUMBNAILS ROW ───
          if (_capturedImages.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'CAPTURED PHOTOS (${_capturedImages.length}/10)',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70,
                    letterSpacing: 0.8,
                  ),
                ),
                Text(
                  'Tap photo to review',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            SizedBox(
              height: 72,
              child: ListView.separated(
                controller: _thumbScrollCtrl,
                scrollDirection: Axis.horizontal,
                itemCount: _capturedImages.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final img = _capturedImages[index];
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      GestureDetector(
                        onTap: () => _openImagePreview(index),
                        child: Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white38, width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.4),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(
                              File(img.path),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      // Photo index badge (#1, #2)
                      Positioned(
                        bottom: 4,
                        left: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '#${index + 1}',
                            style: GoogleFonts.spaceGrotesk(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      // Delete button (X)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: GestureDetector(
                          onTap: () => _removePhoto(index),
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEF4444),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.5),
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
          ],

          // ─── 2. SHUTTER & CONTROLS ROW ───
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Gallery Button
              GestureDetector(
                onTap: _pickFromGallery,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.photo_library_outlined,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),

              // Capture Shutter Button
              GestureDetector(
                onTap: _takePicture,
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _isCapturing ? const Color(0xFF38BDF8) : Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: _isCapturing
                        ? const Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            ),
                          )
                        : null,
                  ),
                ),
              ),

              // Empty spacer to balance gallery button
              const SizedBox(width: 48, height: 48),
            ],
          ),

          // ─── 3. SUBMIT / NEXT ACTION DOCK ───
          if (_capturedImages.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                // Add Details button
                Expanded(
                  flex: 2,
                  child: OutlinedButton.icon(
                    onPressed: _openDetailsForm,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white38, width: 1.2),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                    ),
                    icon: const Icon(Icons.edit_note_rounded, size: 18),
                    label: Text(
                      'Add Details',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Submit Product button
                Expanded(
                  flex: 3,
                  child: ElevatedButton.icon(
                    onPressed: _submitProductDirectly,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                    label: Text(
                      'Submit Product',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _glassIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.45),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildCameraErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.videocam_off_rounded,
              color: Colors.white54,
              size: 54,
            ),
            const SizedBox(height: 16),
            Text(
              _cameraErrorMessage ?? 'Camera unavailable',
              textAlign: TextAlign.center,
              style: GoogleFonts.spaceGrotesk(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _pickFromGallery,
              icon: const Icon(Icons.photo_library_rounded),
              label: const Text('Pick from Gallery Instead'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.vBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum Corner { topLeft, topRight, bottomLeft, bottomRight }

class _CornerBracket extends StatelessWidget {
  final Corner corner;

  const _CornerBracket({required this.corner});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(28, 28),
      painter: _BracketPainter(corner: corner),
    );
  }
}

class _BracketPainter extends CustomPainter {
  final Corner corner;

  _BracketPainter({required this.corner});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    switch (corner) {
      case Corner.topLeft:
        path.moveTo(0, size.height);
        path.lineTo(0, 0);
        path.lineTo(size.width, 0);
        break;
      case Corner.topRight:
        path.moveTo(size.width - size.height, 0);
        path.lineTo(size.width, 0);
        path.lineTo(size.width, size.height);
        break;
      case Corner.bottomLeft:
        path.moveTo(0, 0);
        path.lineTo(0, size.height);
        path.lineTo(size.width, size.height);
        break;
      case Corner.bottomRight:
        path.moveTo(size.width - size.height, size.height);
        path.lineTo(size.width, size.height);
        path.lineTo(size.width, 0);
        break;
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';

import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/core/widgets/vipto_widgets.dart';
import 'package:vipto_seller/core/services/cloudinary_service.dart';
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

  // Captured photos state (supports multiple photos)
  final List<XFile> _capturedImages = [];
  int _selectedPreviewIndex = 0;
  bool _showingPreview = false;
  bool _isUploading = false;

  final ImagePicker _imagePicker = ImagePicker();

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
      _setupCameraController(_availableCameras[_selectedCameraIndex]);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  /// Initializes the in-app camera (WhatsApp / ChatGPT style)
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
      debugPrint('In-app camera init error: $e');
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
      debugPrint('Camera controller init error: $e');
      if (mounted) {
        setState(() {
          _isCameraInitialized = false;
          _isCameraInitializing = false;
          _cameraErrorMessage = 'Camera permission or device error: $e';
        });
      }
    }
  }

  /// Flip front/back lens
  Future<void> _toggleCameraLens() async {
    if (_availableCameras.length < 2) return;
    HapticFeedback.lightImpact();

    setState(() => _isCameraInitialized = false);
    _selectedCameraIndex =
        (_selectedCameraIndex + 1) % _availableCameras.length;
    await _setupCameraController(_availableCameras[_selectedCameraIndex]);
  }

  /// Toggle flash mode (off -> auto -> always)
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

  /// Snap photo in-app (Point & Shoot)
  Future<void> _takePicture() async {
    final controller = _cameraController;
    if (controller == null ||
        !_isCameraInitialized ||
        controller.value.isTakingPicture) {
      return;
    }

    try {
      HapticFeedback.mediumImpact();
      final xFile = await controller.takePicture();

      if (mounted) {
        setState(() {
          _capturedImages.add(xFile);
          _selectedPreviewIndex = _capturedImages.length - 1;
          _showingPreview = true;
        });
      }
    } catch (e) {
      debugPrint('Take picture error: $e');
      if (mounted) {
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
            _selectedPreviewIndex = _capturedImages.length - 1;
            _showingPreview = true;
          }
        });
      }
    } catch (e) {
      debugPrint('Gallery picker error: $e');
    }
  }

  /// Retake current image (discards current photo and re-opens live camera)
  void _retakeCurrent() {
    HapticFeedback.lightImpact();
    setState(() {
      if (_capturedImages.isNotEmpty) {
        _capturedImages.removeAt(_selectedPreviewIndex);
      }
      if (_capturedImages.isEmpty) {
        _showingPreview = false;
        _selectedPreviewIndex = 0;
      } else {
        _selectedPreviewIndex =
            _selectedPreviewIndex.clamp(0, _capturedImages.length - 1);
      }
    });

    if (_capturedImages.isEmpty) {
      // Reopen live camera view
      setState(() => _showingPreview = false);
    }
  }

  /// Switch to live camera feed to add another photo
  void _addAnotherPhoto() {
    HapticFeedback.lightImpact();
    if (_capturedImages.length >= 10) {
      ViptoSnackbar.show(
        context,
        message: 'Maximum 10 photos per product reached',
      );
      return;
    }
    setState(() {
      _showingPreview = false;
    });
  }

  /// Confirms photos, uploads all to Cloudinary, and moves to details
  Future<void> _confirmAndUpload() async {
    if (_capturedImages.isEmpty || _isUploading) return;

    setState(() => _isUploading = true);

    try {
      final shopId = widget.phone;

      // Upload all captured photos to Cloudinary in parallel
      final uploadFutures = _capturedImages.map(
        (img) => CloudinaryService.uploadImage(File(img.path)),
      );
      final imageUrls = await Future.wait(uploadFutures).timeout(
        const Duration(seconds: 12),
      );

      if (!mounted) return;

      setState(() => _isUploading = false);

      // Smooth transition to ProductDetailsScreen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailsScreen(
            shopId: shopId,
            imageUrl: imageUrls.isNotEmpty ? imageUrls.first : '',
            imageUrls: imageUrls,
            imageCount: imageUrls.length,
          ),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Product upload failed: $error\n$stackTrace');
      if (!mounted) return;

      setState(() => _isUploading = false);
      ViptoSnackbar.show(
        context,
        message: 'Upload failed. Please check your connection and try again.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showingPreview && _capturedImages.isNotEmpty) {
      return _buildReviewScreen();
    }

    return _buildLiveCameraScreen();
  }

  // ─────────────────────────────────────────────────────────
  // 1. LIVE IN-APP CAMERA SCREEN (WHATSAPP / CHATGPT STYLE)
  // ─────────────────────────────────────────────────────────
  Widget _buildLiveCameraScreen() {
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

            // Top Camera Controls (Flash, Close, Lens Toggle)
            SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: _buildLiveCameraTopBar(),
              ),
            ),

            // Viewfinder Corner Brackets & Guidance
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
                        bottom: 40,
                        left: 20,
                        child: _CornerBracket(corner: Corner.bottomLeft),
                      ),
                      Positioned(
                        bottom: 40,
                        right: 20,
                        child: _CornerBracket(corner: Corner.bottomRight),
                      ),
                    ],
                  ),
                ),
              ),

            // Bottom Shutter & Controls Dock
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: _buildLiveCameraBottomDock(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveCameraTopBar() {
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

          // Photos Counter Pill (if photos already taken)
          if (_capturedImages.isNotEmpty)
            GestureDetector(
              onTap: () => setState(() => _showingPreview = true),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A8A).withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.photo_library_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${_capturedImages.length} ready',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Colors.white70,
                      size: 10,
                    ),
                  ],
                ),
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

              // Flip camera lens (front / back)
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

  Widget _buildLiveCameraBottomDock() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Hint text
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              _capturedImages.isEmpty
                  ? 'Tap shutter to capture product'
                  : 'Tap shutter to add another angle (${_capturedImages.length}/10)',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontFamily: 'DM Sans',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Action row: [Gallery] [Shutter Button] [Review / Done]
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Gallery Button
              GestureDetector(
                onTap: _pickFromGallery,
                child: Container(
                  width: 50,
                  height: 50,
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
                    size: 24,
                  ),
                ),
              ),

              // Shutter Click Button (WhatsApp Style)
              GestureDetector(
                onTap: _takePicture,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),

              // Review / Next Button (if photos already captured)
              if (_capturedImages.isNotEmpty)
                GestureDetector(
                  onTap: () => setState(() => _showingPreview = true),
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E3A8A),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1E3A8A).withValues(alpha: 0.5),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.file(
                            File(_capturedImages.last.path),
                            fit: BoxFit.cover,
                            width: 50,
                            height: 50,
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: Colors.black.withValues(alpha: 0.35),
                          ),
                          child: Center(
                            child: Text(
                              '${_capturedImages.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: 'DM Mono',
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                const SizedBox(width: 50, height: 50),
            ],
          ),
        ],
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
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontFamily: 'Nunito',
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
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

  // ─────────────────────────────────────────────────────────
  // 2. INSTANT REVIEW & MULTI-PHOTO PREVIEW SCREEN
  // ─────────────────────────────────────────────────────────
  Widget _buildReviewScreen() {
    final currentImage = _capturedImages[_selectedPreviewIndex];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF090D16),
        body: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  // Review Top Bar
                  _buildReviewTopBar(),

                  // Distraction-free Interactive Photo Preview
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF131B2E),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.12),
                              width: 1.5,
                            ),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              InteractiveViewer(
                                maxScale: 3.5,
                                child: Image.file(
                                  File(currentImage.path),
                                  fit: BoxFit.contain,
                                  width: double.infinity,
                                  height: double.infinity,
                                ),
                              ),

                              // Viewfinder Corner Brackets
                              const Positioned(
                                top: 16,
                                left: 16,
                                child: _CornerBracket(corner: Corner.topLeft),
                              ),
                              const Positioned(
                                top: 16,
                                right: 16,
                                child: _CornerBracket(corner: Corner.topRight),
                              ),
                              const Positioned(
                                bottom: 16,
                                left: 16,
                                child: _CornerBracket(corner: Corner.bottomLeft),
                              ),
                              const Positioned(
                                bottom: 16,
                                right: 16,
                                child:
                                    _CornerBracket(corner: Corner.bottomRight),
                              ),

                              // Photo Index & Status Badge
                              Positioned(
                                top: 14,
                                left: 0,
                                right: 0,
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.black.withValues(alpha: 0.55),
                                      borderRadius: BorderRadius.circular(100),
                                      border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.15),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.check_circle_rounded,
                                          color: Color(0xFF22C55E),
                                          size: 14,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Photo ${_selectedPreviewIndex + 1} of ${_capturedImages.length}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontFamily: 'Nunito',
                                            fontWeight: FontWeight.w700,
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
                      ),
                    ),
                  ),

                  // Horizontal Thumbnails Strip (Multiple Photos)
                  _buildThumbnailStrip(),

                  // Bottom Action Dock ("Retake", "+ Add Photo", "Use Photos")
                  _buildReviewBottomBar(),
                ],
              ),
            ),

            // In-flight Cloudinary Upload Overlay
            if (_isUploading) _buildUploadProgressOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Discard / Back Button
          _glassIconButton(
            icon: Icons.close_rounded,
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Product Photos',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  '${_capturedImages.length} ${_capturedImages.length == 1 ? 'photo' : 'photos'} ready to list',
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                    fontFamily: 'DM Sans',
                  ),
                ),
              ],
            ),
          ),
          // Gallery shortcut
          GestureDetector(
            onTap: _pickFromGallery,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.15),
                  width: 1,
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.photo_library_outlined,
                    color: Colors.white70,
                    size: 16,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Gallery',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Multi-photo thumbnail carousel bar
  Widget _buildThumbnailStrip() {
    return Container(
      height: 72,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: _capturedImages.length + (_capturedImages.length < 10 ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          // Add Photo button card at the end
          if (index == _capturedImages.length) {
            return GestureDetector(
              onTap: _addAnotherPhoto,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25),
                    style: BorderStyle.solid,
                    width: 1.5,
                  ),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Add',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final isSelected = index == _selectedPreviewIndex;
          final img = _capturedImages[index];

          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedPreviewIndex = index);
            },
            child: Stack(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF38BDF8)
                          : Colors.white.withValues(alpha: 0.2),
                      width: isSelected ? 2.5 : 1.0,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      File(img.path),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                // Delete individual thumbnail button
                Positioned(
                  top: -2,
                  right: -2,
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() {
                        _capturedImages.removeAt(index);
                        if (_capturedImages.isEmpty) {
                          _showingPreview = false;
                          _selectedPreviewIndex = 0;
                        } else {
                          _selectedPreviewIndex = _selectedPreviewIndex.clamp(
                            0,
                            _capturedImages.length - 1,
                          );
                        }
                      });
                    },
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildReviewBottomBar() {
    final count = _capturedImages.length;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Retake current shot
              Expanded(
                flex: 4,
                child: _ActionButton(
                  label: 'Retake',
                  icon: Icons.replay_rounded,
                  isPrimary: false,
                  onTap: _retakeCurrent,
                ),
              ),
              const SizedBox(width: 10),

              // Add another photo button
              if (count < 10) ...[
                Expanded(
                  flex: 4,
                  child: _ActionButton(
                    label: '+ Add Photo',
                    icon: Icons.camera_alt_outlined,
                    isPrimary: false,
                    onTap: _addAnotherPhoto,
                  ),
                ),
                const SizedBox(width: 10),
              ],

              // Use Photos / Continue
              Expanded(
                flex: 5,
                child: _ActionButton(
                  label: count == 1 ? 'Use Photo' : 'Use ($count) Photos',
                  icon: Icons.arrow_forward_rounded,
                  isPrimary: true,
                  onTap: _confirmAndUpload,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────
  // 3. STREAMLINED UPLOAD OVERLAY
  // ─────────────────────────────────────────────────────────
  Widget _buildUploadProgressOverlay() {
    final count = _capturedImages.length;

    return Container(
      color: Colors.black.withValues(alpha: 0.78),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A8A).withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: const CircularProgressIndicator(
                  color: Color(0xFF38BDF8),
                  strokeWidth: 3.5,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                count == 1
                    ? 'Uploading Product Photo...'
                    : 'Uploading $count Product Photos...',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Optimizing & securing images for buyers',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                  fontFamily: 'DM Sans',
                ),
              ),
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: const LinearProgressIndicator(
                  backgroundColor: Color(0xFF334155),
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF38BDF8)),
                  minHeight: 4,
                ),
              ),
            ],
          ),
        ),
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
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.4),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// ACTION BUTTON COMPONENT
// ─────────────────────────────────────────────────────────
class _ActionButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      lowerBound: 0.95,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPrimary = widget.isPrimary;

    return GestureDetector(
      onTapDown: (_) => _ctrl.reverse(),
      onTapUp: (_) {
        _ctrl.forward();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.forward(),
      child: ScaleTransition(
        scale: _ctrl,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: isPrimary
                ? const Color(0xFF1E3A8A)
                : Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: isPrimary
                ? null
                : Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 1.5,
                  ),
            boxShadow: isPrimary
                ? [
                    BoxShadow(
                      color: const Color(0xFF1E3A8A).withValues(alpha: 0.45),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: Colors.white, size: 17),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// VIEWFINDER CORNER BRACKETS
// ─────────────────────────────────────────────────────────
enum Corner { topLeft, topRight, bottomLeft, bottomRight }

class _CornerBracket extends StatelessWidget {
  final Corner corner;

  const _CornerBracket({required this.corner});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(22, 22),
      painter: _CornerPainter(corner: corner),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Corner corner;

  _CornerPainter({required this.corner});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final h = size.height;

    switch (corner) {
      case Corner.topLeft:
        canvas.drawLine(Offset(0, h), const Offset(0, 0), paint);
        canvas.drawLine(const Offset(0, 0), Offset(w, 0), paint);
        break;
      case Corner.topRight:
        canvas.drawLine(Offset(0, 0), Offset(w, 0), paint);
        canvas.drawLine(Offset(w, 0), Offset(w, h), paint);
        break;
      case Corner.bottomLeft:
        canvas.drawLine(Offset(0, 0), Offset(0, h), paint);
        canvas.drawLine(Offset(0, h), Offset(w, h), paint);
        break;
      case Corner.bottomRight:
        canvas.drawLine(Offset(w, 0), Offset(w, h), paint);
        canvas.drawLine(Offset(0, h), Offset(w, h), paint);
        break;
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:vipto_seller/core/widgets/vipto_widgets.dart';
import 'package:vipto_seller/core/services/cloudinary_service.dart';
import 'package:vipto_seller/features/upload/presentation/screens/product_details_screen.dart';

class UploadProductScreen extends StatefulWidget {
  final String phone;

  const UploadProductScreen({
    super.key,
    required this.phone,
  });

  @override
  State<UploadProductScreen> createState() => _UploadProductScreenState();
}

enum UploadState { idle, uploading, failed, retrying }

class _UploadProductScreenState extends State<UploadProductScreen>
    with TickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();
  final List<XFile> _images = [];

  UploadState _uploadState = UploadState.idle;
  VoidCallback? _lastUploadAction;

  late AnimationController _headerCtrl;
  late Animation<double> _headerFade;

  @override
  void initState() {
    super.initState();
    _headerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
    _headerFade =
        CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickCamera() async {
    final img = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );
    if (img != null && _images.length < 10) {
      HapticFeedback.lightImpact();
      setState(() => _images.add(img));
    }
  }

  Future<void> _pickGallery() async {
    final imgs = await _picker.pickMultiImage(imageQuality: 80);
    if (imgs.isNotEmpty) {
      HapticFeedback.lightImpact();
      setState(() {
        if (_images.length + imgs.length <= 10) {
          _images.addAll(imgs);
        } else {
          _images.addAll(imgs.take(10 - _images.length));
        }
      });
    }
  }

  void _remove(int index) {
    HapticFeedback.lightImpact();
    setState(() => _images.removeAt(index));
  }

  Future<void> _uploadDirect() async {
    if (_images.isEmpty) return;

    if (_uploadState == UploadState.uploading || _uploadState == UploadState.retrying) return;

    _lastUploadAction = _uploadDirect;

    setState(() {
      _uploadState = _uploadState == UploadState.failed
          ? UploadState.retrying
          : UploadState.uploading;
    });

    try {
      final shopId = widget.phone;
      final uploadFutures = _images.map(
        (img) => CloudinaryService.uploadImage(File(img.path)),
      );
      final imageUrls = await Future.wait(uploadFutures).timeout(
        const Duration(seconds: 12),
      );

      await FirebaseFirestore.instance.collection('products').add({
        "shopId": shopId,
        "imageUrl": imageUrls.isNotEmpty ? imageUrls.first : "",
        "imageUrls": imageUrls,
        "name": "",
        "category": "",
        "price": "",
        "imageCount": imageUrls.length.toString(),
        "createdAt": DateTime.now().toIso8601String(),
      });

      if (!mounted) return;

      setState(() {
        _uploadState = UploadState.idle;
        _images.clear();
      });

      Navigator.popUntil(context, (route) => route.isFirst);

      ViptoSnackbar.show(
        context,
        message: 'Product uploaded! Tap on it anytime to add details.',
        isSuccess: true,
      );
    } catch (error, stackTrace) {
      debugPrint('Product upload failed: $error\n$stackTrace');
      if (!mounted) return;
      
      setState(() => _uploadState = UploadState.failed);
    }
  }

  Future<void> _uploadWithDetails() async {
    if (_images.isEmpty) return;

    if (_uploadState == UploadState.uploading || _uploadState == UploadState.retrying) return;

    _lastUploadAction = _uploadWithDetails;

    setState(() {
      _uploadState = _uploadState == UploadState.failed
          ? UploadState.retrying
          : UploadState.uploading;
    });

    try {
      final shopId = widget.phone;
      final uploadFutures = _images.map(
        (img) => CloudinaryService.uploadImage(File(img.path)),
      );
      final imageUrls = await Future.wait(uploadFutures).timeout(
        const Duration(seconds: 12),
      );

      if (!mounted) return;

      setState(() {
        _uploadState = UploadState.idle;
        _images.clear();
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailsScreen(
            shopId: shopId,
            imageUrl: imageUrls.isNotEmpty ? imageUrls.first : "",
            imageUrls: imageUrls,
            imageCount: imageUrls.length,
          ),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Product upload failed: $error\n$stackTrace');
      if (!mounted) return;
      
      setState(() => _uploadState = UploadState.failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: Column(
        children: [
          // ─── TOP BAR ───
          _UploadTopBar(),

          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 16),

                  // ─── CAMERA ZONE ───
                  FadeTransition(
                    opacity: _headerFade,
                    child: _CameraZone(
                      hasImages: _images.isNotEmpty,
                      firstImage:
                          _images.isNotEmpty ? _images[0] : null,
                    ),
                  ),

                  const SizedBox(height: 14),

                  // ─── PICK BUTTONS ───
                  _PickButtons(
                    onCamera: _pickCamera,
                    onGallery: _pickGallery,
                  ),

                  const SizedBox(height: 16),

                  // ─── COUNT INDICATOR ───
                  _ImageCountBar(count: _images.length),

                  const SizedBox(height: 12),

                  // ─── IMAGE GRID ───
                  if (_images.isNotEmpty)
                    _ImageGrid(
                      images: _images,
                      onRemove: _remove,
                    ),

                  // ─── EMPTY HINT ───
                  if (_images.isEmpty)
                    _EmptyImageHint(),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // ─── UPLOAD ACTION BAR OR ERROR STATE ───
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: (_uploadState == UploadState.failed ||
                    _uploadState == UploadState.retrying)
                ? _UploadErrorArea(
                    key: const ValueKey('error'),
                    isRetrying: _uploadState == UploadState.retrying,
                    onRetry: _lastUploadAction ?? _uploadDirect,
                  )
                : _UploadActionBar(
                    key: const ValueKey('action_bar'),
                    uploading: _uploadState == UploadState.uploading,
                    enabled: _images.isNotEmpty,
                    count: _images.length,
                    onDirectUpload: _uploadDirect,
                    onAddDetails: _uploadWithDetails,
                  ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// TOP BAR
// ─────────────────────────────────────────────
class _UploadTopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E3A8A), Color(0xFF1A3380)],
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x451E3A8A),
            blurRadius: 16,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const Text(
                  'Upload Product',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// CAMERA ZONE
// ─────────────────────────────────────────────
class _CameraZone extends StatelessWidget {
  final bool hasImages;
  final XFile? firstImage;

  const _CameraZone({required this.hasImages, this.firstImage});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 200,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x30000000),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            // Background image if available
            if (hasImages && firstImage != null)
              Positioned.fill(
                child: Image.file(
                  File(firstImage!.path),
                  fit: BoxFit.cover,
                ),
              ),

            // Dark overlay on image
            if (hasImages)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.35),
                ),
              ),

            // Corner viewfinder brackets
            Positioned(
              top: 14,
              left: 14,
              child: _CornerBracket(corner: Corner.topLeft),
            ),
            Positioned(
              top: 14,
              right: 14,
              child: _CornerBracket(corner: Corner.topRight),
            ),
            Positioned(
              bottom: 14,
              left: 14,
              child: _CornerBracket(corner: Corner.bottomLeft),
            ),
            Positioned(
              bottom: 14,
              right: 14,
              child: _CornerBracket(corner: Corner.bottomRight),
            ),

            // Center content
            if (!hasImages)
              const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add_a_photo_rounded,
                      color: Color(0xFF334155),
                      size: 36,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Add product photos',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Camera or Gallery',
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 12,
                        fontFamily: 'DM Sans',
                      ),
                    ),
                  ],
                ),
              ),

            if (hasImages)
              const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Looking good!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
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
      size: const Size(20, 20),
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
      ..color = Colors.white.withValues(alpha: 0.6)
      ..strokeWidth = 1.5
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

// ─────────────────────────────────────────────
// PICK BUTTONS
// ─────────────────────────────────────────────
class _PickButtons extends StatelessWidget {
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  const _PickButtons({required this.onCamera, required this.onGallery});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _PickButton(
              icon: Icons.camera_alt_rounded,
              label: 'Camera',
              onTap: onCamera,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _PickButton(
              icon: Icons.photo_library_rounded,
              label: 'Gallery',
              onTap: onGallery,
            ),
          ),
        ],
      ),
    );
  }
}

class _PickButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PickButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  State<_PickButton> createState() => _PickButtonState();
}

class _PickButtonState extends State<_PickButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      lowerBound: 0.96,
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
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x08000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, size: 18, color: const Color(0xFF1E3A8A)),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 14,
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// IMAGE COUNT BAR
// ─────────────────────────────────────────────
class _ImageCountBar extends StatelessWidget {
  final int count;

  const _ImageCountBar({required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            'Images: ',
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 13,
              fontFamily: 'DM Sans',
            ),
          ),
          Text(
            '$count',
            style: TextStyle(
              color: count > 0
                  ? const Color(0xFF1E3A8A)
                  : const Color(0xFF94A3B8),
              fontSize: 13,
              fontFamily: 'DM Mono',
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '/10',
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 13,
              fontFamily: 'DM Mono',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: count / 10,
                backgroundColor: const Color(0xFFE2E8F0),
                valueColor: AlwaysStoppedAnimation<Color>(
                  count > 7
                      ? const Color(0xFFF59E0B)
                      : const Color(0xFF1E3A8A),
                ),
                minHeight: 4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// IMAGE GRID
// ─────────────────────────────────────────────
class _ImageGrid extends StatelessWidget {
  final List<XFile> images;
  final void Function(int) onRemove;

  const _ImageGrid({required this.images, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        itemCount: images.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemBuilder: (context, i) => _GridImageTile(
          image: images[i],
          onRemove: () => onRemove(i),
          index: i,
        ),
      ),
    );
  }
}

class _GridImageTile extends StatefulWidget {
  final XFile image;
  final VoidCallback onRemove;
  final int index;

  const _GridImageTile({
    required this.image,
    required this.onRemove,
    required this.index,
  });

  @override
  State<_GridImageTile> createState() => _GridImageTileState();
}

class _GridImageTileState extends State<_GridImageTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(
              File(widget.image.path),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),

          // Index badge (bottom left)
          Positioned(
            bottom: 5,
            left: 5,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF1E3A8A).withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                '${widget.index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontFamily: 'DM Mono',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          // Remove button
          Positioned(
            top: 5,
            right: 5,
            child: GestureDetector(
              onTap: widget.onRemove,
              child: Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x40000000),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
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
      ),
    );
  }
}

// ─────────────────────────────────────────────
// UPLOAD ERROR STATE
// ─────────────────────────────────────────────
class _UploadErrorArea extends StatefulWidget {
  final bool isRetrying;
  final VoidCallback onRetry;

  const _UploadErrorArea({super.key, required this.isRetrying, required this.onRetry});

  @override
  State<_UploadErrorArea> createState() => _UploadErrorAreaState();
}

class _UploadErrorAreaState extends State<_UploadErrorArea>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<Offset> _slide;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _slide = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Container(
          color: const Color(0xFFF4F6FB),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFCA5A5).withValues(alpha: 0.5)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.error_outline_rounded, color: Color(0xFFEF4444)),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Upload Failed',
                          style: TextStyle(
                            color: Color(0xFF991B1B),
                            fontSize: 16,
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "We couldn't upload your product. Please check your internet connection and try again.",
                    style: TextStyle(
                      color: Color(0xFF991B1B),
                      fontSize: 14,
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _RetryButton(
                    isRetrying: widget.isRetrying,
                    onTap: widget.onRetry,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RetryButton extends StatefulWidget {
  final bool isRetrying;
  final VoidCallback onTap;

  const _RetryButton({required this.isRetrying, required this.onTap});

  @override
  State<_RetryButton> createState() => _RetryButtonState();
}

class _RetryButtonState extends State<_RetryButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      lowerBound: 0.97,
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
    return GestureDetector(
      onTapDown: widget.isRetrying ? null : (_) => _ctrl.reverse(),
      onTapUp: widget.isRetrying
          ? null
          : (_) {
              _ctrl.forward();
              widget.onTap();
            },
      onTapCancel: widget.isRetrying ? null : () => _ctrl.forward(),
      child: ScaleTransition(
        scale: _ctrl,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 48,
          decoration: BoxDecoration(
            color: widget.isRetrying ? const Color(0xFFF87171) : const Color(0xFFEF4444),
            borderRadius: BorderRadius.circular(12),
            boxShadow: widget.isRetrying
                ? []
                : const [
                    BoxShadow(
                      color: Color(0x33EF4444),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
          ),
          child: Center(
            child: widget.isRetrying
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Retrying...',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.refresh_rounded, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Retry Upload',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// EMPTY HINT
// ─────────────────────────────────────────────
class _EmptyImageHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
        ),
      ),
      child: const Row(
        children: [
          Text('💡', style: TextStyle(fontSize: 16)),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Multiple angles = more buyer interest',
              style: TextStyle(
                color: Color(0xFF78350F),
                fontSize: 12,
                fontFamily: 'DM Sans',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// UPLOAD ACTION BAR
// ─────────────────────────────────────────────
class _UploadActionBar extends StatefulWidget {
  final bool uploading;
  final bool enabled;
  final int count;
  final VoidCallback onDirectUpload;
  final VoidCallback onAddDetails;

  const _UploadActionBar({
    super.key,
    required this.uploading,
    required this.enabled,
    required this.count,
    required this.onDirectUpload,
    required this.onAddDetails,
  });

  @override
  State<_UploadActionBar> createState() => _UploadActionBarState();
}

class _UploadActionBarState extends State<_UploadActionBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      lowerBound: 0.97,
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
    final isDisabled = !widget.enabled || widget.uploading;

    return Container(
      color: const Color(0xFFF4F6FB),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Optional "Add details first" button (only when photos are selected)
          if (widget.enabled && !widget.uploading)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: widget.onAddDetails,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF1E3A8A).withOpacity(0.25),
                      width: 1,
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.edit_note_rounded,
                        color: Color(0xFF1E3A8A),
                        size: 18,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Add Details First (Optional)',
                        style: TextStyle(
                          color: Color(0xFF1E3A8A),
                          fontSize: 13,
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Primary Direct Upload Button
          GestureDetector(
            onTapDown: isDisabled
                ? null
                : (_) {
                    HapticFeedback.lightImpact();
                    _ctrl.reverse();
                  },
            onTapUp: isDisabled
                ? null
                : (_) {
                    _ctrl.forward();
                    widget.onDirectUpload();
                  },
            onTapCancel: isDisabled ? null : () => _ctrl.forward(),
            child: ScaleTransition(
              scale: _ctrl,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 52,
                decoration: BoxDecoration(
                  color: isDisabled
                      ? const Color(0xFFCBD5E1)
                      : const Color(0xFF1E3A8A),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: isDisabled
                      ? []
                      : const [
                          BoxShadow(
                            color: Color(0x4D1E3A8A),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                          BoxShadow(
                            color: Color(0x261E3A8A),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                ),
                child: Center(
                  child: widget.uploading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (widget.enabled)
                              const Padding(
                                padding: EdgeInsets.only(right: 8),
                                child: Icon(
                                  Icons.cloud_upload_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            Text(
                              widget.enabled
                                  ? 'Upload Product'
                                  : 'Add photos to upload',
                              style: TextStyle(
                                color: isDisabled
                                    ? const Color(0xFF94A3B8)
                                    : Colors.white,
                                fontSize: 16,
                                fontFamily: 'Nunito',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

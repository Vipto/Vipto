import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/core/widgets/vipto_widgets.dart';
import 'package:vipto_seller/core/services/cloudinary_service.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String shopId;
  final String imageUrl;
  final List<String> imageUrls;
  final int imageCount;
  final String? docId;
  final String? initialName;
  final String? initialPrice;
  final String? initialCategory;
  final String? initialDescription;
  final int? initialQuantity;

  const ProductDetailsScreen({
    super.key,
    required this.shopId,
    required this.imageUrl,
    this.imageUrls = const [],
    this.imageCount = 1,
    this.docId,
    this.initialName,
    this.initialPrice,
    this.initialCategory,
    this.initialDescription,
    this.initialQuantity,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen>
    with SingleTickerProviderStateMixin {
  late List<String> _imageUrls;
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _quantityController;
  late final TextEditingController _categoryController;
  late final TextEditingController _descriptionController;

  String? _selectedCategory;
  bool _isSaving = false;
  bool _isUploadingPhoto = false;

  late AnimationController _buttonCtrl;

  bool get _isEditMode => widget.docId != null && widget.docId!.isNotEmpty;

  final List<String> _suggestedCategories = [
    'Electronics',
    'TV',
    'Phone',
    'Laptop',
    'Audio',
    'AC',
    'Fan',
    'Clothing',
    'Footwear',
    'Grocery',
    'Furniture',
    'Others',
  ];

  @override
  void initState() {
    super.initState();
    _imageUrls = List<String>.from(widget.imageUrls.isNotEmpty
        ? widget.imageUrls
        : (widget.imageUrl.isNotEmpty ? [widget.imageUrl] : []));
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _priceController = TextEditingController(text: widget.initialPrice ?? '');
    final initialQty = widget.initialQuantity ?? 1;
    _quantityController = TextEditingController(
      text: initialQty > 0 ? initialQty.toString() : '1',
    );
    _categoryController =
        TextEditingController(text: widget.initialCategory ?? '');
    _descriptionController =
        TextEditingController(text: widget.initialDescription ?? '');
    _selectedCategory = (widget.initialCategory != null &&
            widget.initialCategory!.isNotEmpty &&
            _suggestedCategories.contains(widget.initialCategory))
        ? widget.initialCategory
        : null;

    _buttonCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      lowerBound: 0.97,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _buttonCtrl.dispose();
    super.dispose();
  }

  void _selectCategory(String cat) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedCategory == cat) {
        _selectedCategory = null;
        _categoryController.clear();
      } else {
        _selectedCategory = cat;
        _categoryController.text = cat;
      }
    });
  }

  Future<void> _pickAndAddPhoto(ImageSource source) async {
    final picker = ImagePicker();
    try {
      if (source == ImageSource.gallery) {
        final picked = await picker.pickMultiImage(imageQuality: 85);
        if (picked.isEmpty) return;
        setState(() => _isUploadingPhoto = true);
        final uploadFutures = picked.map(
          (img) => CloudinaryService.uploadImage(File(img.path)),
        );
        final urls = await Future.wait(uploadFutures);
        if (mounted) {
          setState(() {
            _imageUrls.addAll(urls.where((u) => u.isNotEmpty));
            _isUploadingPhoto = false;
          });
          ViptoSnackbar.show(
            context,
            message: '${urls.length} photo(s) added successfully!',
            isSuccess: true,
          );
        }
      } else {
        final picked =
            await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
        if (picked == null) return;
        setState(() => _isUploadingPhoto = true);
        final url = await CloudinaryService.uploadImage(File(picked.path));
        if (mounted) {
          setState(() {
            if (url.isNotEmpty) _imageUrls.add(url);
            _isUploadingPhoto = false;
          });
          ViptoSnackbar.show(
            context,
            message: 'Photo added successfully!',
            isSuccess: true,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploadingPhoto = false);
        ViptoSnackbar.show(
          context,
          message: 'Failed to upload photo: $e',
          isError: true,
        );
      }
    }
  }

  void _showAddPhotoModal() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Add Product Photos',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add more angles or details to attract buyers',
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: 13,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E7FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: Color(0xFF2A4FD6),
                  size: 22,
                ),
              ),
              title: const Text(
                'Take Photo with Camera',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: Color(0xFF0F172A),
                ),
              ),
              subtitle: const Text(
                'Snap a quick shot of the item',
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 12,
                  color: Color(0xFF64748B),
                ),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndAddPhoto(ImageSource.camera);
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E7FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.photo_library_rounded,
                  color: Color(0xFF2A4FD6),
                  size: 22,
                ),
              ),
              title: const Text(
                'Choose from Gallery',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: Color(0xFF0F172A),
                ),
              ),
              subtitle: const Text(
                'Select single or multiple photos',
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 12,
                  color: Color(0xFF64748B),
                ),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndAddPhoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProduct() async {
    final name = _nameController.text.trim();
    final price = _priceController.text.trim();
    final category = _categoryController.text.trim();
    final description = _descriptionController.text.trim();

    // Price is optional, but if entered, it must be valid
    if (price.isNotEmpty) {
      final parsedPrice = num.tryParse(price);
      if (parsedPrice == null || parsedPrice < 0) {
        ViptoSnackbar.show(
          context,
          message: 'Please enter a valid price',
          isError: true,
        );
        return;
      }
    }

    // Quantity defaults to 1 if user enters nothing or invalid number
    final rawQty = int.tryParse(_quantityController.text.trim());
    final int quantity = (rawQty != null && rawQty > 0) ? rawQty : 1;
    final bool inStock = quantity > 0;
    final String stockStatus = quantity <= 3 ? 'low' : 'in_stock';

    setState(() => _isSaving = true);

    try {
      if (_isEditMode) {
        await FirebaseFirestore.instance
            .collection('products')
            .doc(widget.docId)
            .update({
          "name": name,
          "category": category,
          "price": price,
          "description": description,
          "quantity": quantity,
          "qty": quantity,
          "inStock": inStock,
          "stockStatus": stockStatus,
          "isAiEnhancing": false,
          "status": "active",
          if (_imageUrls.isNotEmpty) ...{
            "imageUrl": _imageUrls.first,
            "imageUrls": _imageUrls,
            "imageCount": _imageUrls.length.toString(),
          },
          "updatedAt": DateTime.now().toIso8601String(),
        });

        if (!mounted) return;
        setState(() => _isSaving = false);
        Navigator.pop(context);

        ViptoSnackbar.show(
          context,
          message: 'Product details updated successfully!',
          isSuccess: true,
        );
      } else {
        final primaryUrl =
            _imageUrls.isNotEmpty ? _imageUrls.first : widget.imageUrl;
        final count =
            _imageUrls.isNotEmpty ? _imageUrls.length : widget.imageCount;

        await FirebaseFirestore.instance.collection('products').add({
          "shopId": widget.shopId,
          "imageUrl": primaryUrl,
          "imageUrls": _imageUrls,
          "name": name,
          "category": category,
          "price": price,
          "description": description,
          "quantity": quantity,
          "qty": quantity,
          "inStock": inStock,
          "stockStatus": stockStatus,
          "isAiEnhancing": false,
          "status": "active",
          "imageCount": count.toString(),
          "createdAt": DateTime.now().toIso8601String(),
        });

        if (!mounted) return;
        setState(() => _isSaving = false);
        Navigator.popUntil(context, (route) => route.isFirst);

        ViptoSnackbar.show(
          context,
          message: name.isEmpty && price.isEmpty && category.isEmpty
              ? 'Product listed! Tap on it anytime to add details.'
              : 'Product listed successfully!',
          isSuccess: true,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ViptoSnackbar.show(
        context,
        message: 'Failed to save product: $e',
        isError: true,
      );
    }
  }

  Future<void> _confirmDelete() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Remove Product?',
          style: TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        content: const Text(
          'Are you sure you want to remove this product from your store? This action cannot be undone.',
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 14,
            color: Color(0xFF64748B),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'DM Sans',
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Remove',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    setState(() => _isSaving = true);

    try {
      if (widget.docId != null && widget.docId!.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection('products')
            .doc(widget.docId)
            .delete();
      }

      if (!mounted) return;
      setState(() => _isSaving = false);
      Navigator.pop(context);

      ViptoSnackbar.show(
        context,
        message: 'Product removed successfully',
        isSuccess: true,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ViptoSnackbar.show(
        context,
        message: 'Failed to remove product: $e',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: Column(
        children: [
          // ─── TOP BAR ───
          _DetailsTopBar(
            isEdit: _isEditMode,
            isSaving: _isSaving,
            onDelete: _isEditMode ? _confirmDelete : null,
          ),

          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─── IMAGE PREVIEW CARD ───
                  _ImagePreviewCard(
                    imageUrls: _imageUrls,
                    imageUrl: widget.imageUrl,
                    imageCount: _imageUrls.isNotEmpty
                        ? _imageUrls.length
                        : widget.imageCount,
                    onAddPhoto: _showAddPhotoModal,
                  ),

                  // ─── MULTI-PHOTO THUMBNAIL STRIP ───
                  if (_imageUrls.length > 1) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 56,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _imageUrls.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 8),
                        itemBuilder: (context, idx) {
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  _imageUrls[idx],
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                    width: 56,
                                    height: 56,
                                    color: const Color(0xFFCBD5E1),
                                    child: const Icon(Icons.broken_image, size: 18),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: -4,
                                right: -4,
                                child: GestureDetector(
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    if (_imageUrls.length > 1) {
                                      setState(() {
                                        _imageUrls.removeAt(idx);
                                      });
                                    } else {
                                      ViptoSnackbar.show(
                                        context,
                                        message: 'At least one photo is required.',
                                      );
                                    }
                                  },
                                  child: Container(
                                    width: 18,
                                    height: 18,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFEF4444),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close_rounded,
                                      color: Colors.white,
                                      size: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],

                  if (_isUploadingPhoto) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3A8A).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF1E3A8A),
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Uploading new photo...',
                            style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'DM Sans',
                              color: Color(0xFF1E3A8A),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // ─── PRODUCT NAME FIELD ───
                  _fieldLabel('PRODUCT NAME'),
                  const SizedBox(height: 8),
                  _inputContainer(
                    child: TextField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.vText,
                        fontFamily: 'DM Sans',
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'e.g. Samsung 55" 4K Smart TV',
                        hintStyle: TextStyle(
                          color: AppColors.vSub,
                          fontSize: 14,
                          fontFamily: 'DM Sans',
                        ),
                        prefixIcon: Icon(
                          Icons.shopping_bag_outlined,
                          color: AppColors.vBlue,
                          size: 20,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ─── PRICE FIELD ───
                  _fieldLabel('PRICE (₹)'),
                  const SizedBox(height: 8),
                  _inputContainer(
                    child: TextField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d+\.?\d{0,2}'),
                        ),
                      ],
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.vText,
                        fontFamily: 'DM Mono',
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'e.g. 24999',
                        hintStyle: TextStyle(
                          color: AppColors.vSub,
                          fontSize: 14,
                          fontFamily: 'DM Sans',
                          fontWeight: FontWeight.normal,
                        ),
                        prefixIcon: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Text(
                            '₹',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.vBlue,
                              fontFamily: 'DM Mono',
                            ),
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ─── QUANTITY SECTION ───
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _fieldLabel('STOCK QUANTITY'),
                      const Text(
                        'Default: 1 unit',
                        style: TextStyle(
                          fontSize: 11,
                          fontFamily: 'DM Sans',
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFCBD5E1),
                        width: 1.0,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x06000000),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        _qtyAdjustButton(
                          icon: Icons.remove,
                          tooltip: 'Decrease quantity',
                          onPressed: () {
                            final current =
                                int.tryParse(_quantityController.text.trim()) ??
                                    1;
                            if (current > 1) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _quantityController.text =
                                    (current - 1).toString();
                              });
                            }
                          },
                        ),
                        Expanded(
                          child: TextField(
                            controller: _quantityController,
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            style: const TextStyle(
                              fontSize: 18,
                              color: AppColors.vText,
                              fontFamily: 'DM Mono',
                              fontWeight: FontWeight.w700,
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: '1',
                              hintStyle: TextStyle(
                                color: AppColors.vSub,
                                fontSize: 16,
                                fontFamily: 'DM Mono',
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: (_) {
                              setState(() {});
                            },
                          ),
                        ),
                        _qtyAdjustButton(
                          icon: Icons.add,
                          tooltip: 'Increase quantity',
                          onPressed: () {
                            final current =
                                int.tryParse(_quantityController.text.trim()) ??
                                    1;
                            HapticFeedback.selectionClick();
                            setState(() {
                              _quantityController.text =
                                  (current + 1).toString();
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Preset pills for fast seller convenience
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [1, 2, 5, 10, 25, 50, 100].map((preset) {
                      final isSelected =
                          _quantityController.text.trim() == preset.toString();
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _quantityController.text = preset.toString();
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF1E3A8A)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF1E3A8A)
                                  : const Color(0xFFCBD5E1),
                              width: isSelected ? 1.2 : 0.8,
                            ),
                            boxShadow: isSelected
                                ? const [
                                    BoxShadow(
                                      color: Color(0x331E3A8A),
                                      blurRadius: 6,
                                      offset: Offset(0, 2),
                                    ),
                                  ]
                                : const [
                                    BoxShadow(
                                      color: Color(0x06000000),
                                      blurRadius: 4,
                                      offset: Offset(0, 1),
                                    ),
                                  ],
                          ),
                          child: Text(
                            '$preset',
                            style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'DM Mono',
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF334155),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // ─── CATEGORY FIELD ───
                  _fieldLabel('CATEGORY'),
                  const SizedBox(height: 8),
                  _inputContainer(
                    child: TextField(
                      controller: _categoryController,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (val) {
                        setState(() {
                          if (_suggestedCategories.contains(val.trim())) {
                            _selectedCategory = val.trim();
                          } else {
                            _selectedCategory = null;
                          }
                        });
                      },
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.vText,
                        fontFamily: 'DM Sans',
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Select or type a category',
                        hintStyle: TextStyle(
                          color: AppColors.vSub,
                          fontSize: 14,
                          fontFamily: 'DM Sans',
                        ),
                        prefixIcon: Icon(
                          Icons.category_outlined,
                          color: AppColors.vBlue,
                          size: 20,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ─── CATEGORY CHIPS ───
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _suggestedCategories.map((cat) {
                      final isSelected = _selectedCategory == cat;

                      return GestureDetector(
                        onTap: () => _selectCategory(cat),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF1E3A8A)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF1E3A8A)
                                  : const Color(0xFFCBD5E1),
                              width: isSelected ? 1.2 : 0.8,
                            ),
                            boxShadow: isSelected
                                ? const [
                                    BoxShadow(
                                      color: Color(0x331E3A8A),
                                      blurRadius: 6,
                                      offset: Offset(0, 2),
                                    ),
                                  ]
                                : const [
                                    BoxShadow(
                                      color: Color(0x06000000),
                                      blurRadius: 4,
                                      offset: Offset(0, 1),
                                    ),
                                  ],
                          ),
                          child: Text(
                            cat,
                            style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'DM Sans',
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF334155),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // ─── DESCRIPTION FIELD ───
                  _fieldLabel('DESCRIPTION (OPTIONAL)'),
                  const SizedBox(height: 8),
                  _inputContainer(
                    child: TextField(
                      controller: _descriptionController,
                      maxLines: 4,
                      minLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.vText,
                        fontFamily: 'DM Sans',
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'e.g. Brand new, includes warranty and box',
                        hintStyle: TextStyle(
                          color: AppColors.vSub,
                          fontSize: 14,
                          fontFamily: 'DM Sans',
                        ),
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(bottom: 36),
                          child: Icon(
                            Icons.description_outlined,
                            color: AppColors.vBlue,
                            size: 20,
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),

          // ─── SAVE BUTTON ───
          _SaveButton(
            isSaving: _isSaving,
            isEdit: _isEditMode,
            buttonCtrl: _buttonCtrl,
            onTap: _saveProduct,
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        fontFamily: 'DM Sans',
        color: Color(0xFF64748B),
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _inputContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFCBD5E1),
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _qtyAdjustButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            child: Icon(
              icon,
              color: const Color(0xFF1E293B),
              size: 18,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// TOP BAR
// ─────────────────────────────────────────────
class _DetailsTopBar extends StatelessWidget {
  final bool isEdit;
  final bool isSaving;
  final VoidCallback? onDelete;

  const _DetailsTopBar({
    required this.isEdit,
    required this.isSaving,
    this.onDelete,
  });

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
                Text(
                  isEdit ? 'Edit Product Details' : 'Product Details',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const Spacer(),
                if (isEdit && onDelete != null)
                  IconButton(
                    onPressed: isSaving ? null : onDelete,
                    tooltip: 'Remove Product',
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: Color(0xFFFCA5A5),
                      size: 22,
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
// IMAGE PREVIEW CARD (SWIPABLE CAROUSEL)
// ─────────────────────────────────────────────
class _ImagePreviewCard extends StatefulWidget {
  final List<String> imageUrls;
  final String imageUrl;
  final int imageCount;
  final VoidCallback? onAddPhoto;

  const _ImagePreviewCard({
    this.imageUrls = const [],
    required this.imageUrl,
    required this.imageCount,
    this.onAddPhoto,
  });

  @override
  State<_ImagePreviewCard> createState() => _ImagePreviewCardState();
}

class _ImagePreviewCardState extends State<_ImagePreviewCard> {
  late final PageController _pageController;
  int _currentIndex = 0;

  List<String> get _displayImages {
    if (widget.imageUrls.isNotEmpty) return widget.imageUrls;
    if (widget.imageUrl.isNotEmpty) return [widget.imageUrl];
    return [];
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = _displayImages;
    final total = images.isNotEmpty ? images.length : widget.imageCount;

    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            if (images.isEmpty)
              const Center(
                child: Icon(
                  Icons.image_not_supported_rounded,
                  size: 36,
                  color: Color(0xFF94A3B8),
                ),
              )
            else
              PageView.builder(
                controller: _pageController,
                itemCount: images.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                itemBuilder: (context, index) {
                  return Image.network(
                    images[index],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: const Color(0xFFE2E8F0),
                      child: const Center(
                        child: Icon(
                          Icons.image_not_supported_rounded,
                          size: 36,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                    loadingBuilder: (_, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        color: const Color(0xFF0F172A),
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white70,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),

            // Top Right "+ Add Photo" button
            if (widget.onAddPhoto != null)
              Positioned(
                top: 12,
                right: 12,
                child: GestureDetector(
                  onTap: widget.onAddPhoto,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                        width: 1,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_a_photo_rounded,
                          color: Colors.white,
                          size: 13,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Add Photo',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Bottom gradient overlay with count & status
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0xCC000000), Colors.transparent],
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3A8A).withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.photo_library_rounded,
                            color: Colors.white,
                            size: 12,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            images.length > 1
                                ? '${_currentIndex + 1} of ${images.length} photos'
                                : '$total photo${total > 1 ? 's' : ''}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontFamily: 'DM Mono',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (images.length > 1) ...[
                      const Spacer(),
                      // Page Dots
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          images.length,
                          (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 2.5),
                            width: _currentIndex == i ? 14 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: _currentIndex == i
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: Colors.white,
                            size: 12,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Uploaded',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontFamily: 'DM Sans',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SAVE BUTTON
// ─────────────────────────────────────────────
class _SaveButton extends StatelessWidget {
  final bool isSaving;
  final bool isEdit;
  final AnimationController buttonCtrl;
  final VoidCallback onTap;

  const _SaveButton({
    required this.isSaving,
    required this.isEdit,
    required this.buttonCtrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF4F6FB),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: GestureDetector(
        onTapDown: isSaving
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                buttonCtrl.reverse();
              },
        onTapUp: isSaving
            ? null
            : (_) {
                buttonCtrl.forward();
                onTap();
              },
        onTapCancel: isSaving ? null : () => buttonCtrl.forward(),
        child: ScaleTransition(
          scale: buttonCtrl,
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: isSaving
                  ? const Color(0xFFCBD5E1)
                  : const Color(0xFF1E3A8A),
              borderRadius: BorderRadius.circular(14),
              boxShadow: isSaving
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
              child: isSaving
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
                        Icon(
                          isEdit
                              ? Icons.check_circle_outline_rounded
                              : Icons.cloud_upload_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isEdit ? 'Save Changes' : 'Upload Product',
                          style: const TextStyle(
                            color: Colors.white,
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
    );
  }
}

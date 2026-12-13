import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';

import 'package:chatApp/market/Logic/cubit/listing/listing_cubit.dart';
import 'package:chatApp/market/Logic/cubit/listing/listing_state.dart';
import 'package:chatApp/market/data/models/markets/market_category_with_types.dart';
import 'package:chatApp/market/data/models/markets/market_type.dart';
import 'package:chatApp/market/data/repositories/listing_repository.dart';
import 'package:chatApp/market/data/repositories/market_categories_type_repository.dart';
import 'package:chatApp/market/data/web/admin/market/market_categories_web_type_service.dart';
import 'package:chatApp/market/data/web/listings/listing_web_service.dart';

class CreateListingScreen extends StatelessWidget {
  const CreateListingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ListingCubit(
        repository: ListingRepository(webService: ListingWebService()),
      ),
      child: const _CreateListingView(),
    );
  }
}

class _CreateListingView extends StatefulWidget {
  const _CreateListingView();

  @override
  State<_CreateListingView> createState() => _CreateListingViewState();
}

class _CreateListingViewState extends State<_CreateListingView> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _cityController = TextEditingController();
  final _districtController = TextEditingController();
  final _addressController = TextEditingController();

  final _picker = ImagePicker();
  final List<File> _images = [];

  List<MarketCategoryWithTypes> _categories = [];
  List<MarketType> _types = [];
  MarketCategoryWithTypes? _selectedCategory;
  MarketType? _selectedType;

  String _priceType = 'fixed';
  String _condition = 'used';

  double? _lat, _lng;
  bool _gettingLocation = false;
  bool _loadingCategories = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final repository = MarketCategoriesRepository(
        webService: MarketCategoriesWebService(),
      );
      final categories = await repository.getCategoriesWithTypes();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _loadingCategories = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingCategories = false);
      _showSnack('تعذر تحميل الفئات. حاول ثانية.', isError: true);
    }
  }

  Future<void> _pickImages() async {
    try {
      final picked = await _picker.pickMultiImage(
        imageQuality: 82,
        maxWidth: 1600,
      );
      if (picked.isEmpty) return;
      final remaining = 10 - _images.length;
      if (remaining <= 0) {
        _showSnack('الحد الأقصى هو 10 صور فقط', isError: true);
        return;
      }
      setState(() {
        _images.addAll(picked.take(remaining).map((e) => File(e.path)));
      });
    } catch (_) {
      _showSnack('تعذر اختيار الصور', isError: true);
    }
  }

  Future<void> _getCurrentLocation() async {
    if (_gettingLocation) return;
    setState(() => _gettingLocation = true);

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _showSnack('يرجى تفعيل خدمة الموقع (GPS)', isError: true);
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        _showSnack('تم رفض صلاحية تحديد الموقع', isError: true);
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
      });
      _showSnack('تم التقاط إحداثيات موقعك بنجاح');
    } catch (_) {
      _showSnack('فشل الحصول على الموقع الحالي', isError: true);
    } finally {
      if (mounted) setState(() => _gettingLocation = false);
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null || _selectedType == null) {
      _showSnack('يرجى اختيار الفئة والنوع', isError: true);
      return;
    }

    final price = double.tryParse(
      _priceController.text.trim().replaceAll(',', ''),
    );
    if (price != null && price < 0) {
      _showSnack('السعر لا يمكن أن يكون سالباً', isError: true);
      return;
    }

    context.read<ListingCubit>().createListing(
      categoryId: _selectedCategory!.id,
      typeId: _selectedType!.id,
      title: _titleController.text.trim(),
      description: _descController.text.trim().isEmpty
          ? null
          : _descController.text.trim(),
      price: price,
      priceType: _priceType,
      condition: _condition,
      city: _cityController.text.trim().isEmpty
          ? null
          : _cityController.text.trim(),
      district: _districtController.text.trim().isEmpty
          ? null
          : _districtController.text.trim(),
      address: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      lat: _lat,
      lng: _lng,
      images: List<File>.from(_images),
    );
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError ? Iconsax.warning_2 : Iconsax.tick_circle,
                color: isError ? Colors.white : const Color(0xFF0F172A),
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  msg,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: isError ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: isError ? const Color(0xFFE11D48) : Colors.white,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ListingCubit, ListingState>(
      listener: (context, state) {
        if (state is ListingCreated) {
          _showSnack('تم نشر الإعلان في الحراج بنجاح');
          Navigator.of(context).pop(state.listing);
        } else if (state is ListingCreateError) {
          _showSnack(state.message, isError: true);
        }
      },
      builder: (context, state) {
        final isCreating = state is ListingCreating;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: const Color(0xFF090D16),
            body: Stack(
              children: [
                _ambientBackgroundGradients(),
                SafeArea(
                  child: AbsorbPointer(
                    absorbing: isCreating,
                    child: Form(
                      key: _formKey,
                      child: CustomScrollView(
                        physics: const BouncingScrollPhysics(),
                        slivers: [
                          _buildGlassHeader(),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildImagesGlassCard(),
                                  const SizedBox(height: 16),
                                  _buildBasicInfoGlassCard(),
                                  const SizedBox(height: 16),
                                  _buildPricingAndConditionGlassCard(),
                                  const SizedBox(height: 16),
                                  _buildLocationGlassCard(),
                                  const SizedBox(height: 26),
                                  _buildSubmitButton(isCreating),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (isCreating) _buildLoadingOverlay(state),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================================
  // Header
  // ==========================================================

  Widget _buildGlassHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _glassIconButton(
              icon: Iconsax.arrow_right_3,
              onTap: () => Navigator.pop(context),
            ),
            const Column(
              children: [
                Text(
                  'إضافة إعلان جديد',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'انشر معروضاتك في سوق الحراج المفتوح',
                  style: TextStyle(
                    color: Color(0xFFE2E8F0),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.25)),
              ),
              child: const Icon(
                Iconsax.shop_add,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // 1. كرت وسائط الإعلان (الصور)
  // ==========================================================

  Widget _buildImagesGlassCard() {
    return _glassCard(
      title: 'معرض الصور',
      icon: Iconsax.gallery,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Text(
          '${_images.length}/10 صور',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      children: [
        if (_images.isEmpty)
          InkWell(
            onTap: _pickImages,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 130,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withOpacity(0.18),
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Iconsax.gallery_add,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'اضغط لتحديد صور السلعة أو المعدة',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'الصورة الأولى ستكون الغلاف الأساسي للإعلان',
                    style: TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 104,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _images.length < 10
                  ? _images.length + 1
                  : _images.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                if (index == _images.length) {
                  return InkWell(
                    onTap: _pickImages,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 96,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Iconsax.add, color: Colors.white, size: 24),
                          SizedBox(height: 4),
                          Text(
                            'إضافة',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final isMainCover = index == 0;

                return Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isMainCover
                              ? Colors.white
                              : Colors.white.withOpacity(0.18),
                          width: isMainCover ? 2 : 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.file(
                          _images[index],
                          width: 96,
                          height: 104,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    if (isMainCover)
                      Positioned(
                        bottom: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'الغلاف',
                            style: TextStyle(
                              color: Color(0xFF0F172A),
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 4,
                      left: 4,
                      child: InkWell(
                        onTap: () => setState(() => _images.removeAt(index)),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.black87,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Iconsax.close_circle,
                            color: Colors.white,
                            size: 15,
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
    );
  }

  // ==========================================================
  // 2. كرت بيانات الإعلان الأساسية
  // ==========================================================

  Widget _buildBasicInfoGlassCard() {
    return _glassCard(
      title: 'معلومات الإعلان',
      icon: Iconsax.document_text,
      children: [
        Row(
          children: [
            Expanded(
              child: _loadingCategories
                  ? _buildLoadingField('تحميل الفئات...')
                  : _buildDropdown<MarketCategoryWithTypes>(
                      hint: 'الفئة',
                      value: _selectedCategory,
                      items: _categories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(
                                c.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (cat) => setState(() {
                        _selectedCategory = cat;
                        _selectedType = null;
                        _types = cat?.types ?? [];
                      }),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildDropdown<MarketType>(
                hint: 'النوع',
                value: _selectedType,
                items: _types
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(t.name, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: _selectedCategory == null
                    ? null
                    : (t) => setState(() => _selectedType = t),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _buildTextField(
          controller: _titleController,
          hint: 'عنوان الإعلان (مثال: دريل بوش ألماني أصلي)',
          icon: Iconsax.edit,
          validator: (v) =>
              (v == null || v.trim().length < 3) ? 'أدخل عنواناً واضحاً' : null,
        ),
        const SizedBox(height: 14),
        _buildTextField(
          controller: _descController,
          hint: 'تفاصيل ومواصفات السلعة أو المعدة بدقة...',
          icon: Iconsax.note_2,
          maxLines: 3,
        ),
      ],
    );
  }

  // ==========================================================
  // 3. كرت السعر وحالة المنتج
  // ==========================================================

  Widget _buildPricingAndConditionGlassCard() {
    return _glassCard(
      title: 'السعر والحالة',
      icon: Iconsax.coin,
      children: [
        _buildTextField(
          controller: _priceController,
          hint: 'السعر التقديري (اختياري)',
          icon: Iconsax.money_3,
          keyboardType: TextInputType.number,
          suffixText: 'ريال',
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildSegmentedSelect(
                label: 'نوع السعر',
                values: const {'fixed': 'ثابت', 'negotiable': 'تفاوضي'},
                selected: _priceType,
                onSelect: (v) => setState(() => _priceType = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSegmentedSelect(
                label: 'حالة المنتج',
                values: const {'new': 'جديد', 'used': 'مستعمل'},
                selected: _condition,
                onSelect: (v) => setState(() => _condition = v),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================================
  // 4. كرت الموقع والمكان
  // ==========================================================

  Widget _buildLocationGlassCard() {
    final hasLocation = _lat != null;

    return _glassCard(
      title: 'الموقع الجغرافي',
      icon: Iconsax.location,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: _cityController,
                hint: 'المدينة (صنعاء)',
                icon: Iconsax.building,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildTextField(
                controller: _districtController,
                hint: 'المنطقة / الحي',
                icon: Iconsax.map_1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _buildTextField(
          controller: _addressController,
          hint: 'تفاصيل العنوان ونقطة دالة مميزة',
          icon: Iconsax.routing,
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: _gettingLocation ? null : _getCurrentLocation,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
            decoration: BoxDecoration(
              color: hasLocation
                  ? Colors.white.withOpacity(0.12)
                  : Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: hasLocation
                    ? Colors.white
                    : Colors.white.withOpacity(0.2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_gettingLocation)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                else
                  Icon(
                    hasLocation ? Iconsax.tick_circle : Iconsax.gps,
                    size: 19,
                    color: Colors.white,
                  ),
                const SizedBox(width: 8),
                Text(
                  _gettingLocation
                      ? 'جاري التقاط الإحداثيات...'
                      : hasLocation
                      ? 'تم تحديد الموقع (${_lat!.toStringAsFixed(3)}, ${_lng!.toStringAsFixed(3)})'
                      : 'التقاط موقعي الحالي تلقائياً (GPS)',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // زر النشر والإرسال
  // ==========================================================

  Widget _buildSubmitButton(bool isCreating) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isCreating ? null : _submit,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isCreating
                    ? [Colors.white24, Colors.white12]
                    : [Colors.white, const Color(0xFFE2E8F0)],
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: isCreating
                  ? []
                  : [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.18),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Center(
              child: isCreating
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Iconsax.send_1,
                          color: Color(0xFF090D16),
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'نشر الإعلان الآن',
                          style: TextStyle(
                            color: Color(0xFF090D16),
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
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

  // ==========================================================
  // مكونات البناء الزجاجية المساعدة
  // ==========================================================

  Widget _glassCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
    Widget? trailing,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.16)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(icon, size: 17, color: Colors.white),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  if (trailing != null) trailing,
                ],
              ),
              const SizedBox(height: 16),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? suffixText,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.045),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.14)),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: Icon(icon, color: Colors.white70, size: 19),
          suffixText: suffixText,
          suffixStyle: const TextStyle(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          errorStyle: const TextStyle(
            color: Color(0xFFFB7185),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String hint,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?>? onChanged,
  }) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.045),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.14)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFF0F172A),
          icon: const Icon(
            Iconsax.arrow_down_1,
            color: Colors.white70,
            size: 16,
          ),
          hint: Text(
            hint,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildSegmentedSelect({
    required String label,
    required Map<String, String> values,
    required String selected,
    required ValueChanged<String> onSelect,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
          ),
          child: Row(
            children: values.entries.map((e) {
              final isCur = e.key == selected;
              return Expanded(
                child: InkWell(
                  onTap: () => onSelect(e.key),
                  borderRadius: BorderRadius.circular(9),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isCur ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      e.value,
                      style: TextStyle(
                        color: isCur
                            ? const Color(0xFF090D16)
                            : const Color(0xFFCBD5E1),
                        fontSize: 12,
                        fontWeight: isCur ? FontWeight.w900 : FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingField(String text) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 1.8,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay(ListingCreating state) {
    final progress = state.progress.clamp(0.0, 1.0);
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.75),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Center(
            child: Container(
              width: 270,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A).withOpacity(0.96),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.22)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      strokeWidth: 3.2,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'جاري نشر الإعلان...',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: Colors.white10,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(progress * 100).round()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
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

  Widget _ambientBackgroundGradients() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -50,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
            Positioned(
              top: 360,
              left: -70,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF38BDF8).withOpacity(0.05),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

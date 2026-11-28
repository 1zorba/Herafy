import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';

import 'package:chatApp/market/Logic/cubit/Listing_market_categories/market_cubit.dart';
import 'package:chatApp/market/Logic/cubit/Listing_market_categories/market_state.dart';
import 'package:chatApp/market/data/repositories/market_category_repository.dart';
import 'package:chatApp/market/data/web/admin/market/categories_CURD.dart';
import 'package:chatApp/market/data/web/admin/market/showListCategoreis.dart';

class AddCategoryScreen extends StatefulWidget {
  const AddCategoryScreen({super.key});

  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController slugController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  File? selectedImage;

  bool isActive = true;
  bool _isSlugManuallyEdited = false;

  @override
  void initState() {
    super.initState();
    nameController.addListener(_autoGenerateSlug);
    slugController.addListener(_handleSlugChanged);
  }

  void _handleSlugChanged() {
    if (slugController.text.isEmpty) return;
    if (!nameController.text.contains(slugController.text)) {
      _isSlugManuallyEdited = true;
    }
  }

  void _autoGenerateSlug() {
    if (_isSlugManuallyEdited) return;

    final text = nameController.text.trim().toLowerCase();
    final slug = text
        .replaceAll(RegExp(r'[^\w\s\u0621-\u064A-]'), '')
        .replaceAll(RegExp(r'\s+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');

    slugController.value = slugController.value.copyWith(
      text: slug,
      selection: TextSelection.collapsed(offset: slug.length),
    );
    setState(() {}); // تحديث بطاقة المعاينة الفورية
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (image == null || !mounted) return;

      setState(() {
        selectedImage = File(image.path);
      });
    } catch (e) {
      if (!mounted) return;
      _showCustomSnackBar(
        context,
        message: 'تعذر اختيار الصورة، يرجى المحاولة ثانية',
        isError: true,
      );
    }
  }

  void removeImage() {
    setState(() {
      selectedImage = null;
    });
  }

  void submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    if (selectedImage == null) {
      _showCustomSnackBar(
        context,
        message: 'يرجى إرفاق صورة غلاف أو أيقونة للفئة أولاً',
        isError: true,
      );
      return;
    }

    final name = nameController.text.trim();
    final slug = slugController.text.trim();

    context.read<MarketCubit>().addCategory(
      name: name,
      slug: slug.isEmpty ? null : slug,
      image: selectedImage,
      isActive: isActive,
    );
  }

  void _showCustomSnackBar(
    BuildContext context, {
    required String message,
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError ? Iconsax.warning_2 : Iconsax.tick_circle,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor:
              isError ? const Color(0xFFF43F5E) : const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
  }

  @override
  void dispose() {
    nameController.removeListener(_autoGenerateSlug);
    slugController.removeListener(_handleSlugChanged);
    nameController.dispose();
    slugController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MarketCubit(
        repository: MarketRepository(
          addCategoryWebService: AddCategoryWebService(),
          showListCategoriesWebService: ShowListCategoriesWebService(),
        ),
      ),
      child: BlocConsumer<MarketCubit, MarketState>(
        listener: (context, state) {
          if (state is CategoryAdded) {
            _showCustomSnackBar(context, message: 'تم حفظ الفئة بنجاح وإضافتها للمتجر');
            Navigator.pop(context, state.category);
          }

          if (state is MarketError) {
            _showCustomSnackBar(context, message: state.message, isError: true);
          }
        },
        builder: (context, state) {
          final bool loading = state is MarketLoading;

          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: const Color(0xFF070B12),
              body: Stack(
                children: [
                  _ambientBackdrop(),
                  SafeArea(
                    child: AbsorbPointer(
                      absorbing: loading,
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        slivers: [
                          _buildModernBar(context, loading),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(18, 8, 18, 36),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // 1. بطاقة المعاينة الحية المباشرة (Live Bento Preview)
                                    _buildLivePreviewCard(),

                                    const SizedBox(height: 20),

                                    // 2. حاضنة وسائط العرض (صورة الغلاف والأيقونة)
                                    _buildMediaUploader(),

                                    const SizedBox(height: 20),

                                    // 3. نموذج تفاصيل الفئة (الاسم والرابط الدائم)
                                    _buildFieldControls(),

                                    const SizedBox(height: 20),

                                    // 4. مفتاح حالة الفئة وتفعيلها في المتجر
                                    _buildStatusToggle(),

                                    const SizedBox(height: 28),

                                    // 5. زر الحفظ والتأكيد
                                    _buildSaveButton(context, loading),
                                  ],
                                ),
                              ),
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
        },
      ),
    );
  }

  // ==========================================================
  // شريط علوي مصقول (Glass Navigation)
  // ==========================================================

  Widget _buildModernBar(BuildContext context, bool loading) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: loading ? null : () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: const Icon(
                  Iconsax.arrow_right_3,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
            const Column(
              children: [
                Text(
                  'استوديو الفئات',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'تهيئة وتخصيص تصنيفات المعروضات',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF38BDF8).withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.25)),
              ),
              child: const Icon(
                Iconsax.box_add,
                size: 20,
                color: Color(0xFF38BDF8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // 1. بطاقة المعاينة الفورية (Live Preview Bento)
  // ==========================================================

  Widget _buildLivePreviewCard() {
    final displayName = nameController.text.trim().isEmpty
        ? 'عنوان الفئة يظهر هنا'
        : nameController.text.trim();

    final displaySlug = slugController.text.trim().isEmpty
        ? 'category-slug'
        : slugController.text.trim();

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF38BDF8).withOpacity(0.12),
                Colors.white.withOpacity(0.02),
              ],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.07),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Iconsax.eye, size: 14, color: Color(0xFF38BDF8)),
                        SizedBox(width: 6),
                        Text(
                          'معاينة حية للمتجر',
                          style: TextStyle(
                            color: Color(0xFF38BDF8),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: isActive
                          ? const Color(0xFF10B981).withOpacity(0.15)
                          : const Color(0xFF64748B).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isActive
                            ? const Color(0xFF10B981).withOpacity(0.3)
                            : const Color(0xFF64748B).withOpacity(0.2),
                      ),
                    ),
                    child: Text(
                      isActive ? 'نشطة في المتجر' : 'غير معروضة',
                      style: TextStyle(
                        color: isActive ? const Color(0xFF10B981) : const Color(0xFF94A3B8),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.12)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: selectedImage != null
                        ? Image.file(selectedImage!, fit: BoxFit.cover)
                        : const Icon(Iconsax.image, color: Color(0xFF64748B), size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Iconsax.link_2, size: 12, color: Color(0xFF64748B)),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '/category/$displaySlug',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 11,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // 2. منطقة رفع واختيار الصور (Media Uploader)
  // ==========================================================

  Widget _buildMediaUploader() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.035),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Iconsax.gallery_export, size: 16, color: Color(0xFF38BDF8)),
                  SizedBox(width: 8),
                  Text(
                    'الهوية البصرية والغلاف',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: pickImage,
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.02),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: selectedImage != null
                          ? const Color(0xFF38BDF8).withOpacity(0.4)
                          : Colors.white.withOpacity(0.09),
                      style: BorderStyle.solid,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: selectedImage == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF38BDF8).withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Iconsax.document_upload,
                                color: Color(0xFF38BDF8),
                                size: 22,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'اضغط لاختيار صورة الغلاف',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'أبعاد مثالية (1:1 أو 16:9) بصيغة PNG أو JPG',
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        )
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(selectedImage!, fit: BoxFit.cover),
                            Container(color: Colors.black.withOpacity(0.35)),
                            Positioned(
                              top: 10,
                              left: 10,
                              child: InkWell(
                                onTap: removeImage,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF43F5E),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Iconsax.trash,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Iconsax.refresh, size: 12, color: Colors.white),
                                    SizedBox(width: 4),
                                    Text(
                                      'اضغط للاستبدال',
                                      style: TextStyle(color: Colors.white, fontSize: 10),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // 3. حقول الإدخال والـ Slug التلقائي
  // ==========================================================

  Widget _buildFieldControls() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.035),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Iconsax.edit_2, size: 16, color: Color(0xFF38BDF8)),
                  SizedBox(width: 8),
                  Text(
                    'البيانات الأساسية',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildDarkInputField(
                controller: nameController,
                label: 'اسم الفئة بالمتجر',
                hint: 'مثال: مواد البناء والسباكة',
                icon: Iconsax.tag,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'الرجاء كتابة اسم الفئة';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              _buildDarkInputField(
                controller: slugController,
                label: 'الرابط الدائم (Slug)',
                hint: 'يتم توليده تلقائياً أو أدخله يدوياً',
                icon: Iconsax.link,
                isSlug: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDarkInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isSlug = false,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: TextFormField(
            controller: controller,
            validator: validator,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Color(0xFF475569), fontSize: 12),
              prefixIcon: Icon(icon, color: const Color(0xFF38BDF8), size: 18),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              errorStyle: const TextStyle(color: Color(0xFFF43F5E), fontSize: 10.5),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // 4. مفتاح تفعيل الفئة
  // ==========================================================

  Widget _buildStatusToggle() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.035),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (isActive ? const Color(0xFF10B981) : const Color(0xFF64748B))
                          .withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isActive ? Iconsax.tick_circle : Iconsax.close_circle,
                      color: isActive ? const Color(0xFF10B981) : const Color(0xFF64748B),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'إتاحة الفئة فوراً للمستخدمين',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        isActive ? 'الفئة ظاهرة في قوائم المتجر' : 'الفئة معطلة مؤقتاً ومخفية',
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
              Switch.adaptive(
                value: isActive,
                activeColor: const Color(0xFF38BDF8),
                activeTrackColor: const Color(0xFF38BDF8).withOpacity(0.3),
                inactiveThumbColor: const Color(0xFF64748B),
                inactiveTrackColor: Colors.white.withOpacity(0.08),
                onChanged: (val) {
                  setState(() {
                    isActive = val;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // 5. زر الحفظ والإرسال
  // ==========================================================

  Widget _buildSaveButton(BuildContext context, bool loading) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: loading ? null : () => submit(context),
          borderRadius: BorderRadius.circular(18),
          splashColor: Colors.white.withOpacity(0.15),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 52,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: loading
                    ? [
                        const Color(0xFF38BDF8).withOpacity(0.3),
                        const Color(0xFF0284C7).withOpacity(0.3),
                      ]
                    : [
                        const Color(0xFF38BDF8),
                        const Color(0xFF0284C7),
                      ],
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: loading
                  ? []
                  : [
                      BoxShadow(
                        color: const Color(0xFF38BDF8).withOpacity(0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
            ),
            child: Center(
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Color(0xFF070B12),
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Iconsax.add_circle, color: Color(0xFF070B12), size: 20),
                        SizedBox(width: 8),
                        Text(
                          'نشر الفئة بالمتجر',
                          style: TextStyle(
                            color: Color(0xFF070B12),
                            fontSize: 15,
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
  // الخلفية المتوهجة الموحدة
  // ==========================================================

  Widget _ambientBackdrop() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -50,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF38BDF8).withOpacity(0.12),
                ),
              ),
            ),
            Positioned(
              top: 320,
              left: -70,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFA855F7).withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              bottom: 40,
              right: 10,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF34D399).withOpacity(0.07),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
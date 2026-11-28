import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:chatApp/market/Logic/cubit/Listing_market_categories/mark_type_cubit.dart';
import 'package:chatApp/market/Logic/cubit/Listing_market_categories/mark_type_state.dart';
import 'package:chatApp/market/presentation/home/widget/admin/type_card_build.dart';
import 'package:chatApp/market/constance/Api.dart';
import 'package:chatApp/market/data/models/markets/market_category.dart';
import 'package:chatApp/market/data/models/markets/market_type.dart';

class MarketTypeAdminScreen extends StatefulWidget {
  final List<MarketCategory> categories;
  const MarketTypeAdminScreen({super.key, required this.categories});

  @override
  State<MarketTypeAdminScreen> createState() => _MarketTypeAdminScreenState();
}

class _MarketTypeAdminScreenState extends State<MarketTypeAdminScreen> {
  static const Color bgDark = Color(0xFF080C14);
  static const Color cyan = Color(0xFF38BDF8);
  static const Color emerald = Color(0xFF10B981);
  static const Color error = Color(0xFFF43F5E);
  static const Color muted = Color(0xFF94A3B8);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bgDark,
        body: Stack(
          children: [
            _ambientGlow(),
            SafeArea(
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  _buildGlassAppBar(),
                  BlocConsumer<MarketTypeCubit, MarketTypeState>(
                    listener: (context, state) {
                      if (state is MarketTypeError)
                        _msg(state.message, isError: true);
                      if (state is TypeAdded) _msg('تمت إضافة النوع بنجاح');
                      if (state is TypeUpdated) _msg('تم تعديل النوع بنجاح');
                      if (state is TypeDeleted) _msg(state.message);
                    },
                    builder: (context, state) {
                      if (state is MarketTypeLoading) {
                        return const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: cyan,
                            ),
                          ),
                        );
                      }
                      if (state is MarketTypeError) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: _errorView(state.message),
                        );
                      }
                      if (state is TypesLoaded) {
                        if (state.types.isEmpty) {
                          return SliverFillRemaining(
                            hasScrollBody: false,
                            child: _emptyView(),
                          );
                        }
                        return SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 90),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) => _typeCard(state.types[index])
                                  .animate()
                                  .fadeIn(
                                    delay: (30 * index).ms,
                                    duration: 250.ms,
                                  )
                                  .slideY(begin: 0.04, end: 0),
                              childCount: state.types.length,
                            ),
                          ),
                        );
                      }
                      return const SliverToBoxAdapter(child: SizedBox.shrink());
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: _buildFab(),
      ),
    );
  }

  // ==========================================
  // Glass AppBar
  // ==========================================
  Widget _buildGlassAppBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                _glassBtn(
                  Iconsax.arrow_right_3,
                  () => Navigator.maybePop(context),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إدارة الأنواع',
                      style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'تهيئة وتصنيف أقسام السوق',
                      style: GoogleFonts.cairo(
                        color: muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            _glassBtn(Iconsax.refresh_2, () {
              HapticFeedback.lightImpact();
              context.read<MarketTypeCubit>().getTypes();
            }),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // Card
  // ==========================================
  Widget _typeCard(MarketType type) {
    final catName = type.categoryName ?? _categoryName(type.categoryId);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _glass(
        padding: const EdgeInsets.all(12),
        radius: 20,
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 72,
                height: 72,
                color: Colors.white.withOpacity(0.04),
                child: type.image != null && type.image!.trim().isNotEmpty
                    ? Image.network(
                        _imageUrl(type.image!),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Iconsax.category,
                          color: muted,
                          size: 24,
                        ),
                      )
                    : const Icon(Iconsax.category, color: cyan, size: 24),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          type.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '#${type.sortOrder}',
                          style: GoogleFonts.cairo(
                            color: cyan,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(Iconsax.folder_2, color: muted, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        catName,
                        style: GoogleFonts.cairo(
                          color: muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: (type.isActive ? emerald : error).withOpacity(
                        0.12,
                      ),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: (type.isActive ? emerald : error).withOpacity(
                          0.3,
                        ),
                      ),
                    ),
                    child: Text(
                      type.isActive ? 'نشط' : 'غير نشط',
                      style: GoogleFonts.cairo(
                        color: type.isActive ? emerald : error,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Iconsax.more, color: muted, size: 18),
              color: const Color(0xFF0F172A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: Colors.white.withOpacity(0.1)),
              ),
              onSelected: (val) {
                if (val == 'edit') _showTypeSheet(type: type);
                if (val == 'delete') _confirmDelete(type);
              },
              itemBuilder: (_) => [
                _popItem('edit', 'تعديل', Iconsax.edit_2, cyan),
                _popItem('delete', 'حذف', Iconsax.trash, error),
              ],
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _popItem(
    String val,
    String text,
    IconData icon,
    Color c,
  ) => PopupMenuItem(
    value: val,
    child: Row(
      children: [
        Icon(icon, color: c, size: 16),
        const SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  // ==========================================
  // Bottom Sheet (Add / Edit)
  // ==========================================
  void _showTypeSheet({MarketType? type}) {
    HapticFeedback.lightImpact();
    final nameCtrl = TextEditingController(text: type?.name ?? '');
    final slugCtrl = TextEditingController(text: type?.slug ?? '');
    final descCtrl = TextEditingController(text: type?.description ?? '');
    final sortCtrl = TextEditingController(
      text: type?.sortOrder.toString() ?? '0',
    );
    int? catId = type?.categoryId;
    bool active = type?.isActive ?? true;
    File? imgFile;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.9,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: cyan.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    20,
                    10,
                    20,
                    MediaQuery.of(ctx).viewInsets.bottom + 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        type == null ? 'إضافة نوع جديد' : 'تعديل النوع',
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Image Selector
                      GestureDetector(
                        onTap: () async {
                          final source = await chooseImageSource(context);
                          if (source != null) {
                            final p = await ImagePicker().pickImage(
                              source: source,
                              imageQuality: 85,
                            );
                            if (p != null) setS(() => imgFile = File(p.path));
                          }
                        },
                        child: Container(
                          height: 110,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.08),
                            ),
                          ),
                          child: imgFile != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.file(
                                    imgFile!,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : (type?.image?.isNotEmpty ?? false)
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.network(
                                    _imageUrl(type!.image!),
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Iconsax.camera,
                                      color: cyan,
                                      size: 26,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'انقر لتحديد صورة النوع',
                                      style: GoogleFonts.cairo(
                                        color: muted,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Category Dropdown
                      DropdownButtonFormField<int>(
                        value: catId,
                        dropdownColor: const Color(0xFF0F172A),
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: _inputDec(
                          'الفئة الرئيسية',
                          Iconsax.folder_2,
                        ),
                        items: widget.categories
                            .map(
                              (c) => DropdownMenuItem(
                                value: c.id,
                                child: Text(c.name),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setS(() => catId = v),
                      ),
                      const SizedBox(height: 12),
                      _field(nameCtrl, 'اسم النوع (مثال: تويوتا)', Iconsax.tag),
                      const SizedBox(height: 12),
                      _field(
                        slugCtrl,
                        'الرابط (Slug - اختياري)',
                        Iconsax.link,
                        ltr: true,
                      ),
                      const SizedBox(height: 12),
                      _field(
                        descCtrl,
                        'الوصف (اختياري)',
                        Iconsax.note_text,
                        lines: 2,
                      ),
                      const SizedBox(height: 12),
                      _field(sortCtrl, 'الترتيب', Iconsax.sort, num: true),
                      const SizedBox(height: 14),
                      // Switch
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'تفعيل النوع بالسوق',
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        value: active,
                        activeColor: cyan,
                        onChanged: (v) => setS(() => active = v),
                      ),
                      const SizedBox(height: 18),
                      // Submit
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cyan,
                            foregroundColor: bgDark,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () async {
                            if (catId == null || nameCtrl.text.trim().isEmpty) {
                              _msg(
                                'يرجى تحديد الفئة واسم النوع',
                                isError: true,
                              );
                              return;
                            }
                            final cubit = context.read<MarketTypeCubit>();
                            Navigator.pop(ctx);
                            if (type == null) {
                              await cubit.addType(
                                categoryId: catId!,
                                name: nameCtrl.text.trim(),
                                slug: slugCtrl.text.trim().isEmpty
                                    ? null
                                    : slugCtrl.text.trim(),
                                description: descCtrl.text.trim().isEmpty
                                    ? null
                                    : descCtrl.text.trim(),
                                image: imgFile?.path,
                                sortOrder:
                                    int.tryParse(sortCtrl.text.trim()) ?? 0,
                                isActive: active,
                              );
                            } else {
                              await cubit.updateType(
                                id: type.id,
                                categoryId: catId!,
                                name: nameCtrl.text.trim(),
                                slug: slugCtrl.text.trim().isEmpty
                                    ? null
                                    : slugCtrl.text.trim(),
                                description: descCtrl.text.trim().isEmpty
                                    ? null
                                    : descCtrl.text.trim(),
                                image: imgFile?.path,
                                sortOrder:
                                    int.tryParse(sortCtrl.text.trim()) ?? 0,
                                isActive: active,
                              );
                            }
                          },
                          child: Text(
                            type == null ? 'إضافة النوع' : 'حفظ التعديلات',
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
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
      ),
    );
  }

  // ==========================================
  // Form Field Widget
  // ==========================================
  Widget _field(
    TextEditingController c,
    String hint,
    IconData i, {
    bool ltr = false,
    int lines = 1,
    bool num = false,
  }) {
    return TextFormField(
      controller: c,
      maxLines: lines,
      keyboardType: num ? TextInputType.number : TextInputType.text,
      textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
      style: GoogleFonts.cairo(
        color: Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      decoration: _inputDec(hint, i),
    );
  }

  InputDecoration _inputDec(String hint, IconData i) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.cairo(color: muted, fontSize: 12),
      prefixIcon: Icon(i, color: cyan, size: 18),
      filled: true,
      fillColor: Colors.white.withOpacity(0.04),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }

  // ==========================================
  // Actions & Dialogs
  // ==========================================
  void _confirmDelete(MarketType type) {
    HapticFeedback.heavyImpact();
    showDialog(
      context: context,
      builder: (dCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: error.withOpacity(0.3)),
          ),
          title: Text(
            'حذف النوع',
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: Text(
            'هل أنت متأكد من حذف "${type.name}"؟',
            style: GoogleFonts.cairo(color: muted, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dCtx),
              child: Text(
                'إلغاء',
                style: GoogleFonts.cairo(
                  color: muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: error,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              onPressed: () {
                Navigator.pop(dCtx);
                context.read<MarketTypeCubit>().deleteType(type.id);
              },
              child: Text(
                'حذف',
                style: GoogleFonts.cairo(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFab() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: cyan.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: FloatingActionButton.extended(
        backgroundColor: cyan,
        foregroundColor: bgDark,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => _showTypeSheet(),
        icon: const Icon(Iconsax.add, size: 20),
        label: Text(
          'نوع جديد',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 13.5),
        ),
      ),
    );
  }

  Widget _emptyView() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Iconsax.box_remove, color: muted.withOpacity(0.5), size: 54),
        const SizedBox(height: 12),
        Text(
          'لا توجد أنواع حالياً',
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          'انقر على زر "نوع جديد" للبدء بالإدخال',
          style: GoogleFonts.cairo(color: muted, fontSize: 12),
        ),
      ],
    ),
  );

  Widget _errorView(String m) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Iconsax.warning_2, color: error, size: 42),
        const SizedBox(height: 10),
        Text(
          'تعذر تحميل البيانات',
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(m, style: GoogleFonts.cairo(color: muted, fontSize: 12)),
      ],
    ),
  );

  void _msg(String text, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: (isError ? error : emerald).withOpacity(0.35),
            ),
          ),
          content: Text(
            text,
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
        ),
      );
  }

  String _categoryName(int id) => widget.categories
      .firstWhere(
        (c) => c.id == id,
        orElse: () => MarketCategory(id: 0, name: 'غير معروف', status: null),
      )
      .name;

  String _imageUrl(String img) => img.startsWith('http')
      ? img
      : '${MarketApi.serverUrl}/storage/${img.replaceFirst(RegExp(r'^/+'), '')}';

  Widget _glassBtn(IconData icon, VoidCallback onTap) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    ),
  );

  Widget _glass({
    required Widget child,
    required EdgeInsetsGeometry padding,
    required double radius,
  }) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: child,
      ),
    ),
  );

  Widget _ambientGlow() => Positioned.fill(
    child: IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -60,
            right: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cyan.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            bottom: 60,
            left: -60,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: emerald.withOpacity(0.06),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
